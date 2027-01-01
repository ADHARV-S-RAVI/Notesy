# Notesy product requirements

## Outcome

A student can retrieve the right lecture notes weeks after receiving a poorly named
attachment, without remembering which chat it came from. Organize originals by
academic meaning. Preserve a usable personal library offline even when the student
declines cloud processing.

## Core journeys and acceptance criteria

1. **Start a library.** Choose a local profile or authenticate by email. See a
   personalized Home with real document and subject totals, quick subject access,
   recent additions, recently opened items and favourites. Create, edit and remove
   subjects. Prevent ambiguous duplicates. A restart preserves changes. Sign-out
   hides account data. Never silently merge a guest and account library.
2. **Collect intentionally.** Pick files or share one or several from WhatsApp.
   Copy readable PDFs, images, PPT/PPTX and DOC/DOCX before temporary grants expire.
   Report failures independently. Save the original name and available provenance,
   never infer the sender. Match exact bytes even after renames, explain a match,
   retain additional source history and allow an explicit extra copy.
3. **Collect automatically.** After explaining scope, let the student choose
   Android/media/com.whatsapp/WhatsApp/Media or another available tree. Include
   Documents, Images and optionally Sent. Preview scope and filter by format and
   excluded subtree. Show last scan, progress and history. Pause, revoke and
   recover from lost permission. The OS can delay periodic scans. No promise of
   instant delivery. Sharing remains available when folders are inaccessible.
4. **Understand.** Inbox tracks importing, extracting, analysing, classified,
   needs review and failed. Preserve manual corrections. A scanned lecture about
   classification algorithms should become Machine Learning → Unit 3 → Classification
   Algorithms when supported by evidence. Missing evidence, unrelated content or
   uncertainty requires confirmation. Never discard originals based on AI output.
5. **Study.** Browse by subject, unit or topic with thumbnails, recent additions
   and scoped search. Open a PDF or image, zoom, toggle full screen, bookmark,
   favourite, share, rename, inspect and move. Search names, subjects, topics and
   keywords locally. Surface Office formats through compatible viewers.
6. **Sync optionally.** Show storage, account, theme, processing preference, consent
   scope and sync status in Settings. Explain which files or text leave the phone,
   the recipient and purpose before transmission. Allow separate cloud storage
   and AI choices. Provide export via sharing and deletion including derived data.
7. **Ask with evidence.** AI Search finds related notes by meaning. Support
   summaries, comparisons, previous papers and practice questions. Cite document
   and page or slide for supported claims. Label generated practice material,
   keep general knowledge separate and admit when the library lacks an answer.

## Quality and boundaries

Android first, Material 3, scalable text, accessible labels, dark theme, responsive
cards and clear empty, offline, loading and error states. No sample records in
production. Keep the UI responsive during large batches and recover interrupted
jobs. Test on actual scoped-storage devices with revoked grants, low space,
duplicate shares, airplane mode and account switches. Track import completion,
time to first result, classification corrections and citation correctness on
consented evaluation fixtures. Never log personal document text or chat data.
No chat access, private WhatsApp databases, permission bypasses or public buckets.
