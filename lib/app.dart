import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/animations/page_transitions.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/folders/presentation/folders_screen.dart';
import 'features/notes/presentation/note_editor_screen.dart';
import 'features/notes/presentation/notes_list_screen.dart';
import 'features/search/presentation/search_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/splash/splash_screen.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Splash — no transition wrapper, it IS the transition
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

    // Note editor — slide right (most common push navigation)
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

    // Folders — fade through (secondary screen)
    GoRoute(
      path: '/folders',
      pageBuilder: (context, state) => fadeThroughPage(
        pageKey: state.pageKey,
        child: const FoldersScreen(),
      ),
    ),

    // Search — slide up from bottom
    GoRoute(
      path: '/search',
      pageBuilder: (context, state) => sharedAxisVerticalPage(
        pageKey: state.pageKey,
        child: const SearchScreen(),
      ),
    ),

    // Settings — fade through
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => fadeThroughPage(
        pageKey: state.pageKey,
        child: const SettingsScreen(),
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

    return MaterialApp.router(
      title: 'NoteCalc',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: pureBlackDark ? AppTheme.darkPureBlack : AppTheme.dark,
      routerConfig: _router,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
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
        );
      },
    );
  }
}
