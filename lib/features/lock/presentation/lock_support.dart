import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../services/lock_platform_service.dart';

/// Explains that private notes need a device screen lock and offers to open
/// the system security settings. Used instead of silently failing when
/// `local_auth` reports that no credentials are configured.
Future<void> showNoSecureLockScreenDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final t = context.tokens;
  final openSettings = await AppDialog.show<bool>(
    context,
    builder: (dialogContext) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 22, color: t.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Set up a screen lock',
                  style: AppTypeScale.title(
                    context: dialogContext,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Private notes are protected by your device biometrics or PIN, '
            'pattern or passcode. This device has no secure screen lock yet.',
            style: AppTypeScale.body(
              context: dialogContext,
              fontSize: 13.5,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set one up in system settings, then try again.',
            style: AppTypeScale.body(
              context: dialogContext,
              fontSize: 13.5,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Not now'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  if (openSettings != true || !context.mounted) return;

  final opened =
      await ref.read(lockPlatformServiceProvider).openSecuritySettings();
  if (!opened && context.mounted) {
    AppSnackBar.show(
      context,
      message:
          'Open your device settings and set a PIN, pattern or password.',
      icon: Icons.settings_outlined,
    );
  }
}
