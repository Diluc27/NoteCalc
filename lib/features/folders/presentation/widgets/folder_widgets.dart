import 'package:material_ui/material_ui.dart';

import '../../../../core/animations/motion.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/tokens/app_design_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/emoji_badge.dart';
import '../../../../core/widgets/emoji_picker_sheet.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../data/db/app_database.dart';

// ── New / edit sheet ─────────────────────────────────────────────────────────

/// The editable folder fields returned by [showFolderEditorSheet].
class FolderDraft {
  const FolderDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final int color;
}

/// Shows a sheet to create a folder or edit its name, emoji and colour.
/// Returns null when dismissed.
Future<FolderDraft?> showFolderEditorSheet(
  BuildContext context, {
  String? initialName,
  String? initialEmoji,
  int? initialColor,
  required String title,
}) {
  return AppBottomSheet.show<FolderDraft>(
    context,
    title: title,
    builder: (ctx) => _FolderEditorSheet(
      initialName: initialName,
      initialEmoji: initialEmoji,
      initialColor: initialColor,
    ),
  );
}

/// Backwards-compatible name for callers that only care about the folder name.
Future<FolderDraft?> showFolderNameSheet(
  BuildContext context, {
  String? initialName,
  String? initialEmoji,
  int? initialColor,
  required String title,
}) =>
    showFolderEditorSheet(
      context,
      initialName: initialName,
      initialEmoji: initialEmoji,
      initialColor: initialColor,
      title: title,
    );

class _FolderEditorSheet extends StatefulWidget {
  const _FolderEditorSheet({
    this.initialName,
    this.initialEmoji,
    this.initialColor,
  });

  final String? initialName;
  final String? initialEmoji;
  final int? initialColor;

  @override
  State<_FolderEditorSheet> createState() => _FolderEditorSheetState();
}

class _FolderEditorSheetState extends State<_FolderEditorSheet> {
  late final TextEditingController _ctrl;
  late String _emoji;
  late int _color;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName ?? '');
    _emoji = widget.initialEmoji ?? '📁';
    _color = widget.initialColor ?? AppTokens.folderPalette.first.toARGB32();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      FolderDraft(name: name, emoji: _emoji, color: _color),
    );
  }

  Future<void> _pickEmoji() async {
    final picked = await showEmojiPicker(context, selected: _emoji);
    if (picked != null && mounted) setState(() => _emoji = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            cursorColor: t.accent,
            decoration: InputDecoration(
              hintText: 'Folder name',
              hintStyle: AppTypeScale.body(
                context: context,
                color: t.textSecondary,
              ),
              filled: true,
              fillColor: t.surfaceSunken,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius10),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Emoji',
            style: AppTypeScale.label(
              context: context,
              fontSize: 11.5,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          PressableScale(
            onTap: _pickEmoji,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.surfaceSunken,
                borderRadius: BorderRadius.circular(t.radius10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmojiBadge(emoji: _emoji, size: 30),
                  const SizedBox(width: 10),
                  Text(
                    'Choose emoji',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 13.5,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Colour',
            style: AppTypeScale.label(
              context: context,
              fontSize: 11.5,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in AppTokens.folderPalette)
                PressableScale(
                  onTap: () => setState(() => _color = color.toARGB32()),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == color.toARGB32()
                            ? t.textPrimary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: _color == color.toARGB32()
                        ? Icon(Icons.check_rounded, size: 17, color: t.onAccent)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: Text(widget.initialName == null ? 'Create folder' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Folder picker ────────────────────────────────────────────────────────────

/// Wraps a folder id so "Unfiled" (null) can be told apart from dismissal.
class FolderChoice {
  const FolderChoice(this.id);
  final int? id;
}

Future<FolderChoice?> showFolderPicker(
  BuildContext context, {
  required List<Folder> folders,
  int? selectedId,
  String title = 'Move to folder',
}) {
  return AppBottomSheet.show<FolderChoice>(
    context,
    title: title,
    builder: (sheetContext) {
      final t = sheetContext.tokens;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.6,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            AppListTile(
              icon: Icons.inbox_rounded,
              title: 'Unfiled',
              showChevron: false,
              trailing: selectedId == null
                  ? Icon(Icons.check_rounded, size: 20, color: t.accent)
                  : null,
              onTap: () =>
                  Navigator.of(sheetContext).pop(const FolderChoice(null)),
            ),
            for (final folder in folders)
              AppListTile(
                icon: Icons.folder_rounded,
                title: folder.name,
                subtitle: folder.emoji,
                showChevron: false,
                trailing: selectedId == folder.id
                    ? Icon(Icons.check_rounded, size: 20, color: t.accent)
                    : null,
                onTap: () =>
                    Navigator.of(sheetContext).pop(FolderChoice(folder.id)),
              ),
          ],
        ),
      );
    },
  );
}

// ── Folder card ───────────────────────────────────────────────────────────────

/// A folder represented as a card: emoji tile, name, note count and its
/// chosen colour. The permanent Unfiled row passes null menu callbacks, so it
/// has no rename/delete actions.
class FolderRow extends StatelessWidget {
  const FolderRow({
    super.key,
    required this.folder,
    required this.noteCount,
    required this.onTap,
    this.onRename,
    this.onDelete,
  });

  final Folder folder;
  final int noteCount;
  final VoidCallback onTap;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final storedColor =
        folder.color == null ? null : Color(folder.color!);
    final swatchColor = storedColor ?? folderSwatchColor(folder.id);
    final dotColor = storedColor ?? folderDotColor(folder.id);
    final menuMotion = AppMotion.prefersReducedMotion(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
            curve: AppMotion.easeOutCubic,
            reverseCurve: AppMotion.easeOutCubic,
          );
    final canManage = onRename != null || onDelete != null;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          EmojiBadge(
            emoji: folder.emoji ?? '📁',
            size: 42,
            filled: true,
            background: swatchColor.withValues(alpha: 0.55),
            semanticLabel: 'Folder ${folder.name}',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder.name,
                  style: AppTypeScale.title(context: context, fontSize: 14.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                      style: AppTypeScale.body(
                        context: context,
                        fontSize: 12.5,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (canManage)
            PressableScale(
              child: PopupMenuButton<_FolderAction>(
                icon: Icon(Icons.more_vert_rounded,
                    color: t.textSecondary, size: 20),
                popUpAnimationStyle: menuMotion,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(t.radius14),
                  side: BorderSide(color: t.outline),
                ),
                onSelected: (action) {
                  switch (action) {
                    case _FolderAction.rename:
                      onRename?.call();
                    case _FolderAction.delete:
                      onDelete?.call();
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: _FolderAction.rename,
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded, size: 18, color: t.textPrimary),
                        const SizedBox(width: 10),
                        Text(
                          'Edit',
                          style: AppTypeScale.body(context: ctx, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _FolderAction.delete,
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            size: 18, color: t.negative),
                        const SizedBox(width: 10),
                        Text(
                          'Delete',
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
        ],
      ),
    );
  }
}

enum _FolderAction { rename, delete }
