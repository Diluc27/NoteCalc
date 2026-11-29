import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/notecalc_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/db/app_database.dart';
import '../providers/search_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _query = value.trim());
    });
  }

  void _selectRecent(String query) {
    _ctrl.text = query;
    _ctrl.selection = TextSelection.collapsed(offset: query.length);
    setState(() => _query = query);
  }

  void _clear() {
    _ctrl.clear();
    setState(() => _query = '');
    _focusNode.requestFocus();
  }

  void _submitSearch() {
    final q = _ctrl.text.trim();
    if (q.isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).add(q);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final recents = ref.watch(recentSearchesProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Search bar ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _SearchBar(
                      controller: _ctrl,
                      focusNode: _focusNode,
                      onChanged: _onChanged,
                      onSubmitted: (_) => _submitSearch(),
                      onClear: _ctrl.text.isNotEmpty ? _clear : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.body(
                        context: context,
                        fontSize: 14.5,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Body: recents OR results ──────────────────────────────────
            Expanded(
              child: _query.isEmpty
                  ? _RecentsSection(
                      recents: recents,
                      onSelect: _selectRecent,
                      onRemove: (q) =>
                          ref.read(recentSearchesProvider.notifier).remove(q),
                    )
                  : _ResultsSection(query: _query),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Search bar widget ─────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.primary, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 20, color: nc.text2),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: AppTextStyles.body(context: context, fontSize: 14.5),
              decoration: InputDecoration(
                hintText: 'Search notes…',
                hintStyle:
                    AppTextStyles.body(context: context, color: nc.text2),
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
              textInputAction: TextInputAction.search,
            ),
          ),
          if (onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Icon(Icons.close_rounded, size: 18, color: nc.text2),
            ),
        ],
      ),
    );
  }
}

// ── Recent searches ───────────────────────────────────────────────────────────
class _RecentsSection extends StatelessWidget {
  const _RecentsSection({
    required this.recents,
    required this.onSelect,
    required this.onRemove,
  });

  final List<String> recents;
  final void Function(String) onSelect;
  final void Function(String) onRemove;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;

    if (recents.isEmpty) {
      return Center(
        child: Text(
          'Your recent searches will appear here.',
          style: AppTextStyles.body(
              context: context, fontSize: 13.5, color: nc.text2),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Text(
            'Recent searches',
            style: AppTextStyles.display(
                context: context, fontSize: 13, color: nc.text2),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 0,
          children: recents
              .map(
                (q) => Padding(
                  padding: const EdgeInsets.only(left: 18, bottom: 8),
                  child: _RecentChip(
                    label: q,
                    onTap: () => onSelect(q),
                    onRemove: () => onRemove(q),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.only(left: 14, right: 8, top: 7, bottom: 7),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: nc.border),
          borderRadius: BorderRadius.circular(AppTokens.radiusChip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_rounded, size: 14, color: nc.text2),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.body(
                context: context,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: nc.text2,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.close_rounded, size: 14, color: nc.text2),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Results section ───────────────────────────────────────────────────────────
class _ResultsSection extends ConsumerWidget {
  const _ResultsSection({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nc = context.nc;
    final resultsAsync = ref.watch(searchResultsProvider(query));

    return resultsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (notes) {
        if (notes.isEmpty) {
          return EmptyState(
            icon: Icon(
              Icons.search_off_rounded,
              size: 80,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.5),
            ),
            title: 'No results found',
            body: 'Try a different word, or check your spelling.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
              child: Text(
                '${notes.length} ${notes.length == 1 ? 'result' : 'results'}',
                style: AppTextStyles.display(
                    context: context, fontSize: 13, color: nc.text2),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border.all(color: nc.border),
                  borderRadius:
                      BorderRadius.circular(AppTokens.radiusPanel),
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AppTokens.radiusPanel),
                  child: ListView.separated(
                    itemCount: notes.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: nc.border),
                    itemBuilder: (ctx, i) => _ResultRow(
                      note: notes[i],
                      query: query,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

// ── Individual result row ─────────────────────────────────────────────────────
class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.note, required this.query});
  final Note note;
  final String query;

  /// Finds the first content line containing [query] (case-insensitive).
  String? _findSnippet() {
    final lines = note.content.split('\n');
    for (final line in lines) {
      if (line.toLowerCase().contains(query.toLowerCase())) return line.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;
    final snippet = _findSnippet();
    final title =
        note.title.isEmpty ? 'Untitled' : note.title;

    return InkWell(
      onTap: () => context.push('/notes/${note.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HighlightedText(
              text: title,
              query: query,
              style: AppTextStyles.display(
                context: context,
                fontSize: 14,
              ),
              highlightBg: nc.accent2,
              highlightFg: cs.primary,
            ),
            if (snippet != null) ...[
              const SizedBox(height: 4),
              _HighlightedText(
                text: snippet,
                query: query,
                style: AppTextStyles.body(
                  context: context,
                  fontSize: 12.5,
                  color: nc.text2,
                ),
                highlightBg: nc.accent2,
                highlightFg: cs.primary,
                maxLines: 1,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Inline highlight widget ───────────────────────────────────────────────────
class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightBg,
    required this.highlightFg,
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle style;
  final Color highlightBg;
  final Color highlightFg;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null);
    }

    final lower = text.toLowerCase();
    final qLower = query.toLowerCase();
    final idx = lower.indexOf(qLower);

    if (idx == -1) {
      return Text(text, style: style, maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null);
    }

    final highlightStyle = style.copyWith(
      backgroundColor: highlightBg,
      color: highlightFg,
      fontWeight: FontWeight.w600,
    );

    return RichText(
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
      text: TextSpan(
        style: style,
        children: [
          if (idx > 0) TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: highlightStyle,
          ),
          if (idx + query.length < text.length)
            TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
