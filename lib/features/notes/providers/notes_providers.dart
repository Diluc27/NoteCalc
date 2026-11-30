import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../settings/providers/settings_providers.dart';

// ── Selected folder filter ────────────────────────────────────────────────────
/// null = "All notes" (no folder filter).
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

// ── Notes stream ──────────────────────────────────────────────────────────────
/// Streams all notes, filtered by the selected folder chip and ordered by the
/// sort settings from the Settings screen.
final activeNotesProvider = StreamProvider<List<Note>>((ref) {
  final selectedFolder = ref.watch(selectedFolderProvider);
  final sortBy = ref.watch(sortByProvider);
  final sortDirection = ref.watch(sortDirectionProvider);
  final repo = ref.watch(notesRepositoryProvider);

  return selectedFolder == null
      ? repo.watchAllNotes(sortBy: sortBy, sortDirection: sortDirection)
      : repo.watchNotesByFolder(
          selectedFolder,
          sortBy: sortBy,
          sortDirection: sortDirection,
        );
});

/// One-off lookup for a single note by ID (used in the editor).
final noteByIdProvider =
    FutureProvider.family<Note?, int>((ref, id) {
  return ref.watch(notesRepositoryProvider).getNoteById(id);
});
