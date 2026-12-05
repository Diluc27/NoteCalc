import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/format/amount_formatter.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_list_tile.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/emoji_badge.dart';
import '../domain/export_document.dart';
import '../services/export_service.dart';
import '../services/note_pdf_builder.dart';

enum _ExportAction { text, pdf, image, csv }

/// Opens the export chooser for a saved note.
Future<void> showNoteExportSheet(
  BuildContext context, {
  required ExportDocument document,
  required String currencySymbol,
  required NumberGrouping numberGrouping,
}) async {
  final action = await AppBottomSheet.show<_ExportAction>(
    context,
    title: 'Export note',
    subtitle: 'Share a copy of "${document.title}"',
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppListTile(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Share as text',
          subtitle: 'Emoji, text and amounts with the total',
          onTap: () => Navigator.pop(sheetContext, _ExportAction.text),
        ),
        AppListTile(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Export as PDF',
          subtitle: 'A clean table with the app fonts embedded',
          onTap: () => Navigator.pop(sheetContext, _ExportAction.pdf),
        ),
        AppListTile(
          icon: Icons.image_outlined,
          title: 'Export as image',
          subtitle: 'A themed card saved as a 3x PNG',
          onTap: () => Navigator.pop(sheetContext, _ExportAction.image),
        ),
        AppListTile(
          icon: Icons.table_chart_outlined,
          title: 'Export as CSV',
          subtitle: 'One row per line plus a total row',
          onTap: () => Navigator.pop(sheetContext, _ExportAction.csv),
        ),
      ],
    ),
  );

  if (action == null || !context.mounted) return;
  await _runExport(
    context,
    action: action,
    document: document,
    currencySymbol: currencySymbol,
    numberGrouping: numberGrouping,
  );
}

Future<void> _runExport(
  BuildContext context, {
  required _ExportAction action,
  required ExportDocument document,
  required String currencySymbol,
  required NumberGrouping numberGrouping,
}) async {
  const service = ExportService();
  final baseName = exportFileBaseName(document.title);

  try {
    switch (action) {
      case _ExportAction.text:
        await service.shareText(
          text: buildShareText(
            document,
            currencySymbol: currencySymbol,
            numberGrouping: numberGrouping,
          ),
          subject: document.title,
        );
      case _ExportAction.pdf:
        final bytes = await buildNotePdf(
          document,
          currencySymbol: currencySymbol,
          numberGrouping: numberGrouping,
        );
        await service.shareBytes(
          bytes: bytes,
          fileName: '$baseName.pdf',
          mimeType: 'application/pdf',
          subject: document.title,
        );
      case _ExportAction.csv:
        final bytes = Uint8List.fromList(utf8.encode(buildCsv(document)));
        await service.shareBytes(
          bytes: bytes,
          fileName: '$baseName.csv',
          mimeType: 'text/csv',
          subject: document.title,
        );
      case _ExportAction.image:
        if (!context.mounted) return;
        await AppDialog.show<void>(
          context,
          builder: (dialogContext) => NoteImageExportDialog(
            document: document,
            currencySymbol: currencySymbol,
            numberGrouping: numberGrouping,
          ),
        );
    }
  } catch (error) {
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      message: 'Export failed: $error',
      icon: Icons.error_outline_rounded,
    );
  }
}

/// Preview of the PNG export with a share action.
///
/// The card lives inside a [RepaintBoundary] so [ExportService.capturePng] can
/// rasterise exactly the note, not the dialog chrome.
class NoteImageExportDialog extends StatefulWidget {
  const NoteImageExportDialog({
    super.key,
    required this.document,
    required this.currencySymbol,
    required this.numberGrouping,
  });

  final ExportDocument document;
  final String currencySymbol;
  final NumberGrouping numberGrouping;

  @override
  State<NoteImageExportDialog> createState() => _NoteImageExportDialogState();
}

class _NoteImageExportDialogState extends State<NoteImageExportDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final bytes = await const ExportService().capturePng(_boundaryKey);
      await const ExportService().shareBytes(
        bytes: bytes,
        fileName: '${exportFileBaseName(widget.document.title)}.png',
        mimeType: 'image/png',
        subject: widget.document.title,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _sharing = false);
      AppSnackBar.show(
        context,
        message: 'Could not share the image: $error',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            child: NoteExportCard(
              document: widget.document,
              currencySymbol: widget.currencySymbol,
              numberGrouping: widget.numberGrouping,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _sharing ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _sharing ? null : _share,
                icon: _sharing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(_sharing ? 'Preparing…' : 'Share image'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The note as a shareable themed card.
class NoteExportCard extends StatelessWidget {
  const NoteExportCard({
    super.key,
    required this.document,
    required this.currencySymbol,
    required this.numberGrouping,
  });

  final ExportDocument document;
  final String currencySymbol;
  final NumberGrouping numberGrouping;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final amountStyle = AppTypeScale.amount(
      context: context,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: t.textPrimary,
    );

    return Container(
      width: 360,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radius20),
        border: Border.all(color: t.outline),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            document.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypeScale.display(
              context: context,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatExportDate(document.date),
            style: AppTypeScale.body(
              context: context,
              fontSize: 11,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          for (final line in document.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  EmojiBadge(emoji: line.emoji, size: 24),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypeScale.body(
                        context: context,
                        fontSize: 13,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                  if (line.amount != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      formatAmount(
                        line.amount!,
                        currencySymbol: currencySymbol,
                        numberGrouping: numberGrouping,
                      ),
                      style: amountStyle,
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 14),
          Divider(height: 1, color: t.outline),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: AppTypeScale.label(
                    context: context,
                    fontSize: 11,
                    color: t.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                formatAmount(
                  document.total,
                  currencySymbol: currencySymbol,
                  numberGrouping: numberGrouping,
                ),
                style: AppTypeScale.amount(
                  context: context,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: t.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Made with NoteCalc',
            style: AppTypeScale.body(
              context: context,
              fontSize: 9,
              color: t.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
