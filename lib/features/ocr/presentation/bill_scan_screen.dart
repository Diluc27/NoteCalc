import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/animations/motion.dart';
import '../../../core/parsing/line_parser.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../notes/providers/notes_providers.dart';
import '../../settings/providers/settings_providers.dart';
import '../domain/bill_line_grouper.dart';
import '../domain/bill_scan_result.dart';

enum BillScanStage { picking, scanning, review, empty, error }

class BillScanScreen extends ConsumerStatefulWidget {
  const BillScanScreen({super.key, this.initialSource});

  /// If provided, the source picker is skipped.
  final ImageSource? initialSource;

  @override
  ConsumerState<BillScanScreen> createState() => _BillScanScreenState();
}

class _BillScanScreenState extends ConsumerState<BillScanScreen> {
  final _picker = ImagePicker();
  final _grouper = const BillLineGrouper();

  BillScanStage _stage = BillScanStage.picking;
  String? _message;
  String? _detail;
  List<BillCandidateLine> _candidates = const [];
  final List<TextEditingController> _controllers = [];
  final List<bool> _selected = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initialSource != null) {
        _pickAndScan(widget.initialSource!);
      } else {
        _showSourcePicker();
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _showSourcePicker() async {
    final source = await AppBottomSheet.show<ImageSource>(
      context,
      isScrollControlled: false,
      builder: (sheetContext) {
        final t = sheetContext.tokens;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    'Scan bill',
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Take photo'),
                  subtitle: const Text('Use the camera to scan a bill'),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from gallery'),
                  subtitle: const Text('Pick an existing photo'),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.close_rounded),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (source == null) {
      context.pop();
      return;
    }
    await _pickAndScan(source);
  }

  Future<void> _pickAndScan(ImageSource source) async {
    setState(() {
      _stage = BillScanStage.picking;
      _message = null;
      _detail = null;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 100,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (!mounted) return;
      if (picked == null) {
        // User cancelled picker.
        context.pop();
        return;
      }
      await _scanFile(picked.path);
    } on Exception catch (e) {
      if (!mounted) return;
      _handlePickError(e, source);
    }
  }

  void _handlePickError(Exception e, ImageSource source) {
    final name = e.toString().toLowerCase();
    final permissionDenied = name.contains('permission') ||
        name.contains('denied') ||
        name.contains('access');
    final cameraUnavailable = name.contains('camera') && name.contains('available');

    if (permissionDenied) {
      setState(() {
        _stage = BillScanStage.error;
        _message = source == ImageSource.camera
            ? 'Camera permission is needed'
            : 'Photo access is needed';
        _detail =
            'Allow access in system settings, then try again. You can also pick a photo from the gallery.';
      });
      return;
    }

    if (cameraUnavailable) {
      setState(() {
        _stage = BillScanStage.error;
        _message = 'Camera is not available';
        _detail = 'Try choosing a photo from the gallery instead.';
      });
      return;
    }

    setState(() {
      _stage = BillScanStage.error;
      _message = 'Could not open the image';
      _detail = 'Please try again with a different photo.';
    });
  }

  Future<void> _scanFile(String path) async {
    setState(() {
      _stage = BillScanStage.scanning;
      _message = 'Scanning bill…';
      _detail = 'Reading text on your device. No network is used.';
    });

    final file = File(path);
    if (!await file.exists()) {
      if (!mounted) return;
      setState(() {
        _stage = BillScanStage.error;
        _message = 'Image not found';
        _detail = 'The selected image could not be opened.';
      });
      return;
    }

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(path);
      final recognized = await recognizer.processImage(input);
      if (!mounted) return;

      final items = <OcrTextItem>[];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final text = line.text.trim();
          if (text.isEmpty) continue;
          items.add(OcrTextItem.fromRect(text, line.boundingBox));
        }
      }

      if (items.isEmpty) {
        setState(() {
          _stage = BillScanStage.empty;
          _message = 'No text found';
          _detail =
              'Try a clearer photo with good lighting, or enter the bill manually.';
        });
        return;
      }

      final candidates = _grouper.buildCandidates(items);
      if (candidates.isEmpty) {
        setState(() {
          _stage = BillScanStage.empty;
          _message = 'No bill lines detected';
          _detail =
              'Text was found, but it did not look like item lines. Try a clearer photo or enter the bill manually.';
        });
        return;
      }

      final amountCount = candidates.where((c) => c.amount != null).length;
      final lowConfidence = amountCount == 0;

      _setCandidates(candidates);

      if (lowConfidence) {
        // Still show review, but with a warning.
        setState(() {
          _stage = BillScanStage.review;
          _message = 'Low confidence result';
          _detail =
              'Text was found, but no amounts were detected. Review the lines carefully before adding them.';
        });
      } else {
        setState(() {
          _stage = BillScanStage.review;
          _message = null;
          _detail = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = BillScanStage.error;
        _message = 'Could not scan this image';
        _detail = 'Try a different photo. On-device text recognition failed for this image.';
      });
    } finally {
      await recognizer.close();
    }
  }

  void _setCandidates(List<BillCandidateLine> candidates) {
    for (final c in _controllers) {
      c.dispose();
    }
    _controllers.clear();
    _selected.clear();
    _candidates = candidates;
    for (final c in candidates) {
      _controllers.add(TextEditingController(text: c.text));
      _selected.add(c.suggested);
    }
  }

  void _removeLine(int index) {
    setState(() {
      _controllers[index].dispose();
      _controllers.removeAt(index);
      _selected.removeAt(index);
      final next = List<BillCandidateLine>.from(_candidates)..removeAt(index);
      _candidates = next;
    });
  }

  List<String> _selectedLines() {
    final lines = <String>[];
    for (var i = 0; i < _controllers.length; i++) {
      if (!_selected[i]) continue;
      final text = _controllers[i].text.trim();
      if (text.isEmpty) continue;
      // Ensure it parses cleanly; keep as typed (parser handles it).
      lines.add(text);
    }
    return lines;
  }

  Future<void> _addToNote() async {
    final lines = _selectedLines();
    if (lines.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'Select at least one line to add',
        icon: Icons.info_outline_rounded,
      );
      return;
    }

    final action = await _showDestinationPicker();
    if (action == null || !mounted) return;

    final notesRepo = ref.read(notesRepositoryProvider);
    final customEmoji = ref.read(customEmojiMapProvider).value ?? const <String, String>{};
    final contentToAppend = lines.join('\n');

    try {
      if (action.createNew) {
        final folderId =
            ref.read(selectedFolderProvider) ?? ref.read(defaultFolderIdProvider);
        final title = action.title?.trim().isNotEmpty == true
            ? action.title!.trim()
            : 'Scanned bill';
        final total = _computeTotal(contentToAppend, customEmoji);
        final id = await notesRepo.createNote(
          title: title,
          content: contentToAppend,
          folderId: folderId,
        );
        // updateNote also persists total.
        await notesRepo.updateNote(
          id: id,
          title: title,
          content: contentToAppend,
          total: total,
        );
        if (!mounted) return;
        context.go('/notes/$id');
        return;
      }

      // Append to existing note.
      final note = action.note!;
      final existing = note.content.trimRight();
      final merged = existing.isEmpty ? contentToAppend : '$existing\n$contentToAppend';
      final total = _computeTotal(merged, customEmoji);
      await notesRepo.updateNote(
        id: note.id,
        title: note.title,
        content: merged,
        total: total,
      );
      if (!mounted) return;
      context.go('/notes/${note.id}');
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: 'Could not add the scanned lines. Please try again.',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  double _computeTotal(String content, Map<String, String> customEmoji) {
    var total = 0.0;
    for (final raw in content.split('\n')) {
      final parsed = parseLine(raw, customEmoji: customEmoji);
      total += parsed.amount ?? 0.0;
    }
    return total;
  }

  Future<_ScanDestination?> _showDestinationPicker() async {
    final notes = ref.read(activeNotesProvider).value ?? const <Note>[];
    final titleController = TextEditingController(text: 'Scanned bill');
    final result = await AppBottomSheet.show<_ScanDestination>(
      context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final t = sheetContext.tokens;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: 8,
              right: 8,
              top: 8,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Add to note',
                      style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                            color: t.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      'Create a new note or append to an existing one.',
                      style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                            color: t.textSecondary,
                          ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'New note title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.note_add_outlined),
                    title: const Text('Create new note'),
                    onTap: () => Navigator.of(sheetContext).pop(
                      _ScanDestination.createNew(titleController.text),
                    ),
                  ),
                  if (notes.isNotEmpty) ...[
                    const Divider(height: 16),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        'Or append to an existing note',
                        style: Theme.of(sheetContext).textTheme.labelLarge?.copyWith(
                              color: t.textSecondary,
                            ),
                      ),
                    ),
                    for (final note in notes.take(20))
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(
                          note.title.trim().isEmpty ? 'Untitled note' : note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          note.content.trim().isEmpty
                              ? 'Empty note'
                              : note.content.split('\n').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(
                          _ScanDestination.appendTo(note),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    titleController.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_stage) {
      BillScanStage.review => 'Review scanned lines',
      _ => 'Scan bill',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_stage == BillScanStage.review)
            TextButton(
              onPressed: _showSourcePicker,
              child: const Text('Rescan'),
            ),
          if (_stage == BillScanStage.error || _stage == BillScanStage.empty)
            TextButton(
              onPressed: _showSourcePicker,
              child: const Text('Try again'),
            ),
        ],
      ),
      body: ContentWidth(
        child: AnimatedSwitcher(
          duration: AppMotion.base,
          child: switch (_stage) {
            BillScanStage.picking || BillScanStage.scanning => _buildStatus(
                context,
                icon: Icons.document_scanner_outlined,
                title: _message ?? 'Scanning bill…',
                detail: _detail ?? 'Reading text on your device. No network is used.',
                showProgress: true,
              ),
            BillScanStage.empty => _buildStatus(
                context,
                icon: Icons.search_off_rounded,
                title: _message ?? 'No text found',
                detail: _detail ??
                    'Try a clearer photo with good lighting, or enter the bill manually.',
                showProgress: false,
              ),
            BillScanStage.error => _buildStatus(
                context,
                icon: Icons.error_outline_rounded,
                title: _message ?? 'Could not scan this image',
                detail: _detail ?? 'Please try again.',
                showProgress: false,
              ),
            BillScanStage.review => _buildReview(context),
          },
        ),
      ),
      bottomNavigationBar: _stage == BillScanStage.review
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: PressableScale(
                  child: FilledButton.icon(
                    onPressed: _addToNote,
                    icon: const Icon(Icons.playlist_add_rounded),
                    label: Text('Add ${_selectedLines().length} lines to note'),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatus(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String detail,
    required bool showProgress,
  }) {
    final t = context.tokens;
    return Center(
      key: ValueKey(title),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: t.textSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: t.textSecondary,
                  ),
            ),
            if (showProgress) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReview(BuildContext context) {
    final t = context.tokens;
    final selectedCount = _selected.where((v) => v).length;
    return ListView(
      key: const ValueKey('review'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        if (_message != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(t.radius14),
              border: Border.all(color: t.warning.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: t.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_message!}${_detail == null ? '' : ' $_detail'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: t.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'Review $selectedCount of ${_candidates.length} lines selected. Edit text, uncheck lines you don\'t want, or remove them.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: t.textSecondary,
              ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _candidates.length; i++) _buildCandidateRow(context, i),
      ],
    );
  }

  Widget _buildCandidateRow(BuildContext context, int index) {
    final t = context.tokens;
    final candidate = _candidates[index];
    final reasonLabel = switch (candidate.reason) {
      BillLineSuggestionReason.likelyTotal => 'Likely total',
      BillLineSuggestionReason.likelySubtotal => 'Likely subtotal',
      BillLineSuggestionReason.likelyTax => 'Likely tax/charge',
      BillLineSuggestionReason.noAmount => 'No amount detected',
      BillLineSuggestionReason.normal => null,
      BillLineSuggestionReason.empty => null,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: t.surfaceRaised,
          borderRadius: BorderRadius.circular(t.radius14),
          border: Border.all(color: t.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _selected[index],
                onChanged: (v) => setState(() => _selected[index] = v ?? false),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _controllers[index],
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(),
                        hintText: 'Item and amount',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (reasonLabel != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        reasonLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: t.textSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove line',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => _removeLine(index),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanDestination {
  const _ScanDestination._({required this.createNew, this.note, this.title});
  const _ScanDestination.createNew(String title)
      : this._(createNew: true, title: title);
  const _ScanDestination.appendTo(Note note)
      : this._(createNew: false, note: note);

  final bool createNew;
  final Note? note;
  final String? title;
}
