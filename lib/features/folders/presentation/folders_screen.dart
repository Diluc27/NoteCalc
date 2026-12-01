import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/providers/data_providers.dart';
import '../../notes/providers/notes_providers.dart';
import '../providers/folders_providers.dart';
import 'widgets/folder_widgets.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersListProvider);
    final countsAsync = ref.watch(noteCountPerFolderProvider);
    final counts = countsAsync.value ?? const <int, int>{};

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Folders',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () => _createFolder(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                minimumSize: const Size(0, 38),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: foldersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (folders) {
            if (folders.isEmpty) {
              return EmptyState(
                kind: EmptyIllustrationKind.folders,
                title: 'No folders yet',
                body: 'Organise your notes into folders to keep things tidy.',
                action: FilledButton(
                  onPressed: () => _createFolder(context, ref),
                  child: const Text('Create first folder'),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: folders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final folder = folders[i];
                return FolderRow(
                  key: ValueKey(folder.id),
                  folder: folder,
                  noteCount: counts[folder.id] ?? 0,
                  onTap: () {
                    ref
                        .read(selectedFolderProvider.notifier)
                        .select(folder.id);
                    Navigator.pop(context);
                  },
                  onRename: () => _renameFolder(context, ref, folder),
                  onDelete: () =>
                      _deleteFolder(context, ref, folder, counts[folder.id] ?? 0),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _createFolder(BuildContext context, WidgetRef ref) async {
    final name = await showFolderNameSheet(context, title: 'New folder');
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
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete folder?',
      message: noteCount > 0
          ? '"${folder.name}" has $noteCount ${noteCount == 1 ? 'note' : 'notes'}. They will be moved to Unfiled.'
          : 'Delete "${folder.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(foldersRepositoryProvider).deleteFolder(folder.id);
      // Clear filter if we just deleted the currently-selected folder.
      if (ref.read(selectedFolderProvider) == folder.id) {
        ref.read(selectedFolderProvider.notifier).select(null);
      }
    }
  }
}
