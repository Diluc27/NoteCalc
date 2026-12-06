# Releasing NoteCalc

This document covers signing, building, and publishing a release of NoteCalc
(`com.sm1th.notecalc`).

## 1. Create an upload keystore (one time)

Run this command from a safe working directory (PowerShell or any shell with
the JDK on PATH). It creates a keystore file you will keep for the lifetime of
the app on Google Play.

```powershell
keytool -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

You will be prompted for:

- a **keystore password** (store password)
- a **key password** (can be the same as the store password)
- your name/organization/location (used in the certificate)

**Store the keystore safely.** Keep `upload-keystore.jks` in a password manager
/ encrypted backup that is NOT in this repository and NOT on only one machine.
Recommended: an encrypted vault (for example 1Password, Bitwarden, or an
encrypted offline drive) plus one offline backup.

> **WARNING: Losing the keystore blocks future updates.** If you lose
> `upload-keystore.jks` (or forget its passwords/alias), you cannot sign an
> update with the same key. Google Play will reject updates signed with a
> different key. Recovery is only possible if you enrolled in Play App Signing
> and Google manages the app signing key; otherwise you would have to publish a
> new app with a new package name. Treat the keystore and its passwords as
> irreplaceable.

Never commit the keystore, passwords, or `key.properties` to git. The repo
`.gitignore` already ignores `*.jks`, `*.keystore`, and `key.properties`.

## 2. Configure `android/key.properties` (local, not committed)

Create `android/key.properties` on the machine that builds releases (this file
is gitignored):

```properties
storePassword=<your-keystore-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=../upload-keystore.jks
```

Notes:

- `storeFile` is resolved relative to the `android/app/` module directory.
  The example above expects the keystore at `android/upload-keystore.jks`.
  You can also use an absolute path to a location outside the repo.
- `android/key.properties` must never be committed.

## 3. Build the release

From the repository root (PowerShell 5.1, use `;` not `&&`):

```powershell
flutter pub get
flutter analyze
flutter test --timeout 120s
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

Outputs:

- Split APKs: `build/app/outputs/flutter-apk/app-*-release.apk`
- App bundle (Play upload): `build/app/outputs/bundle/release/app-release.aab`

`android/app/build.gradle.kts` enables R8 minification and resource shrinking
for release builds and reads signing config from `android/key.properties` when
present. If `key.properties` is missing, the release build falls back to debug
signing so local `flutter run --release` still works; Play uploads must use the
real upload keystore.

## 4. Versioning

- Bump `version:` in `pubspec.yaml` (`name: x.y.z+buildNumber`).
- Add a matching entry to `CHANGELOG.md`.
- Commit, merge to master, then tag: `git tag vX.Y.Z`.

## 5. Pre-release checklist

- `flutter analyze` reports zero issues.
- `flutter test --timeout 120s` passes.
- Release APK and AAB build successfully.
- Install the new build over an older one on a real device and confirm existing
  notes survive (required after schema/data changes).
- Dark and light checked at large text size; airplane-mode first launch works.
- Every Settings row does something.
- No failing CI job.
