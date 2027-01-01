# Notesy

An Android-first academic library built with Flutter. This checkout contains
the first development phase. Profiles, subject folders and preferences live in
SQLite. A fresh install has no sample records. AI Search and Inbox describe
future capabilities. Document ingestion is gated on Phase 1 validation.

<p>
  <img src="docs/welcome.png" width="260" alt="Create a device library">
  <img src="docs/home.png" width="260" alt="Home with four test subjects">
</p>

These images are Flutter widget renders using test data. Regenerate with
`flutter test tool/screenshots.dart` using Flutter 3.35.7.

## Run

Use Flutter 3.35.7 (Dart 3.9.2), a JDK 17 or 21, the Android SDK with platform
36 and build tools 35.0.0, and a device or emulator on Android 7+ (API 24+).
Run from the checkout root. Linux tests use libsqlite3.so.0.

```sh
flutter doctor -v
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter devices
flutter run
```

See the [Supabase guide](docs/AUTH.md) for setup and verification.
The default build works locally without a server. For optional Supabase email
authentication, enable the email provider in a development project. Create
`config/auth.local.json` under the checkout with the following fields, using
your project's public client configuration.

```json
{
  "SUPABASE_URL": "https://<project-ref>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "<public key beginning with sb_publishable_>"
}
```

```sh
flutter run --dart-define-from-file=config/auth.local.json
```

Dart defines are recoverable from the app. Never include a service role, private
API key or Gemini credentials. Supabase manages the session. With confirmation
enabled, confirm by email and return to sign in. Signing out returns to the
device profile. Account libraries remain local and separate. Uninstalling erases
them. Local profiles provide no device lock or encryption guarantee.

## Development map

- [Product requirements](PRD.md) and [technical design](TRD.md)
- [Database model](DATABASE_SCHEMA.md), [phase gates](DEVELOPMENT_PLAN.md)
  and [current verification](PROGRESS.md)
- `lib/main.dart` composes dependencies and rebuilds navigation on identity change.
- `lib/data/` contains authentication and SQLite persistence.
- `lib/library_controller.dart` coordinates library state.
- `lib/ui/` contains the design system, onboarding, navigation and subject views.

## Android acceptance checklist

1. Create a device profile in airplane mode. Add two subjects, reject a duplicate,
   search, edit a colour and name, change theme, force stop and relaunch.
2. Confirm the saved data, cancel a deletion and then confirm it. Check navigation
   at large font sizes and while the keyboard is visible.
3. With public Supabase configuration, register a test account, confirm email,
   test a failed login, sign in, create a different subject and restart. Sign out
   while on a nested route or trigger session expiry. Confirm isolation between
   the device profile and two accounts. Check offline and restored sessions.
4. Confirm no media or storage access is requested. Verify Android backup policy
   and the session storage threat model before distributing builds.
