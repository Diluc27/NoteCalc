import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/utils/app_logger.dart';
import 'data/db/app_database.dart';
import 'data/providers/data_providers.dart';
import 'data/repositories/notes_repository.dart';
import 'features/notes/providers/notes_providers.dart';
import 'features/settings/providers/settings_providers.dart';

Future<void> main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      AppLogger.error('FlutterError', details.exception, details.stack);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      AppLogger.error('PlatformDispatcher', error, stack);
      return true;
    };

    ErrorWidget.builder = (details) {
      return const _AppErrorFallback();
    };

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
  }, (error, stack) {
    AppLogger.error('Uncaught zone error', error, stack);
  });
}

class _AppErrorFallback extends StatelessWidget {
  const _AppErrorFallback();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: colorScheme.surface,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your notes are safe. Restart the app and try again.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
