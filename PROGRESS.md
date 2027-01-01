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

- `flutter build apk --debug --no-pub` succeeded, including a rebuild after the startup theme fix.
- Size 146,486,713 bytes. SHA-256 `eef2433fa336c89441be6077dc611832c02aac62b74d75d3b0f8d0da2e6eb495`.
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
- `flutter test --no-pub -r expanded` passed all 13 tests.
  - Five SQLite tests use real files and native SQLite on Linux. They cover
    schema version and integrity, defaults, persistence on reopen, owner
    isolation, CRUD, duplicate normalization, invalid changes, preservation
    after failed edits and deletion after reopen.
  - Five widget tests cover onboarding, all five tabs, the full subject
    lifecycle, search, clearing filters, duplicate feedback, deletion
    cancellation, dark theme on the first Home frame, long strings, 200% text scaling, 320×568,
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

## Android device checks

Installed the verified debug APK with ADB on an Android 9 (API 28) x86_64
emulator at 360×720. Checks through duplicate prevention used the first build.
The update and deletion checks used the rebuilt APK above. These [Android screenshots](docs/android/) came from
the running APK. The device profile and subject were created through the UI.

| Check | Observed result |
| --- | --- |
| First run | Created a profile. [Home](docs/android/home.png) showed zero subjects and [Subjects](docs/android/subjects.png) offered the add button. See the input timeout below. |
| Navigation | Opened Home, Subjects, [AI Search](docs/android/ai-search.png), [Inbox](docs/android/inbox.png) and Settings. Each showed the expected page and selected tab. |
| Create and edit | Added [Math](docs/android/created.png), opened it, renamed it to [Maths](docs/android/edited.png) and saw the new name on the detail page. |
| Search | Entering `z` showed [no matches](docs/android/no-results.png). Cleared the field and entered `ath` to find [Maths](docs/android/match.png). |
| Theme | Selected [Light](docs/android/light.png), then [Dark](docs/android/dark.png). The Settings selection and colors changed. Home also adopted the dark palette. |
| Persistence | [Before stopping](docs/android/before-stop.png), Home had one subject. Ran `adb shell am force-stop app.notesy.notesy`, verified the PID was gone and relaunched MainActivity. [Home in the new process](docs/android/after-restart.png) restored the profile, Maths and Dark. |
| On-device SQLite | Queried `databases/notesy.db` with Android sqlite3 in query-only mode after restart. Integrity check returned `ok`, schema version was 1, the profile used `dark`, and the one subject had name `Maths` and normalized name `maths`. |
| Duplicate prevention | Tried adding `maths` while `Maths` existed. [Inline feedback](docs/android/duplicate.png) explained the conflict. The same query returned one unchanged subject and a clean integrity check. |
| In-place update | Installed the rebuilt APK from `69244f7` with `adb install -r -t`. The [first captured Home](docs/android/after-update.png) showed Maths in dark mode, with the same data on disk. |
| Delete on the rebuilt APK | Opened Maths from Home and [confirmed removal](docs/android/confirm-delete.png). [Home](docs/android/deleted.png) showed zero subjects and the add button. SQLite returned zero subjects, the dark profile and integrity result `ok`. |

### Startup and remaining checks

The first APK (SHA-256 `537f5376107279a1a2b29bfa331a4155fec035fe43b590bd22a2f15438034c3c`)
briefly drew Home in light mode before applying the saved dark preference.
A regression test failed on the first Home frame with light instead of dark.
Starting a fresh MaterialApp when loading completes now applies the preference
on that frame and retains animated changes in Settings. The new test passed.
The loading indicator still follows the system theme while preferences load.

This emulator used software CPU emulation without KVM. Android logged launch
timeouts and reported 128 seconds to first display on the initial launch and
65 seconds on the force-stop restart. The updated build took 118 seconds.
During onboarding Android reported one
input-dispatch ANR. Selecting Wait allowed the same process to continue.
No further Notesy ANRs or Flutter exceptions appeared in the captured logs.
The captured main thread was in Android's message loop. System UI and Dialer
also timed out on this emulator. The cause remains unresolved. Repeat cold
launch and rapid keyboard input on an accelerated emulator or a physical
device before signing off on responsiveness.

Phase 2 remains on hold. Hosted Supabase and Android account checks still
need a development project as described above.
