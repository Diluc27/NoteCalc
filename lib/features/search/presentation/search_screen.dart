import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animations/motion.dart';
import '../../../core/animations/page_transitions.dart' show StaggeredListItem;
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/db/app_database.dart';
import '../../notes/presentation/widgets/note_open_container.dart';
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
    final t = context.tokens;
    final recents = ref.watch(recentSearchesProvider);

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Pill search field ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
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
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        'Cancel',
                        style: AppTypeScale.body(
                          context: context,
                          fontSize: 14.5,
                          color: t.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // ── Recents or results ────────────────────────────────────
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.resolve(context, AppMotion.base),
                  switchInCurve: AppMotion.easeOutCubic,
                  switchOutCurve: AppMotion.easeOutCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _query.isEmpty
                      ? _RecentsSection(
                          key: const ValueKey('recents'),
                          recents: recents,
                          onSelect: _selectRecent,
                          onRemove: (q) => ref
                              .read(recentSearchesProvider.notifier)
                              .remove(q),
                        )
                      : _ResultsSection(
                          key: ValueKey('results-$_query'),
                          query: _query,
                          onClear: _clear,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pill search field ────────────────────────────────────────────────────────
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
    final t = context.tokens;

    return Material(
      color: t.surface,
      shape: StadiumBorder(side: BorderSide(color: t.outline)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 19, color: t.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                cursorColor: t.accent,
                style: AppTypeScale.body(context: context, fontSize: 14.5),
                decoration: InputDecoration(
                  hintText: 'Search notes…',
                  isDense: true,
                  hintStyle: AppTypeScale.body(
                    context: context,
                    fontSize: 14.5,
                    color: t.textSecondary,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                textInputAction: TextInputAction.search,
              ),
            ),
            if (onClear != null)
              PressableScale(
                child: GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close_rounded,
                      size: 17, color: t.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Recent searches ──────────────────────────────────────────────────────────
class _RecentsSection extends StatelessWidget {
  const _RecentsSection({
    super.key,
    required this.recents,
    required this.onSelect,
    required this.onRemove,
  });

  final List<String> recents;
  final void Function(String) onSelect;
  final void Function(String) onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    if (recents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Your recent searches will appear here.',
            style: AppTypeScale.body(
              context: context,
              fontSize: 13.5,
              color: t.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(label: 'Recent searches'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in recents)
                AppChip(
                  label: q,
                  leading: Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: t.textSecondary,
                  ),
                  onTap: () => onSelect(q),
                  semanticLabel: 'Search again for $q',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Results ──────────────────────────────────────────────────────────────────
class _ResultsSection extends ConsumerWidget {
  const _ResultsSection({super.key, required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(searchResultsProvider(query));

    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (notes) {
        if (notes.isEmpty) {
          return EmptyState(
            kind: EmptyIllustrationKind.search,
            title: 'No results found',
            body: 'Try a different word, or check your spelling.',
            action: TextButton(
              onPressed: onClear,
              child: const Text('Clear search'),
            ),
          );
        }

         return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            SectionHeader(
              label:
                  '${notes.length} ${notes.length == 1 ? 'result' : 'results'}',
            ),
            for (var i = 0; i < notes.length; i++)
              StaggeredListItem(
                key: ValueKey('result-${notes[i].id}'),
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: NoteOpenContainer(
                    noteId: notes[i].id,
                    builder: (context, open) =>
                        _ResultCard(note: notes[i], query: query, onTap: open),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.note, required this.query, required this.onTap});

  final Note note;
  final String query;
  final VoidCallback onTap;

  /// Finds the first content line containing [query] (case-insensitive).
  /// Locked notes never expose their content, so they return no snippet.
  String? _findSnippet() {
    if (note.isLocked) return null;
    for (final line in note.content.split('\n')) {
      if (line.toLowerCase().contains(query.toLowerCase())) return line.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final snippet = _findSnippet();
    final title = note.title.isEmpty ? 'Untitled' : note.title;
    final highlightBg = t.accent.withValues(alpha: 0.14);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (note.isLocked) ...[
                Icon(
                  Icons.lock_rounded,
                  size: 13,
                  color: t.textSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: _HighlightedText(
                  text: title,
                  query: query,
                  style: AppTypeScale.title(context: context, fontSize: 14),
                  highlightBg: highlightBg,
                  highlightFg: t.accent,
                ),
              ),
            ],
          ),
          if (snippet != null) ...[
            const SizedBox(height: 4),
            _HighlightedText(
              text: snippet,
              query: query,
              style: AppTypeScale.body(
                context: context,
                fontSize: 12.5,
                color: t.textSecondary,
              ),
              highlightBg: highlightBg,
              highlightFg: t.accent,
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Inline highlight ─────────────────────────────────────────────────────────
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
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
      );
    }

    final idx = text.toLowerCase().indexOf(query.toLowerCase());
    if (idx == -1) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
      );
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
