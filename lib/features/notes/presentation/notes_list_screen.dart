import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animations/motion.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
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
import 'note_editor_screen.dart';
import 'widgets/note_open_container.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;

    final foldersAsync = ref.watch(foldersListProvider);
    final selectedFolder = ref.watch(selectedFolderProvider);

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
                _ActionIcon(
                  icon: Icons.search_rounded,
                  tooltip: 'Search',
                  onPressed: () => context.push('/search'),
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
            const _NotesSliver(),
          ],
        ),
      ),

      // ── Extended FAB with a container transform into the new note ──────
      floatingActionButton: OpenContainer(
        transitionDuration: AppMotion.prefersReducedMotion(context)
            ? Duration.zero
            : AppMotion.base,
        transitionType: ContainerTransitionType.fade,
        tappable: false,
        closedColor: Colors.transparent,
        openColor: Theme.of(context).scaffoldBackgroundColor,
        middleColor: Theme.of(context).scaffoldBackgroundColor,
        closedElevation: 0,
        openElevation: 0,
        closedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius20),
        ),
        openShape: const RoundedRectangleBorder(),
        closedBuilder: (context, open) => PressableScale(
          child: FloatingActionButton.extended(
            onPressed: () {
              AppHaptics.selection(context);
              open();
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('New note'),
          ),
        ),
        openBuilder: (context, close) => const _NewNoteGate(),
      ),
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

/// Creates the note, then shows the editor inside the already-open container.
class _NewNoteGate extends ConsumerStatefulWidget {
  const _NewNoteGate();

  @override
  ConsumerState<_NewNoteGate> createState() => _NewNoteGateState();
}

class _NewNoteGateState extends ConsumerState<_NewNoteGate> {
  int? _noteId;

  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    // A folder chip that is explicitly selected wins; otherwise new notes go
    // into the default folder chosen in Settings.
    final folderId = ref.read(selectedFolderProvider) ??
        ref.read(defaultFolderIdProvider);
    final id = await ref
        .read(notesRepositoryProvider)
        .createNote(title: '', folderId: folderId);
    if (mounted) setState(() => _noteId = id);
  }

  @override
  Widget build(BuildContext context) {
    final id = _noteId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return NoteEditorScreen(noteId: id);
  }
}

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

    return SwipeToDelete(
      onDelete: () => _trashNote(note),
      semanticLabel: 'Delete ${note.title.isEmpty ? 'untitled note' : note.title}',
      child: NoteOpenContainer(
        noteId: note.id,
        builder: (context, open) => RepaintBoundary(
          child: NoteCard(
            note: note,
            folder: folder,
            onTap: open,
            onLongPress: () => _trashNote(note),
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
    _folderMap = {
      for (final folder in foldersAsync.value ?? const <Folder>[])
        folder.id: folder,
    };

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
