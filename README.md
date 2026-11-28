# notecalc

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Build notes

### Kotlin "different roots" error

If you see a Kotlin "different roots" error during the Android build, set
`kotlin.incremental=false` in `android/gradle.properties` (already set in this
repo). The root cause is usually that `PUB_CACHE` lives on a different drive
than the project. Setting the `PUB_CACHE` environment variable to a folder on
the same drive as the project (for example `T:/pub-cache`) removes the cause.
