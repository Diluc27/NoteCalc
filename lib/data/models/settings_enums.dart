/// Shared settings enums used by the data layer, providers and UI.
///
/// Kept in a neutral file so DAOs can sort without importing a repository.
enum SortBy { updated, created, title }

enum SortDirection { asc, desc }

enum NumberGrouping { international, indian }

/// How long a locked note stays open after the app is backgrounded.
enum AutoLockDelay {
  immediately,
  thirtySeconds,
  twoMinutes;

  Duration get duration => switch (this) {
        AutoLockDelay.immediately => Duration.zero,
        AutoLockDelay.thirtySeconds => const Duration(seconds: 30),
        AutoLockDelay.twoMinutes => const Duration(minutes: 2),
      };
}
