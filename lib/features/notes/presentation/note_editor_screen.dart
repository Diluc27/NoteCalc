import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/parsing/note_parser.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/providers/data_providers.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, required this.noteId});
  final int noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  // ── State ────────────────────────────────────────────────────────────────
  late final TextEditingController _titleController;
  final List<TextEditingController> _lineControllers = [];
  final List<FocusNode> _lineFocusNodes = [];
  List<String> _lines = [''];
  double _total = 0.0;
  bool _loaded = false;

  Timer? _saveTimer;
  Timer? _totalTimer;

  // ── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _addLineController('');
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note =
        await ref.read(notesRepositoryProvider).getNoteById(widget.noteId);
    if (note == null || !mounted) return;

    final rawLines =
        note.content.isEmpty ? [''] : note.content.split('\n');

    // Rebuild controllers to match loaded lines
    _disposeLineControllers();
    for (final line in rawLines) {
      _addLineController(line);
    }

    setState(() {
      _titleController.text = note.title;
      _lines = List<String>.from(rawLines);
      _loaded = true;
    });

    _recomputeTotal();

    // Auto-focus title if it's empty (new note)
    if (note.title.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) FocusScope.of(context).requestFocus(FocusNode());
      });
    }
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
    _saveTimer?.cancel();
    _totalTimer?.cancel();
    _titleController.dispose();
    _disposeLineControllers();
    super.dispose();
  }

  // ── Line editing ─────────────────────────────────────────────────────────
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

  // ── Total & save ─────────────────────────────────────────────────────────
  void _scheduleTotal() {
    _totalTimer?.cancel();
    _totalTimer = Timer(const Duration(milliseconds: 200), _recomputeTotal);
  }

  void _recomputeTotal() {
    if (!mounted) return;
    final parsed = parseNote(_lines.join('\n'));
    setState(() => _total = parsed.total);
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _save);
  }

  Future<void> _save() async {
    await ref.read(notesRepositoryProvider).updateNote(
          id: widget.noteId,
          title: _titleController.text,
          content: _lines.join('\n'),
          total: _total,
        );
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<void> _deleteNote() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(color: context.nc.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _saveTimer?.cancel();
      await ref.read(notesRepositoryProvider).deleteNote(widget.noteId);
      if (mounted) context.pop();
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(context, cs, nc),
      body: Column(
        children: [
          // ── Title ────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
            child: TextField(
              controller: _titleController,
              style: AppTextStyles.display(
                context: context,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: 'Untitled',
                hintStyle: AppTextStyles.display(
                  context: context,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: nc.text2,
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

          // ── Lines ────────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.only(left: 18, right: 18, bottom: 120),
              child: Column(
                children: [
                  for (int i = 0; i < _lines.length; i++)
                    _buildLineRow(context, i, nc, cs),
                  // Tap-to-add new line at the bottom
                  GestureDetector(
                    onTap: () => _insertLineAfter(_lines.length - 1, ''),
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox(height: 60, width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Sticky total bar ─────────────────────────────────────────────────
      bottomNavigationBar: _TotalBar(total: _total),
    );
  }

  AppBar _buildAppBar(
      BuildContext context, ColorScheme cs, NoteCalcColors nc) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () async {
          _saveTimer?.cancel();
          await _save();
          if (mounted) {
            // ignore: use_build_context_synchronously
            context.pop();
          }
        },
      ),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (v) {
            if (v == 'delete') _deleteNote();
          },
          itemBuilder: (ctx) => [
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete note'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLineRow(
      BuildContext context, int i, NoteCalcColors nc, ColorScheme cs) {
    final parsed = parseLine(_lines[i]);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: nc.border, width: 1, style: BorderStyle.solid),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Emoji column (fixed width)
          SizedBox(
            width: 32,
            child: parsed.emoji != null
                ? Text(
                    parsed.emoji!,
                    style: const TextStyle(fontSize: 17),
                  )
                : null,
          ),

          // Text input (expands)
          Expanded(
            child: Focus(
              onKeyEvent: (node, event) =>
                  _onLineKeyEvent(i, node, event),
              child: TextField(
                controller: _lineControllers[i],
                focusNode: _lineFocusNodes[i],
                style: AppTextStyles.body(
                  context: context,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: i == 0 ? 'coffee 150…' : '',
                  hintStyle: AppTextStyles.body(
                    context: context,
                    fontSize: 15,
                    color: nc.text2,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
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

          // Amount column (fixed width, mono)
          SizedBox(
            width: 80,
            child: parsed.hasAmount
                ? Text(
                    formatAmount(parsed.amount!),
                    textAlign: TextAlign.right,
                    style: AppTextStyles.mono(
                      context: context,
                      fontSize: 14.5,
                      color: parsed.amount! < 0 ? nc.danger : cs.primary,
                    ),
                  )
                : Text(
                    '—',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.mono(
                      context: context,
                      fontSize: 14,
                      color: nc.text2,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Sticky total bar ─────────────────────────────────────────────────────────
class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.total});
  final double total;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: nc.border),
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              'Total',
              style: AppTextStyles.display(
                context: context,
                fontSize: 13,
                color: nc.text2,
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                formatAmount(total),
                key: ValueKey(total),
                style: AppTextStyles.mono(
                  context: context,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
