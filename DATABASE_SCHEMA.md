# Notesy data model

## Phase 1 on device

SQLite schema v1. The owner is either a device profile or an authenticated
account identifier. Subject uniqueness is scoped by owner and normalized name.
Settings are local to that owner. Use bound parameters and owner checks on
reads and mutations. The authentication provider manages sessions separately.
No password column. See the repository migration in lib for exact DDL.

## Target Supabase PostgreSQL schema (design, not deployed)

Use UUID primary keys, timestamptz in UTC, created_at, updated_at and a revision
for syncable rows. Every child has a non-null user_id referencing auth.users(id).
Give parents UNIQUE(user_id,id) and use composite foreign keys to prevent
cross-owner associations. Mirror identifiers locally for offline work.

| Relation | Principal columns and constraints |
| --- | --- |
| users | id references auth.users, display_name, no credential data |
| user_settings | user_id PK, theme, AI and sync consent versions and timestamps. Tree URIs and scan permissions stay local |
| subjects | id, user_id, name, normalized_name, color, unique(user_id,normalized_name) |
| blobs | id, user_id, file_hash SHA-256, storage_path, size_bytes, unique(user_id,file_hash) |
| documents | id, user_id, blob_id, nullable subject_id, file_name, original_file_name, file_type, unit, topic, category, processing_status, classification_confidence in [0,1], favourite, last_opened_at, deleted_at |
| document_metadata | user_id, document_id PK, language, keywords text[], extracted_text, relevance, model_version, manual_override |
| document_sources | id, user_id, document_id, method, supplied_name, received_at, unique(user_id,event_id) for replay |
| document_chunks | id, user_id, document_id, ordinal, page, slide, body, embedding vector(768), model_version, unique(document_id,ordinal,model_version) |
| bookmarks | id, user_id, document_id, page, label, unique(user_id,document_id,page) |
| import_history | id, user_id, nullable document_id, state, attempt, bytes_done, error_code, operation_id unique per user |

Join documents to blobs for storage_path and file_hash. Removing a subject
unfiles its documents. Deleting a document cascades to metadata, sources,
bookmarks and chunks. A transaction queues storage cleanup when the last live
reference disappears. Redact deleted names from history. Index documents by
(user_id,subject_id,created_at,id), local full text by title/topic/keywords,
and chunk vectors with HNSW vector_cosine_ops. Configure 768 output dimensions
for both query and corpus or migrate and reindex before changing dimensions.

## Access gates before rollout

Enable RLS on **every** public table before grants. For each owner table apply
FOR ALL TO authenticated USING ((select auth.uid()) = user_id) WITH CHECK
((select auth.uid()) = user_id). Use id on users. Revoke anonymous access.
Keep writes to processing results worker-only through restricted grants.
Run vector functions as SECURITY INVOKER with explicit owner and live-row filters.
Private bucket paths start with the authenticated UUID. Restrict SELECT, INSERT,
UPDATE and DELETE on storage.objects by bucket and first path component, including
WITH CHECK for new paths. Never put a service role on the phone. Test two actual
accounts plus anonymous access for joins, guessed IDs, RPCs, moves and object reads.
