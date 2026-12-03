# AGENTS.md — standing rules for every session

NoteCalc is a Flutter note-taking / calculator app. These rules apply to every
human or agent session that changes this repository.

## Non-negotiables

1. **Verify after every change.** Run `flutter analyze` and `flutter test` after
   every code change. Do not finish a session with a red analyzer or failing
   tests.
2. **Never commit a failing build.** If a check cannot pass, stop and report the
   exact failure instead of committing around it.
3. **Small, focused commits.** One logical change per commit. Do not mix
   refactors, formatting sweeps and behaviour changes.
4. **No new dependency without a reason.** Every added package needs a one-line
   justification in the commit message (and, when non-obvious, in `pubspec.yaml`).
5. **Use design tokens.** All colours, spacing, radii, durations and curves come
   from the token files (`lib/core/theme/app_tokens.dart`,
   `lib/core/theme/notecalc_colors.dart`, `lib/core/theme/app_text_styles.dart`,
   `lib/core/animations/page_transitions.dart`). Never hardcode a `Color`,
   pixel spacing, radius, `Duration` or `Curve` in a widget.
6. **Protect existing behaviour.** Keep existing tests passing and add a test
   for every new behaviour or bug fix.
7. **Resolve ambiguity explicitly.** When the spec is ambiguous, pick a sensible
   default and list the decision in the final report/handoff note.

## Repository conventions

- Flutter 3.50 / Dart 3.14, Material UI via `package:material_ui/material_ui.dart`
  (do not import `package:flutter/material.dart`), Riverpod 3, Drift, go_router.
- Generated Drift files (`*.g.dart`) are committed. Regenerate with:
  `dart run build_runner build --delete-conflicting-outputs`
  and commit the result; CI fails when committed generated files are stale.
- `pubspec.lock` is committed so CI resolves exactly the versions used locally.
- The data layer is Drift; schema changes require a migration in
  `lib/data/db/app_database.dart` plus a migration test.

## Local commands (Windows PowerShell 5.1)

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test --timeout 120s
flutter build apk --debug
```

Use `;` to chain commands in PowerShell, never `&&` or `||`.

## Testing rules

- **Always pass `--timeout 120s` and run `flutter test` in the foreground** (never background it or pipe/orphan it; always let it finish or terminate cleanly).
- **In-memory database in widget tests:** open with `openTestDatabase()` from `test/helpers/test_db.dart` (`AppDatabase(NativeDatabase.memory())`) and pass `appDatabaseProvider.overrideWithValue(db)` (or override every watched Drift provider, including `allTagsProvider`, `noteTagMapProvider`, and `unfiledNoteCountProvider`) so widget tests never open the on-disk app database.
- **Dispose widget tree and flush timers before closing the DB:** do **not** call `addTearDown(db.close)` or `tearDown(db.close)` directly on a mounted `testWidgets` tree. Always wrap widget-test bodies in `try { ... } finally { await disposeWidgetTreeAndDb(tester, db); }` (`pumpWidget(const SizedBox.shrink())`, advance frames `pump(Duration.zero)` + `pump(const Duration(milliseconds: 1))` so Riverpod disposals and Drift's `StreamQueryStore.markAsClosed` timers fire cleanly inside `FakeAsync`, then close `db` via `tester.runAsync`).
- **Settling animations:** avoid `pumpAndSettle()` on screens with repeating tickers (use `EmptyIllustration.idleMotionEnabled = false` via `flutter_test_config.dart`, or advance animations with bounded `pump(Duration(...))` calls).
- **Golden images:** never run `--update-goldens` or overwrite golden PNGs unless an intentional UI change in the active phase explains every diff; inspect `git diff --stat -- test/golden/goldens/` before keeping any golden change.

## CI

`.github/workflows/ci.yml` runs on every push and pull request:

- **analyze-test-build** (ubuntu, Flutter 3.50.0): pub get, build_runner,
  generated-file drift check, analyze, test, debug APK build.
- **build-ios** (macos, Flutter 3.50.0): pub get and `flutter build ios
  --no-codesign`. This is the only iOS verification available from Windows.

Do not push directly to `master`; branch per phase, keep CI green, then merge.
