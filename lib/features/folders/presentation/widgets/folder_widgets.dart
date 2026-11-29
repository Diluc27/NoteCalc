import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/notecalc_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/db/app_database.dart';

// ── New / rename sheet ────────────────────────────────────────────────────────

/// Shows a bottom sheet with a text field to create or rename a folder.
/// Returns the submitted name, or null if dismissed.
Future<String?> showFolderNameSheet(
  BuildContext context, {
  String? initialName,
  required String title,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _FolderNameSheet(
      initialName: initialName,
      title: title,
    ),
  );
}

class _FolderNameSheet extends StatefulWidget {
  const _FolderNameSheet({this.initialName, required this.title});
  final String? initialName;
  final String title;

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
    final nc = context.nc;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 18 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grabber
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 34,
              height: 4,
              decoration: BoxDecoration(
                color: nc.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            widget.title,
            style: AppTextStyles.display(context: context, fontSize: 15),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Folder name',
              hintStyle:
                  AppTextStyles.body(context: context, color: nc.text2),
              filled: true,
              fillColor: nc.surface2,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppTokens.radiusIconBtn),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: Text(
                  widget.initialName == null ? 'Create folder' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Folder row ────────────────────────────────────────────────────────────────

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
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;
    final swatchColor = folderSwatchColor(folder.id);
    final dotColor = folderDotColor(folder.id);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            // Colored swatch
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: swatchColor,
                borderRadius: BorderRadius.circular(AppTokens.radiusIconBtn),
              ),
              child: Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Name + count
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    folder.name,
                    style: AppTextStyles.body(
                      context: context,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                    style: AppTextStyles.body(
                      context: context,
                      fontSize: 12.5,
                      color: nc.text2,
                    ),
                  ),
                ],
              ),
            ),

            // Kebab menu
            PopupMenuButton<_FolderAction>(
              icon: Icon(Icons.more_vert_rounded,
                  color: nc.text2, size: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: nc.border),
              ),
              elevation: 4,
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
                      Icon(Icons.edit_rounded,
                          size: 18, color: cs.onSurface),
                      const SizedBox(width: 10),
                      Text('Rename',
                          style: AppTextStyles.body(
                              context: context, fontSize: 14)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _FolderAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: nc.danger),
                      const SizedBox(width: 10),
                      Text(
                        'Delete',
                        style: AppTextStyles.body(
                          context: context,
                          fontSize: 14,
                          color: nc.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _FolderAction { rename, delete }
