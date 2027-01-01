# Delivery and test gates

Work through the phases in order. Keep the next phase gated on evidence for
the previous slice. Record passes, failures and unrun checks in PROGRESS.md.

1. **Foundation** — bootstrap Flutter Android, design tokens, usable Home,
   navigation, local profile, Supabase email auth and subject CRUD. Test validation,
   persistence after reopen, account separation, theme and navigation. Verify a
   configured account and Android launch before relying on platform integration.
2. **Documents** — picker, managed storage, Android shares, digest deduplication,
   viewer and organization. Test real cold/warm single and multiple shares,
   duplicate choices, invalid URIs, previews, moves, deletion and recovery.
3. **Automatic collection** — persisted tree grants, type and exclusion filters,
   progress, history and WorkManager. Test permission loss, pause, reboot and
   repeated scans on scoped storage with and without WhatsApp.
4. **Understanding** — FastAPI processing, extraction, OCR and Gemini. Check
   digital and scanned PDFs, Office files, multilingual handwriting, malformed
   inputs and low-confidence review against labelled fixtures.
5. **Cloud** — versioned migrations, RLS, private storage and optional sync.
   Exercise two-user isolation, token expiry, consent revocation, offline retries,
   conflicts and deletion of derived data. Auth wiring starts in Phase 1.
6. **Study** — indexing, local and semantic search, cited answers. Measure
   retrieval and citation accuracy. Test empty evidence and instruction injection.
7. **Release** — profile large collections on low-memory Android, audit security,
   accessibility, privacy disclosures, licensing and backups. Run regression and
   device matrix, then build and verify signed APK and AAB with external signing keys.
