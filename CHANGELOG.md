# Changelog

## 1.0.0+1 (2026-12-05)

Initial release of NoteCalc.

### Phase 0 - Guardrails and CI
- Added AGENTS.md standing rules and GitHub Actions CI (analyze, test, debug APK, iOS no-codesign build).

### Phase 1 - Green build
- Replaced stale widget test with NoteCalcApp smoke test (in-memory Drift overrides).
- Android toolchain updated (AGP 9.3.1, Gradle 9.5.0) with build reliability fixes.

### Phase 2 - material_ui migration
- Migrated Flutter Material imports to `package:material_ui/material_ui.dart`.
- Mapped app theme to material_ui and removed redundant deprecation ignores.

### Phase 3 - Data layer v2
- Drift schema v2 with settings, custom emoji, soft-delete/pinned notes, folder emoji/color.
- Migration, settings repository/providers loaded before first frame, auto-purge of old trash.
- Switched to `drift_flutter`; added migration and data-layer tests.

### Phase 4 - Parser and formatting
- Line parsing/amount formatting hardened (grouping, currency formats, edge cases) with tests.

### Phase 5 - Settings and branding
- Settings rebuilt (appearance, notes, formatting, emoji, data, about) wired to persisted providers.
- App branding set to NoteCalc (`com.sm1th.notecalc`) with regenerated icons.

### Phase 6 - Full redesign
- Design tokens (light/dark/pure-black, spacing/radii/type scale, Inter bundled offline).
- Component library and redesigned list/editor/search/folders/settings/splash screens.
- Golden coverage and 200% text-scale overflow fixes.

### Phase 7 - Premium motion
- Shared motion system, haptics, splash hand-off, shared-axis/OpenContainer transitions.
- Animated list/editor/search/dialog interactions with reduce-motion fallback.

### Phase 8 - Editor, list and organization
- Pin/duplicate/move-folder/tag/trash flows; multi-select bulk actions.
- Trash screen (restore/delete forever/empty), emoji dictionary (built-ins + custom CRUD).
- Folder emoji/color editor, per-line emoji override, long-press copy amount.

### Phase 9 - Export, share and backup
- Share note as text/PDF/PNG/CSV.
- Full JSON backup/restore (merge/replace, schema validation) with progress/summary.

### Phase 10 - Note lock
- Biometric/device-credential lock for notes, auto re-lock, masked list/search previews.
- Android FLAG_SECURE while a locked note is open; AppCompat biometric wiring.

### Phase 11 - Quality hardening
- Autosave flush on lifecycle/close with save-error handling; release-safe error fallback.
- Accessibility/semantics/localization improvements and performance guard tests.

### Phase 12a - Insights charts
- Insights screen with category donut/ranked bars, time-series totals, and folder comparison.

### Phase 12b - Voice input
- On-device speech-to-text dictation in editor with spoken number parsing.

### Phase 12c - Bill scan
- On-device ML Kit OCR bill scan with review/edit and add-to-note flow.

### Phase 13 - Release readiness
- Release signing config (key.properties), R8/resource shrinking, split-per-abi/AAB build.
- Adaptive icon monochrome layer, Android 12 splash alignment, privacy docs/statement.
- Integration happy-path test, README, and release documentation.
