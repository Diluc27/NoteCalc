import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/amount_formatter.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_list_tile.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/db/app_database.dart';
import '../../folders/providers/folders_providers.dart';
import '../providers/settings_providers.dart';

/// Amount used by the formatting preview (large enough to show grouping).
const _previewAmount = 120000.5;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;

    final themeMode = ref.watch(themeModeProvider);
    final pureBlackDark = ref.watch(pureBlackDarkProvider);
    final sortBy = ref.watch(sortByProvider);
    final sortDirection = ref.watch(sortDirectionProvider);
    final defaultFolderId = ref.watch(defaultFolderIdProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final numberGrouping = ref.watch(numberGroupingProvider);
    final autoLockDelay = ref.watch(autoLockDelayProvider);

    final folders = ref.watch(foldersListProvider).value ?? const <Folder>[];
    final version = ref.watch(appVersionProvider).value ?? '—';
    final preview = formatAmount(
      _previewAmount,
      currencySymbol: currencySymbol,
      numberGrouping: numberGrouping,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Settings',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ── Appearance ────────────────────────────────────────────────
            const SectionHeader(label: 'Appearance'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: AppTypeScale.body(
                            context: context,
                            fontSize: 14,
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          selected: {themeMode},
                          onSelectionChanged: (s) => ref
                              .read(themeModeProvider.notifier)
                              .setMode(s.first),
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded, size: 17),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded, size: 17),
                              label: Text('Dark'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_rounded, size: 17),
                              label: Text('System'),
                            ),
                          ],
                          style: SegmentedButton.styleFrom(
                            textStyle: AppTypeScale.body(
                              context: context,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.contrast_rounded,
                    title: 'Pure black dark mode',
                    subtitle: 'True-black background when dark theme is active',
                    trailing: Switch(
                      value: pureBlackDark,
                      onChanged: (v) =>
                          ref.read(pureBlackDarkProvider.notifier).set(v),
                    ),
                    onTap: () =>
                        ref.read(pureBlackDarkProvider.notifier).set(!pureBlackDark),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Notes ─────────────────────────────────────────────────────
            const SectionHeader(label: 'Notes'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppListTile(
                    icon: Icons.sort_rounded,
                    title: 'Sort notes by',
                    trailing: _TrailingValue(text: _sortByLabel(sortBy)),
                    showChevron: true,
                    onTap: () async {
                      final picked = await _showChoices<SortBy>(
                        context,
                        title: 'Sort notes by',
                        selected: sortBy,
                        options: const [
                          _Choice(SortBy.updated, 'Last modified'),
                          _Choice(SortBy.created, 'Date created'),
                          _Choice(SortBy.title, 'Title'),
                        ],
                      );
                      if (picked != null) {
                        await ref.read(sortByProvider.notifier).set(picked);
                      }
                    },
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.swap_vert_rounded,
                    title: 'Sort direction',
                    trailing: _TrailingValue(
                      text: _sortDirectionLabel(sortBy, sortDirection),
                    ),
                    showChevron: true,
                    onTap: () async {
                      final picked = await _showChoices<SortDirection>(
                        context,
                        title: 'Sort direction',
                        selected: sortDirection,
                        options: [
                          _Choice(
                            SortDirection.asc,
                            _sortDirectionLabel(sortBy, SortDirection.asc),
                          ),
                          _Choice(
                            SortDirection.desc,
                            _sortDirectionLabel(sortBy, SortDirection.desc),
                          ),
                        ],
                      );
                      if (picked != null) {
                        await ref
                            .read(sortDirectionProvider.notifier)
                            .set(picked);
                      }
                    },
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.folder_rounded,
                    title: 'Default folder for new notes',
                    trailing: _TrailingValue(
                      text: _folderName(folders, defaultFolderId),
                    ),
                    showChevron: true,
                    onTap: () async {
                      final picked = await _showChoices<_FolderSelection>(
                        context,
                        title: 'Default folder',
                        selected: _FolderSelection(defaultFolderId),
                        options: [
                          const _Choice(
                            _FolderSelection(null),
                            'None',
                            subtitle: 'New notes stay unfiled',
                          ),
                          for (final folder in folders)
                            _Choice(_FolderSelection(folder.id), folder.name),
                        ],
                      );
                      if (picked != null) {
                        await ref
                            .read(defaultFolderIdProvider.notifier)
                            .set(picked.id);
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Security ──────────────────────────────────────────────────
            const SectionHeader(label: 'Security'),
            AppCard(
              padding: EdgeInsets.zero,
              child: AppListTile(
                icon: Icons.lock_clock_outlined,
                title: 'Auto-lock private notes',
                subtitle: 'Close an open locked note after you leave the app',
                trailing: _TrailingValue(text: _autoLockLabel(autoLockDelay)),
                showChevron: true,
                onTap: () async {
                  final picked = await _showChoices<AutoLockDelay>(
                    context,
                    title: 'Auto-lock private notes',
                    selected: autoLockDelay,
                    options: const [
                      _Choice(
                        AutoLockDelay.immediately,
                        'Immediately',
                        subtitle: 'Lock as soon as the app is backgrounded',
                      ),
                      _Choice(
                        AutoLockDelay.thirtySeconds,
                        'After 30 seconds',
                        subtitle: 'Recommended',
                      ),
                      _Choice(
                        AutoLockDelay.twoMinutes,
                        'After 2 minutes',
                      ),
                    ],
                  );
                  if (picked != null) {
                    await ref
                        .read(autoLockDelayProvider.notifier)
                        .set(picked);
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            // ── Formatting ────────────────────────────────────────────────
            const SectionHeader(label: 'Formatting'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppListTile(
                    icon: Icons.payments_outlined,
                    title: 'Currency symbol',
                    trailing:
                        _TrailingValue(text: _currencyLabel(currencySymbol)),
                    showChevron: true,
                    onTap: () async {
                      final picked = await _showChoices<String>(
                        context,
                        title: 'Currency symbol',
                        selected: currencySymbol,
                        options: const [
                          _Choice('₹', 'Rupee (₹)'),
                          _Choice(r'$', r'Dollar ($)'),
                          _Choice('€', 'Euro (€)'),
                          _Choice('£', 'Pound (£)'),
                          _Choice(
                            '',
                            'None',
                            subtitle: 'Show amounts without a symbol',
                          ),
                        ],
                      );
                      if (picked != null) {
                        await ref
                            .read(currencySymbolProvider.notifier)
                            .set(picked);
                      }
                    },
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.pin_outlined,
                    title: 'Number grouping',
                    trailing:
                        _TrailingValue(text: _groupingLabel(numberGrouping)),
                    showChevron: true,
                    onTap: () async {
                      final picked = await _showChoices<NumberGrouping>(
                        context,
                        title: 'Number grouping',
                        selected: numberGrouping,
                        options: const [
                          _Choice(
                            NumberGrouping.international,
                            'International',
                            subtitle: '1,234,567.89',
                          ),
                          _Choice(
                            NumberGrouping.indian,
                            'Indian',
                            subtitle: '12,34,567.89',
                          ),
                        ],
                      );
                      if (picked != null) {
                        await ref
                            .read(numberGroupingProvider.notifier)
                            .set(picked);
                      }
                    },
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.visibility_outlined,
                    title: 'Preview',
                    subtitle: 'How totals look with these settings',
                    trailing: SizedBox(
                      width: 160,
                      child: AmountText.text(
                        'Total: $preview',
                        fontSize: 14.5,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Emoji ─────────────────────────────────────────────────────
            const SectionHeader(label: 'Emoji'),
            AppCard(
              padding: EdgeInsets.zero,
              child: AppListTile(
                icon: Icons.emoji_emotions_outlined,
                title: 'Emoji dictionary',
                subtitle: 'Built-in keywords and your custom mappings',
                showChevron: true,
                onTap: () => context.push('/emoji-dictionary'),
              ),
            ),

            const SizedBox(height: 24),

            // ── Data ──────────────────────────────────────────────────────
            const SectionHeader(label: 'Data'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppListTile(
                    icon: Icons.backup_outlined,
                    title: 'Backup & restore',
                    subtitle: 'Export or import all data as JSON',
                    showChevron: true,
                    onTap: () => context.push('/backup'),
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.delete_outline_rounded,
                    title: 'Trash',
                    subtitle: 'Restore or permanently delete notes',
                    showChevron: true,
                    onTap: () => context.push('/trash'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── About ─────────────────────────────────────────────────────
            const SectionHeader(label: 'About'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppListTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Version',
                    trailing: AmountText.text(
                      version,
                      fontSize: 13,
                      color: t.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.description_outlined,
                    title: 'Open source licenses',
                    showChevron: true,
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'NoteCalc',
                      applicationVersion: version,
                    ),
                  ),
                  Divider(height: 1, color: t.outline),
                  AppListTile(
                    icon: Icons.shield_outlined,
                    title: 'Privacy',
                    subtitle:
                        'Everything is stored on your device. Nothing is sent anywhere. No account, no tracking, no ads.',
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Privacy'),
                        content: const SingleChildScrollView(
                          child: Text(
                            'NoteCalc is a private, offline notes and calculator app.\n\n'
                            '• On-device storage only. Your notes, folders, tags, emoji mappings, settings, and backups are stored on your device.\n\n'
                            '• No account required. NoteCalc does not require sign-in or registration.\n\n'
                            '• No data collection. NoteCalc does not collect, transmit, sell, or share personal data.\n\n'
                            '• No tracking or analytics. No advertising SDKs, analytics, or third-party trackers.\n\n'
                            '• No network features. The app works fully offline and does not send your content anywhere.\n\n'
                            '• Permissions are used only for features you invoke (microphone for voice input, camera/photos for bill scan, device credential/biometric for note lock).\n\n'
                            'If you export or share a note or backup, that file is handled by the app you choose and is under your control.',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 4, right: 4),
              child: Text(
                'Works fully offline, no account, no tracking',
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 12.5,
                  color: t.textSecondary,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // ── App credit ────────────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: t.accent,
                      borderRadius: BorderRadius.circular(t.radius14),
                    ),
                    child: Center(
                      child: Text(
                        'N',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: t.onAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'NoteCalc',
                    style: AppTypeScale.title(
                      context: context,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Notes that do the math',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 12.5,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Labels ────────────────────────────────────────────────────────────────────
String _sortByLabel(SortBy value) => switch (value) {
      SortBy.updated => 'Last modified',
      SortBy.created => 'Date created',
      SortBy.title => 'Title',
    };

String _sortDirectionLabel(SortBy sortBy, SortDirection direction) {
  if (sortBy == SortBy.title) {
    return direction == SortDirection.asc ? 'A to Z' : 'Z to A';
  }
  return direction == SortDirection.asc ? 'Oldest first' : 'Newest first';
}

String _groupingLabel(NumberGrouping value) => switch (value) {
      NumberGrouping.international => 'International',
      NumberGrouping.indian => 'Indian',
    };

String _autoLockLabel(AutoLockDelay value) => switch (value) {
      AutoLockDelay.immediately => 'Immediately',
      AutoLockDelay.thirtySeconds => 'After 30 seconds',
      AutoLockDelay.twoMinutes => 'After 2 minutes',
    };

String _currencyLabel(String symbol) => switch (symbol) {
      '₹' => 'Rupee (₹)',
      r'$' => r'Dollar ($)',
      '€' => 'Euro (€)',
      '£' => 'Pound (£)',
      '' => 'None',
      _ => symbol,
    };

String _folderName(List<Folder> folders, int? id) {
  if (id == null) return 'None';
  for (final folder in folders) {
    if (folder.id == id) return folder.name;
  }
  return 'Unknown folder';
}

// ── Choice sheet ──────────────────────────────────────────────────────────────
class _Choice<T> {
  const _Choice(this.value, this.label, {this.subtitle});
  final T value;
  final String label;
  final String? subtitle;
}

/// Distinguishes "no folder" (a valid choice) from dismissing the sheet.
class _FolderSelection {
  const _FolderSelection(this.id);
  final int? id;

  @override
  bool operator ==(Object other) =>
      other is _FolderSelection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

Future<T?> _showChoices<T>(
  BuildContext context, {
  required String title,
  required List<_Choice<T>> options,
  required T selected,
}) {
  final t = context.tokens;

  return AppBottomSheet.show<T>(
    context,
    title: title,
    builder: (sheetContext) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.6,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final option in options)
              AppListTile(
                title: option.label,
                subtitle: option.subtitle,
                onTap: () => Navigator.of(sheetContext).pop(option.value),
                showChevron: false,
                trailing: option.value == selected
                    ? Icon(Icons.check_rounded, size: 20, color: t.accent)
                    : null,
              ),
          ],
        ),
      );
    },
  );
}

// ── Trailing value ────────────────────────────────────────────────────────────
class _TrailingValue extends StatelessWidget {
  const _TrailingValue({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Text(
      text,
      style: AppTypeScale.body(
        context: context,
        fontSize: 13.5,
        color: t.textSecondary,
      ),
    );
  }
}
