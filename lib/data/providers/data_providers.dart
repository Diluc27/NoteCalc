import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../repositories/folders_repository.dart';
import '../repositories/notes_repository.dart';
import '../repositories/tags_repository.dart';

/// Single shared database instance; disposed when the ProviderContainer is torn down.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(appDatabaseProvider)),
);

final foldersRepositoryProvider = Provider<FoldersRepository>(
  (ref) => FoldersRepository(ref.watch(appDatabaseProvider)),
);

final tagsRepositoryProvider = Provider<TagsRepository>(
  (ref) => TagsRepository(ref.watch(appDatabaseProvider)),
);
