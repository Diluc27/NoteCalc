import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/parsing/emoji_dictionary.dart';
import '../../../core/parsing/note_parser.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_list_tile.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/emoji_badge.dart';
import '../../../core/widgets/emoji_picker_sheet.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../providers/emoji_providers.dart';

class EmojiDictionaryScreen extends ConsumerStatefulWidget {
  const EmojiDictionaryScreen({super.key});

  @override
  ConsumerState<EmojiDictionaryScreen> createState() =>
      _EmojiDictionaryScreenState();
}

class _EmojiDictionaryScreenState extends ConsumerState<EmojiDictionaryScreen> {
  final _searchCtrl = TextEditingController();
  final _previewCtrl = TextEditingController(text: 'coffee 150');
  String _search = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _previewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final customAsync = ref.watch(customEmojiProvider);
    final custom = customAsync.value ?? const <CustomEmojiData>[];
    final customMap = {for (final row in custom) row.keyword: row.emoji};

    final preview = parseLine(_previewCtrl.text, customEmoji: customMap);
    final query = _search.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Emoji dictionary',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ── Live preview ──────────────────────────────────────────────
            const SectionHeader(label: 'Try it'),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _previewCtrl,
                    onChanged: (_) => setState(() {}),
                    cursorColor: t.accent,
                    style: AppTypeScale.body(context: context, fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: 'coffee 150',
                      hintStyle: AppTypeScale.body(
                        context: context,
                        fontSize: 14.5,
                        color: t.textSecondary,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      EmojiBadge(emoji: preview.emoji, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          preview.displayText.isEmpty
                              ? 'Type a line to preview it'
                              : preview.displayText,
                          style: AppTypeScale.body(
                            context: context,
                            fontSize: 13,
                            color: t.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (preview.amount != null)
                        AmountText(
                          preview.amount!,
                          fontSize: 14,
                          color: t.accent,
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Custom entries ────────────────────────────────────────────
            SectionHeader(
              label: 'Custom entries',
              trailing: TextButton.icon(
                onPressed: () => _addCustom(context),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add'),
              ),
            ),
            if (custom.isEmpty)
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(
                  'No custom entries yet. Add a keyword to give it your own emoji.',
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 13,
                    color: t.textSecondary,
                  ),
                ),
              )
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < custom.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: t.outline),
                      AppListTile(
                        title: custom[i].keyword,
                        subtitle: 'Custom override',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              custom[i].emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Delete ${custom[i].keyword}',
                              onPressed: () =>
                                  _deleteCustom(context, custom[i]),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: t.negative,
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _editCustom(context, custom[i]),
                        showChevron: false,
                      ),
                    ],
                  ],
                ),
              ),
            if (custom.isNotEmpty) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _resetCustom(context),
                  style: TextButton.styleFrom(foregroundColor: t.negative),
                  child: const Text('Reset custom entries'),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // ── Built-in keywords ─────────────────────────────────────────
            const SectionHeader(label: 'Built-in keywords'),
            TextField(
              controller: _searchCtrl,
              onChanged: (value) => setState(() => _search = value),
              textInputAction: TextInputAction.search,
              cursorColor: t.accent,
              decoration: InputDecoration(
                hintText: 'Search keywords or emoji',
                prefixIcon: Icon(Icons.search_rounded,
                    size: 19, color: t.textSecondary),
                hintStyle: AppTypeScale.body(
                  context: context,
                  fontSize: 13.5,
                  color: t.textSecondary,
                ),
                isDense: true,
                filled: true,
                fillColor: t.surfaceSunken,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(t.radius10),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
            const SizedBox(height: 8),
            for (final group in emojiKeywordGroups)
              _BuiltInGroup(
                group: group,
                query: query,
                customKeywords: customMap.keys.toSet(),
              ),
            const SizedBox(height: 8),
            Text(
              '${emojiKeywordGroups.expand((g) => g.keywords).length} built-in keywords. '
              'Custom entries always win over built-ins.',
              style: AppTypeScale.body(
                context: context,
                fontSize: 12.5,
                color: t.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Custom entry actions ───────────────────────────────────────────────────

  Future<void> _addCustom(BuildContext context) async {
    final draft = await _showCustomEmojiSheet(context, title: 'New custom entry');
    if (draft == null || !mounted) return;
    await _saveCustom(draft: draft);
  }

  Future<void> _editCustom(
    BuildContext context,
    CustomEmojiData entry,
  ) async {
    final draft = await _showCustomEmojiSheet(
      context,
      title: 'Edit custom entry',
      keyword: entry.keyword,
      emoji: entry.emoji,
    );
    if (draft == null || !mounted) return;
    await _saveCustom(draft: draft, editingId: entry.id);
  }

  Future<void> _deleteCustom(
    BuildContext context,
    CustomEmojiData entry,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete custom entry?',
      message:
          '"${entry.keyword}" will fall back to its built-in emoji, if it has one.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(emojiRepositoryProvider).deleteCustomEmoji(entry.id);
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Custom entry deleted');
    }
  }

  Future<void> _saveCustom({
    required _CustomEmojiDraft draft,
    int? editingId,
  }) async {
    final repo = ref.read(emojiRepositoryProvider);
    final keyword = draft.keyword.trim().toLowerCase();
    final exists = await repo.keywordExists(keyword, excludingId: editingId);
    if (exists) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Keyword "$keyword" already exists',
          icon: Icons.error_outline_rounded,
        );
      }
      return;
    }
    if (editingId == null) {
      await repo.addCustomEmoji(keyword, draft.emoji);
    } else {
      await repo.updateCustomEmoji(
        editingId,
        keyword: keyword,
        emoji: draft.emoji,
      );
    }
    if (mounted) {
      AppSnackBar.show(
        context,
        message: editingId == null ? 'Custom entry added' : 'Custom entry updated',
      );
    }
  }

  Future<void> _resetCustom(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Reset custom entries?',
      message: 'Every custom keyword mapping will be removed. Built-ins stay.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(emojiRepositoryProvider).clearCustomEmoji();
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Custom entries reset');
    }
  }

  Future<_CustomEmojiDraft?> _showCustomEmojiSheet(
    BuildContext context, {
    required String title,
    String keyword = '',
    String emoji = '✨',
  }) {
    return AppBottomSheet.show<_CustomEmojiDraft>(
      context,
      title: title,
      builder: (ctx) => _CustomEmojiSheet(
        keyword: keyword,
        emoji: emoji,
      ),
    );
  }
}

// ── Built-in group ───────────────────────────────────────────────────────────

class _BuiltInGroup extends StatelessWidget {
  const _BuiltInGroup({
    required this.group,
    required this.query,
    required this.customKeywords,
  });

  final EmojiKeywordGroup group;
  final String query;
  final Set<String> customKeywords;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final matches = group.keywords.where((keyword) {
      if (query.isEmpty) return true;
      final emoji = keywordToEmoji[keyword] ?? '';
      return keyword.contains(query) ||
          emoji.contains(query) ||
          group.name.toLowerCase().contains(query);
    }).toList();
    if (matches.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.name.toUpperCase(),
            style: AppTypeScale.label(
              context: context,
              fontSize: 10.5,
              color: t.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < matches.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.outline),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            keywordToEmoji[matches[i]] ?? '',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            matches[i],
                            style: AppTypeScale.body(
                              context: context,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        if (customKeywords.contains(matches[i]))
                          Text(
                            'Overridden',
                            style: AppTypeScale.label(
                              context: context,
                              fontSize: 10.5,
                              color: t.accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Custom entry sheet ───────────────────────────────────────────────────────

class _CustomEmojiDraft {
  const _CustomEmojiDraft({required this.keyword, required this.emoji});
  final String keyword;
  final String emoji;
}

class _CustomEmojiSheet extends StatefulWidget {
  const _CustomEmojiSheet({required this.keyword, required this.emoji});

  final String keyword;
  final String emoji;

  @override
  State<_CustomEmojiSheet> createState() => _CustomEmojiSheetState();
}

class _CustomEmojiSheetState extends State<_CustomEmojiSheet> {
  late final TextEditingController _keywordCtrl;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _keywordCtrl = TextEditingController(text: widget.keyword);
    _emoji = widget.emoji;
  }

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final keyword = _keywordCtrl.text.trim().toLowerCase();
    if (keyword.isEmpty) return;
    Navigator.pop(
      context,
      _CustomEmojiDraft(keyword: keyword, emoji: _emoji),
    );
  }

  Future<void> _pickEmoji() async {
    final picked = await showEmojiPicker(context, selected: _emoji);
    if (picked != null && mounted) setState(() => _emoji = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _keywordCtrl,
            autofocus: widget.keyword.isEmpty,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            cursorColor: t.accent,
            decoration: InputDecoration(
              hintText: 'Keyword (e.g. chai)',
              hintStyle: AppTypeScale.body(
                context: context,
                color: t.textSecondary,
              ),
              filled: true,
              fillColor: t.surfaceSunken,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius10),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          PressableScale(
            onTap: _pickEmoji,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.surfaceSunken,
                borderRadius: BorderRadius.circular(t.radius10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_emoji, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Text(
                    'Choose emoji',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 13.5,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: Text(widget.keyword.isEmpty ? 'Add entry' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}
