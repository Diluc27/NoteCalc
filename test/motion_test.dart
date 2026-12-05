import 'package:animations/animations.dart' show SharedAxisTransition;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/app.dart';
import 'package:notecalc/core/animations/motion.dart';
import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/core/widgets/app_card.dart';
import 'package:notecalc/core/widgets/app_dialog.dart';
import 'package:notecalc/core/widgets/empty_state.dart';
import 'package:notecalc/core/widgets/pressable_scale.dart';
import 'package:notecalc/core/widgets/swipe_to_delete.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/features/folders/providers/folders_providers.dart';
import 'package:notecalc/features/notes/presentation/note_editor_screen.dart';
import 'package:notecalc/features/notes/presentation/widgets/note_open_container.dart';
import 'package:notecalc/features/notes/providers/notes_providers.dart';
import 'package:notecalc/features/settings/providers/settings_providers.dart';

import 'helpers/test_db.dart';

/// Phase 7 — motion vocabulary, reduce-motion fallbacks, press feedback,
/// container transform, swipe-to-delete and the ambient empty-state float.

Widget _scoped({
  required Widget child,
  bool reduceMotion = false,
  bool haptics = true,
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  return MotionScope(
    reduceMotion: reduceMotion,
    hapticsEnabled: haptics,
    child: MaterialApp(theme: AppTheme.light, home: child, navigatorKey: navigatorKey),
  );
}

void main() {
  group('motion tokens', () {
    test('durations sit inside the 150–400 ms budget', () {
      for (final duration in [
        AppMotion.fast,
        AppMotion.base,
        AppMotion.slow,
      ]) {
        expect(duration.inMilliseconds, inInclusiveRange(150, 400));
      }
    });

    test('shared curves are available', () {
      expect(AppMotion.easeOutCubic, isNotNull);
      expect(AppMotion.easeInOutCubicEmphasized, isNotNull);
      expect(AppMotion.gentleSpring, isNotNull);
      expect(AppMotion.springDescription, isNotNull);
    });

    testWidgets('resolve collapses to zero under reduce-motion',
        (tester) async {
      late Duration resolved;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Builder(
            builder: (context) {
              resolved = AppMotion.resolve(context, AppMotion.slow);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, Duration.zero);
    });
  });

  group('reduce motion', () {
    testWidgets('the in-app override reaches the whole app', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reduceMotionOverrideProvider.overrideWith(
              () => ReduceMotionOverrideNotifier(true),
            ),
            activeNotesProvider.overrideWith((ref) => Stream.value(const [])),
            foldersListProvider.overrideWith((ref) => Stream.value(const [])),
            allTagsProvider.overrideWith((ref) => Stream.value(const [])),
            noteTagMapProvider.overrideWith((ref) => Stream.value(const {})),
          ],
          child: const NoteCalcApp(),
        ),
      );
      await tester.pump();

      final scope = tester.widget<MotionScope>(find.byType(MotionScope));
      expect(scope.reduceMotion, isTrue);

      // Let the reduced splash hand-off timer fire so the test leaves no
      // pending timers behind.
      await tester.pump(AppMotion.fast);
      await tester.pumpAndSettle();
    });

    testWidgets('page transitions fade instead of sliding', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _scoped(
          reduceMotion: true,
          child: Scaffold(
            body: TextButton(
              onPressed: () {},
              child: const Text('home'),
            ),
          ),
          navigatorKey: navigator,
        ),
      );

      navigator.currentState!.push(
        MaterialPageRoute(
          builder: (context) => const Scaffold(body: Text('next')),
        ),
      );
      await tester.pump();

      expect(find.byType(SharedAxisTransition), findsNothing);
      expect(find.byType(FadeTransition), findsWidgets);

      await tester.pumpAndSettle();
      expect(find.text('next'), findsOneWidget);
    });
  });

  group('haptics', () {
    testWidgets('selection ticks only when haptics are enabled',
        (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add('${call.arguments}');
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      Widget harness({required bool enabled}) => _scoped(
            haptics: enabled,
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => AppHaptics.selection(context),
                child: const Text('tap'),
              ),
            ),
          );

      await tester.pumpWidget(harness(enabled: true));
      await tester.tap(find.text('tap'));
      await tester.pumpAndSettle();
      expect(calls, isNotEmpty);

      calls.clear();
      await tester.pumpWidget(harness(enabled: false));
      await tester.tap(find.text('tap'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
    });
  });

  group('press feedback', () {
    testWidgets('PressableScale shrinks under the finger and springs back',
        (tester) async {
      await tester.pumpWidget(
        _scoped(
          child: Center(
            child: PressableScale(
              onTap: () {},
              child: const SizedBox(
                width: 100,
                height: 100,
                child: ColoredBox(color: Colors.green),
              ),
            ),
          ),
        ),
      );

      double scale() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

      expect(scale(), 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PressableScale)),
      );
      await tester.pump();
      expect(scale(), lessThan(1));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('press feedback is instant under reduce-motion',
        (tester) async {
      await tester.pumpWidget(
        _scoped(
          reduceMotion: true,
          child: Center(
            child: PressableScale(
              onTap: () {},
              child: const SizedBox(
                width: 100,
                height: 100,
                child: ColoredBox(color: Colors.green),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PressableScale)),
      );
      await tester.pump();

      final animated =
          tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(animated.duration, Duration.zero);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('dialogs', () {
    testWidgets('confirm scales in and resolves the chosen action',
        (tester) async {
      late BuildContext host;
      await tester.pumpWidget(
        _scoped(
          child: Builder(
            builder: (context) {
              host = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final confirmed = AppDialog.confirm(
        host,
        title: 'Delete note?',
        message: 'This cannot be undone.',
        confirmLabel: 'Delete',
        destructive: true,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ScaleTransition), findsWidgets);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(await confirmed, isTrue);
    });

    testWidgets('confirm fades only under reduce-motion', (tester) async {
      late BuildContext host;
      await tester.pumpWidget(
        _scoped(
          reduceMotion: true,
          child: Builder(
            builder: (context) {
              host = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final confirmed = AppDialog.confirm(
        host,
        title: 'Delete note?',
        message: 'This cannot be undone.',
        confirmLabel: 'Delete',
        destructive: true,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ScaleTransition), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await confirmed, isFalse);
    });
  });

  group('swipe to delete', () {
    testWidgets('a swipe past the threshold commits the delete',
        (tester) async {
      var deleted = 0;
      await tester.pumpWidget(
        _scoped(
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: SwipeToDelete(
                onDelete: () => deleted++,
                child: const AppCard(
                  child: SizedBox(
                    height: 80,
                    width: double.infinity,
                    child: Text('row'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(SwipeToDelete), const Offset(-120, 0));
      await tester.pumpAndSettle();

      expect(deleted, 1);
      // The card snaps back rather than disappearing on its own.
      expect(find.text('row'), findsOneWidget);
    });

    testWidgets('a short swipe springs back without deleting', (tester) async {
      var deleted = 0;
      await tester.pumpWidget(
        _scoped(
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: SwipeToDelete(
                onDelete: () => deleted++,
                child: const AppCard(
                  child: SizedBox(
                    height: 80,
                    width: double.infinity,
                    child: Text('row'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(SwipeToDelete), const Offset(-30, 0));
      await tester.pumpAndSettle();

      expect(deleted, 0);
    });
  });

  group('container transform', () {
    testWidgets('a card opens the editor and closes back to the card',
        (tester) async {
      final db = openTestDatabase();
      try {
        final id = await NotesRepository(db).createNote(
          title: 'Boxed note',
          content: 'coffee 20',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: _scoped(
              child: Scaffold(
                body: Center(
                  child: NoteOpenContainer(
                    noteId: id,
                    builder: (context, open) => AppCard(
                      onTap: open,
                      child: const Text('Open note'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open note'));
        await tester.pumpAndSettle();
        expect(find.byType(NoteEditorScreen), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(NoteEditorScreen), findsNothing);
        expect(find.text('Open note'), findsOneWidget);
      } finally {
        await disposeWidgetTreeAndDb(tester, db);
      }
    });
  });

  group('empty state float', () {
    testWidgets('the illustration drifts while motion is allowed',
        (tester) async {
      EmptyIllustration.idleMotionEnabled = true;
      addTearDown(() => EmptyIllustration.idleMotionEnabled = false);

      await tester.pumpWidget(
        _scoped(
          child: const Center(
            child: EmptyIllustration(kind: EmptyIllustrationKind.notes),
          ),
        ),
      );

      double offset() => tester
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(EmptyIllustration),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .getTranslation()
          .y;

      await tester.pump(const Duration(milliseconds: 500));
      final first = offset();
      await tester.pump(const Duration(milliseconds: 700));
      final second = offset();

      expect(first, isNot(equals(second)));
    });

    testWidgets('no drift is built under reduce-motion', (tester) async {
      EmptyIllustration.idleMotionEnabled = true;
      addTearDown(() => EmptyIllustration.idleMotionEnabled = false);

      await tester.pumpWidget(
        _scoped(
          reduceMotion: true,
          child: const Center(
            child: EmptyIllustration(kind: EmptyIllustrationKind.search),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(EmptyIllustration),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });
  });
}
