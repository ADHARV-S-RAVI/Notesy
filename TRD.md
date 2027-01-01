# Notesy technical design

## Client boundary

Flutter and Material 3 on Android. Keep composition at the entry point, session
handling behind an authentication interface, view state in controllers, persistence
in repositories and platform-specific capabilities in Android adapters. SQLite
is authoritative for local navigation. Use a stable local namespace for device
use and the authenticated UUID for each account. Rebuild scoped state on identity
change. Local mode has no backend dependency. Supabase Auth uses the project URL
and publishable key supplied at build time. Never include privileged keys. A
cached session is not proof for a backend request. Verify JWT signature, issuer,
audience and expiry server-side. Require device security for local privacy.

## Planned ingestion path

- Android handles ACTION_SEND and ACTION_SEND_MULTIPLE on cold and warm launch.
  Validate schemes, MIME and signatures. Stream ContentResolver grants to private
  staging while hashing SHA-256. Bound file sizes, available disk, file count,
  decompressed size and processing time. Use generated blob names. Never trust a
  display name as a path. Persist a pending batch before notifying Flutter.
- Use ACTION_OPEN_DOCUMENT_TREE with persisted read permission for opt-in scans.
  Traverse via DocumentsContract, apply subtree exclusions before descent, use
  MediaStore only for accessible shared media. Track provider IDs and modification
  hints. WorkManager unique periodic work (minimum 15 minutes) observes preferences
  and backs off. Recheck consent and account at execution. Pause cancels scans.
- Serialize hash lookup and metadata updates by owner. Retain one blob per owner
  and digest, multiple logical records on demand. Atomic rename, a durable job
  journal and startup reconciliation handle process death. Page listings by
  timestamp plus ID. Cache thumbnails within a byte budget. Use FileProvider
  read grants for outbound shares. Clean up only after the last reference.
- Local OCR uses ML Kit for images and rasterized scanned pages. With explicit
  consent, FastAPI accepts bounded multipart input, extracts page text with
  PyMuPDF, slide or paragraph text with python-pptx/python-docx, and converts
  legacy Office files in an isolated worker without macros or network. Review
  PyMuPDF licensing before distribution. Validate Gemini structured output for
  subject, unit, topic, category, language, keywords, relevance and confidence.
  Start at 0.85 confidence pending calibration. Unknown subjects, conflicting
  evidence and invalid responses go to review. Manual edits win.

## Planned API and sync

Authenticated /v1 endpoints: POST /imports returns 202 and a job ID, GET
/imports/{id} returns state and retryability, PATCH /documents/{id} accepts
versioned edits, DELETE /documents/{id} schedules idempotent cleanup, POST
/search and /ask return ranked evidence. Derive owner from verified auth.
Use client operation IDs, bounded retries with jitter on transient errors,
structured error codes, rate limits and a resumable outbox. Check consent again
before upload. Sync changes by server revision. Surface conflicting manual edits,
and keep tombstones until deletion is acknowledged. Remove cached files, metadata,
chunks and remote objects. Keep provider retention terms visible.

## Planned grounded retrieval

Segment by heading within pages or slides, target 500 tokens with 60 overlap,
preserve offsets and page identity. Index Gemini document embeddings with model
version and matching dimensions. Embed queries in retrieval mode. Combine scoped
pgvector cosine ranking with keyword, subject, type and unit filters. Diversify
sources for comparisons. Treat retrieved text as untrusted data. Give Gemini only
authorized excerpts with opaque citation IDs. Validate references against the
retrieved set and abstain for weak evidence or invalid citations. Open citations
at the original page. Evaluate recall and unsupported claims against held-out
questions. Reindex on model changes without mixing vector spaces.
