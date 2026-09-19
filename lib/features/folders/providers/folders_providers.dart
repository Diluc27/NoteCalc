import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';

/// Streams the list of all folders, ordered alphabetically.
final foldersListProvider = StreamProvider<List<Folder>>((ref) {
  return ref.watch(foldersRepositoryProvider).watchAllFolders();
});

/// Async map of folderId → note count (refreshes on demand).
final noteCountPerFolderProvider =
    FutureProvider<Map<int, int>>((ref) {
  return ref.watch(foldersRepositoryProvider).getNoteCountPerFolder();
});
