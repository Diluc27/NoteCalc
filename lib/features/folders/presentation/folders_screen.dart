import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/db/app_database.dart';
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
    final unfiledCount = ref.watch(unfiledNoteCountProvider).value ?? 0;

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
            final unfiled = Folder(
              id: kUnfiledFolderId,
              name: 'Unfiled',
              createdAt: DateTime.fromMillisecondsSinceEpoch(0),
              emoji: '📥',
              color: null,
            );

            if (folders.isEmpty) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  FolderRow(
                    key: const ValueKey('unfiled'),
                    folder: unfiled,
                    noteCount: unfiledCount,
                    onTap: () => _openUnfiled(context, ref),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 320,
                    child: EmptyState(
                      kind: EmptyIllustrationKind.folders,
                      title: 'No folders yet',
                      body:
                          'Organise your notes into folders to keep things tidy.',
                      action: FilledButton(
                        onPressed: () => _createFolder(context, ref),
                        child: const Text('Create first folder'),
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: folders.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return FolderRow(
                    key: const ValueKey('unfiled'),
                    folder: unfiled,
                    noteCount: unfiledCount,
                    onTap: () => _openUnfiled(context, ref),
                  );
                }
                final folder = folders[i - 1];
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

  void _openUnfiled(BuildContext context, WidgetRef ref) {
    ref.read(selectedFolderProvider.notifier).select(kUnfiledFolderId);
    Navigator.pop(context);
  }

  Future<void> _createFolder(BuildContext context, WidgetRef ref) async {
    final draft = await showFolderEditorSheet(context, title: 'New folder');
    if (draft != null) {
      await ref.read(foldersRepositoryProvider).createFolder(
            draft.name,
            emoji: draft.emoji,
            color: draft.color,
          );
    }
  }

  Future<void> _renameFolder(
      BuildContext context, WidgetRef ref, Folder folder) async {
    final draft = await showFolderEditorSheet(
      context,
      title: 'Edit folder',
      initialName: folder.name,
      initialEmoji: folder.emoji,
      initialColor: folder.color,
    );
    if (draft != null) {
      await ref.read(foldersRepositoryProvider).updateFolder(
            folder.id,
            name: draft.name,
            emoji: draft.emoji,
            color: draft.color,
          );
    }
  }

  Future<void> _deleteFolder(
    BuildContext context,
    WidgetRef ref,
    Folder folder,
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
      ref.invalidate(noteCountPerFolderProvider);
      ref.invalidate(unfiledNoteCountProvider);
    }
  }
}
