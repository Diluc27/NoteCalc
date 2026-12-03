import 'package:material_ui/material_ui.dart';

import '../../../../core/animations/motion.dart';
import '../../../../core/theme/tokens/app_design_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/emoji_badge.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../data/db/app_database.dart';

// ── New / rename sheet ────────────────────────────────────────────────────────

/// Shows a bottom sheet with a text field to create or rename a folder.
/// Returns the submitted name, or null if dismissed.
Future<String?> showFolderNameSheet(
  BuildContext context, {
  String? initialName,
  required String title,
}) {
  return AppBottomSheet.show<String>(
    context,
    title: title,
    builder: (ctx) => _FolderNameSheet(initialName: initialName),
  );
}

class _FolderNameSheet extends StatefulWidget {
  const _FolderNameSheet({this.initialName});
  final String? initialName;

  @override
  State<_FolderNameSheet> createState() => _FolderNameSheetState();
}

class _FolderNameSheetState extends State<_FolderNameSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _ctrl.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Padding(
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

// ── Folder card ───────────────────────────────────────────────────────────────

/// A folder represented as a card: emoji tile, name, note count and a color
/// dot derived deterministically from the folder id.
class FolderRow extends StatelessWidget {
  const FolderRow({
    super.key,
    required this.folder,
    required this.noteCount,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Folder folder;
  final int noteCount;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final swatchColor = folderSwatchColor(folder.id);
    final dotColor = folderDotColor(folder.id);
    final menuMotion = AppMotion.prefersReducedMotion(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
            curve: AppMotion.easeOutCubic,
            reverseCurve: AppMotion.easeOutCubic,
          );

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
                    onRename();
                  case _FolderAction.delete:
                    onDelete();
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
                        'Rename',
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
