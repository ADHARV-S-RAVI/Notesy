# Phase 1 authentication

## Use a Supabase development project on Android

1. Create or select a development project in Supabase. Under Authentication,
   enable the email provider, allow new users and choose whether email
   confirmation is required. Set the Site URL to a valid page for users to
   return to after clicking the confirmation link. The app supports manual
   return and sign-in after confirmation.
2. From the project's Connect dialog or API settings copy its HTTPS project
   URL and **publishable** key. Use the base URL without an auth path.
   Never use a database password, service role, secret API key or JWT signing
   secret here. Build constants can be recovered from an APK.
3. From the repository root, create the ignored file
   `config/auth.local.json`. Replace both placeholders locally.

   ```json
   {
     "SUPABASE_URL": "https://<project-ref>.supabase.co",
     "SUPABASE_PUBLISHABLE_KEY": "<project publishable key starting with sb_publishable_>"
   }
   ```

4. Run `flutter run --dart-define-from-file=config/auth.local.json` or
   `flutter build apk --debug --dart-define-from-file=config/auth.local.json`.
   Rebuild after edits. Ensure the Android device can reach the project over
   HTTPS. Both fields omitted selects local-only mode. Invalid or incomplete
   configuration leaves the local library available with a warning.
5. Choose **Sign in or register** at onboarding or in Settings. Register with
   an email you control and a unique password of at least eight characters.
   If confirmation is enabled, follow the email link, return and sign in.
   Check the account in Authentication → Users. With confirmation disabled
   sign-up should start a session immediately.
6. Create a subject, force-stop Notesy, reopen it and check the same account
   and subject. Sign out and confirm the account's subjects are hidden, including
   after relaunch. Verify an incorrect password gives a credential error and
   airplane mode gives a connection error. Reconnect, sign back in and confirm
   the original subject is still present.

Authentication uses Supabase Flutter's persisted session and local sign-out.
Device and account libraries are separate SQLite records on this installation.
There is no Notesy cloud schema or document upload in Phase 1. The session store
is SharedPreferences and the database uses Android app-private storage. Avoid
shared or untrusted devices. Clearing app data deletes the local library.

## Local service integration check on Linux

Run `bash tool/check_auth.sh` from the checkout after `flutter pub get` with
Docker, OpenSSL, curl and port 15499 available. This creates a temporary
PostgreSQL database and a **real** Supabase GoTrue service with automatic email
confirmation. Only the loopback port is published. The Dart test bridges the SDK
route prefix to standalone GoTrue, checks a per-run key and forwards actual
requests and responses. The script generates temporary credentials and isolates
the Linux preference store. It removes its containers and test data on exit.

The test signs up and signs out, rejects a wrong password, signs in, checks
the persisted account on disk, recreates the client, verifies the restored
identity with GoTrue, checks that sign-out clears storage, then disconnects
the transport and checks the connection error. This covers the SDK and app
adapter locally. It does not exercise hosted project settings, email delivery,
Android preferences, or the production HTTPS gateway.
