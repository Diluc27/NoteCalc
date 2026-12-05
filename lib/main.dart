import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/providers/data_providers.dart';
import 'data/repositories/notes_repository.dart';
import 'features/notes/providers/notes_providers.dart';
import 'features/settings/providers/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Draw behind the status/navigation bars; icon brightness is set by the
  // theme in app.dart so both light and dark read correctly.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  final db = AppDatabase();
  final settingsRepo = SettingsRepository(db);
  final initial = await settingsRepo.loadAll();

  // Auto-purge trashed notes older than 30 days at app start.
  await NotesRepository(db).purgeOldTrash();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        settingsRepositoryProvider.overrideWithValue(settingsRepo),
        themeModeProvider.overrideWith(
          () => ThemeModeNotifier(initial.themeMode),
        ),
        pureBlackDarkProvider.overrideWith(
          () => PureBlackDarkNotifier(initial.pureBlackDark),
        ),
        sortByProvider.overrideWith(() => SortByNotifier(initial.sortBy)),
        sortDirectionProvider.overrideWith(
          () => SortDirectionNotifier(initial.sortDirection),
        ),
        defaultFolderIdProvider.overrideWith(
          () => DefaultFolderIdNotifier(initial.defaultFolderId),
        ),
        currencySymbolProvider.overrideWith(
          () => CurrencySymbolNotifier(initial.currencySymbol),
        ),
        numberGroupingProvider.overrideWith(
          () => NumberGroupingNotifier(initial.numberGrouping),
        ),
        hapticsEnabledProvider.overrideWith(
          () => HapticsEnabledNotifier(initial.hapticsEnabled),
        ),
        reduceMotionOverrideProvider.overrideWith(
          () => ReduceMotionOverrideNotifier(initial.reduceMotionOverride),
        ),
        autoLockDelayProvider.overrideWith(
          () => AutoLockDelayNotifier(initial.autoLockDelay),
        ),
        // Open the notes list on the configured default folder.
        selectedFolderProvider.overrideWith(
          () => SelectedFolderNotifier(initial.defaultFolderId),
        ),
      ],
      child: const NoteCalcApp(),
    ),
  );
}
