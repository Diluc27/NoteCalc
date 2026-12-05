import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/animations/motion.dart';
import '../../../core/parsing/line_emoji.dart';
import '../../../core/parsing/note_parser.dart';
import '../../../core/parsing/number_words_parser.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/app_logger.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/emoji_badge.dart';
import '../../../core/widgets/emoji_picker_sheet.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../export/domain/export_document.dart';
import '../../export/presentation/note_export_sheet.dart';
import '../../folders/presentation/widgets/folder_widgets.dart';
import '../../folders/providers/folders_providers.dart';
import '../../lock/presentation/lock_support.dart';
import '../../lock/services/lock_auth_service.dart';
import '../../lock/services/lock_platform_service.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/notes_providers.dart';
import 'widgets/tag_picker_sheet.dart';


AppLocalizations _l10n(BuildContext context) {
  return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      lookupAppLocalizations(const Locale('en'));
}
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, required this.noteId});
  final int noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen>
    with WidgetsBindingObserver {
  // â”€â”€ State â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  late final TextEditingController _titleController;
  final List<TextEditingController> _lineControllers = [];
  final List<FocusNode> _lineFocusNodes = [];
  List<String> _lines = [''];
  Note? _note;
  double _total = 0.0;
  bool _loaded = false;

  /// True while a locked note is open but has not been authenticated yet.
  bool _locked = false;
  bool _authenticating = false;
  bool _lockAuthenticated = false;
  bool _secureWindowApplied = false;
  DateTime? _backgroundedAt;
  late final LockPlatformService _lockPlatform;

  Timer? _saveTimer;
  Timer? _totalTimer;
  bool _dirty = false;

  // â”€â”€ Speech dictation (Phase 12b) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _speechInitializing = false;
  int _dictationLineIndex = -1;
  String _dictationBaseText = '';

  // â”€â”€ Lifecycle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  void initState() {
    super.initState();
    _lockPlatform = ref.read(lockPlatformServiceProvider);
    WidgetsBinding.instance.addObserver(this);
    _titleController = TextEditingController();
    _addLineController('');
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note =
        await ref.read(notesRepositoryProvider).getNoteById(widget.noteId);
    if (note == null || !mounted) return;

    if (note.isLocked) {
      setState(() {
        _note = note;
        _locked = true;
        _loaded = true;
      });
      _applySecureWindow(true);
      final unlocked = await _authenticateForUnlock();
      if (!mounted || !unlocked) return;
      await _applyNote(note);
      return;
    }

    await _applyNote(note);
  }

  Future<void> _applyNote(Note note) async {
    final rawLines =
        note.content.isEmpty ? [''] : note.content.split('\n');

    // Rebuild controllers to match loaded lines
    _disposeLineControllers();
    for (final line in rawLines) {
      _addLineController(line);
    }

    if (!mounted) return;
    setState(() {
      _titleController.text = note.title;
      _lines = List<String>.from(rawLines);
      _note = note;
      _loaded = true;
      _locked = false;
      _lockAuthenticated = note.isLocked;
    });

    _recomputeTotal();

    // Auto-focus title if it's empty (new note)
    if (note.title.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) FocusScope.of(context).requestFocus(FocusNode());
      });
    }
  }

  Future<bool> _authenticateForUnlock() async {
    final result = await _authenticate('Unlock this private note');
    if (!mounted) return false;
    if (result == LockAuthResult.success) {
      setState(() => _lockAuthenticated = true);
      return true;
    }
    if (result == LockAuthResult.unavailable) {
      await showNoSecureLockScreenDialog(context, ref);
    }
    return false;
  }

  Future<LockAuthResult> _authenticate(String reason) async {
    if (_authenticating) return LockAuthResult.failed;
    _authenticating = true;
    try {
      return await ref.read(lockAuthServiceProvider).authenticate(reason);
    } finally {
      _authenticating = false;
    }
  }

  /// Authenticates for an action that exposes locked content (export, share,
  /// duplicate or changing the lock itself).
  Future<bool> _requireAuthentication(String action) async {
    final result = await _authenticate('Authenticate to $action this note');
    if (!mounted) return false;
    switch (result) {
      case LockAuthResult.success:
        return true;
      case LockAuthResult.unavailable:
        await showNoSecureLockScreenDialog(context, ref);
        return false;
      case LockAuthResult.cancelled:
        return false;
      case LockAuthResult.failed:
      case LockAuthResult.error:
        AppSnackBar.show(
          context,
          message: 'Authentication required to $action this note',
          icon: Icons.lock_outline_rounded,
        );
        return false;
    }
  }

  void _applySecureWindow(bool secure) {
    if (_secureWindowApplied == secure) return;
    _secureWindowApplied = secure;
    unawaited(_lockPlatform.setSecure(secure));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Flush autosave immediately on lifecycle transitions so no keystroke is
    // lost when the app is backgrounded or the activity is paused.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (!_authenticating && _loaded && !_locked) {
        unawaited(flushPendingSave());
      }
    }

    // Ignore the lifecycle churn caused by the system authentication prompt.
    if (_authenticating || !(_note?.isLocked ?? false)) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
      if (ref.read(autoLockDelayProvider) == AutoLockDelay.immediately) {
        _relockAndClose();
      }
    } else if (state == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (since == null) return;
      final delay = ref.read(autoLockDelayProvider);
      if (delay == AutoLockDelay.immediately) {
        _relockAndClose();
      } else if (DateTime.now().difference(since) >= delay.duration) {
        _relockAndClose();
      }
    }
  }

  void _relockAndClose() {
    if (!mounted || !_lockAuthenticated) return;
    setState(() {
      _lockAuthenticated = false;
      _locked = true;
    });
    _close();
  }

  void _addLineController(String text) {
    _lineControllers.add(TextEditingController(text: text));
    _lineFocusNodes.add(FocusNode());
  }

  void _disposeLineControllers() {
    for (final c in _lineControllers) {
      c.dispose();
    }
    for (final f in _lineFocusNodes) {
      f.dispose();
    }
    _lineControllers.clear();
    _lineFocusNodes.clear();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_secureWindowApplied) {
      unawaited(_lockPlatform.setSecure(false));
    }
    unawaited(_speech.stop());
    // Best-effort flush: cancel the debounce and write immediately so a
    // system back / route pop does not lose the last keystroke.
    _saveTimer?.cancel();
    _saveTimer = null;
    if (_dirty && _loaded) {
      _dirty = false;
      unawaited(ref.read(notesRepositoryProvider).updateNote(
            id: widget.noteId,
            title: _titleController.text,
            content: _lines.join('\n'),
            total: _total,
          ));
    }
    _totalTimer?.cancel();
    _titleController.dispose();
    _disposeLineControllers();
    super.dispose();
  }

  // â”€â”€ Line editing â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  void _onLineChanged(int index, String value) {
    // Detect Enter key via newline character inserted by the soft keyboard
    if (value.contains('\n')) {
      final parts = value.split('\n');
      _lineControllers[index].text = parts[0];
      _lines[index] = parts[0];
      _insertLineAfter(index, parts.sublist(1).join(''));
      return;
    }
    _lines[index] = value;
    setState(() {}); // rebuild emoji/amount display
    _scheduleTotal();
    _scheduleSave();
  }

  void _insertLineAfter(int index, String initialText) {
    setState(() {
      _lines.insert(index + 1, initialText);
      final ctrl = TextEditingController(text: initialText);
      final node = FocusNode();
      _lineControllers.insert(index + 1, ctrl);
      _lineFocusNodes.insert(index + 1, node);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lineFocusNodes[index + 1].requestFocus();
      _lineControllers[index + 1].selection = TextSelection.collapsed(
        offset: _lineControllers[index + 1].text.length,
      );
    });
    _scheduleTotal();
    _scheduleSave();
  }

  KeyEventResult _onLineKeyEvent(int index, FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        index > 0 &&
        _lineControllers[index].text.isEmpty) {
      _mergeLinesUp(index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _mergeLinesUp(int index) {
    final ctrl = _lineControllers.removeAt(index);
    final node = _lineFocusNodes.removeAt(index);
    _lines.removeAt(index);
    ctrl.dispose();
    node.dispose();

    setState(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lineFocusNodes[index - 1].requestFocus();
      _lineControllers[index - 1].selection = TextSelection.collapsed(
        offset: _lineControllers[index - 1].text.length,
      );
    });
    _scheduleTotal();
    _scheduleSave();
  }

  // â”€â”€ Total & save â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // â”€â”€ Speech dictation (Phase 12b) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  int _currentLineIndex() {
    for (var i = 0; i < _lineFocusNodes.length; i++) {
      if (_lineFocusNodes[i].hasFocus) return i;
    }
    return _lines.isEmpty ? -1 : _lines.length - 1;
  }

  Future<void> _toggleDictation() async {
    if (_isListening) {
      await _stopDictation();
      return;
    }
    await _startDictation();
  }

  Future<void> _startDictation() async {
    if (_speechInitializing || _locked || !_loaded) return;
    final lineIndex = _currentLineIndex();
    if (lineIndex < 0) return;

    setState(() => _speechInitializing = true);
    try {
      final available = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
      );
      if (!mounted) return;
      if (!available) {
        setState(() => _speechInitializing = false);
        _showDictationUnavailable();
        return;
      }

      // speech_to_text requests mic+speech permission on initialize. If the
      // user denied access, show a clear rationale and a graceful disabled state.
      final hasPermission = await _speech.hasPermission;
      if (!hasPermission) {
        setState(() => _speechInitializing = false);
        _showDictationPermissionDenied();
        return;
      }

      _dictationLineIndex = lineIndex;
      _dictationBaseText = _lineControllers[lineIndex].text;

      setState(() {
        _speechInitializing = false;
        _isListening = true;
      });

      await _speech.listen(
        onResult: _onSpeechResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(minutes: 2),
          pauseFor: const Duration(seconds: 3),
          autoPunctuation: true,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Speech init failed', e, st);
      if (!mounted) return;
      setState(() {
        _speechInitializing = false;
        _isListening = false;
      });
      _showDictationUnavailable();
    }
  }

  Future<void> _stopDictation() async {
    if (!_isListening && !_speechInitializing) return;
    try {
      await _speech.stop();
    } catch (_) {
      // Ignore stop errors; status callback will reset state.
    }
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _speechInitializing = false;
    });
  }

  void _onSpeechStatus(String status) {
    if (!mounted) return;
    if (status == 'notListening' || status == 'done') {
      final wasListening = _isListening;
      setState(() {
        _isListening = false;
        _speechInitializing = false;
      });
      // A pause/end-of-utterance starts the next line (Phase 12b).
      if (wasListening &&
          _dictationLineIndex >= 0 &&
          _dictationLineIndex < _lines.length) {
        final currentText = _lineControllers[_dictationLineIndex].text.trim();
        if (currentText.isNotEmpty) {
          _insertLineAfter(_dictationLineIndex, '');
        }
        // Prevent double-advance when both a final result and a pause status fire.
        _dictationLineIndex = -1;
        _dictationBaseText = '';
      }
    } else if (status == 'listening') {
      setState(() => _isListening = true);
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    final permanent = error.permanent;
    final msg = error.errorMsg.toLowerCase();
    final isPermission = msg.contains('permission') || msg.contains('denied');
    setState(() {
      _isListening = false;
      _speechInitializing = false;
    });
    if (isPermission) {
      _showDictationPermissionDenied();
      return;
    }
    if (permanent) {
      AppLogger.error('Speech error', error.errorMsg);
      AppSnackBar.show(
        context,
        message: 'Voice input is unavailable. Check microphone access.',
        icon: Icons.mic_off_rounded,
      );
    }
    // Non-permanent errors (e.g. no match) are ignored so the user can retry.
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    if (_dictationLineIndex < 0 || _dictationLineIndex >= _lines.length) return;

    final raw = result.recognizedWords.trim();
    if (raw.isEmpty) return;

    final newLinePattern = RegExp(r'\bnew\s+line\b|\bnewline\b', caseSensitive: false);
    final hasNewLineCommand = newLinePattern.hasMatch(raw);

    // Only act on "new line" commands on final results to avoid creating
    // duplicate lines from repeated partial updates.
    if (!result.finalResult) {
      final preview = raw.replaceAll(newLinePattern, ' ').trim();
      final parsed = parseSpokenNumbers(preview);
      _setLineText(_dictationLineIndex, _joinDictation(_dictationBaseText, parsed));
      return;
    }

    final segments = raw
        .split(newLinePattern)
        .map((s) => parseSpokenNumbers(s.trim()))
        .toList();
    if (segments.isEmpty) return;

    final first = segments.first;
    _setLineText(_dictationLineIndex, _joinDictation(_dictationBaseText, first));

    // Explicit "new line" commands commit segments into new lines.
    if (hasNewLineCommand && segments.length > 1) {
      var targetIndex = _dictationLineIndex;
      for (var i = 1; i < segments.length; i++) {
        final segment = segments[i];
        final isLast = i == segments.length - 1;
        if (segment.isEmpty && !isLast) {
          _insertLineAfter(targetIndex, '');
          targetIndex = targetIndex + 1;
          continue;
        }
        _insertLineAfter(targetIndex, segment);
        targetIndex = targetIndex + 1;
        if (isLast) {
          _dictationLineIndex = targetIndex;
          _dictationBaseText = '';
        }
      }
      if (segments.last.isEmpty) {
        _dictationLineIndex = targetIndex;
        _dictationBaseText = '';
      }
      // The line was already advanced by the command; pause handler should not
      // add another empty line for this same utterance.
      if (_dictationLineIndex >= 0 &&
          _dictationLineIndex < _lines.length &&
          _lineControllers[_dictationLineIndex].text.trim().isEmpty) {
        // Landed on a fresh empty line - keep it as the next dictation target.
      } else {
        // Landed on a line with content; mark as consumed so pause won't double-add.
        _dictationLineIndex = -1;
        _dictationBaseText = '';
      }
      return;
    }

    // Final result with no new-line command: commit this utterance and let the
    // pause status advance to the next line.
    _dictationBaseText = _lineControllers[_dictationLineIndex].text;
  }

  String _joinDictation(String base, String dictated) {
    if (dictated.isEmpty) return base;
    if (base.isEmpty) return dictated;
    final separator = base.endsWith(' ') ? '' : ' ';
    return '$base$separator$dictated';
  }

  void _setLineText(int index, String text) {
    if (index < 0 || index >= _lines.length) return;
    _lines[index] = text;
    final controller = _lineControllers[index];
    controller.value = controller.value.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
      composing: TextRange.empty,
    );
    setState(() {});
    _scheduleTotal();
    _scheduleSave();
  }

  void _showDictationPermissionDenied() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final t = dialogContext.tokens;
        return AlertDialog(
          title: Text(
            'Microphone permission needed',
            style: AppTypeScale.title(
              context: dialogContext,
              color: t.textPrimary,
            ),
          ),
          content: Text(
            'NoteCalc needs microphone and speech recognition access to turn your voice into note lines. You can allow access in system settings.',
            style: AppTypeScale.body(
              context: dialogContext,
              color: t.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Not now'),
            ),
          ],
        );
      },
    );
  }

  void _showDictationUnavailable() {
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: 'Voice input is not available on this device.',
      icon: Icons.mic_off_rounded,
    );
  }

  void _scheduleTotal() {
    _totalTimer?.cancel();
    _totalTimer = Timer(const Duration(milliseconds: 200), _recomputeTotal);
  }

  void _recomputeTotal() {
    if (!mounted) return;
    final customEmoji =
        ref.read(customEmojiMapProvider).value ?? const <String, String>{};
    final parsed = parseNote(_lines.join('\n'), customEmoji: customEmoji);
    setState(() => _total = parsed.total);
  }

  void _scheduleSave() {
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _save);
  }

  Future<void> _save() async {
    if (!_loaded) return;
    _dirty = false;
    try {
      await ref.read(notesRepositoryProvider).updateNote(
            id: widget.noteId,
            title: _titleController.text,
            content: _lines.join('\n'),
            total: _total,
          );
    } catch (e, st) {
      AppLogger.error('notes.save', e, st);
      _dirty = true; // allow retry on next change/flush
      if (mounted) {
        final l10n = _l10n(context);
        AppSnackBar.show(
          context,
          message: l10n.couldNotSaveChanges,
          icon: Icons.error_outline_rounded,
        );
      }
    }
  }

  /// Flushes a pending autosave immediately. Safe to call from lifecycle
  /// transitions and dispose; no-ops when nothing is dirty.
  Future<void> flushPendingSave() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    if (!_dirty || !_loaded) return;
    await _save();
  }

  // â”€â”€ Menu actions â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> _saveNow() async {
    await flushPendingSave();
  }

  Future<void> _togglePin() async {
    await _saveNow();
    final pinned = !(_note?.isPinned ?? false);
    final repo = ref.read(notesRepositoryProvider);
    await repo.updateNote(id: widget.noteId, isPinned: pinned);
    if (!mounted) return;
    setState(() => _note = _note?.copyWith(isPinned: pinned));
    final l10n = _l10n(context);
    AppSnackBar.show(
      context,
      message: pinned ? l10n.notePinned : l10n.noteUnpinned,
      icon: Icons.push_pin_rounded,
    );
  }

  Future<void> _duplicateNote() async {
    await _saveNow();
    if ((_note?.isLocked ?? false) &&
        !await _requireAuthentication('duplicate')) {
      return;
    }
    await ref.read(notesRepositoryProvider).duplicateNote(widget.noteId);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: _l10n(context).noteDuplicated,
      icon: Icons.copy_rounded,
    );
  }

  Future<void> _moveNote() async {
    await _saveNow();
    if (!mounted) return;
    final folders = ref.read(foldersListProvider).value ?? const <Folder>[];
    final choice = await showFolderPicker(
      context,
      folders: folders,
      selectedId: _note?.folderId,
    );
    if (choice == null || !mounted) return;
    await ref.read(notesRepositoryProvider).updateNote(
          id: widget.noteId,
          folderId: Value<int?>(choice.id),
        );
    if (!mounted) return;
    setState(() => _note = _note?.copyWith(folderId: Value(choice.id)));
    AppSnackBar.show(context, message: 'Note moved');
  }

  Future<void> _exportNote() async {
    await _saveNow();
    if ((_note?.isLocked ?? false) &&
        !await _requireAuthentication('export')) {
      return;
    }
    final note =
        await ref.read(notesRepositoryProvider).getNoteById(widget.noteId);
    if (note == null || !mounted) return;

    final customEmoji =
        ref.read(customEmojiMapProvider).value ?? const <String, String>{};
    await showNoteExportSheet(
      context,
      document: buildExportDocument(note, customEmoji: customEmoji),
      currencySymbol: ref.read(currencySymbolProvider),
      numberGrouping: ref.read(numberGroupingProvider),
    );
  }

  Future<void> _toggleLock() async {
    await _saveNow();
    final note =
        await ref.read(notesRepositoryProvider).getNoteById(widget.noteId);
    if (note == null || !mounted) return;

    final locking = !note.isLocked;
    if (!await _requireAuthentication(locking ? 'lock' : 'unlock')) return;
    if (!mounted) return;

    await ref
        .read(notesRepositoryProvider)
        .updateNote(id: widget.noteId, isLocked: locking);
    if (!mounted) return;

    if (locking) {
      _applySecureWindow(true);
      setState(() {
        _note = _note?.copyWith(isLocked: true);
        _locked = true;
        _lockAuthenticated = false;
      });
      AppSnackBar.show(
        context,
        message: 'Note locked',
        icon: Icons.lock_rounded,
      );
      _close();
      return;
    }

    _applySecureWindow(false);
    setState(() {
      _note = _note?.copyWith(isLocked: false);
      _locked = false;
    });
    AppSnackBar.show(
      context,
      message: 'Note unlocked',
      icon: Icons.lock_open_rounded,
    );
  }

  Future<void> _deleteNote() async {
    AppHaptics.medium(context);
    await _saveNow();
    final repo = ref.read(notesRepositoryProvider);
    await repo.trashNote(widget.noteId);
    if (!mounted) return;
    // The app-level ScaffoldMessenger outlives this route, so the undo action
    // is still available on the list after the editor closes.
    AppSnackBar.show(
      context,
      message: 'Note moved to trash',
      icon: Icons.delete_outline_rounded,
      actionLabel: 'Undo',
      onAction: () => repo.restoreNote(widget.noteId),
    );
    _close();
  }

  Future<void> _addTag() async {
    final allTags = ref.read(allTagsProvider).value ?? const <Tag>[];
    final current =
        ref.read(noteTagsProvider(widget.noteId)).value ?? const <Tag>[];
    final selection = await showTagPicker(
      context,
      tags: allTags,
      selectedIds: current.map((tag) => tag.id).toList(),
    );
    if (selection == null || !mounted) return;

    final tag = selection.tag ??
        await ref
            .read(tagsRepositoryProvider)
            .findOrCreateTag(selection.newName ?? '');
    if (!mounted) return;
    final ids = {...current.map((t) => t.id), tag.id}.toList();
    await ref.read(tagsRepositoryProvider).setTagsForNote(widget.noteId, ids);
  }

  Future<void> _removeTag(Tag tag) async {
    final current =
        ref.read(noteTagsProvider(widget.noteId)).value ?? const <Tag>[];
    final ids = current
        .where((existing) => existing.id != tag.id)
        .map((existing) => existing.id)
        .toList();
    await ref.read(tagsRepositoryProvider).setTagsForNote(widget.noteId, ids);
  }

  // â”€â”€ Copy total / line amount â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<void> _copyTotal() async {
    AppHaptics.selection(context);
    await Clipboard.setData(ClipboardData(text: formatAmount(_total)));
    if (mounted) {
      AppSnackBar.show(
        context,
        message: _l10n(context).totalCopied,
      );
    }
  }

  Future<void> _copyLineAmount(double amount) async {
    AppHaptics.selection(context);
    await Clipboard.setData(ClipboardData(text: formatAmount(amount)));
    if (mounted) {
      AppSnackBar.show(
        context,
        message: _l10n(context).amountCopied,
      );
    }
  }

  Future<void> _chooseLineEmoji(int index) async {
    final current = parseLine(
      _lines[index],
      customEmoji:
          ref.read(customEmojiMapProvider).value ?? const <String, String>{},
    ).emoji;
    final picked = await showEmojiPicker(context, selected: current);
    if (picked == null || !mounted) return;

    final (_, rest) = splitLeadingEmoji(_lines[index]);
    final next = rest.isEmpty ? picked : '$picked $rest';
    _lineControllers[index].text = next;
    _lineControllers[index].selection =
        TextSelection.collapsed(offset: next.length);
    setState(() => _lines[index] = next);
    _scheduleTotal();
    _scheduleSave();
  }

  /// Closes the editor whether it is a pushed route or an OpenContainer
  /// (container transform) route.
  Future<void> _close() async {
    await flushPendingSave();
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  // â”€â”€ Build â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tags =
        ref.watch(noteTagsProvider(widget.noteId)).value ?? const <Tag>[];
    final customEmoji =
        ref.watch(customEmojiMapProvider).value ?? const <String, String>{};

    if (_locked) {
      return _buildLockedScaffold(context);
    }

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final lineCount = _lines.where((l) => l.trim().isNotEmpty).length;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final reduceMotion = AppMotion.prefersReducedMotion(context);

    return Scaffold(
      // The keyboard inset is animated by hand below instead of being applied
      // instantly by the Scaffold, so the sticky total bar glides up with the
      // keyboard rather than jumping.
      resizeToAvoidBottomInset: false,
      appBar: _buildAppBar(context),
      body: AnimatedPadding(
        duration:
            reduceMotion ? Duration.zero : AppMotion.base,
        curve: AppMotion.easeOutCubic,
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: Column(
          children: [
            Expanded(
              child: ContentWidth(
                child: Column(
                  children: [
                    // â”€â”€ Borderless title â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: TextField(
                        controller: _titleController,
                        cursorColor: t.accent,
                        style: AppTypeScale.display(
                          context: context,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Untitled',
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                          hintStyle: AppTypeScale.display(
                            context: context,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: t.textSecondary.withValues(alpha: 0.65),
                          ),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => _scheduleSave(),
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          if (_lineFocusNodes.isNotEmpty) {
                            _lineFocusNodes.first.requestFocus();
                          }
                        },
                      ),
                    ),

                    // â”€â”€ Tags â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final tag in tags)
                            _TagChip(
                              tag: tag,
                              onRemove: () => _removeTag(tag),
                            ),
                          AppChip(
                            label: tags.isEmpty ? 'Add tag' : 'Tag',
                            leading: Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: t.textSecondary,
                            ),
                            onTap: _addTag,
                            semanticLabel: 'Add tag',
                          ),
                        ],
                      ),
                    ),

                    // â”€â”€ Lines â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                        child: Column(
                          children: [
                            for (int i = 0; i < _lines.length; i++)
                              _buildLineRow(context, i, customEmoji),
                            // Tap-to-add new line at the bottom
                            GestureDetector(
                              onTap: () =>
                                  _insertLineAfter(_lines.length - 1, ''),
                              behavior: HitTestBehavior.opaque,
                              child: const SizedBox(
                                height: 64,
                                width: double.infinity,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // â”€â”€ Sticky total bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            _TotalBar(
              total: _total,
              lineCount: lineCount,
              onCopy: _copyTotal,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedScaffold(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(
        leading: PressableScale(
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
            onPressed: _close,
          ),
        ),
      ),
      body: ContentWidth(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: t.surfaceSunken,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.outline),
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    size: 28,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _l10n(context).thisNoteLocked,
                  textAlign: TextAlign.center,
                  style: AppTypeScale.title(context: context, fontSize: 19),
                ),
                const SizedBox(height: 8),
                Text(
                  _l10n(context).lockedNoteBody,
                  textAlign: TextAlign.center,
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 13.5,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: _retryUnlock,
                  icon: const Icon(Icons.lock_open_rounded, size: 18),
                  label: Text(_l10n(context).unlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _retryUnlock() async {
    final note = _note;
    if (note == null || _authenticating) return;
    final unlocked = await _authenticateForUnlock();
    if (!mounted || !unlocked) return;
    await _applyNote(note);
  }

  AppBar _buildAppBar(BuildContext context) {
    final t = context.tokens;
    final menuMotion = AppMotion.prefersReducedMotion(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
            curve: AppMotion.easeOutCubic,
            reverseCurve: AppMotion.easeOutCubic,
          );

    return AppBar(
      leading: PressableScale(
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: _close,
        ),
      ),
      actions: [
        _MicButton(
          isListening: _isListening,
          isInitializing: _speechInitializing,
          onPressed: _toggleDictation,
        ),
        PressableScale(
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            popUpAnimationStyle: menuMotion,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: t.outline),
            ),
            onSelected: (v) async {
              switch (v) {
                case 'pin':
                  await _togglePin();
                case 'duplicate':
                  await _duplicateNote();
                case 'move':
                  await _moveNote();
                case 'export':
                  await _exportNote();
                case 'lock':
                  await _toggleLock();
                case 'delete':
                  await _deleteNote();
              }
            },
            itemBuilder: (ctx) => [
              _menuItem(
                ctx,
                value: 'pin',
                icon: Icons.push_pin_outlined,
                label: (_note?.isPinned ?? false) ? 'Unpin note' : 'Pin note',
              ),
              _menuItem(
                ctx,
                value: 'duplicate',
                icon: Icons.copy_rounded,
                label: 'Duplicate',
              ),
              _menuItem(
                ctx,
                value: 'move',
                icon: Icons.drive_file_move_outline,
                label: 'Move to folder',
              ),
              _menuItem(
                ctx,
                value: 'lock',
                icon: (_note?.isLocked ?? false)
                    ? Icons.lock_open_rounded
                    : Icons.lock_outline_rounded,
                label: (_note?.isLocked ?? false)
                    ? 'Unlock note'
                    : 'Lock note',
              ),
              _menuItem(
                ctx,
                value: 'export',
                icon: Icons.ios_share_rounded,
                label: 'Export',
              ),
              const PopupMenuDivider(),
              _menuItem(
                ctx,
                value: 'delete',
                icon: Icons.delete_outline_rounded,
                label: 'Move to trash',
                destructive: true,
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
    BuildContext context, {
    required String value,
    required IconData icon,
    required String label,
    bool enabled = true,
    bool destructive = false,
  }) {
    final t = context.tokens;
    final color = !enabled
        ? t.textSecondary
        : destructive
            ? t.negative
            : t.textPrimary;
    return PopupMenuItem<String>(
      value: value,
      enabled: enabled,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTypeScale.body(
              context: context,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineRow(
    BuildContext context,
    int i,
    Map<String, String> customEmoji,
  ) {
    final t = context.tokens;
    final parsed = parseLine(_lines[i], customEmoji: customEmoji);

    return GestureDetector(
      onLongPress: parsed.amount == null
          ? null
          : () => _copyLineAmount(parsed.amount!),
      behavior: HitTestBehavior.translucent,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.outline)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Fixed 36 px emoji slot keeps every line aligned. Tapping it
            // stores an explicit emoji at the start of this line's text.
            GestureDetector(
              onTap: () => _chooseLineEmoji(i),
              behavior: HitTestBehavior.opaque,
              child: _EmojiPop(emoji: parsed.emoji),
            ),

            // Text input (expands)
            Expanded(
              child: Focus(
              onKeyEvent: (node, event) => _onLineKeyEvent(i, node, event),
              child: TextField(
                controller: _lineControllers[i],
                focusNode: _lineFocusNodes[i],
                cursorColor: t.accent,
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 15.5,
                  height: 1.45,
                ),
                decoration: InputDecoration(
                  hintText: i == 0 ? 'coffee 150â€¦' : '',
                  isDense: true,
                  hintStyle: AppTypeScale.body(
                    context: context,
                    fontSize: 15.5,
                    color: t.textSecondary.withValues(alpha: 0.65),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                maxLines: 1,
                textInputAction: TextInputAction.next,
                onChanged: (v) => _onLineChanged(i, v),
                onSubmitted: (_) => _insertLineAfter(i, ''),
              ),
            ),
          ),

          // Right-aligned amount column in tabular figures. Lines without a
          // parseable amount stay quiet instead of showing a placeholder.
          SizedBox(
            width: 96,
            child: parsed.hasAmount
                ? AmountText(
                    parsed.amount!,
                    textAlign: TextAlign.right,
                    fontSize: 14.5,
                    color: parsed.amount! < 0 ? t.negative : t.textPrimary,
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Emoji slot with a pop when the match changes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _EmojiPop extends StatelessWidget {
  const _EmojiPop({required this.emoji});

  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.fast);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.gentleSpring,
      switchOutCurve: AppMotion.easeOutCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.5, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: EmojiBadge(
        // Keying by the emoji restarts the pop whenever the match changes.
        key: ValueKey<String?>(emoji),
        emoji: emoji,
        size: 36,
      ),
    );
  }
}

// â”€â”€ Tag chip â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag, required this.onRemove});

  final Tag tag;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.only(left: 11, right: 5, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: t.surfaceSunken,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tag.name,
            style: AppTypeScale.label(
              context: context,
              fontSize: 12,
              color: t.textSecondary,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Icon(
                Icons.close_rounded,
                size: 13,
                color: t.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Sticky total bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TotalBar extends StatelessWidget {
  const _TotalBar({
    required this.total,
    required this.lineCount,
    required this.onCopy,
  });

  final double total;
  final int lineCount;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    // Above ~150% text the right-hand stats and the total no longer fit side
    // by side, so the line count moves next to the "Total" label instead.
    final stackStats = MediaQuery.textScalerOf(context).scale(16) > 22;

    final totalBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stackStats)
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [_label(context, t), _lineCount(context, t)],
          )
        else
          _label(context, t),
        const SizedBox(height: 2),
        _AnimatedTotal(total: total, reduceMotion: reduceMotion),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: t.surfaceRaised,
        border: Border(top: BorderSide(color: t.outline)),
      ),
      child: SafeArea(
        top: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
            child: Row(
              children: [
                Expanded(child: totalBlock),
                if (!stackStats) ...[
                  const SizedBox(width: 12),
                  _lineCount(context, t),
                ],
                const SizedBox(width: 10),
                PressableScale(
                  child: IconButton(
                    onPressed: onCopy,
                    tooltip: _l10n(context).copyTotal,
                    style: IconButton.styleFrom(
                      backgroundColor: t.surfaceSunken,
                      foregroundColor: t.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(t.radius10),
                      ),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, AppDesignTokens t) => Text(
        _l10n(context).total,
        style: AppTypeScale.label(
          context: context,
          fontSize: 11.5,
          color: t.textSecondary,
          letterSpacing: 0.8,
        ),
      );

  Widget _lineCount(BuildContext context, AppDesignTokens t) => Text(
        _l10n(context).lineCount(lineCount),
        style: AppTypeScale.body(
          context: context,
          fontSize: 12.5,
          color: t.textSecondary,
        ),
      );
}

/// Counts the total up/down on every change and adds a small pulse.
///
/// [TweenAnimationBuilder] animates from the previously rendered value to the
/// new one. The inner builder is re-keyed by the target so the pulse restarts
/// once per change, not on every frame.
class _AnimatedTotal extends StatelessWidget {
  const _AnimatedTotal({required this.total, required this.reduceMotion});

  final double total;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final duration = reduceMotion ? Duration.zero : AppMotion.base;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: total),
      duration: duration,
      curve: AppMotion.easeOutCubic,
      builder: (context, value, _) {
        return TweenAnimationBuilder<double>(
          key: ValueKey(total),
          tween: Tween<double>(begin: 1.035, end: 1),
          duration: reduceMotion ? Duration.zero : AppMotion.fast,
          curve: AppMotion.easeOutCubic,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            alignment: Alignment.centerLeft,
            child: child,
          ),
          child: Semantics(
            liveRegion: true,
            container: true,
            label: _l10n(context).totalLabel(formatAmount(value)),
            child: ExcludeSemantics(
              child: AmountText(
                value,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: t.accent,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MicButton extends StatefulWidget {
  const _MicButton({
    required this.isListening,
    required this.isInitializing,
    required this.onPressed,
  });

  final bool isListening;
  final bool isInitializing;
  final VoidCallback onPressed;

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isListening != widget.isListening) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.isListening) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    final listening = widget.isListening;
    final icon = listening ? Icons.mic_rounded : Icons.mic_none_rounded;
    final tooltip = listening ? 'Stop voice input' : 'Dictate note';

    final button = IconButton(
      tooltip: tooltip,
      onPressed: widget.isInitializing ? null : widget.onPressed,
      icon: Icon(
        icon,
        color: listening ? t.accent : null,
      ),
    );

    if (!listening || reduceMotion) {
      return PressableScale(child: button);
    }

    return PressableScale(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final scale = 1.0 + (_pulse.value * 0.16);
          return Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.accent.withValues(alpha: 0.10 + (_pulse.value * 0.12)),
              ),
              child: child,
            ),
          );
        },
        child: button,
      ),
    );
  }
}

