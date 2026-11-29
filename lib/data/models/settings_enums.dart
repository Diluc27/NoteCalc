/// Shared settings enums used by the data layer, providers and UI.
///
/// Kept in a neutral file so DAOs can sort without importing a repository.
enum SortBy { updated, created, title }

enum SortDirection { asc, desc }

enum NumberGrouping { international, indian }
