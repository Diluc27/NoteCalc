import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/data_providers.dart';
import '../data/insights_models.dart';
import '../data/insights_repository.dart';

final insightsRepositoryProvider = Provider<InsightsRepository>((ref) {
  return InsightsRepository(ref.watch(appDatabaseProvider));
});

class InsightsFilterNotifier extends Notifier<InsightsFilter> {
  @override
  InsightsFilter build() => const InsightsFilter();

  void set(InsightsFilter value) => state = value;
}

final insightsFilterProvider =
    NotifierProvider<InsightsFilterNotifier, InsightsFilter>(
  InsightsFilterNotifier.new,
);

final insightsDataProvider = FutureProvider<InsightsData>((ref) async {
  final repo = ref.watch(insightsRepositoryProvider);
  final filter = ref.watch(insightsFilterProvider);
  return repo.load(filter: filter);
});
