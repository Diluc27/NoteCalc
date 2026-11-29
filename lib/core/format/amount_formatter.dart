import 'package:intl/intl.dart';

import '../../data/repositories/settings_repository.dart';

/// Number grouping styles supported by NoteCalc.
export '../../data/repositories/settings_repository.dart' show NumberGrouping;

/// Formats a numeric amount for display using the configured currency symbol
/// and grouping style.
///
/// Uses the `intl` package so Indian grouping (1,23,456.78) and international
/// grouping (123,456.78) are both correct. Very large totals are abbreviated to
/// avoid overflow.
String formatAmount(
  num value, {
  String? currencySymbol,
  String? currency,
  String? symbol,
  NumberGrouping? numberGrouping,
  NumberGrouping? grouping,
  NumberGrouping? numberGroupingStyle,
  int? decimalDigits,
  int? decimals,
  bool compact = false,
  bool abbreviate = false,
}) {
  final sym = currencySymbol ?? currency ?? symbol ?? r'$';
  final grp = numberGrouping ?? grouping ?? numberGroupingStyle ??
      NumberGrouping.international;
  final dd = decimals ?? decimalDigits ?? 2;

  final locale = grp == NumberGrouping.indian ? 'en_IN' : 'en_US';

  // Abbreviate very large totals to avoid overflow.
  final shouldCompact = compact ||
      abbreviate ||
      value.abs() >= 1000000;
  if (shouldCompact) {
    final fmt = NumberFormat.compactCurrency(
      locale: locale,
      symbol: sym,
      decimalDigits: dd,
    );
    return fmt.format(value);
  }

  final fmt = NumberFormat.currency(
    locale: locale,
    symbol: sym,
    decimalDigits: dd,
  );
  return fmt.format(value);
}

/// Alias kept for callers that prefer a "money" wording.
String formatMoney(
  num value, {
  String? currencySymbol,
  String? currency,
  String? symbol,
  NumberGrouping? numberGrouping,
  NumberGrouping? grouping,
  NumberGrouping? numberGroupingStyle,
  int? decimalDigits,
  int? decimals,
  bool compact = false,
  bool abbreviate = false,
}) =>
    formatAmount(
      value,
      currencySymbol: currencySymbol,
      currency: currency,
      symbol: symbol,
      numberGrouping: numberGrouping,
      grouping: grouping,
      numberGroupingStyle: numberGroupingStyle,
      decimalDigits: decimalDigits,
      decimals: decimals,
      compact: compact,
      abbreviate: abbreviate,
    );

/// Alias kept for callers that prefer a "currency" wording.
String formatCurrency(
  num value, {
  String? currencySymbol,
  String? currency,
  String? symbol,
  NumberGrouping? numberGrouping,
  NumberGrouping? grouping,
  NumberGrouping? numberGroupingStyle,
  int? decimalDigits,
  int? decimals,
  bool compact = false,
  bool abbreviate = false,
}) =>
    formatAmount(
      value,
      currencySymbol: currencySymbol,
      currency: currency,
      symbol: symbol,
      numberGrouping: numberGrouping,
      grouping: grouping,
      numberGroupingStyle: numberGroupingStyle,
      decimalDigits: decimalDigits,
      decimals: decimals,
      compact: compact,
      abbreviate: abbreviate,
    );
