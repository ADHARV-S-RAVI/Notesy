# Phase 1 validation

## Scope

Notesy has a local profile, personalized Home, five navigation destinations,
subject creation, search, editing, confirmed removal, theme settings, SQLite
storage and optional Supabase email authentication. Inbox and AI Search explain
their availability. They perform no document processing. Phase 2 has not started.

## Android build

**Debug APK generated** at `build/app/outputs/flutter-apk/app-debug.apk`
relative to the repository root. It is a local-only build without hosted
Supabase configuration. It is debug-signed and unsuitable for distribution.

- `flutter build apk --debug --no-pub` succeeded, including a second incremental build.
- Size 146,486,713 bytes. SHA-256 `537f5376107279a1a2b29bfa331a4155fec035fe43b590bd22a2f15438034c3c`.
- `apksigner verify -v` passed with one signer, APK signature scheme v2.
- `aapt dump badging` confirmed package `app.notesy.notesy`, version 0.1.0+1,
  activity `app.notesy.notesy.MainActivity`, minimum API 24, compile and target
  API 36, and arm64-v8a, armeabi-v7a and x86_64 native libraries.

### Build diagnosis

The prior HTTP 403 affected
`io.flutter:flutter_embedding_debug:1.0.0-035316565ad77281a75305515e4682e6c4c6f7ca`.
The engine matches Flutter 3.35.7. The POM now returns HTTP 200, and Gradle
retrieved the POM and JAR from `storage.googleapis.com/download.flutter.io`.
Misses for the same artifact at Google Maven and Maven Central are normal.
No repository mirror or dependency version change was needed.

The first new build failed while the Android plugin tried to write
`/home/agent/.android` on a read-only filesystem. Cloud activation now sets
ANDROID_USER_HOME, ANDROID_AVD_HOME and the Java user home under the writable
SDK home. Run `source /workspace/sdk/activate.sh` in this cloud workspace
before using Flutter. The build used Dart 3.9.2, JDK 21, Gradle 8.12, Android
Gradle plugin 8.9.1, Kotlin 2.1.0, Android platform 36, build tools 35.0.0,
NDK 27.0.12077973 and CMake 3.22.1. Flutter's automatic migration replaced
the old API 23 minimum with flutter.minSdkVersion (24). Android 6 is no
longer listed as supported.

## Automated results

- `flutter analyze --no-pub` passed with no issues.
- `flutter test --no-pub -r expanded` passed all 12 tests.
  - Five SQLite tests use real files and native SQLite on Linux. They cover
    schema version and integrity, defaults, persistence on reopen, owner
    isolation, CRUD, duplicate normalization, invalid changes, preservation
    after failed edits and deletion after reopen.
  - Four widget tests cover onboarding, all five tabs, the full subject
    lifecycle, search, clearing filters, duplicate feedback, deletion
    cancellation, dark theme, long strings, 200% text scaling, 320×568,
    720×360 and 1024×768 layouts and a closed-database retry state.
  - Three configuration and error tests cover local-only startup, malformed
    account settings and safe error messages.
- Reviewed Flutter renders of all five tabs in dark mode at 320×600 and
  a larger-text Home. Added space for wrapped navigation labels, reserved
  additional lines for input errors, let the brand shrink and removed the
  decorative illustration when competing with large text. Added clear-search.

## Supabase

`bash tool/check_auth.sh` passed its separate Linux integration test using
a disposable PostgreSQL 16 database and actual Supabase GoTrue v2.177.0.
It exercised initialization, sign-up, logout, wrong-password rejection,
password login, on-disk session persistence, identity lookup after SDK
reinitialization, logout persistence and a disconnected endpoint. Invalid
credentials and connection failures now have distinct messages. No test
passwords, API keys or session tokens are committed.

No hosted Supabase URL or publishable key was configured. Auto-confirm was
enabled only on the disposable service. Hosted email delivery, confirmation
links, hosted project policy and Android-side account session persistence
remain unverified. See [the configuration guide](docs/AUTH.md).
