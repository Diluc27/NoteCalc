import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/providers/data_providers.dart';
import '../../notes/providers/notes_providers.dart';
import '../providers/folders_providers.dart';
import 'widgets/folder_widgets.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nc = context.nc;
    final foldersAsync = ref.watch(foldersListProvider);
    final countsAsync = ref.watch(noteCountPerFolderProvider);

    final counts = countsAsync.value ?? {};

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Folders',
          style: AppTextStyles.display(context: context, fontSize: 17),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () => _createFolder(context, ref),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '+ New',
                style: AppTextStyles.display(
                  context: context,
                  fontSize: 13.5,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),

      body: foldersAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (folders) {
          if (folders.isEmpty) {
            return EmptyState(
              icon: Icon(
                Icons.folder_open_rounded,
                size: 80,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.5),
              ),
              title: 'No folders yet',
              body:
                  'Organise your notes into folders to keep things tidy.',
              action: ElevatedButton(
                onPressed: () => _createFolder(context, ref),
                child: const Text('Create first folder'),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: folders.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: nc.border),
            itemBuilder: (ctx, i) {
              final folder = folders[i];
              final count = counts[folder.id] ?? 0;
              return Container(
                color: Theme.of(context).colorScheme.surface,
                child: FolderRow(
                  folder: folder,
                  noteCount: count,
                  onTap: () {
                    // Filter notes list to this folder
                    ref
                        .read(selectedFolderProvider.notifier)
                        .select(folder.id);
                    Navigator.pop(context);
                  },
                  onRename: () => _renameFolder(context, ref, folder),
                  onDelete: () =>
                      _deleteFolder(context, ref, folder, count),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _createFolder(BuildContext context, WidgetRef ref) async {
    final name = await showFolderNameSheet(
      context,
      title: 'New folder',
    );
    if (name != null) {
      await ref.read(foldersRepositoryProvider).createFolder(name);
    }
  }

  Future<void> _renameFolder(
      BuildContext context, WidgetRef ref, folder) async {
    final name = await showFolderNameSheet(
      context,
      title: 'Rename folder',
      initialName: folder.name,
    );
    if (name != null && name != folder.name) {
      await ref.read(foldersRepositoryProvider).renameFolder(folder.id, name);
    }
  }

  Future<void> _deleteFolder(
    BuildContext context,
    WidgetRef ref,
    folder,
    int noteCount,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete folder?'),
        content: Text(
          noteCount > 0
              ? '"${folder.name}" has $noteCount ${noteCount == 1 ? 'note' : 'notes'}. '
                  'They will be moved to Unfiled.'
              : 'Delete "${folder.name}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(
                  color: Theme.of(ctx).extension<NoteCalcColors>()!.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(foldersRepositoryProvider).deleteFolder(folder.id);
      // Clear filter if we just deleted the currently-selected folder
      if (ref.read(selectedFolderProvider) == folder.id) {
        ref.read(selectedFolderProvider.notifier).select(null);
      }
    }
  }
}
