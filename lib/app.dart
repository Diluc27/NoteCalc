import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/animations/motion.dart';
import 'core/animations/page_transitions.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/backup/presentation/backup_screen.dart';
import 'features/emoji/presentation/emoji_dictionary_screen.dart';
import 'features/folders/presentation/folders_screen.dart';
import 'features/insights/presentation/insights_screen.dart';
import 'features/notes/presentation/note_editor_screen.dart';
import 'features/notes/presentation/notes_list_screen.dart';
import 'features/ocr/presentation/bill_scan_screen.dart';
import 'features/search/presentation/search_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/providers/settings_providers.dart';
import 'features/splash/splash_screen.dart';
import 'features/trash/presentation/trash_screen.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Splash — fade-through into the list, which is the app's first screen.
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => fadeThroughPage(
        pageKey: state.pageKey,
        child: SplashScreen(onDone: () => context.go('/')),
      ),
    ),

    // Home — root
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => fadeThroughPage(
        pageKey: state.pageKey,
        child: const NotesListScreen(),
      ),
    ),

    // Deep-link / programmatic editor entry. The primary card → editor path
    // uses an OpenContainer transform; this route keeps `/notes/:id` working
    // and gives it the same shared-axis feel.
    GoRoute(
      path: '/notes/:id',
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return sharedAxisPage(
          pageKey: state.pageKey,
          child: NoteEditorScreen(noteId: id),
        );
      },
    ),

    // Folders — shared axis, secondary screen
    GoRoute(
      path: '/folders',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const FoldersScreen(),
      ),
    ),

    // Search — shared axis from the bottom
    GoRoute(
      path: '/search',
      pageBuilder: (context, state) => sharedAxisVerticalPage(
        pageKey: state.pageKey,
        child: const SearchScreen(),
      ),
    ),

    // Settings — shared axis, secondary screen
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const SettingsScreen(),
      ),
    ),

    // Trash — soft-deleted notes and permanent deletion.
    GoRoute(
      path: '/trash',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const TrashScreen(),
      ),
    ),

    // Emoji dictionary — built-ins plus custom keyword mappings.
    GoRoute(
      path: '/emoji-dictionary',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const EmojiDictionaryScreen(),
      ),
    ),

    // Full JSON backup and restore.
    GoRoute(
      path: '/backup',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const BackupScreen(),
      ),
    ),

    // Insights / charts.
    GoRoute(
      path: '/insights',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const InsightsScreen(),
      ),
    ),

    // Bill scan (OCR) -> review -> add to note.
    GoRoute(
      path: '/scan-bill',
      pageBuilder: (context, state) => sharedAxisPage(
        pageKey: state.pageKey,
        child: const BillScanScreen(),
      ),
    ),
  ],
);

class NoteCalcApp extends ConsumerWidget {
  const NoteCalcApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final pureBlackDark = ref.watch(pureBlackDarkProvider);
    final reduceMotionOverride = ref.watch(reduceMotionOverrideProvider);
    final hapticsEnabled = ref.watch(hapticsEnabledProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: pureBlackDark ? AppTheme.darkPureBlack : AppTheme.dark,
      // Theme toggles cross-fade instead of hard-cutting.
      themeAnimationDuration:
          reduceMotionOverride ? Duration.zero : AppMotion.base,
      themeAnimationCurve: AppMotion.easeInOutCubicEmphasized,
      routerConfig: _router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final reduceMotion = media.disableAnimations || reduceMotionOverride;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return MotionScope(
          reduceMotion: reduceMotion,
          hapticsEnabled: hapticsEnabled,
          // Publish the combined preference so any widget (and any
          // third-party transition) can read the platform flag in the
          // usual place.
          child: MediaQuery(
            data: media.copyWith(disableAnimations: reduceMotion),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: (isDark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarDividerColor: Colors.transparent,
                systemNavigationBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
