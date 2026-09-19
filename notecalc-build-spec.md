# NoteCalc — Build Spec

## 1. Overview
Flutter app (Android + iOS), fully local, no backend/network. Notes where each line can contain text + auto-matched emoji + a parsed number. Running total shown live per note.

## 2. Tech Stack
- Flutter (latest stable), Dart
- State management: Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- Local DB: Drift (`drift`, `sqlite3_flutter_libs`)
- Auth/lock: `local_auth`
- Export: `pdf`, `share_plus`, `screenshot` (for image export)
- Speech-to-text (phase 2): `speech_to_text`
- OCR (phase 2): `google_mlkit_text_recognition`
- Routing: `go_router`
- Icons/emoji: standard Unicode emoji, no external assets needed

## 3. Folder Structure
```
lib/
  core/
    theme/          # light/dark ThemeData, design tokens (colors, spacing, radius)
    parsing/         # emoji dictionary + line parser engine
    widgets/         # shared UI: NoteCard, EmptyState, AppButton, etc.
    utils/           # formatters, currency/number formatting
  data/
    db/              # Drift database, tables, DAOs
    repositories/     # NotesRepository, FoldersRepository, TagsRepository
  features/
    notes/
      presentation/  # NotesListScreen, NoteEditorScreen, widgets
      providers/     # Riverpod providers/controllers
    folders/
    search/
    settings/
  main.dart
  app.dart           # MaterialApp/GoRouter setup
```

## 4. Database Schema (Drift)

**folders**
- id (int, PK, autoincrement)
- name (text)
- created_at (datetime)

**notes**
- id (int, PK, autoincrement)
- title (text)
- content (text) — raw line-by-line text as typed
- folder_id (int, nullable, FK -> folders.id)
- total (real) — cached computed sum, recalculated on save
- is_locked (bool, default false)
- created_at (datetime)
- updated_at (datetime)

**tags**
- id (int, PK, autoincrement)
- name (text, unique)

**note_tags** (join table)
- note_id (int, FK -> notes.id)
- tag_id (int, FK -> tags.id)

Indexes: notes(folder_id), notes(updated_at), note_tags(note_id), note_tags(tag_id).

## 5. Parsing Engine (core/parsing)
Input: a single line of text as the user types.
Steps:
1. Extract trailing/embedded numeric token via regex, e.g. `(-?\d+(\.\d{1,2})?)` — prefer the last number on the line if multiple.
2. Strip the number from the display text (keep raw text in DB, only strip for rendering).
3. Match keywords in the text (case-insensitive, whole-word) against a `Map<String, String> keywordToEmoji` dictionary (ship a default JSON dictionary of ~100 common keywords: food, travel, bills, shopping, health, etc.). First match wins; no match = no emoji.
4. Render row: `[emoji] [text]` left-aligned, `[number formatted to 2 decimals]` right-aligned (use a Row with `Expanded` + fixed-width trailing number widget).
5. On every content change, recompute the note's `total` = sum of all parsed numbers in all lines (support negative numbers for subtractions per ruban ebenezer's review feedback — treat leading `-` as subtract from total).
6. Debounce total recalculation (150–250ms) to avoid recomputing on every keystroke.
Dictionary should be user-editable later (phase 2) but ship with sane defaults for phase 1.

## 6. Screens & Behavior

**Home / Notes List**
- Grid or list toggle, each item: title, first-line preview, total (formatted with 2 decimals), last updated, folder chip
- FAB to create new note
- Long-press: multi-select for delete/move/lock
- Empty state when no notes

**Note Editor**
- Multiline text field, one logical "line" = one row rendered with parsing applied live
- Sticky bottom bar: running total, updates live
- App bar actions: lock, tag, export, delete, duplicate
- Autosave on every change (debounced) directly to Drift, no explicit save button

**Folders**
- List of folders with note counts
- Create/rename/delete (deleting folder does NOT delete notes — set folder_id to null)
- Move notes between folders via drag or menu action

**Search**
- Search bar filtering notes by title + content (SQL LIKE query via Drift), live results

**Note lock**
- Toggle in note menu → prompts `local_auth` biometric/PIN
- Locked notes show a lock icon on list, blurred preview, require auth to open

**Settings**
- Theme: light/dark/system
- Default number/currency format
- Export/backup all notes (JSON export to file via share_plus)
- About/version

## 7. Design System
- Rounded cards (16px radius), soft elevation/shadow, generous padding (16–20px)
- Accent color: pick one non-default (e.g. teal or warm coral) — apply consistently across FAB, active states, total text
- Support light + dark ColorScheme via `ThemeData.from(colorScheme)`
- Typography: use `google_fonts` for a modern sans (e.g. Inter or Manrope)

## 8. Build Phases
**Phase 1 (MVP, local only)**
- DB schema + repositories
- Notes list + editor with live parsing + running total
- Folders (basic CRUD)
- Search
- Theme (light/dark)

**Phase 2**
- Note lock (biometric)
- Tags
- Export (PDF/image/text)
- Editable emoji dictionary in settings

**Phase 3**
- OCR receipt scan → auto-create note lines
- Speech-to-text input
- Charts/insights per note (per user review feedback: spending breakdown)

## 9. Non-goals for now
- No cloud sync / no backend / no network calls
- No user accounts

## 10. Acceptance Criteria (Phase 1)
- Typing "coffee 150" on a line shows ☕ coffee ..... 150.00 right-aligned
- Note total updates within 250ms of typing a valid number
- Notes persist across app restarts (Drift/SQLite)
- Creating/deleting/renaming folders works and reassigns notes correctly
- Search returns matching notes by title or content substring
- Dark/light theme toggle works app-wide
