import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTextStyles.display(context: context, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: AppTokens.paddingScreen.copyWith(top: 16),
        children: [
          // ── Appearance ────────────────────────────────────────────────────
          _SectionHeader(label: 'Appearance'),
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
                    const SizedBox(height: 12),
                    // Segmented button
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
                          icon:
                              Icon(Icons.brightness_auto_rounded, size: 17),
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
            ],
          ),

          const SizedBox(height: 24),

          // ── General ───────────────────────────────────────────────────────
          _SectionHeader(label: 'General'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.sort_rounded,
                label: 'Sort notes by',
                trailing: Text(
                  'Last modified',
                  style: AppTextStyles.body(
                    context: context,
                    fontSize: 13.5,
                    color: nc.text2,
                  ),
                ),
                onTap: () {}, // Phase 2
              ),
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.folder_rounded,
                label: 'Default folder',
                trailing: Text(
                  'None',
                  style: AppTextStyles.body(
                    context: context,
                    fontSize: 13.5,
                    color: nc.text2,
                  ),
                ),
                onTap: () {}, // Phase 2
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── About ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'About'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                label: 'Version',
                trailing: Text(
                  '1.0.0',
                  style: AppTextStyles.mono(
                    context: context,
                    fontSize: 13,
                    color: nc.text2,
                  ),
                ),
                onTap: null,
              ),
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.mail_outline_rounded,
                label: 'Send feedback',
                onTap: () {}, // Phase 2
              ),
              Divider(height: 1, color: nc.border),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy policy',
                onTap: () {}, // Phase 2
              ),
            ],
          ),

          const SizedBox(height: 48),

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

// ── Settings tile ─────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body(
                  context: context,
                  fontSize: 14.5,
                ),
              ),
            ),
            ?trailing,
            if (onTap != null) ...[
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
