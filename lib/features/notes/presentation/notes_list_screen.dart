import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animations/page_transitions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/note_card.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../folders/presentation/widgets/folder_widgets.dart';
import '../../folders/providers/folders_providers.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/notes_providers.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nc = context.nc;

    final notesAsync = ref.watch(activeNotesProvider);
    final foldersAsync = ref.watch(foldersListProvider);
    final selectedFolder = ref.watch(selectedFolderProvider);

    // Build a folderId → Folder lookup map for O(1) access in card builder.
    final folderMap = foldersAsync.value != null
        ? {for (final f in foldersAsync.value!) f.id: f}
        : <int, Folder>{};

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App bar ────────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            title: Text(
              'Notes',
              style: AppTextStyles.display(context: context, fontSize: 17),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded),
                onPressed: () => context.push('/search'),
                tooltip: 'Search',
              ),
              IconButton(
                icon: const Icon(Icons.folder_outlined),
                onPressed: () => context.push('/folders'),
                tooltip: 'Folders',
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
                tooltip: 'Settings',
              ),
            ],
          ),

          // ── Folder chip row ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _FolderChipRow(
              folders: foldersAsync.value ?? [],
              selectedFolderId: selectedFolder,
              onSelect: (id) =>
                  ref.read(selectedFolderProvider.notifier).select(id),
              onNewFolder: () async {
                final name = await showFolderNameSheet(
                  context,
                  title: 'New folder',
                );
                if (name != null) {
                  await ref.read(foldersRepositoryProvider).createFolder(name);
                }
              },
            ),
          ),

          // ── Notes list / loading / error / empty ──────────────────────────
          notesAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(
                child: Text(
                  'Something went wrong.\n$e',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(
                      context: context, color: nc.danger),
                ),
              ),
            ),
            data: (notes) {
              if (notes.isEmpty) {
                return SliverFillRemaining(
                  child: EmptyState(
                    title: 'No notes yet',
                    body:
                        'Notes you create will show up here, with their totals calculated as you go.',
                    action: ElevatedButton(
                      onPressed: () => _createNote(context, ref),
                      child: const Text('Create your first note'),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: AppTokens.paddingScreen
                    .copyWith(top: 8, bottom: 100),
                sliver: SliverList.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, i) {
                    final note = notes[i];
                    return StaggeredListItem(
                      key: ValueKey(note.id),
                      index: i,
                      child: NoteCard(
                        note: note,
                        folder: note.folderId != null
                            ? folderMap[note.folderId]
                            : null,
                        onTap: () => context.push('/notes/${note.id}'),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createNote(context, ref),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Future<void> _createNote(BuildContext context, WidgetRef ref) async {
    // A folder chip that is explicitly selected wins; otherwise new notes go
    // into the default folder chosen in Settings.
    final folderId = ref.read(selectedFolderProvider) ??
        ref.read(defaultFolderIdProvider);
    final id = await ref
        .read(notesRepositoryProvider)
        .createNote(title: '', folderId: folderId);
    if (context.mounted) context.push('/notes/$id');
  }
}

// ── Folder chip row ───────────────────────────────────────────────────────────
class _FolderChipRow extends StatelessWidget {
  const _FolderChipRow({
    required this.folders,
    required this.selectedFolderId,
    required this.onSelect,
    required this.onNewFolder,
  });

  final List<Folder> folders;
  final int? selectedFolderId;
  final void Function(int? folderId) onSelect;
  final VoidCallback onNewFolder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppTokens.paddingScreen.copyWith(top: 10, bottom: 6),
        children: [
          // "All" chip
          _Chip(
            label: 'All',
            isActive: selectedFolderId == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: 8),
          // One chip per folder
          ...folders.map(
            (f) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _Chip(
                label: f.name,
                isActive: selectedFolderId == f.id,
                onTap: () => onSelect(f.id),
              ),
            ),
          ),
          // + New folder chip
          _Chip(
            label: '+ New',
            isActive: false,
            onTap: onNewFolder,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? cs.primary : cs.surface,
          border: Border.all(
            color: isActive ? cs.primary : nc.border,
          ),
          borderRadius:
              BorderRadius.circular(AppTokens.radiusChip),
        ),
        child: Text(
          label,
          style: AppTextStyles.body(
            context: context,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: isActive ? cs.onPrimary : nc.text2,
          ),
        ),
      ),
    );
  }
}
