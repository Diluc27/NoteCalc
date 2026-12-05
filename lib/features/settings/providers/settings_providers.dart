import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../data/providers/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';

export '../../../data/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

/// Version string from the platform bundle, e.g. "1.0.0 (1)".
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty
      ? info.version
      : '${info.version} (${info.buildNumber})';
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier([this._initial = ThemeMode.system]);
  final ThemeMode _initial;

  @override
  ThemeMode build() => _initial;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).setThemeMode(mode);
  }

  Future<void> setThemeMode(ThemeMode mode) => setMode(mode);
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class PureBlackDarkNotifier extends Notifier<bool> {
  PureBlackDarkNotifier([this._initial = false]);
  final bool _initial;

  @override
  bool build() => _initial;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setPureBlackDark(value);
  }

  Future<void> setPureBlackDark(bool value) => set(value);
  void toggle() => set(!state);
}

final pureBlackDarkProvider =
    NotifierProvider<PureBlackDarkNotifier, bool>(PureBlackDarkNotifier.new);

class SortByNotifier extends Notifier<SortBy> {
  SortByNotifier([this._initial = SortBy.updated]);
  final SortBy _initial;

  @override
  SortBy build() => _initial;

  Future<void> set(SortBy value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setSortBy(value);
  }

  Future<void> setSortBy(SortBy value) => set(value);
}

final sortByProvider = NotifierProvider<SortByNotifier, SortBy>(SortByNotifier.new);

class SortDirectionNotifier extends Notifier<SortDirection> {
  SortDirectionNotifier([this._initial = SortDirection.desc]);
  final SortDirection _initial;

  @override
  SortDirection build() => _initial;

  Future<void> set(SortDirection value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setSortDirection(value);
  }

  Future<void> setSortDirection(SortDirection value) => set(value);
}

final sortDirectionProvider =
    NotifierProvider<SortDirectionNotifier, SortDirection>(
        SortDirectionNotifier.new);

class DefaultFolderIdNotifier extends Notifier<int?> {
  DefaultFolderIdNotifier([this._initial]);
  final int? _initial;

  @override
  int? build() => _initial;

  Future<void> set(int? value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setDefaultFolderId(value);
  }

  Future<void> setDefaultFolderId(int? value) => set(value);
}

final defaultFolderIdProvider =
    NotifierProvider<DefaultFolderIdNotifier, int?>(DefaultFolderIdNotifier.new);

class CurrencySymbolNotifier extends Notifier<String> {
  CurrencySymbolNotifier([this._initial = '\$']);
  final String _initial;

  @override
  String build() => _initial;

  Future<void> set(String value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setCurrencySymbol(value);
  }

  Future<void> setCurrencySymbol(String value) => set(value);
}

final currencySymbolProvider =
    NotifierProvider<CurrencySymbolNotifier, String>(CurrencySymbolNotifier.new);

class NumberGroupingNotifier extends Notifier<NumberGrouping> {
  NumberGroupingNotifier([this._initial = NumberGrouping.international]);
  final NumberGrouping _initial;

  @override
  NumberGrouping build() => _initial;

  Future<void> set(NumberGrouping value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setNumberGrouping(value);
  }

  Future<void> setNumberGrouping(NumberGrouping value) => set(value);
}

final numberGroupingProvider =
    NotifierProvider<NumberGroupingNotifier, NumberGrouping>(
        NumberGroupingNotifier.new);

class HapticsEnabledNotifier extends Notifier<bool> {
  HapticsEnabledNotifier([this._initial = true]);
  final bool _initial;

  @override
  bool build() => _initial;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setHapticsEnabled(value);
  }

  Future<void> setHapticsEnabled(bool value) => set(value);
  void toggle() => set(!state);
}

final hapticsEnabledProvider =
    NotifierProvider<HapticsEnabledNotifier, bool>(HapticsEnabledNotifier.new);

class ReduceMotionOverrideNotifier extends Notifier<bool> {
  ReduceMotionOverrideNotifier([this._initial = false]);
  final bool _initial;

  @override
  bool build() => _initial;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setReduceMotionOverride(value);
  }

  Future<void> setReduceMotionOverride(bool value) => set(value);
  void toggle() => set(!state);
}

final reduceMotionOverrideProvider =
    NotifierProvider<ReduceMotionOverrideNotifier, bool>(
        ReduceMotionOverrideNotifier.new);

class AutoLockDelayNotifier extends Notifier<AutoLockDelay> {
  AutoLockDelayNotifier([this._initial = AutoLockDelay.thirtySeconds]);
  final AutoLockDelay _initial;

  @override
  AutoLockDelay build() => _initial;

  Future<void> set(AutoLockDelay value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setAutoLockDelay(value);
  }

  Future<void> setAutoLockDelay(AutoLockDelay value) => set(value);
}

final autoLockDelayProvider =
    NotifierProvider<AutoLockDelayNotifier, AutoLockDelay>(
        AutoLockDelayNotifier.new);
