# NoteCalc design system

The visual language is calm, premium and finance-grade: numbers are the hero,
surfaces are tonal rather than shadowed, and one accent colour carries
interaction and emphasis. The HTML source of truth lives in
`Design/notecalc-design.html`; this note records how the Flutter implementation
is organised.

## Tokens

All values come from `lib/core/theme/tokens/app_design_tokens.dart` and are read
from a widget with `context.tokens`. Never hardcode a colour, spacing, radius,
duration or curve in a screen.

| Role | Meaning |
| --- | --- |
| `surface` | Cards, sheets, raised content |
| `surfaceRaised` | Sticky bars and slightly elevated panels |
| `surfaceSunken` | Page background and inset controls |
| `outline` | Hairlines and card borders |
| `textPrimary` / `textSecondary` | Body copy / captions and metadata |
| `accent` / `onAccent` | Single accent and content painted on it |
| `positive` / `negative` / `warning` | Semantic amounts and destructive actions |

Three variants are produced by `AppDesignTokens.light()`, `.dark()` and
`.pureBlack()`. Pure black uses `#000000` surfaces with dimmer outlines so cards
read as hairline panels on AMOLED screens. Text combinations meet WCAG AA;
secondary text is intentionally darker than a typical grey.

Spacing is `4 / 8 / 12 / 16 / 24 / 32 / 48` (`space4` … `space48`) and radii are
`10 / 14 / 20 / 28` (`radius10` … `radius28`).

## Typography

Inter is bundled as an asset (Regular, Medium, SemiBold; see `assets/fonts` and
the `fonts:` section of `pubspec.yaml`), so the app renders identically offline.
`AppTypeScale` provides `display`, `title`, `body`, `label` and `amount`.
`amount` enables `FontFeature.tabularFigures()` so digits line up in columns.

## Components (`lib/core/widgets`)

| Widget | Use |
| --- | --- |
| `AppCard` | Tonal tappable card with a hairline border |
| `AppChip` | Selectable filter / recent-search pill |
| `AmountText` | Tabular money text; optionally configured currency/grouping |
| `TotalPill` | Accent-tinted total badge on note cards |
| `EmojiBadge` | Fixed-size emoji slot (editor lines, folder cards) |
| `SectionHeader` | Uppercase group label with optional action |
| `AppListTile` | Grouped settings row; stacks its trailing widget at large text |
| `EmptyState` | Painted illustration, title, one line, primary action |
| `AppSnackBar` / `AppDialog` / `AppBottomSheet` | Themed transient UI |
| `ContentWidth` | Caps body content at 720 px on tablets and landscape |
| `PressableScale` | Subtle press feedback (Phase 7 interactions) |

Screens compose these widgets; ad-hoc colours, containers and shadows are not
expected outside the component library.

## Screen patterns

- **Notes list** – collapsing large-title app bar, horizontally scrolling folder
  chips, pinned section then the rest, cards with a two-line emoji preview and
  relative date, extended `New note` FAB.
- **Editor** – borderless title, one row per line with a 36 px emoji slot, a
  right-aligned amount column, hairline dividers, quiet lines without amounts,
  and a tonal sticky bar with Total, line count and copy-total.
- **Search** – pill field, recent-search chips, result cards with the matched
  query highlighted in the accent colour.
- **Folders** – cards with emoji badge, note count and a deterministic colour
  dot; create and rename use a bottom sheet.
- **Settings** – grouped inset lists under section headers; choices open a
  bottom sheet with a check on the selected row.

## Accessibility

Every screen must stay usable at 200% text size. `test/text_scaling_test.dart`
pumps the notes list, editor, settings, folders and search at a 2× text scaler
and fails on any layout overflow. `AppListTile` moves its trailing widget below
the label and the editor total bar moves the line count next to its label when
space runs out.

## Theming and system bars

`AppTheme.light`, `AppTheme.dark` and `AppTheme.darkPureBlack` wire the colour
scheme, text theme, app bar, cards, chips, inputs, sheets, menus, snack bars,
dialogs, switches and buttons from the same tokens. `main.dart` enables
edge-to-edge; `app.dart` publishes the matching `SystemUiOverlayStyle`
brightness through `AnnotatedRegion`.

## Golden tests

`test/golden/screens_golden_test.dart` covers the notes list (light, dark, pure
black), editor and settings (light, dark). Goldens are generated on Windows and
compared on the Linux CI runner, so the test installs a tolerant comparator
(12/255 per channel, up to 2% differing pixels) instead of requiring a byte
match. Regenerate with:

```powershell
flutter test test/golden/screens_golden_test.dart --update-goldens
```

The Windows test host has no emoji font, so emoji glyphs appear as fallback
boxes in goldens; devices render them with the system emoji font.
