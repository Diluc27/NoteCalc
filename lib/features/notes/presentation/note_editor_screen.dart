import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/animations/motion.dart';
import '../../../core/parsing/note_parser.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/emoji_badge.dart';
import '../../../core/widgets/pressable_scale.dart';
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
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete note?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed && mounted) {
      AppHaptics.medium(context);
      _saveTimer?.cancel();
      await ref.read(notesRepositoryProvider).deleteNote(widget.noteId);
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  // ── Copy total ────────────────────────────────────────────────────────────
  Future<void> _copyTotal() async {
    AppHaptics.selection(context);
    await Clipboard.setData(ClipboardData(text: formatAmount(_total)));
    if (mounted) AppSnackBar.show(context, message: 'Total copied');
  }

  /// Closes the editor whether it is a pushed route or an OpenContainer
  /// (container transform) route.
  void _close() {
    Navigator.of(context).maybePop();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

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
                    // ── Borderless title ────────────────────────────────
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

                    // ── Lines ───────────────────────────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                        child: Column(
                          children: [
                            for (int i = 0; i < _lines.length; i++)
                              _buildLineRow(context, i),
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

            // ── Sticky total bar ─────────────────────────────────────────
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: () async {
            _saveTimer?.cancel();
            await _save();
            if (mounted) _close();
          },
        ),
      ),
      actions: [
        PressableScale(
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            popUpAnimationStyle: menuMotion,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: t.outline),
            ),
            onSelected: (v) {
              if (v == 'delete') _deleteNote();
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        size: 18, color: t.negative),
                    const SizedBox(width: 10),
                    Text(
                      'Delete note',
                      style: AppTypeScale.body(
                        context: ctx,
                        fontSize: 14,
                        color: t.negative,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildLineRow(BuildContext context, int i) {
    final t = context.tokens;
    final parsed = parseLine(_lines[i]);

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.outline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Fixed 36 px emoji slot keeps every line aligned.
          _EmojiPop(emoji: parsed.emoji),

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
                  hintText: i == 0 ? 'coffee 150…' : '',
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
    );
  }
}

// ── Emoji slot with a pop when the match changes ─────────────────────────────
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

// ── Sticky total bar ─────────────────────────────────────────────────────────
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
                    tooltip: 'Copy total',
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
        'Total',
        style: AppTypeScale.label(
          context: context,
          fontSize: 11.5,
          color: t.textSecondary,
          letterSpacing: 0.8,
        ),
      );

  Widget _lineCount(BuildContext context, AppDesignTokens t) => Text(
        '$lineCount ${lineCount == 1 ? 'line' : 'lines'}',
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
          child: AmountText(
            value,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: t.accent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
