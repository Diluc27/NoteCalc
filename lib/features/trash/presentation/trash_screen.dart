import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/animations/motion.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../../notes/providers/notes_providers.dart';

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trashAsync = ref.watch(trashNotesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Trash',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
        actions: [
          if ((trashAsync.value ?? const <Note>[]).isNotEmpty)
            TextButton(
              onPressed: () => _emptyTrash(context, ref),
              child: Text(
                'Empty',
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 14,
                  color: context.tokens.negative,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ContentWidth(
        child: trashAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (notes) {
            if (notes.isEmpty) {
              return const EmptyState(
                kind: EmptyIllustrationKind.trash,
                title: 'Trash is empty',
                body: 'Deleted notes stay here for 30 days before they go away.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: notes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _TrashRow(
                key: ValueKey(notes[index].id),
                note: notes[index],
                onRestore: () => _restore(context, ref, notes[index]),
                onDeleteForever: () => _deleteForever(context, ref, notes[index]),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref, Note note) async {
    AppHaptics.selection(context);
    await ref.read(notesRepositoryProvider).restoreNote(note.id);
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Note restored');
    }
  }

  Future<void> _deleteForever(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete forever?',
      message: 'This note cannot be recovered after it is deleted.',
      confirmLabel: 'Delete forever',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(notesRepositoryProvider).deleteNoteForever(note.id);
  }

  Future<void> _emptyTrash(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Empty trash?',
      message: 'Every note in the trash will be deleted forever.',
      confirmLabel: 'Empty trash',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(notesRepositoryProvider).emptyTrash();
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Trash emptied');
    }
  }
}

class _TrashRow extends StatelessWidget {
  const _TrashRow({
    super.key,
    required this.note,
    required this.onRestore,
    required this.onDeleteForever,
  });

  final Note note;
  final VoidCallback onRestore;
  final VoidCallback onDeleteForever;

  static const _retentionDays = 30;

  int get _daysLeft {
    final deleted = note.deletedAt;
    if (deleted == null) return _retentionDays;
    final elapsed = DateTime.now().difference(deleted).inDays;
    return (_retentionDays - elapsed).clamp(0, _retentionDays);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final days = _daysLeft;
    final expiry = days == 0
        ? 'Deleted today — purges soon'
        : '$days ${days == 1 ? 'day' : 'days'} left';

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Icon(Icons.delete_outline_rounded, size: 20, color: t.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title.isEmpty ? 'Untitled' : note.title,
                  style: AppTypeScale.title(context: context, fontSize: 14.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  expiry,
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 12.5,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          PressableScale(
            child: IconButton(
              tooltip: 'Restore',
              onPressed: onRestore,
              icon: Icon(Icons.restore_rounded, size: 20, color: t.accent),
            ),
          ),
          PressableScale(
            child: IconButton(
              tooltip: 'Delete forever',
              onPressed: onDeleteForever,
              icon: Icon(Icons.delete_forever_rounded,
                  size: 20, color: t.negative),
            ),
          ),
        ],
      ),
    );
  }
}
