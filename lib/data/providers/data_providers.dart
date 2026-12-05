import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/backup/data/backup_service.dart';
import '../db/app_database.dart';
import '../repositories/emoji_repository.dart';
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

final emojiRepositoryProvider = Provider<EmojiRepository>(
  (ref) => EmojiRepository(ref.watch(appDatabaseProvider)),
);

/// Full-database backup/restore shared by Settings > Data.
final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);

/// Custom keyword → emoji overrides, kept live for the editor previews and
/// note cards.
final customEmojiMapProvider = StreamProvider<Map<String, String>>((ref) {
  return ref
      .watch(emojiRepositoryProvider)
      .watchCustomEmoji()
      .map((rows) => {for (final row in rows) row.keyword: row.emoji});
});
