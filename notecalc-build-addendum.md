# NoteCalc — Build Addendum (read alongside notecalc-build-spec.md)

## 1. Bootstrap
- Run `flutter create notecalc --org com.<yourname>.notecalc --platforms=android,ios`
- App display name: "NoteCalc"
- Package/bundle id: `com.<yourname>.notecalc` (replace with your actual reverse-domain id)
- Set up `flutter_lints` for static analysis

## 2. Package Versions (pin these, check pub.dev for latest stable at build time)
- flutter_riverpod, riverpod_annotation, riverpod_generator, build_runner
- drift, drift_dev, sqlite3_flutter_libs, path_provider, path
- local_auth
- pdf, share_plus, screenshot
- go_router
- google_fonts
- speech_to_text (phase 2)
- google_mlkit_text_recognition (phase 2)

Use `flutter pub add <package>` for each rather than hand-editing pubspec, to get correct current versions.

## 3. UI Guidance (no mockup yet)
- Until design images are provided, use Material 3 (`useMaterial3: true`) with the accent color and rounded-card rules from the spec as a placeholder look
- Structure widgets so styling (colors, radius, spacing, fonts) is centralized in `core/theme/` — swapping in final design tokens later should not require touching screen logic
- If design images are supplied later, re-skin via the theme layer first before touching layout logic

## 4. Edge Cases to Handle
- Decimal separator: support `.` only for now (no locale switching); reject/ignore malformed numbers instead of crashing
- Multiple numbers on one line: only the **last** number on the line is treated as the amount; earlier numeric-looking tokens are treated as plain text
- Empty note / empty line: contributes 0 to total, no emoji
- Very long notes (1000+ lines): parsing/debounce must not block UI thread — run parsing on a compute isolate if typing lag appears
- Negative numbers: leading `-` before the number subtracts from total (e.g. `-50` on a line = total -= 50)

## 5. Assets/Branding
- Use a simple placeholder app icon (solid accent color + "N" glyph or similar) via `flutter_launcher_icons` package — replace later when real branding exists
- No other custom assets needed for MVP (emoji are Unicode, no image assets required)

## 6. Testing (minimum for MVP)
- Unit tests for the parsing engine (core/parsing): number extraction, emoji matching, total calculation, negative number handling
- Widget test: creating a note, typing a line, verifying total updates
- No integration/e2e tests required for MVP

## 7. Platform Permissions
- Android `AndroidManifest.xml`: `USE_BIOMETRIC` / `USE_FINGERPRINT` (for local_auth); add `CAMERA` and `RECORD_AUDIO` only when phase 2 (OCR/speech) is implemented, not now
- iOS `Info.plist`: `NSFaceIDUsageDescription` for local_auth; add `NSCameraUsageDescription` and `NSMicrophoneUsageDescription` only when phase 2 is implemented

## 8. Execution Order for the Agent
1. Bootstrap project + add all Phase 1 packages
2. Set up Drift DB + schema + repositories
3. Set up theme (core/theme) with placeholder Material 3 tokens
4. Build Notes List screen (static UI first, then wire to DB)
5. Build Note Editor screen + parsing engine + live total
6. Build Folders CRUD
7. Build Search
8. Wire dark/light theme toggle in Settings
9. Write unit tests for parsing engine
10. Manual pass through Phase 1 acceptance criteria in the main spec file
