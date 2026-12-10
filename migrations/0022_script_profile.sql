-- Migration 0022: per-version script profile (QL-871 PR 3).
--
-- `versions.script_profile` records which sanitizer allowlist produced the
-- version's render H:
--   'static'   — the scriptless allowlist (`sanitize()`, stamp `ammonia-v…`)
--                every version has always been written under.
--   'scripted' — the `sanitize_scripted()` allowlist (inline <script> + six
--                interactive elements, stamp `ammonia-scripted-v…`).
--
-- PER VERSION, like `source_format` (0003): a document's history may mix both,
-- and the render rule (PR 4a) derives the sandbox/CSP from the SERVED version's
-- profile. NOT NULL with a constant DEFAULT 'static', so every existing row is
-- truthfully static (no scripted allowlist existed before this migration) and
-- the CHECK pins the two legal values.
--
-- INERT ON ITS OWN. Nothing in this release can select 'scripted' (the operator
-- write door lands in PR 4a, agent doors in PR 4b), and no render surface runs
-- script yet — every version still renders under `default-src 'none'`.
--
-- The column also joins `updateDocumentCore`'s identical-write collapse key
-- (src/document-write.ts): changing a document's profile is a content write.
--
-- `audit_events` is rebuilt to admit one new kind, 'script_profile_written'
-- (src/audit.ts): a CHECK constraint can't be altered in place in SQLite, so the
-- table is recreated with the widened list, every row copied verbatim, and the
-- (at DESC, id DESC) index restored — the 0021 rebuild pattern. The ledger stays
-- append-only: the copy preserves ids, stamps and payloads exactly.

ALTER TABLE versions ADD COLUMN script_profile TEXT NOT NULL DEFAULT 'static'
  CHECK (script_profile IN ('static', 'scripted'));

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
                   'script_profile_written'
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
