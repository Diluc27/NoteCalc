import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens/app_design_tokens.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../data/db/app_database.dart';

/// Result of the tag picker: either an existing tag or a new name to create.
class TagSelection {
  const TagSelection.existing(this.tag) : newName = null;
  const TagSelection.create(this.newName) : tag = null;

  final Tag? tag;
  final String? newName;
}

Future<TagSelection?> showTagPicker(
  BuildContext context, {
  required List<Tag> tags,
  required List<int> selectedIds,
}) {
  return AppBottomSheet.show<TagSelection>(
    context,
    title: 'Add tag',
    builder: (sheetContext) => _TagPickerSheet(
      tags: tags,
      selectedIds: selectedIds,
    ),
  );
}

class _TagPickerSheet extends StatefulWidget {
  const _TagPickerSheet({required this.tags, required this.selectedIds});

  final List<Tag> tags;
  final List<int> selectedIds;

  @override
  State<_TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<_TagPickerSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _create() {
    final name = _ctrl.text.trim();
    if (name.isNotEmpty) {
      Navigator.pop(context, TagSelection.create(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final query = _ctrl.text.trim().toLowerCase();
    final matches = widget.tags
        .where((tag) => query.isEmpty || tag.name.toLowerCase().contains(query))
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _create(),
            textCapitalization: TextCapitalization.words,
            cursorColor: t.accent,
            decoration: InputDecoration(
              hintText: 'Search or create a tag',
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
          const SizedBox(height: 8),
          if (query.isNotEmpty &&
              !widget.tags.any(
                (tag) => tag.name.toLowerCase() == query,
              ))
            AppListTile(
              icon: Icons.add_rounded,
              title: 'Create "$query"',
              showChevron: false,
              onTap: _create,
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final tag in matches)
                  AppListTile(
                    icon: Icons.label_outline_rounded,
                    title: tag.name,
                    showChevron: false,
                    trailing: widget.selectedIds.contains(tag.id)
                        ? Icon(Icons.check_rounded, size: 20, color: t.accent)
                        : null,
                    onTap: widget.selectedIds.contains(tag.id)
                        ? null
                        : () => Navigator.pop(
                              context,
                              TagSelection.existing(tag),
                            ),
                  ),
                if (matches.isEmpty && query.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No tags yet. Type a name to create one.',
                      style: AppTypeScale.body(
                        context: context,
                        fontSize: 13,
                        color: t.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
