# NoteCalc

NoteCalc is a private, offline Flutter app for notes where every line can carry
an amount and the note keeps a live running total. It is built for quick
everyday math notes (groceries, bills, expenses) without accounts, ads, or
cloud sync.

## Features

- **Smart note lines** — type text with an amount (for example `Milk 50`) and
  NoteCalc parses the value, shows a matching emoji, and updates the total.
- **Live totals** — per-note total with tabular amounts, copy-total action, and
  support for ₹ / $ / € / £ or no currency symbol.
- **Number formats** — international (`1,234,567.89`) or Indian (`12,34,567.89`)
  grouping, with plain-decimal math-safe parsing.
- **Organization** — folders (with emoji/color), tags, pinned notes, search,
  multi-select actions, and soft-delete Trash with restore.
- **Editor tools** — pin/unpin, duplicate, move to folder, per-line emoji
  override, long-press amount copy, and line reordering.
- **Export & share** — share note as text, export PDF/PNG/CSV, and full JSON
  backup/restore (merge or replace).
- **Private notes** — lock/unlock notes with device biometric/PIN/passcode;
  locked notes hide previews and are masked in search.
- **Insights** — spending by emoji category, totals over time, and per-folder
  comparison (on-device aggregation).
- **Voice input** — dictate amounts/lines into the editor (on-device/platform
  speech recognition).
- **Bill scan** — scan a bill/receipt photo, review detected amount lines, then
  add them to a note.
- **Personalization** — light/dark/system theme, pure-black dark mode, sort
  options, default folder, emoji dictionary with custom mappings.
- **Offline & private** — all data stays on device. No account, no tracking, no
  network features.

## Screenshots

<!-- Replace with real screenshots before store/release publishing. -->

| Notes list | Editor | Insights |
| --- | --- | --- |
| _screenshot placeholder_ | _screenshot placeholder_ | _screenshot placeholder_ |

## Setup

Requirements:

- Flutter 3.50.x (Dart 3.14.x)
- Android SDK / Xcode as needed for platform builds

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## Test and build

PowerShell 5.1 note: use `;` to chain commands, not `&&` or `||`.

```powershell
flutter analyze
flutter test --timeout 120s
flutter build apk --debug
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

Run the device/emulator integration test manually before release:

```powershell
flutter test integration_test/app_happy_path_test.dart -d <deviceId>
```

Release signing and keystore setup: see [docs/RELEASING.md](docs/RELEASING.md).

## Folder structure

```text
lib/
  app.dart                 # MaterialApp.router, GoRouter routes, app shell
  main.dart                # bootstrap, providers, startup purge, error handling
  core/                    # theme/tokens, animations, parsing, format, widgets, utils
  data/                    # Drift DB, DAOs, models, repositories, providers
  features/                # feature UI + state (notes, folders, search, settings, ...)
  l10n/                    # ARB localization (en, hi) and generated delegates
assets/
  fonts/                   # bundled Inter + Noto Emoji (offline)
  icons/                   # app icon source
docs/                      # release/privacy docs
integration_test/          # device happy-path integration test
test/                      # unit/widget/golden tests
```

## Architecture summary

- **UI:** Flutter + `material_ui` widgets, Riverpod 3 for state, GoRouter for
  navigation.
- **Data:** Drift (SQLite) is the source of truth. DAOs handle queries; Riverpod
  providers expose streams/state to features. Schema migrations live in
  `lib/data/db/app_database.dart`.
- **Parsing:** `lib/core/parsing` contains the pure-Dart line parser and number
  parsing/formatting logic (including Indian grouping and spoken-number parsing)
  used by the editor and insights/export flows.
- **Features:** each feature owns its presentation/providers under
  `lib/features/<feature>/`, with shared design system pieces in `lib/core/`.
- **Theme:** design tokens (`lib/core/theme/tokens/`) define colors, spacing,
  radii, type scale, and motion; widgets use tokens instead of hardcoded values.

## Known limitations

- iOS cannot fully prevent screenshots/recents previews for locked notes
  (Android uses `FLAG_SECURE` while a locked note is open).
- Voice input quality/availability depends on the platform speech engine and
  language support.
- Bill scan uses on-device ML Kit OCR; results depend on photo quality and may
  require review (subtotal/tax/total lines are flagged).
- The happy-path integration test is documented for local device runs; emulator
  CI can be flaky and is not enabled by default.
- Cold-start time should be measured on a real device before release (not
  measurable in this headless Windows environment).

## Privacy

Everything is stored on your device. Nothing is sent anywhere. No account, no
tracking, no ads. See [docs/PRIVACY.md](docs/PRIVACY.md).
