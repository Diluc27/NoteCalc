import 'package:material_ui/material_ui.dart';

import '../parsing/line_parser.dart';
import '../theme/tokens/app_design_tokens.dart';
import '../utils/formatters.dart';
import '../../data/db/app_database.dart';
import 'amount_text.dart';
import 'app_card.dart';
import 'total_pill.dart';

/// A ledger-style note card: title, a two-line preview with emojis, the
/// relative edit date and the note's running total in a [TotalPill].
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.folder,
    this.tags = const [],
    this.selectionMode = false,
    this.isSelected = false,
    required this.onTap,
    this.onLongPress,
  });

  final Note note;
  final Folder? folder;
  final List<Tag> tags;
  final bool selectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locked = note.isLocked;

    final parsed = locked
        ? const <ParsedLine>[]
        : note.content
            .split('\n')
            .where((line) => line.trim().isNotEmpty)
            .map(parseLine)
            .toList();
    final visible = parsed.take(2).toList();
    final extraCount = (parsed.length - 2).clamp(0, 999);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: onTap,
        onLongPress: onLongPress,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectionMode) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? t.accent : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? t.accent : t.outline,
                          width: 1.5,
                        ),
                      ),
                      child: isSelected
                          ? Icon(Icons.check_rounded,
                              size: 13, color: t.onAccent)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 9),
                ],
                if (locked) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 14,
                      color: t.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    style: AppTypeScale.title(context: context, fontSize: 15.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  timeAgo(note.updatedAt),
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 11.5,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
            if (note.isPinned) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.push_pin_rounded, size: 12, color: t.accent),
                  const SizedBox(width: 4),
                  Text(
                    'Pinned',
                    style: AppTypeScale.label(
                      context: context,
                      fontSize: 10.5,
                      color: t.accent,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ],
            if (tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tag in tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: t.surfaceSunken,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.outline),
                      ),
                      child: Text(
                        tag.name,
                        style: AppTypeScale.label(
                          context: context,
                          fontSize: 10.5,
                          color: t.textSecondary,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (locked) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.visibility_off_rounded,
                    size: 14,
                    color: t.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '••••••••••',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 12.5,
                      color: t.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ] else if (visible.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final line in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        child: line.emoji == null
                            ? null
                            : Text(
                                line.emoji!,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                      ),
                      Expanded(
                        child: Text(
                          line.displayText.isEmpty
                              ? '—'
                              : line.displayText,
                          style: AppTypeScale.body(
                            context: context,
                            fontSize: 12.5,
                            color: t.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (line.amount != null) ...[
                        const SizedBox(width: 8),
                        AmountText(
                          line.amount!,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: t.textSecondary,
                        ),
                      ],
                    ],
                  ),
                ),
              if (extraCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 2, left: 20),
                  child: Text(
                    '+$extraCount more line${extraCount == 1 ? '' : 's'}',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 11.5,
                      color: t.textSecondary,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Container(height: 1, color: t.outline),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: folder == null
                        ? t.textSecondary
                        : folderDotColor(folder!.id),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    folder?.name ?? 'Unfiled',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 12,
                      color: t.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (locked)
                  TotalPill.text(
                    '••••',
                    semanticLabel: 'Total hidden because this note is locked',
                  )
                else
                  TotalPill(note.total),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
