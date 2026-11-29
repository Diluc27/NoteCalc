import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/notecalc_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import '../../data/db/app_database.dart';

// ── Minimal preview-line parser ───────────────────────────────────────────────
// A lightweight subset of the full parsing engine (Step 5).
// Extracts the LAST number from a line; the rest is the display text.
// The full parser will add emoji matching and debounce — this is preview-only.
class _PreviewLine {
  const _PreviewLine(this.text, this.amount);
  final String text;
  final String? amount; // null when the line has no parseable number
}

List<_PreviewLine> _parsePreview(String content) {
  final lines = content
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();

  return lines.map((line) {
    final matches =
        RegExp(r'-?\d+(?:\.\d{1,2})?').allMatches(line);
    if (matches.isEmpty) return _PreviewLine(line.trim(), null);
    final match = matches.last;
    final numStr = match.group(0)!;
    final text = line.replaceFirst(numStr, '').trim();
    final value = double.tryParse(numStr);
    return _PreviewLine(
      text.isEmpty ? '—' : text,
      value != null ? formatAmount(value) : null,
    );
  }).toList();
}

// ── NoteCard ─────────────────────────────────────────────────────────────────
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.folder,
    required this.onTap,
    this.onLongPress,
  });

  final Note note;
  final Folder? folder;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    final previewLines = _parsePreview(note.content);
    final visibleLines = previewLines.take(2).toList();
    final extraCount = (previewLines.length - 2).clamp(0, 999);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: AppTokens.paddingCard,
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: nc.border),
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    style: AppTextStyles.display(
                      context: context,
                      fontSize: 15.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  timeAgo(note.updatedAt),
                  style: AppTextStyles.body(
                    context: context,
                    fontSize: 11.5,
                    color: nc.text2,
                  ),
                ),
              ],
            ),

            // ── Preview lines ────────────────────────────────────────────────
            if (visibleLines.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...visibleLines.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          line.text,
                          style: AppTextStyles.body(
                            context: context,
                            fontSize: 12.5,
                            color: nc.text2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (line.amount != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          line.amount!,
                          style: AppTextStyles.mono(
                            context: context,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: nc.text2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (extraCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '+$extraCount more line${extraCount == 1 ? '' : 's'}',
                    style: AppTextStyles.body(
                      context: context,
                      fontSize: 11.5,
                      color: nc.text2,
                    ),
                  ),
                ),
            ],

            // ── Footer ──────────────────────────────────────────────────────
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: nc.border)),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    // Folder tag
                    if (folder != null) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: folderDotColor(folder!.id),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        folder!.name,
                        style: AppTextStyles.body(
                          context: context,
                          fontSize: 12,
                          color: nc.text2,
                        ),
                      ),
                    ] else ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: nc.text2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Unfiled',
                        style: AppTextStyles.body(
                          context: context,
                          fontSize: 12,
                          color: nc.text2,
                        ),
                      ),
                    ],
                    const Spacer(),
                    // Running total
                    Text(
                      formatAmount(note.total),
                      style: AppTextStyles.mono(
                        context: context,
                        fontSize: 15,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
