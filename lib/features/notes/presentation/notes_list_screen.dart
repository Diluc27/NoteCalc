import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animations/motion.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/note_card.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/swipe_to_delete.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../folders/presentation/widgets/folder_widgets.dart';
import '../../folders/providers/folders_providers.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/notes_providers.dart';
import 'widgets/note_open_container.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;

    final foldersAsync = ref.watch(foldersListProvider);
    final selectedFolder = ref.watch(selectedFolderProvider);
    final selectedTag = ref.watch(selectedTagProvider);
    final tags = ref.watch(allTagsProvider).value ?? const <Tag>[];
    final selectedIds = ref.watch(noteSelectionProvider);
    final selectionMode = selectedIds.isNotEmpty;

    final folders = foldersAsync.value ?? const <Folder>[];

    return PopScope<Object?>(
      canPop: !selectionMode,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) ref.read(noteSelectionProvider.notifier).clear();
      },
      child: Scaffold(
        body: ContentWidth(
          child: CustomScrollView(
            slivers: [
              // ── Collapsing large-title app bar ─────────────────────────
              SliverAppBar(
                pinned: true,
                stretch: true,
                expandedHeight: 124,
                toolbarHeight: 64,
                titleSpacing: 20,
                automaticallyImplyLeading: false,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                leading: selectionMode
                    ? IconButton(
                        tooltip: 'Close selection',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () =>
                            ref.read(noteSelectionProvider.notifier).clear(),
                      )
                    : null,
                actions: selectionMode
                    ? [
                        _ActionIcon(
                          icon: Icons.select_all_rounded,
                          tooltip: 'Select all',
                          onPressed: () => _selectAll(ref),
                        ),
                        _ActionIcon(
                          icon: Icons.drive_file_move_outline,
                          tooltip: 'Move to folder',
                          onPressed: () => _moveSelected(context, ref),
                        ),
                        _ActionIcon(
                          icon: Icons.push_pin_outlined,
                          tooltip: 'Pin',
                          onPressed: () => _pinSelected(context, ref),
                        ),
                        _ActionIcon(
                          icon: Icons.delete_outline_rounded,
                          tooltip: 'Delete',
                          onPressed: () => _deleteSelected(context, ref),
                        ),
                        const SizedBox(width: 8),
                      ]
                    : [
                        _ActionIcon(
                          icon: Icons.search_rounded,
                          tooltip: 'Search',
                          onPressed: () => context.push('/search'),
                        ),
                        _ActionIcon(
                          icon: Icons.insights_rounded,
                          tooltip: 'Insights',
                          onPressed: () => context.push('/insights'),
                        ),
                        _ActionIcon(
                          icon: Icons.folder_outlined,
                          tooltip: 'Folders',
                          onPressed: () => context.push('/folders'),
                        ),
                        _ActionIcon(
                          icon: Icons.settings_outlined,
                          tooltip: 'Settings',
                          onPressed: () => context.push('/settings'),
                        ),
                        const SizedBox(width: 8),
                      ],
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  expandedTitleScale: 1.65,
                  titlePadding:
                      const EdgeInsetsDirectional.only(start: 20, bottom: 16),
                  title: Text(
                    selectionMode ? '${selectedIds.length} selected' : 'Notes',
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
                      label: 'Unfiled',
                      selected: selectedFolder == kUnfiledFolderId,
                      leading: Icon(
                        Icons.inbox_rounded,
                        size: 14,
                        color: t.textSecondary,
                      ),
                      onTap: () => ref
                          .read(selectedFolderProvider.notifier)
                          .select(kUnfiledFolderId),
                    ),
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'Trash',
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        size: 14,
                        color: t.textSecondary,
                      ),
                      onTap: () => context.push('/trash'),
                    ),
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'New',
                      leading: Icon(
                        Icons.add_rounded,
                        size: 15,
                        color: t.textSecondary,
                      ),
                      onTap: () async {
                        final draft = await showFolderEditorSheet(
                          context,
                          title: 'New folder',
                        );
                        if (draft != null) {
                          await ref.read(foldersRepositoryProvider).createFolder(
                                draft.name,
                                emoji: draft.emoji,
                                color: draft.color,
                              );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ── Tag filter row ───────────────────────────────────────────
            if (tags.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                    children: [
                      AppChip(
                        label: 'All tags',
                        selected: selectedTag == null,
                        onTap: () =>
                            ref.read(selectedTagProvider.notifier).select(null),
                      ),
                      for (final tag in tags) ...[
                        const SizedBox(width: 8),
                        AppChip(
                          label: tag.name,
                          selected: selectedTag == tag.id,
                          leading: Icon(
                            Icons.label_outline_rounded,
                            size: 13,
                            color: t.textSecondary,
                          ),
                          onTap: () => ref
                              .read(selectedTagProvider.notifier)
                              .select(tag.id),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            // ── Notes / loading / error / empty ──────────────────────────
            const _NotesSliver(),
          ],
        ),
      ),

        // New-note menu (new note / scan bill).
        floatingActionButton: selectionMode
            ? null
            : PressableScale(
                child: FloatingActionButton.extended(
                  onPressed: () {
                    AppHaptics.selection(context);
                    _showNewNoteMenu(context, ref);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New note'),
                ),
              ),
      ),
    );
  }

  Future<void> _showNewNoteMenu(BuildContext context, WidgetRef ref) async {
    final action = await AppBottomSheet.show<_NewNoteAction>(
      context,
      isScrollControlled: false,
      builder: (sheetContext) {
        final t = sheetContext.tokens;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    'New note',
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: const Text('Blank note'),
                  subtitle: const Text('Start typing items and amounts'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_NewNoteAction.blank),
                ),
                ListTile(
                  leading: const Icon(Icons.document_scanner_outlined),
                  title: const Text('Scan bill'),
                  subtitle: const Text('Take a photo or pick from gallery'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_NewNoteAction.scanBill),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case _NewNoteAction.blank:
        await _createAndOpenNote(context, ref);
      case _NewNoteAction.scanBill:
        context.push('/scan-bill');
    }
  }

  Future<void> _createAndOpenNote(BuildContext context, WidgetRef ref) async {
    final folderId =
        ref.read(selectedFolderProvider) ?? ref.read(defaultFolderIdProvider);
    final id = await ref
        .read(notesRepositoryProvider)
        .createNote(title: '', folderId: folderId);
    if (!context.mounted) return;
    context.push('/notes/$id');
  }
  void _selectAll(WidgetRef ref) {
    final notes = ref.read(activeNotesProvider).value ?? const <Note>[];
    ref
        .read(noteSelectionProvider.notifier)
        .selectAll(notes.map((note) => note.id));
  }

  List<int> _selectedIds(WidgetRef ref) =>
      ref.read(noteSelectionProvider).toList();

  Future<void> _moveSelected(BuildContext context, WidgetRef ref) async {
    final ids = _selectedIds(ref);
    if (ids.isEmpty) return;
    final folders = ref.read(foldersListProvider).value ?? const <Folder>[];
    final choice = await showFolderPicker(context, folders: folders);
    if (choice == null || !context.mounted) return;
    await ref.read(notesRepositoryProvider).moveNotesToFolder(ids, choice.id);
    ref.read(noteSelectionProvider.notifier).clear();
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Moved ${ids.length} notes');
    }
  }

  Future<void> _pinSelected(BuildContext context, WidgetRef ref) async {
    final ids = _selectedIds(ref);
    if (ids.isEmpty) return;
    await ref.read(notesRepositoryProvider).setPinnedForNotes(ids, true);
    ref.read(noteSelectionProvider.notifier).clear();
    if (context.mounted) {
      AppSnackBar.show(
        context,
        message: 'Pinned ${ids.length} ${ids.length == 1 ? 'note' : 'notes'}',
        icon: Icons.push_pin_rounded,
      );
    }
  }

  Future<void> _deleteSelected(BuildContext context, WidgetRef ref) async {
    final ids = _selectedIds(ref);
    if (ids.isEmpty) return;
    final repo = ref.read(notesRepositoryProvider);
    await repo.trashNotes(ids);
    ref.read(noteSelectionProvider.notifier).clear();
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      message: 'Moved ${ids.length} ${ids.length == 1 ? 'note' : 'notes'} to trash',
      icon: Icons.delete_outline_rounded,
      actionLabel: 'Undo',
      onAction: () => repo.restoreNotes(ids),
    );
  }
}

/// Round icon button with press scaling and a selection tick.
class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: () {
          AppHaptics.selection(context);
          onPressed();
        },
      ),
    );
  }
}

enum _NewNoteAction { blank, scanBill }

/// One row in the animated list: either a section header or a note.
@immutable
class _NoteRow {
  const _NoteRow._({
    required this.key,
    required this.stagger,
    this.headerLabel,
    this.headerTop = 8,
    this.note,
  });

  factory _NoteRow.header({
    required String key,
    required String label,
    double top = 8,
  }) =>
      _NoteRow._(key: key, stagger: 0, headerLabel: label, headerTop: top);

  factory _NoteRow.note(Note note, {required int stagger}) =>
      _NoteRow._(key: 'note:${note.id}', stagger: stagger, note: note);

  final String key;
  final String? headerLabel;
  final double headerTop;
  final Note? note;
  final int stagger;

  bool get isNote => note != null;

  @override
  bool operator ==(Object other) =>
      other is _NoteRow &&
      other.key == key &&
      other.headerLabel == headerLabel &&
      other.headerTop == headerTop &&
      other.note == note;

  @override
  int get hashCode => Object.hash(key, headerLabel, note);
}

/// Sliver body with staggered first load, animated insert/remove, a fade on
/// sort reorder and swipe-to-delete with undo.
class _NotesSliver extends ConsumerStatefulWidget {
  const _NotesSliver();

  @override
  ConsumerState<_NotesSliver> createState() => _NotesSliverState();
}

class _NotesSliverState extends ConsumerState<_NotesSliver>
    with SingleTickerProviderStateMixin {
  final GlobalKey<SliverAnimatedListState> _listKey =
      GlobalKey<SliverAnimatedListState>();

  /// Rows currently held by the AnimatedList, in on-screen order.
  List<_NoteRow> _rows = const [];
  Map<int, Folder> _folderMap = const {};
  Map<int, List<Tag>> _tagMap = const {};
  Set<int> _selection = const {};
  bool _syncScheduled = false;

  late final AnimationController _reorderController;
  late final Animation<double> _reorderFade;

  @override
  void initState() {
    super.initState();
    _reorderController = AnimationController(
      vsync: this,
      duration: AppMotion.base,
      value: 1,
    );
    _reorderFade = Tween<double>(begin: 0.35, end: 1).animate(
      CurvedAnimation(
        parent: _reorderController,
        curve: AppMotion.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _reorderController.dispose();
    super.dispose();
  }

  // ── Target rows ─────────────────────────────────────────────────────────

  List<_NoteRow> _targetRows(List<Note> notes) {
    final pinned = notes.where((n) => n.isPinned).toList();
    final others = notes.where((n) => !n.isPinned).toList();
    final rows = <_NoteRow>[];
    if (pinned.isNotEmpty) {
      rows.add(_NoteRow.header(key: 'header:pinned', label: 'Pinned'));
      for (var i = 0; i < pinned.length; i++) {
        rows.add(_NoteRow.note(pinned[i], stagger: i + 1));
      }
    }
    if (others.isNotEmpty) {
      rows.add(
        _NoteRow.header(
          key: 'header:notes',
          label: pinned.isEmpty ? 'All notes' : 'Notes',
          // Extra breathing room after the pinned block, matching the old
          // explicit spacer.
          top: pinned.isEmpty ? 8 : 16,
        ),
      );
      for (var i = 0; i < others.length; i++) {
        rows.add(
          _NoteRow.note(others[i], stagger: (pinned.isEmpty ? 0 : 1) + i + 1),
        );
      }
    }
    return rows;
  }

  bool _matches(List<_NoteRow> target) {
    if (_rows.length != target.length) return false;
    for (var i = 0; i < target.length; i++) {
      if (_rows[i] != target[i]) return false;
    }
    return true;
  }

  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      final value = ref.read(activeNotesProvider).value;
      if (value != null) _sync(_targetRows(value));
    });
  }

  // ── Animated diffing ────────────────────────────────────────────────────

  void _sync(List<_NoteRow> target) {
    if (!mounted) return;
    final state = _listKey.currentState;

    // No list on screen (the empty state is showing): adopt directly. The
    // list is rebuilt from [_rows] on the next frame.
    if (state == null) {
      if (_rows.length == target.length &&
          _matches(target)) {
        return;
      }
      setState(() => _rows = List<_NoteRow>.of(target));
      return;
    }

    final targetKeys = target.map((row) => row.key).toSet();
    final duration = AppMotion.resolve(context, AppMotion.base);

    // Remove missing rows, back to front so indices stay valid.
    for (var i = _rows.length - 1; i >= 0; i--) {
      if (!targetKeys.contains(_rows[i].key)) {
        final removed = _rows.removeAt(i);
        state.removeItem(
          i,
          (context, animation) => _animatedRow(context, removed, animation),
          duration: duration,
        );
      }
    }

    // Insert new rows at their target position.
    for (var i = 0; i < target.length; i++) {
      if (!_rows.any((row) => row.key == target[i].key)) {
        _rows.insert(i, target[i]);
        state.insertItem(i, duration: duration);
      }
    }

    final targetOrder = target.map((row) => row.key).toList();
    final currentOrder = _rows.map((row) => row.key).toList();
    final reordered = !_listEquals(currentOrder, targetOrder);

    setState(() {
      // Refresh note data (totals, titles) and apply a changed sort order.
      _rows = List<_NoteRow>.of(target);
    });

    if (reordered && duration > Duration.zero) {
      _reorderController.forward(from: 0);
    }
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ── Row widgets ─────────────────────────────────────────────────────────

  Widget _animatedRow(
    BuildContext context,
    _NoteRow row,
    Animation<double> animation,
  ) {
    final child = _buildRow(context, row);
    if (AppMotion.prefersReducedMotion(context)) return child;

    // Stagger the first load inside the insertion window.
    final start = (row.stagger * 0.05).clamp(0.0, 0.45);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(start, 1, curve: AppMotion.easeOutCubic),
      reverseCurve: AppMotion.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  Widget _buildRow(BuildContext context, _NoteRow row) {
    final note = row.note;
    if (note == null) {
      return SectionHeader(
        label: row.headerLabel ?? '',
        padding: EdgeInsets.fromLTRB(4, row.headerTop, 4, 8),
      );
    }

    final folder = note.folderId != null ? _folderMap[note.folderId] : null;
    final selection = _selection;
    final selectionMode = selection.isNotEmpty;
    final tags = _tagMap[note.id] ?? const <Tag>[];

    return SwipeToDelete(
      enabled: !selectionMode,
      onDelete: () => _trashNote(note),
      semanticLabel: 'Delete ${note.title.isEmpty ? 'untitled note' : note.title}',
      child: NoteOpenContainer(
        noteId: note.id,
        builder: (context, open) => RepaintBoundary(
          child: NoteCard(
            note: note,
            folder: folder,
            tags: tags,
            selectionMode: selectionMode,
            isSelected: selection.contains(note.id),
            onTap: selectionMode
                ? () => ref
                    .read(noteSelectionProvider.notifier)
                    .toggle(note.id)
                : open,
            onLongPress: selectionMode
                ? () => ref
                    .read(noteSelectionProvider.notifier)
                    .toggle(note.id)
                : () => ref
                    .read(noteSelectionProvider.notifier)
                    .enter(note.id),
          ),
        ),
      ),
    );
  }

  Future<void> _trashNote(Note note) async {
    final repo = ref.read(notesRepositoryProvider);
    await repo.trashNote(note.id);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: 'Note moved to trash',
      icon: Icons.delete_outline_rounded,
      actionLabel: 'Undo',
      onAction: () => repo.restoreNote(note.id),
    );
  }

  /// Empty-state action: create the note, then push the editor through the
  /// shared-axis route (the FAB owns the container transform).
  Future<void> _createAndOpen() async {
    final folderId = ref.read(selectedFolderProvider) ??
        ref.read(defaultFolderIdProvider);
    final id = await ref
        .read(notesRepositoryProvider)
        .createNote(title: '', folderId: folderId);
    if (mounted) context.push('/notes/$id');
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(activeNotesProvider);
    final foldersAsync = ref.watch(foldersListProvider);
    final tagMapAsync = ref.watch(noteTagMapProvider);
    _selection = ref.watch(noteSelectionProvider);
    _folderMap = {
      for (final folder in foldersAsync.value ?? const <Folder>[])
        folder.id: folder,
    };
    _tagMap = tagMapAsync.value ?? const {};

    // Stream-driven changes arrive here and are applied outside of build.
    ref.listen<AsyncValue<List<Note>>>(activeNotesProvider, (previous, next) {
      final value = next.value;
      if (value != null) _sync(_targetRows(value));
    });

    final notes = notesAsync.value;
    if (notes == null) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final target = _targetRows(notes);

    if (target.isEmpty && _rows.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          title: 'No notes yet',
          body:
              'Notes you create will show up here, with their totals calculated as you go.',
          action: FilledButton(
            onPressed: _createAndOpen,
            child: const Text('Create your first note'),
          ),
        ),
      );
    }

    if (!_matches(target)) _scheduleSync();

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 104),
      sliver: SliverFadeTransition(
        opacity: _reorderFade,
        sliver: SliverAnimatedList(
          key: _listKey,
          initialItemCount: _rows.length,
          itemBuilder: (context, index, animation) {
            if (index < 0 || index >= _rows.length) {
              return const SizedBox.shrink();
            }
            return _animatedRow(context, _rows[index], animation);
          },
        ),
      ),
    );
  }
}
