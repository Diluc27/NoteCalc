import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../settings/providers/settings_providers.dart';

/// Sentinel for the permanent "Unfiled" folder view on the notes list.
const kUnfiledFolderId = -1;

// ── Filters ───────────────────────────────────────────────────────────────────

/// null = "All notes"; [kUnfiledFolderId] = notes with no folder; anything else
/// is a real folder id.
///
/// [initialFolderId] lets `main()` open the list on the configured default
/// folder without hard-coding that choice into the notifier.
class SelectedFolderNotifier extends Notifier<int?> {
  SelectedFolderNotifier([this._initialFolderId]);
  final int? _initialFolderId;

  @override
  int? build() => _initialFolderId;

  void select(int? folderId) => state = folderId;
}

final selectedFolderProvider = NotifierProvider<SelectedFolderNotifier, int?>(
  SelectedFolderNotifier.new,
);

/// null = no tag filter.
class SelectedTagNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? tagId) => state = tagId;
}

final selectedTagProvider =
    NotifierProvider<SelectedTagNotifier, int?>(SelectedTagNotifier.new);

// ── Notes stream ──────────────────────────────────────────────────────────────

/// Streams all notes, filtered by the selected folder and tag chips and ordered
/// by the sort settings from the Settings screen.
final activeNotesProvider = StreamProvider<List<Note>>((ref) {
  final selectedFolder = ref.watch(selectedFolderProvider);
  final selectedTag = ref.watch(selectedTagProvider);
  final sortBy = ref.watch(sortByProvider);
  final sortDirection = ref.watch(sortDirectionProvider);
  final repo = ref.watch(notesRepositoryProvider);

  if (selectedTag != null) {
    return repo.watchNotesByTag(
      selectedTag,
      folderId: selectedFolder == null || selectedFolder == kUnfiledFolderId
          ? null
          : selectedFolder,
      unfiledOnly: selectedFolder == kUnfiledFolderId,
      sortBy: sortBy,
      sortDirection: sortDirection,
    );
  }

  if (selectedFolder == kUnfiledFolderId) {
    return repo.watchUnfiledNotes(
      sortBy: sortBy,
      sortDirection: sortDirection,
    );
  }

  return selectedFolder == null
      ? repo.watchAllNotes(sortBy: sortBy, sortDirection: sortDirection)
      : repo.watchNotesByFolder(
          selectedFolder,
          sortBy: sortBy,
          sortDirection: sortDirection,
        );
});

/// Trash stream used by the Trash screen.
final trashNotesProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(notesRepositoryProvider).watchTrashNotes();
});

/// One-off lookup for a single note by ID (used in the editor).
final noteByIdProvider =
    FutureProvider.family<Note?, int>((ref, id) {
  return ref.watch(notesRepositoryProvider).getNoteById(id);
});

// ── Tags ──────────────────────────────────────────────────────────────────────

final allTagsProvider = StreamProvider<List<Tag>>((ref) {
  return ref.watch(tagsRepositoryProvider).watchAllTags();
});

final noteTagsProvider =
    StreamProvider.family<List<Tag>, int>((ref, noteId) {
  return ref.watch(tagsRepositoryProvider).watchTagsForNote(noteId);
});

/// Live noteId → tags map for the notes list cards.
final noteTagMapProvider = StreamProvider<Map<int, List<Tag>>>((ref) {
  return ref.watch(tagsRepositoryProvider).watchNoteTagMap();
});

// ── Multi-select ──────────────────────────────────────────────────────────────

/// Ids of notes selected on the notes list. An empty set means normal mode.
class NoteSelectionNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => const <int>{};

  void enter(int id) => state = {id};

  void toggle(int id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
  }

  void selectAll(Iterable<int> ids) => state = ids.toSet();

  void clear() => state = const <int>{};
}

final noteSelectionProvider =
    NotifierProvider<NoteSelectionNotifier, Set<int>>(
  NoteSelectionNotifier.new,
);
