import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';

// ── Live search results ───────────────────────────────────────────────────────

/// Streams notes matching [query] via SQLite LIKE — empty string = no results.
final searchResultsProvider =
    StreamProvider.family<List<Note>, String>((ref, query) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return const Stream.empty();
  return ref.watch(notesRepositoryProvider).searchNotes(trimmed);
});

// ── Recent searches (in-memory, max 5) ───────────────────────────────────────

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    // deduplicate + keep most recent first, cap at 5
    state = [q, ...state.where((s) => s != q)].take(5).toList();
  }

  void remove(String query) =>
      state = state.where((s) => s != query).toList();

  void clear() => state = [];
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);
