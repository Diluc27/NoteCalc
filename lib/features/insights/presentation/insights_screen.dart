import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/animations/motion.dart';
import '../../../core/format/amount_formatter.dart';
import '../../../core/theme/tokens/app_design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/section_header.dart';
import '../../settings/providers/settings_providers.dart';
import '../data/insights_models.dart';
import '../providers/insights_providers.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  bool _showLineChart = true;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final filter = ref.watch(insightsFilterProvider);
    final dataAsync = ref.watch(insightsDataProvider);
    final currency = ref.watch(currencySymbolProvider);
    final grouping = ref.watch(numberGroupingProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Insights',
          style: AppTypeScale.display(context: context, fontSize: 20),
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _RangeSelector(
              filter: filter,
              onChanged: (next) =>
                  ref.read(insightsFilterProvider.notifier).set(next),
            ),
            const SizedBox(height: 12),
            _IncludeNegativesToggle(
              value: filter.includeNegatives,
              onChanged: (value) {
                ref.read(insightsFilterProvider.notifier).set(filter.copyWith(includeNegatives: value));
              },
            ),
            const SizedBox(height: 20),
            dataAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Text(
                  'Could not load insights.',
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 14,
                    color: t.negative,
                  ),
                ),
              ),
              data: (data) {
                if (data.categories.isEmpty &&
                    data.timeBuckets.every((b) => b.total == 0)) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: EmptyState(
                      kind: EmptyIllustrationKind.notes,
                      title: 'No insights yet',
                      body:
                          'Add amounts to your notes and they will show up here by category, time, and folder.',
                    ),
                  );
                }
                return _InsightsBody(
                  data: data,
                  currency: currency,
                  grouping: grouping,
                  showLineChart: _showLineChart,
                  onToggleChart: (value) =>
                      setState(() => _showLineChart = value),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.filter, required this.onChanged});

  final InsightsFilter filter;
  final ValueChanged<InsightsFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = _rangeLabel(filter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppChip(
              label: 'Week',
              selected: filter.preset == InsightsRangePreset.week,
              onTap: () => onChanged(
                filter.copyWith(preset: InsightsRangePreset.week),
              ),
            ),
            AppChip(
              label: 'Month',
              selected: filter.preset == InsightsRangePreset.month,
              onTap: () => onChanged(
                filter.copyWith(preset: InsightsRangePreset.month),
              ),
            ),
            AppChip(
              label: 'Custom',
              selected: filter.preset == InsightsRangePreset.custom,
              leading: Icon(
                Icons.date_range_rounded,
                size: 14,
                color: t.textSecondary,
              ),
              onTap: () => _pickCustomRange(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTypeScale.body(context: context, color: t.textSecondary),
        ),
      ],
    );
  }

  String _rangeLabel(InsightsFilter filter) {
    final range = _computeRange(filter, DateTime.now());
    final fmt = DateFormat('d MMM y');
    return '${fmt.format(range.start)} – ${fmt.format(range.end.subtract(const Duration(days: 1)))}';
  }

  static ({DateTime start, DateTime end}) _computeRange(
    InsightsFilter filter,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    switch (filter.preset) {
      case InsightsRangePreset.week:
        final start = today.subtract(const Duration(days: 6));
        return (start: start, end: today.add(const Duration(days: 1)));
      case InsightsRangePreset.month:
        final start = DateTime(today.year, today.month, 1);
        return (start: start, end: DateTime(today.year, today.month + 1, 1));
      case InsightsRangePreset.custom:
        final from =
            filter.customFrom ?? today.subtract(const Duration(days: 29));
        final to = filter.customTo ?? today;
        final start = DateTime(from.year, from.month, from.day);
        final end =
            DateTime(to.year, to.month, to.day).add(const Duration(days: 1));
        if (!end.isAfter(start)) {
          return (start: start, end: start.add(const Duration(days: 1)));
        }
        return (start: start, end: end);
    }
  }

  Future<void> _pickCustomRange(BuildContext context) async {
    final now = DateTime.now();
    final initial = DateTimeRange(
      start: filter.customFrom ?? now.subtract(const Duration(days: 29)),
      end: filter.customTo ?? now,
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      initialDateRange: initial,
      helpText: 'Select range',
    );
    if (picked == null) return;
    onChanged(
      filter.copyWith(
        preset: InsightsRangePreset.custom,
        customFrom: picked.start,
        customTo: picked.end,
      ),
    );
  }
}

class _IncludeNegativesToggle extends StatelessWidget {
  const _IncludeNegativesToggle({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Include negative amounts',
                  style: AppTypeScale.body(context: context, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  'Off by default so spending totals stay positive.',
                  style: AppTypeScale.body(
                    context: context,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({
    required this.data,
    required this.currency,
    required this.grouping,
    required this.showLineChart,
    required this.onToggleChart,
  });

  final InsightsData data;
  final String currency;
  final NumberGrouping grouping;
  final bool showLineChart;
  final ValueChanged<bool> onToggleChart;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SummaryRow(data: data, currency: currency, grouping: grouping),
        const SizedBox(height: 24),
        const SectionHeader(label: 'By category'),
        const SizedBox(height: 12),
        if (data.categories.isEmpty)
          Text(
            'No matching amounts in this range.',
            style: AppTypeScale.body(context: context, color: t.textSecondary),
          )
        else ...[
          _AnimatedChart(
            child: _CategoryDonut(
              categories: data.categories,
              currency: currency,
              grouping: grouping,
            ),
          ),
          const SizedBox(height: 16),
          _RankedBars(
            categories: data.categories,
            currency: currency,
            grouping: grouping,
            onTap: (cat) => _showCategorySheet(context, cat, currency, grouping),
          ),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: SectionHeader(label: 'Over time')),
            _ChartModeToggle(showLineChart: showLineChart, onChanged: onToggleChart),
          ],
        ),
        const SizedBox(height: 12),
        _AnimatedChart(
          child: _TimeChart(
            buckets: data.timeBuckets,
            currency: currency,
            grouping: grouping,
            showLineChart: showLineChart,
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(label: 'By folder'),
        const SizedBox(height: 12),
        if (data.folderTotals.isEmpty)
          Text(
            'No folder totals in this range.',
            style: AppTypeScale.body(context: context, color: t.textSecondary),
          )
        else
          _FolderComparison(
            folders: data.folderTotals,
            currency: currency,
            grouping: grouping,
          ),
      ],
    );
  }

  void _showCategorySheet(
    BuildContext context,
    CategoryTotal category,
    String currency,
    NumberGrouping grouping,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            final t = context.tokens;
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${category.emoji}  ${category.label == category.emoji ? 'Category' : category.label}',
                  style: AppTypeScale.display(context: context, fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  '${category.lineCount} line${category.lineCount == 1 ? '' : 's'} · ${_fmt(category.total, currency, grouping)}',
                  style: AppTypeScale.body(
                    context: context,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                for (final line in category.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.text,
                                  style: AppTypeScale.body(
                                    context: context,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${line.noteTitle} · ${DateFormat('d MMM').format(line.createdAt)}',
                                  style: AppTypeScale.body(
                                    context: context,
                                    fontSize: 12,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _fmt(line.amount, currency, grouping),
                            style: AppTypeScale.amount(
                              context: context,
                              fontSize: 14,
                              color: line.amount < 0
                                  ? t.negative
                                  : t.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.data,
    required this.currency,
    required this.grouping,
  });

  final InsightsData data;
  final String currency;
  final NumberGrouping grouping;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Total',
            value: _fmt(data.grandTotal, currency, grouping),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            label: 'Lines counted',
            value: '${data.lineCount}',
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypeScale.body(context: context, color: t.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypeScale.amount(context: context, fontSize: 22),
          ),
        ],
      ),
    );
  }
}

class _AnimatedChart extends StatelessWidget {
  const _AnimatedChart({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MotionSettings.of(context).reduceMotion;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: reduce ? Duration.zero : AppMotion.slow,
      curve: AppMotion.easeOutCubic,
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
    );
  }
}

class _CategoryDonut extends StatelessWidget {
  const _CategoryDonut({
    required this.categories,
    required this.currency,
    required this.grouping,
  });

  final List<CategoryTotal> categories;
  final String currency;
  final NumberGrouping grouping;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final total = categories.fold<double>(0, (s, c) => s + c.total.abs());
    final colors = _chartColors(t);
    final top = categories.take(6).toList();
    final otherTotal = categories.skip(6).fold<double>(0, (s, c) => s + c.total);
    final display = [
      ...top,
      if (otherTotal != 0)
        CategoryTotal(
          emoji: '…',
          label: 'Other',
          total: otherTotal,
          lineCount: categories.skip(6).fold<int>(0, (s, c) => s + c.lineCount),
          lines: categories.skip(6).expand((c) => c.lines).toList(),
        ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 34,
                  startDegreeOffset: -90,
                  sections: [
                    for (var i = 0; i < display.length; i++)
                      PieChartSectionData(
                        value: display[i].total.abs().clamp(0.001, double.infinity),
                        color: colors[i % colors.length],
                        radius: 44,
                        showTitle: false,
                      ),
                  ],
                ),
                duration: AppMotion.resolve(context, AppMotion.slow),
                curve: AppMotion.easeOutCubic,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < display.length && i < 6; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _LegendRow(
                        color: colors[i % colors.length],
                        label:
                            '${display[i].emoji} ${_percent(display[i].total.abs(), total)}',
                        value: _fmt(display[i].total, currency, grouping),
                      ),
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

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label, required this.value});
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypeScale.body(context: context, color: t.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: AppTypeScale.body(context: context, color: t.textPrimary),
        ),
      ],
    );
  }
}

class _RankedBars extends StatelessWidget {
  const _RankedBars({
    required this.categories,
    required this.currency,
    required this.grouping,
    required this.onTap,
  });

  final List<CategoryTotal> categories;
  final String currency;
  final NumberGrouping grouping;
  final ValueChanged<CategoryTotal> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final maxValue = categories
        .map((c) => c.total.abs())
        .fold<double>(0, (a, b) => math.max(a, b));
    final colors = _chartColors(t);
    return Column(
      children: [
        for (var i = 0; i < categories.length && i < 8; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PressableScale(
              onTap: () {
                AppHaptics.selection(context);
                onTap(categories[i]);
              },
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(categories[i].emoji, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            categories[i].label == categories[i].emoji
                                ? 'Category'
                                : categories[i].label,
                            style: AppTypeScale.body(context: context, fontSize: 14),
                          ),
                        ),
                        Text(
                          _fmt(categories[i].total, currency, grouping),
                          style: AppTypeScale.amount(context: context, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 8,
                        child: LinearProgressIndicator(
                          value: maxValue == 0
                              ? 0
                              : (categories[i].total.abs() / maxValue).clamp(0.0, 1.0),
                          backgroundColor: t.surfaceSunken,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors[i % colors.length],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${categories[i].lineCount} line${categories[i].lineCount == 1 ? '' : 's'} · tap for details',
                      style: AppTypeScale.body(
                        context: context,
                        fontSize: 12,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChartModeToggle extends StatelessWidget {
  const _ChartModeToggle({required this.showLineChart, required this.onChanged});
  final bool showLineChart;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppChip(
          label: 'Line',
          selected: showLineChart,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 8),
        AppChip(
          label: 'Bars',
          selected: !showLineChart,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _TimeChart extends StatelessWidget {
  const _TimeChart({
    required this.buckets,
    required this.currency,
    required this.grouping,
    required this.showLineChart,
  });

  final List<TimeBucket> buckets;
  final String currency;
  final NumberGrouping grouping;
  final bool showLineChart;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (buckets.isEmpty) {
      return Text(
        'No time data in this range.',
        style: AppTypeScale.body(context: context, color: t.textSecondary),
      );
    }
    final maxY = buckets
        .map((b) => b.total.abs())
        .fold<double>(0, (a, b) => math.max(a, b));
    final safeMaxY = maxY <= 0 ? 1.0 : maxY * 1.2;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
      child: SizedBox(
        height: 240,
        child: showLineChart
            ? LineChart(
                _lineData(context, safeMaxY),
                duration: AppMotion.resolve(context, AppMotion.slow),
                curve: AppMotion.easeOutCubic,
              )
            : BarChart(
                _barData(context, safeMaxY),
                duration: AppMotion.resolve(context, AppMotion.slow),
                curve: AppMotion.easeOutCubic,
              ),
      ),
    );
  }

  LineChartData _lineData(BuildContext context, double maxY) {
    final t = context.tokens;
    return LineChartData(
      minY: 0,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (_) => FlLine(color: t.outline, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: _titlesData(context, maxY),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => t.surfaceRaised,
          getTooltipItems: (spots) => spots
              .map(
                (spot) => LineTooltipItem(
                  _fmt(spot.y, currency, grouping),
                  AppTypeScale.body(context: context, color: t.textPrimary, fontSize: 12),
                ),
              )
              .toList(),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          isCurved: true,
          preventCurveOverShooting: true,
          color: t.accent,
          barWidth: 3,
          dotData: FlDotData(show: buckets.length <= 12),
          belowBarData: BarAreaData(
            show: true,
            color: t.accent.withValues(alpha: 0.12),
          ),
          spots: [
            for (var i = 0; i < buckets.length; i++)
              FlSpot(i.toDouble(), buckets[i].total < 0 ? 0 : buckets[i].total),
          ],
        ),
      ],
    );
  }

  BarChartData _barData(BuildContext context, double maxY) {
    final t = context.tokens;
    return BarChartData(
      minY: 0,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (_) => FlLine(color: t.outline, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: _titlesData(context, maxY),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => t.surfaceRaised,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            return BarTooltipItem(
              _fmt(rod.toY, currency, grouping),
              AppTypeScale.body(context: context, color: t.textPrimary, fontSize: 12),
            );
          },
        ),
      ),
      barGroups: [
        for (var i = 0; i < buckets.length; i++)
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: buckets[i].total < 0 ? 0 : buckets[i].total,
                color: t.accent,
                width: buckets.length > 20 ? 6 : 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          ),
      ],
    );
  }

  FlTitlesData _titlesData(BuildContext context, double maxY) {
    final t = context.tokens;
    final interval = buckets.length <= 8
        ? 1
        : (buckets.length / 6).ceil();
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 44,
          interval: maxY / 4,
          getTitlesWidget: (value, meta) {
            if (value == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                _compact(value),
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 10,
                  color: t.textSecondary,
                ),
              ),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: interval.toDouble(),
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= buckets.length) {
              return const SizedBox.shrink();
            }
            if (index % interval != 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                buckets[index].label,
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 10,
                  color: t.textSecondary,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FolderComparison extends StatelessWidget {
  const _FolderComparison({
    required this.folders,
    required this.currency,
    required this.grouping,
  });

  final List<FolderTotal> folders;
  final String currency;
  final NumberGrouping grouping;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final maxValue = folders
        .map((f) => f.total.abs())
        .fold<double>(0, (a, b) => math.max(a, b));
    final colors = _chartColors(t);

    return Column(
      children: [
        for (var i = 0; i < folders.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        folders[i].emoji ?? '📁',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          folders[i].name,
                          style: AppTypeScale.body(context: context, fontSize: 14),
                        ),
                      ),
                      Text(
                        _fmt(folders[i].total, currency, grouping),
                        style: AppTypeScale.amount(context: context, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 8,
                      child: LinearProgressIndicator(
                        value: maxValue == 0
                            ? 0
                            : (folders[i].total.abs() / maxValue).clamp(0.0, 1.0),
                        backgroundColor: t.surfaceSunken,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors[i % colors.length],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${folders[i].noteCount} note${folders[i].noteCount == 1 ? '' : 's'}',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 12,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

List<Color> _chartColors(AppDesignTokens t) => [
      t.accent,
      t.positive,
      t.warning,
      t.negative,
      t.textSecondary,
      t.accent.withValues(alpha: 0.55),
      t.warning.withValues(alpha: 0.75),
      t.positive.withValues(alpha: 0.6),
    ];

String _percent(double value, double total) {
  if (total <= 0) return '0%';
  final pct = (value / total * 100);
  if (pct >= 10) return '${pct.toStringAsFixed(0)}%';
  return '${pct.toStringAsFixed(1)}%';
}

String _compact(double value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 10000000) return '$sign${(abs / 10000000).toStringAsFixed(1)}Cr';
  if (abs >= 100000) return '$sign${(abs / 100000).toStringAsFixed(1)}L';
  if (abs >= 1000) return '$sign${(abs / 1000).toStringAsFixed(1)}k';
  if (abs == abs.roundToDouble()) return '$sign${abs.toStringAsFixed(0)}';
  return '$sign${abs.toStringAsFixed(1)}';
}

String _fmt(double value, String currency, NumberGrouping grouping) {
  return formatAmount(
    value,
    currencySymbol: currency,
    numberGrouping: grouping,
  );
}
