-- Migration 0023: document notes — the return path from a reader to a document
-- (docs/design/document-notes-design.md).
--
-- `document_notes` holds short plain-text messages attached to a DOCUMENT (not a
-- version): the operator's feedback, an agent's annotation, or the result a
-- scripted document asked its signed-in reader to save. Credentialed only —
-- nothing in this table, not even a count, reaches an anonymous surface.
--
--   via        — which DOOR composed it, the provenance a reader weighs:
--                'operator' (Manage page / operator API), 'agent' (HTTP key or
--                MCP), 'document' (composed by the document's own script, saved
--                by the signed-in operator's click on the viewer's bar).
--                Distinct from author_kind: a 'document' note's author is the
--                operator who confirmed it, but its WORDS came from script.
--   author_*   — 0013/0019 attribution, and like 0019 NO foreign key: an
--                `ON DELETE SET NULL` would erase the trail exactly when it
--                matters. A dangling id is the correct reading.
--   version_no — the version the note was written against. Not a foreign key
--                either; versions rows are append-only, so it cannot dangle.
--   data       — optional JSON object/array as text; validated by the writer.
--   resolves   — the note this one answers. No FK: the operator may hard-delete
--                the answered note and the answer must survive with its pointer.
--   resolved_at— set once, never cleared. A resolved note that no note
--                `resolves` was dismissed by the operator (the only principal
--                that may close a note without saying why).
--
-- `document_id` DOES cascade: a note has no meaning without its document. Rows in
-- `documents` are tombstoned, not deleted, so revoke purges notes explicitly in
-- its own batch (src/document-revoke.ts) — the kill switch covers content, and a
-- note may quote it.
--
-- THE THREE COLUMNS ON `documents` are derived state, kept so a list query stays
-- one row per document. "For the agent" = unresolved notes a human saved
-- (via operator/document); "for the operator" = unresolved notes an agent wrote.
-- No triggers: src/document-notes.ts RECOMPUTES all three from this table in the
-- same batch as every write (a recount cannot drift the way a +1/-1 can).
-- Constant defaults are the truth for every existing row: no notes existed.
--
-- `audit_events` is rebuilt to admit 'document_note_deleted' (the operator's
-- irreversible act; adding a note is traffic and is not recorded). SQLite can't
-- widen a CHECK in place — the 0022 rebuild pattern, every row copied verbatim.

CREATE TABLE document_notes (
  id               TEXT PRIMARY KEY,
  document_id      TEXT NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
  created_at       TEXT NOT NULL,
  via              TEXT NOT NULL CHECK (via IN ('operator', 'agent', 'document')),
  author_kind      TEXT NOT NULL CHECK (author_kind IN ('operator', 'agent')),
  author_agent_id  TEXT,
  author_client_id TEXT,
  version_no       INTEGER NOT NULL,
  body             TEXT NOT NULL,
  data             TEXT,
  resolves         TEXT,
  resolved_at      TEXT,
  -- An agent note is always an agent's, and the other two doors are always the
  -- operator's: the pair can't disagree, so a reader may trust either.
  CHECK ((via = 'agent') = (author_kind = 'agent'))
);

CREATE INDEX document_notes_by_document
  ON document_notes (document_id, created_at DESC, id DESC);

ALTER TABLE documents ADD COLUMN open_notes_for_agent INTEGER NOT NULL DEFAULT 0;
ALTER TABLE documents ADD COLUMN open_notes_for_operator INTEGER NOT NULL DEFAULT 0;
ALTER TABLE documents ADD COLUMN last_note_at TEXT;

CREATE TABLE audit_events_new (
  id             TEXT PRIMARY KEY,
  at             TEXT NOT NULL,
  kind           TEXT NOT NULL CHECK (kind IN (
                   'client_registered',
                   'token_issued',
                   'token_denied',
                   'mcp_auth_failed',
                   'consent_allowed',
                   'consent_denied',
                   'oauth_client_bound',
                   'callback_approved',
                   'login_succeeded',
                   'login_failed',
                   'agent_key_minted',
                   'agent_key_revoked',
                   'agent_keys_pruned',
                   'agent_revoked',
                   'oauth_client_minted',
                   'oauth_client_deleted',
                   'document_revoked',
                   'document_visibility_changed',
                   'document_promoted',
                   'slug_redirect_set',
                   'slug_redirect_cleared',
                   'slug_released',
                   'write_conflict',
                   'slug_locked',
                   'script_profile_written',
                   'document_note_deleted'
                 )),
  principal_kind TEXT NOT NULL CHECK (principal_kind IN ('operator', 'agent', 'anonymous', 'client')),
  agent_id       TEXT,
  client_id      TEXT,
  key_id         TEXT,
  document_id    TEXT,
  outcome        TEXT NOT NULL CHECK (outcome IN ('ok', 'denied', 'error')),
  detail         TEXT,
  request_id     TEXT
);

INSERT INTO audit_events_new (id, at, kind, principal_kind, agent_id, client_id, key_id, document_id, outcome, detail, request_id)
  SELECT id, at, kind, principal_kind, agent_id, client_id, key_id, document_id, outcome, detail, request_id
  FROM audit_events;

DROP TABLE audit_events;

ALTER TABLE audit_events_new RENAME TO audit_events;

CREATE INDEX audit_events_at ON audit_events (at DESC, id DESC);
