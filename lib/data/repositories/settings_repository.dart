import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart';

import '../db/app_database.dart';
import '../models/settings_enums.dart';

export '../models/settings_enums.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const _kThemeMode = 'theme_mode';
  static const _kPureBlackDark = 'pure_black_dark';
  static const _kSortBy = 'sort_by';
  static const _kSortDirection = 'sort_direction';
  static const _kDefaultFolderId = 'default_folder_id';
  static const _kCurrencySymbol = 'currency_symbol';
  static const _kNumberGrouping = 'number_grouping';
  static const _kHapticsEnabled = 'haptics_enabled';
  static const _kReduceMotionOverride = 'reduce_motion_override';
  static const _kAutoLockDelay = 'auto_lock_delay';

  // ── Generic ────────────────────────────────────────────────────────────────

  Future<String?> getString(String key) async {
    final row = await (_db.select(_db.appSettings)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setString(String key, String value) async {
    await _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion(key: Value(key), value: Value(value)),
        );
  }

  Future<void> remove(String key) async {
    await (_db.delete(_db.appSettings)..where((t) => t.key.equals(key))).go();
  }

  // ── Theme ──────────────────────────────────────────────────────────────────

  Future<ThemeMode> getThemeMode() async {
    final v = await getString(_kThemeMode);
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode value) async {
    final v = switch (value) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await setString(_kThemeMode, v);
  }

  // ── Pure black dark ────────────────────────────────────────────────────────

  Future<bool> getPureBlackDark() async {
    final v = await getString(_kPureBlackDark);
    return v == 'true';
  }

  Future<void> setPureBlackDark(bool value) async {
    await setString(_kPureBlackDark, value.toString());
  }

  // ── Sort ───────────────────────────────────────────────────────────────────

  Future<SortBy> getSortBy() async {
    final v = await getString(_kSortBy);
    return SortBy.values.firstWhere(
      (e) => e.name == v,
      orElse: () => SortBy.updated,
    );
  }

  Future<void> setSortBy(SortBy value) async {
    await setString(_kSortBy, value.name);
  }

  Future<SortDirection> getSortDirection() async {
    final v = await getString(_kSortDirection);
    return SortDirection.values.firstWhere(
      (e) => e.name == v,
      orElse: () => SortDirection.desc,
    );
  }

  Future<void> setSortDirection(SortDirection value) async {
    await setString(_kSortDirection, value.name);
  }

  // ── Default folder ─────────────────────────────────────────────────────────

  Future<int?> getDefaultFolderId() async {
    final v = await getString(_kDefaultFolderId);
    if (v == null || v.isEmpty || v == 'null') return null;
    return int.tryParse(v);
  }

  Future<void> setDefaultFolderId(int? value) async {
    if (value == null) {
      await remove(_kDefaultFolderId);
    } else {
      await setString(_kDefaultFolderId, value.toString());
    }
  }

  // ── Currency ───────────────────────────────────────────────────────────────

  Future<String> getCurrencySymbol() async {
    return (await getString(_kCurrencySymbol)) ?? '\$';
  }

  Future<void> setCurrencySymbol(String value) async {
    await setString(_kCurrencySymbol, value);
  }

  // ── Number grouping ────────────────────────────────────────────────────────

  Future<NumberGrouping> getNumberGrouping() async {
    final v = await getString(_kNumberGrouping);
    return NumberGrouping.values.firstWhere(
      (e) => e.name == v,
      orElse: () => NumberGrouping.international,
    );
  }

  Future<void> setNumberGrouping(NumberGrouping value) async {
    await setString(_kNumberGrouping, value.name);
  }

  // ── Haptics ────────────────────────────────────────────────────────────────

  Future<bool> getHapticsEnabled() async {
    final v = await getString(_kHapticsEnabled);
    if (v == null) return true;
    return v == 'true';
  }

  Future<void> setHapticsEnabled(bool value) async {
    await setString(_kHapticsEnabled, value.toString());
  }

  // ── Reduce motion override ─────────────────────────────────────────────────

  Future<bool> getReduceMotionOverride() async {
    final v = await getString(_kReduceMotionOverride);
    if (v == null) return false;
    return v == 'true';
  }

  Future<void> setReduceMotionOverride(bool value) async {
    await setString(_kReduceMotionOverride, value.toString());
  }

  // ── Auto-lock ──────────────────────────────────────────────────────────────

  Future<AutoLockDelay> getAutoLockDelay() async {
    final v = await getString(_kAutoLockDelay);
    return AutoLockDelay.values.firstWhere(
      (e) => e.name == v,
      orElse: () => AutoLockDelay.thirtySeconds,
    );
  }

  Future<void> setAutoLockDelay(AutoLockDelay value) async {
    await setString(_kAutoLockDelay, value.name);
  }

  // ── Bulk load ──────────────────────────────────────────────────────────────

  Future<InitialSettings> loadAll() async {
    return InitialSettings(
      themeMode: await getThemeMode(),
      pureBlackDark: await getPureBlackDark(),
      sortBy: await getSortBy(),
      sortDirection: await getSortDirection(),
      defaultFolderId: await getDefaultFolderId(),
      currencySymbol: await getCurrencySymbol(),
      numberGrouping: await getNumberGrouping(),
      hapticsEnabled: await getHapticsEnabled(),
      reduceMotionOverride: await getReduceMotionOverride(),
      autoLockDelay: await getAutoLockDelay(),
    );
  }
}

class InitialSettings {
  const InitialSettings({
    required this.themeMode,
    required this.pureBlackDark,
    required this.sortBy,
    required this.sortDirection,
    required this.defaultFolderId,
    required this.currencySymbol,
    required this.numberGrouping,
    required this.hapticsEnabled,
    required this.reduceMotionOverride,
    required this.autoLockDelay,
  });

  final ThemeMode themeMode;
  final bool pureBlackDark;
  final SortBy sortBy;
  final SortDirection sortDirection;
  final int? defaultFolderId;
  final String currencySymbol;
  final NumberGrouping numberGrouping;
  final bool hapticsEnabled;
  final bool reduceMotionOverride;
  final AutoLockDelay autoLockDelay;
}
