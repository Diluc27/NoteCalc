import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';

// ── Selected folder filter ────────────────────────────────────────────────────
/// null = "All notes" (no folder filter).
class SelectedFolderNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? folderId) => state = folderId;
}

final selectedFolderProvider = NotifierProvider<SelectedFolderNotifier, int?>(
  SelectedFolderNotifier.new,
);

// ── Notes stream ──────────────────────────────────────────────────────────────
/// Streams all notes, filtered by the currently selected folder chip.
final activeNotesProvider = StreamProvider<List<Note>>((ref) {
  final selectedFolder = ref.watch(selectedFolderProvider);
  final repo = ref.watch(notesRepositoryProvider);

  return selectedFolder == null
      ? repo.watchAllNotes()
      : repo.watchNotesByFolder(selectedFolder);
});

/// One-off lookup for a single note by ID (used in the editor).
final noteByIdProvider =
    FutureProvider.family<Note?, int>((ref, id) {
  return ref.watch(notesRepositoryProvider).getNoteById(id);
});
