import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animations/page_transitions.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/note_card.dart';
import '../../../core/widgets/section_header.dart';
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
    final t = context.tokens;

    final notesAsync = ref.watch(activeNotesProvider);
    final foldersAsync = ref.watch(foldersListProvider);
    final selectedFolder = ref.watch(selectedFolderProvider);

    final folderMap = foldersAsync.value != null
        ? {for (final f in foldersAsync.value!) f.id: f}
        : <int, Folder>{};
    final folders = foldersAsync.value ?? const <Folder>[];

    return Scaffold(
      body: ContentWidth(
        child: CustomScrollView(
          slivers: [
            // ── Collapsing large-title app bar ───────────────────────────
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: 124,
              toolbarHeight: 64,
              titleSpacing: 20,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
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
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                expandedTitleScale: 1.65,
                titlePadding:
                    const EdgeInsetsDirectional.only(start: 20, bottom: 16),
                title: Text(
                  'Notes',
                  style: AppTypeScale.display(
                    context: context,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // ── Folder chips ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  children: [
                    AppChip(
                      label: 'All',
                      selected: selectedFolder == null,
                      onTap: () =>
                          ref.read(selectedFolderProvider.notifier).select(null),
                    ),
                    for (final folder in folders) ...[
                      const SizedBox(width: 8),
                      AppChip(
                        label: folder.name,
                        selected: selectedFolder == folder.id,
                        leading: folder.emoji == null
                            ? null
                            : Text(
                                folder.emoji!,
                                style: const TextStyle(fontSize: 12),
                              ),
                        onTap: () => ref
                            .read(selectedFolderProvider.notifier)
                            .select(folder.id),
                      ),
                    ],
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'New',
                      leading: Icon(
                        Icons.add_rounded,
                        size: 15,
                        color: t.textSecondary,
                      ),
                      onTap: () async {
                        final name = await showFolderNameSheet(
                          context,
                          title: 'New folder',
                        );
                        if (name != null) {
                          await ref
                              .read(foldersRepositoryProvider)
                              .createFolder(name);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ── Notes / loading / error / empty ──────────────────────────
            notesAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                child: Center(
                  child: Text(
                    'Something went wrong.\n$e',
                    textAlign: TextAlign.center,
                    style: AppTypeScale.body(
                      context: context,
                      color: t.negative,
                    ),
                  ),
                ),
              ),
              data: (notes) {
                if (notes.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      title: 'No notes yet',
                      body:
                          'Notes you create will show up here, with their totals calculated as you go.',
                      action: FilledButton(
                        onPressed: () => _createNote(context, ref),
                        child: const Text('Create your first note'),
                      ),
                    ),
                  );
                }

                final pinned = notes.where((n) => n.isPinned).toList();
                final others = notes.where((n) => !n.isPinned).toList();
                final rows = <Widget>[
                  if (pinned.isNotEmpty) ...[
                    SectionHeader(
                      label: 'Pinned',
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                    ),
                    for (var i = 0; i < pinned.length; i++)
                      StaggeredListItem(
                        key: ValueKey('pinned-${pinned[i].id}'),
                        index: i,
                        child: NoteCard(
                          note: pinned[i],
                          folder: pinned[i].folderId != null
                              ? folderMap[pinned[i].folderId]
                              : null,
                          onTap: () =>
                              context.push('/notes/${pinned[i].id}'),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (others.isNotEmpty) ...[
                    SectionHeader(
                      label: pinned.isEmpty ? 'All notes' : 'Notes',
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                    ),
                    for (var i = 0; i < others.length; i++)
                      StaggeredListItem(
                        key: ValueKey(others[i].id),
                        index: i,
                        child: NoteCard(
                          note: others[i],
                          folder: others[i].folderId != null
                              ? folderMap[others[i].folderId]
                              : null,
                          onTap: () => context.push('/notes/${others[i].id}'),
                        ),
                      ),
                  ],
                ];

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 104),
                  sliver: SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) => rows[i],
                  ),
                );
              },
            ),
          ],
        ),
      ),

      // ── Extended FAB ──────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNote(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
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
