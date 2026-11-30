import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/amount_formatter.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../data/db/app_database.dart';
import '../../folders/providers/folders_providers.dart';
import '../providers/settings_providers.dart';

/// Amount used by the formatting preview (large enough to show grouping).
const _previewAmount = 120000.5;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    final themeMode = ref.watch(themeModeProvider);
    final pureBlackDark = ref.watch(pureBlackDarkProvider);
    final sortBy = ref.watch(sortByProvider);
    final sortDirection = ref.watch(sortDirectionProvider);
    final defaultFolderId = ref.watch(defaultFolderIdProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final numberGrouping = ref.watch(numberGroupingProvider);

    final folders = ref.watch(foldersListProvider).value ?? const <Folder>[];
    final version = ref.watch(appVersionProvider).value ?? '—';
    final preview = formatAmount(
      _previewAmount,
      currencySymbol: currencySymbol,
      numberGrouping: numberGrouping,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTextStyles.display(context: context, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: AppTokens.paddingScreen.copyWith(top: AppTokens.gapLarge),
        children: [
          // ── Appearance ────────────────────────────────────────────────────
          _SectionHeader(label: 'Appearance'),
          _SettingsCard(
            children: [
              Padding(
                padding: AppTokens.paddingCard,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: AppTextStyles.body(
                        context: context,
                        fontSize: 14,
                        color: nc.text2,
                      ),
                    ),
                    const SizedBox(height: AppTokens.gapMedium),
                    SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      selected: {themeMode},
                      onSelectionChanged: (s) =>
                          ref.read(themeModeProvider.notifier).setMode(s.first),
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
                        textStyle: AppTextStyles.body(
                          context: context,
                          fontSize: 13,
                        ),
                        selectedBackgroundColor: cs.primary,
                        selectedForegroundColor: cs.onPrimary,
                        foregroundColor: nc.text2,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: nc.border),
              _SwitchTile(
                icon: Icons.contrast_rounded,
                label: 'Pure black dark mode',
                subtitle: 'True-black background when dark theme is active',
                value: pureBlackDark,
                onChanged: (v) =>
                    ref.read(pureBlackDarkProvider.notifier).set(v),
              ),
            ],
          ),

          const SizedBox(height: AppTokens.gapLarge),

          // ── Notes ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'Notes'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.sort_rounded,
                label: 'Sort notes by',
                trailing: _TrailingValue(text: _sortByLabel(sortBy)),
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
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.swap_vert_rounded,
                label: 'Sort direction',
                trailing: _TrailingValue(
                  text: _sortDirectionLabel(sortBy, sortDirection),
                ),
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
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.folder_rounded,
                label: 'Default folder for new notes',
                trailing: _TrailingValue(
                  text: _folderName(folders, defaultFolderId),
                ),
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

          const SizedBox(height: AppTokens.gapLarge),

          // ── Formatting ────────────────────────────────────────────────────
          _SectionHeader(label: 'Formatting'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.payments_outlined,
                label: 'Currency symbol',
                trailing: _TrailingValue(text: _currencyLabel(currencySymbol)),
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
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.pin_outlined,
                label: 'Number grouping',
                trailing: _TrailingValue(text: _groupingLabel(numberGrouping)),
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
              Divider(height: 1, color: nc.border),
              Padding(
                padding: AppTokens.paddingCard,
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 20, color: cs.primary),
                    const SizedBox(width: AppTokens.gapMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preview',
                            style: AppTextStyles.body(
                              context: context,
                              fontSize: 12.5,
                              color: nc.text2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Total: $preview',
                            style: AppTextStyles.mono(
                              context: context,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTokens.gapLarge),

          // ── Emoji ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'Emoji'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.emoji_emotions_outlined,
                label: 'Emoji dictionary',
                subtitle: 'Coming soon',
                enabled: false,
                onTap: null,
              ),
            ],
          ),

          const SizedBox(height: AppTokens.gapLarge),

          // ── Data ──────────────────────────────────────────────────────────
          _SectionHeader(label: 'Data'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.backup_outlined,
                label: 'Backup & restore',
                subtitle: 'Coming soon',
                enabled: false,
                onTap: null,
              ),
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.delete_outline_rounded,
                label: 'Trash',
                subtitle: 'Coming soon',
                enabled: false,
                onTap: null,
              ),
            ],
          ),

          const SizedBox(height: AppTokens.gapLarge),

          // ── About ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'About'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                label: 'Version',
                trailing: _TrailingValue(text: version, mono: true),
                onTap: null,
              ),
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.description_outlined,
                label: 'Open source licenses',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'NoteCalc',
                  applicationVersion: version,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: AppTokens.gapMedium,
              left: 4,
              right: 4,
            ),
            child: Text(
              'Works fully offline, no account, no tracking',
              style: AppTextStyles.body(
                context: context,
                fontSize: 12.5,
                color: nc.text2,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ── App credit ────────────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'N',
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: cs.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'NoteCalc',
                  style: AppTextStyles.display(
                    context: context,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Notes that do the math',
                  style: AppTextStyles.body(
                    context: context,
                    fontSize: 12.5,
                    color: nc.text2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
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
  final nc = context.nc;
  final cs = Theme.of(context).colorScheme;

  return showModalBottomSheet<T>(
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: Text(
                  title,
                  style: AppTextStyles.display(
                    context: sheetContext,
                    fontSize: 16,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      InkWell(
                        onTap: () =>
                            Navigator.of(sheetContext).pop(option.value),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.label,
                                      style: AppTextStyles.body(
                                        context: sheetContext,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    if (option.subtitle != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          option.subtitle!,
                                          style: AppTextStyles.body(
                                            context: sheetContext,
                                            fontSize: 12,
                                            color: nc.text2,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (option.value == selected)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: cs.primary,
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.gapMedium),
            ],
          ),
        ),
      );
    },
  );
}

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.display(
          context: context,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: nc.text2,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Settings card container ───────────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: nc.border),
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: Column(children: children),
      ),
    );
  }
}

// ── Trailing value ────────────────────────────────────────────────────────────
class _TrailingValue extends StatelessWidget {
  const _TrailingValue({required this.text, this.mono = false});
  final String text;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final style = mono
        ? AppTextStyles.mono(
            context: context,
            fontSize: 13,
            color: nc.text2,
          )
        : AppTextStyles.body(
            context: context,
            fontSize: 13.5,
            color: nc.text2,
          );
    return Text(text, style: style);
  }
}

// ── Settings tile ─────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;
    final muted = !enabled;

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: AppTokens.paddingCard,
        child: Row(
          children: [
            Icon(icon, size: 20, color: muted ? nc.text2 : cs.primary),
            const SizedBox(width: AppTokens.gapMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.body(
                      context: context,
                      fontSize: 14.5,
                      color: muted ? nc.text2 : null,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: AppTextStyles.body(
                          context: context,
                          fontSize: 12,
                          color: nc.text2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
            if (onTap != null && enabled) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: nc.text2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Switch tile ───────────────────────────────────────────────────────────────
class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: AppTokens.paddingCard,
        child: Row(
          children: [
            Icon(icon, size: 20, color: cs.primary),
            const SizedBox(width: AppTokens.gapMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.body(
                      context: context,
                      fontSize: 14.5,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: AppTextStyles.body(
                          context: context,
                          fontSize: 12,
                          color: nc.text2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
