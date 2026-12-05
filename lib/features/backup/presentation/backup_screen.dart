import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/providers/data_providers.dart';
import '../../export/services/export_service.dart';
import '../../settings/providers/settings_providers.dart';
import '../data/backup_service.dart';
import '../domain/backup_data.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<void> _createBackup() async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      final version = ref.read(appVersionProvider).value ?? 'unknown';
      final backup = await ref
          .read(backupServiceProvider)
          .createBackup(appVersion: version);
      final bytes = Uint8List.fromList(utf8.encode(backup.encode()));
      final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
      await const ExportService().shareBytes(
        bytes: bytes,
        fileName: 'notecalc-backup-$stamp.json',
        mimeType: 'application/json',
        subject: 'NoteCalc backup',
      );
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: 'Backup ready: ${backup.notes.length} notes, '
            '${backup.folders.length} folders',
        icon: Icons.backup_outlined,
      );
    } catch (error) {
      if (!mounted) return;
      await _showMessage(
        title: 'Backup failed',
        message: '$error',
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    if (_busy) return;

    XFile? file;
    try {
      file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'NoteCalc backup',
            extensions: ['json'],
            mimeTypes: ['application/json'],
          ),
        ],
      );
    } catch (error) {
      if (!mounted) return;
      await _showMessage(
        title: 'Could not open the file',
        message: '$error',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (file == null || !mounted) return;

    setState(() => _busy = true);
    var progressShown = false;
    try {
      final source = await file.readAsString();
      final backup = BackupData.decode(source);
      if (!mounted) return;

      final mode = await _chooseRestoreMode(backup);
      if (mode == null || !mounted) return;

      _showProgress();
      progressShown = true;
      final summary = await ref
          .read(backupServiceProvider)
          .restore(backup, mode: mode);
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();
      progressShown = false;
      await _showRestoreSummary(summary);
    } on BackupException catch (error) {
      if (!mounted) return;
      if (progressShown) {
        Navigator.of(context, rootNavigator: true).pop();
        progressShown = false;
      }
      await _showMessage(
        title: 'Cannot restore this file',
        message: error.message,
        icon: Icons.warning_amber_rounded,
      );
    } catch (error) {
      if (!mounted) return;
      if (progressShown) {
        Navigator.of(context, rootNavigator: true).pop();
        progressShown = false;
      }
      await _showMessage(
        title: 'Restore failed',
        message: '$error',
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<RestoreMode?> _chooseRestoreMode(BackupData backup) {
    final t = context.tokens;
    return AppDialog.show<RestoreMode>(
      context,
      builder: (dialogContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Restore backup',
              style: AppTypeScale.title(
                context: dialogContext,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This file has ${backup.notes.length} notes and '
              '${backup.folders.length} folders, exported '
              '${DateFormat.yMMMd(Localizations.localeOf(dialogContext).toString()).format(backup.exportedAt)}.',
              style: AppTypeScale.body(
                context: dialogContext,
                fontSize: 13.5,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Merge keeps your current notes and adds the backup. '
              'Replace deletes everything first.',
              style: AppTypeScale.body(
                context: dialogContext,
                fontSize: 13.5,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, RestoreMode.merge),
                  child: const Text('Merge'),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, RestoreMode.replace),
                  style: FilledButton.styleFrom(
                    backgroundColor: t.negative,
                    foregroundColor: t.onAccent,
                  ),
                  child: const Text('Replace'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProgress() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: context.tokens.surface,
          content: const Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 16),
              Expanded(child: Text('Restoring backup…')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showRestoreSummary(RestoreSummary summary) {
    final t = context.tokens;
    return AppDialog.show<void>(
      context,
      builder: (dialogContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, color: t.positive),
                const SizedBox(width: 10),
                Text(
                  'Restore complete',
                  style: AppTypeScale.title(
                    context: dialogContext,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${summary.notes} notes and ${summary.folders} folders '
              'restored.',
              style: AppTypeScale.body(
                context: dialogContext,
                fontSize: 13.5,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${summary.tags} tags and ${summary.customEmoji} custom emoji '
              'included.',
              style: AppTypeScale.body(
                context: dialogContext,
                fontSize: 12.5,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMessage({
    required String title,
    required String message,
    required IconData icon,
  }) {
    final t = context.tokens;
    return AppDialog.show<void>(
      context,
      builder: (dialogContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: t.negative),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypeScale.title(
                      context: dialogContext,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTypeScale.body(
                context: dialogContext,
                fontSize: 13.5,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Backup & restore',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const SectionHeader(label: 'Backup'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Copy every note, folder, tag, custom emoji and setting '
                    'into a single JSON file. Trashed notes are included.',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 13.5,
                      color: t.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: t.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Backups are not encrypted. Locked notes are stored '
                          'as-is.',
                          style: AppTypeScale.body(
                            context: context,
                            fontSize: 12.5,
                            color: t.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _createBackup,
              icon: const Icon(Icons.backup_outlined),
              label: const Text('Create backup'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _restoreBackup,
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restore from file'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 28),
            const SectionHeader(label: 'What is included'),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IncludedRow(
                    icon: Icons.description_outlined,
                    text: 'Notes, including locked notes and the trash',
                  ),
                  const SizedBox(height: 10),
                  _IncludedRow(
                    icon: Icons.folder_outlined,
                    text: 'Folders, tags and note-tag links',
                  ),
                  const SizedBox(height: 10),
                  _IncludedRow(
                    icon: Icons.emoji_emotions_outlined,
                    text: 'Custom emoji and all app settings',
                  ),
                  const SizedBox(height: 10),
                  _IncludedRow(
                    icon: Icons.info_outline_rounded,
                    text: 'Schema version and app version, for compatibility',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncludedRow extends StatelessWidget {
  const _IncludedRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: t.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypeScale.body(
              context: context,
              fontSize: 13,
              color: t.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
