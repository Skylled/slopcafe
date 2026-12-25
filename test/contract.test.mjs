// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/contract.ts — the Zod source of truth for the API contract
// (Phase 1 of docs/design/api-contract-design.md). Pure-schema tests in the same
// Node-strip-types harness as the other test/*.test.mjs files. contract.ts is a
// leaf module (only runtime dep: zod), so it imports cleanly here.
//
// Three jobs:
//   1. Schema fidelity — representative valid objects parse; malformed ones
//      (wrong nullability, missing field) are rejected.
//   2. Error-code vocabulary — the enum is exactly the documented set.
//   3. Drift net — every error code LITERALLY emitted anywhere in src/ is a
//      member of ErrorCodeSchema (catches the un-typed `Response.json({error})`
//      paths that jsonError/operatorError typing can't reach).

import { readdirSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import {
  CreatePublishCredentialResponseSchema,
  DeleteOAuthClientResponseSchema,
  DocumentLinksOkSchema,
  DocumentDiffResponseSchema,
  DocumentLinksResponseSchema,
  DocumentListingSchema,
  ErrorBodySchema,
  McpReadDocumentResponseSchema,
  McpSearchDocumentsResponseSchema,
  McpViewDocumentResponseSchema,
  PackDocumentSchema,
  PackOmittedSchema,
  PackResponseSchema,
  ErrorCodeSchema,
  HealthzResponseSchema,
  ListDocumentsResponseSchema,
  ListVersionsOkSchema,
  OutboundLinkSchema,
  ReadSourceOkSchema,
  ReadSourceResponseSchema,
  RevokeOkSchema,
  RevokeResponseSchema,
  SearchDocumentsResponseSchema,
  SearchHitSchema,
  VersionListingSchema,
  WriteOkSchema,
  WriteResponseSchema,
} from "../src/contract.ts";

let fails = 0;

function check(label, cond) {
  console.log(`${cond ? "ok  " : "FAIL"} ${label}`);
  if (!cond) fails++;
}

function parses(label, schema, value) {
  const r = schema.safeParse(value);
  if (!r.success) {
    console.log(`FAIL ${label}`);
    console.log(`  zod: ${JSON.stringify(r.error.issues?.[0] ?? r.error)}`);
    fails++;
  } else {
    console.log(`ok   ${label}`);
  }
}

function rejects(label, schema, value) {
  check(label, schema.safeParse(value).success === false);
}

// ----- representative fixtures ----------------------------------------------

const listing = {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  current_ver: 3,
  created_at: "2026-06-04T00:00:00.000Z",
  // The migration-0017 pair, in their most informative arrangement: this doc's
  // last change (a retag at 09:00) is LATER than its current version's write
  // (06-04), which is the state only a document-level `updated_at` can express.
  updated_at: "2026-07-01T09:00:00.000Z",
  current_version_at: "2026-06-04T00:00:00.000Z",
  created_by_id: "agent-uuid",
  created_by_name: "my-app",
  created_by_kind: "agent",
  // Issue #58: deliberately DIVERGENT from created_by_kind above — this doc was
  // BORN via an agent (created_by_kind "agent") but its current version was
  // last written by the operator, which is exactly the "created_by is stale as
  // a trust signal" case the field pair exists to fix.
  current_author_kind: "operator",
  current_author_id: null,
  current_author_name: null,
  // Issue #63: an OPERATOR-written current version has no OAuth client either —
  // the two nulls travel together on this fixture on purpose. The non-null case
  // is exercised on versionRow below.
  current_author_client_id: null,
  current_size: 2048,
  current_source_sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  // Migration 0023: two notes waiting for an agent, none for the operator.
  open_notes_for_agent: 2,
  open_notes_for_operator: 0,
  last_note_at: "2026-06-03T09:00:00.000Z",
  revoked_at: null,
  title: "My document",
  description: null,
  tags: ["metrics", "q2"],
  slug: "north-island-report",
  status: "active",
  superseded_by: null,
  visibility: "public",
  // Migration 0018 / issue #43. This fixture is a PUBLIC doc mid-divergence:
  // current_ver is 3, but the operator has only promoted v2, so the open web
  // still serves v2's bytes and hash. That gap is the whole point of the field
  // pair — a codegen'd client that types these as non-null, or that assumes
  // published_ver === current_ver, breaks on exactly this row.
  published_ver: 2,
  published_source_sha256: "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
  // QL-871 PR 3 / migration 0022: per-version profiles of both pointers. This
  // fixture is mixed on purpose — a scripted draft (v3) staged above a static
  // published v2 — the state a reviewer must be able to see in a listing row.
  current_script_profile: "scripted",
  published_script_profile: "static",
};

// A revoked doc — the null-bearing variant that a sloppy schema would wrongly
// type as non-null (the #1 codegen footgun this test guards).
const revokedListing = {
  ...listing,
  current_ver: null,
  current_size: null,
  current_source_sha256: null,
  // The version join misses on a revoked doc, so `current_version_at` goes null
  // with its siblings — while `updated_at` stays a string and records the revoke
  // itself (that's how a change feed learns the document died).
  current_version_at: null,
  // Same join miss nulls the current-version-writer trio (issue #58) — unlike
  // created_by_kind, which lives on `documents` and survives revoke untouched.
  current_author_kind: null,
  current_author_id: null,
  current_author_name: null,
  // The same join miss nulls the client attribution (issue #63).
  current_author_client_id: null,
  updated_at: "2026-06-04T01:00:00.000Z",
  revoked_at: "2026-06-04T01:00:00.000Z",
  title: null,
  slug: null,
  // Revoke nulls `published_ver` alongside `current_ver` (revokeDocumentCore),
  // so a dead document keeps no resolvable pointer at purged R2 bytes.
  published_ver: null,
  published_source_sha256: null,
  // No published pointer → no published profile. (A revoked row still has
  // version ROWS — revoke purges R2 bytes, not `versions` — but this fixture
  // pins that both profile fields are nullable, the codegen footgun.)
  current_script_profile: null,
  published_script_profile: null,
  // Revoke purges notes and zeroes the counters in the same batch.
  open_notes_for_agent: 0,
  open_notes_for_operator: 0,
  last_note_at: null,
};

const hit = { ...listing, score: 1.5, matched_field: "title", snippet: "[My] document" };
// QL-871 PR 3: the profile fields are an enum, not free text.
rejects("DocumentListing: current_script_profile must be the enum", DocumentListingSchema, {
  ...listing,
  current_script_profile: "module",
});

const writeOk = {
  ok: true,
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  url: "https://slopcafe.com/d/hdbOcFnhL1y9fe0tWpBvXA",
  version: 1,
  unchanged: false,
  size_bytes: 2048,
  sanitizer_v: "1.2.3",
  source_sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  modified: false,
  stripped: [],
  will_not_render: [],
  title: "My document",
  description: null,
  tags: [],
  slug: null,
  // QL-871 PR 4a: every write echoes the stored version's profile.
  script_profile: "static",
  // 4.0.0: every write also says who can see it and what readers are served.
  visibility: "public",
  published_version: 2,
};
for (const field of ["visibility", "published_version"]) {
  rejects(`WriteOk: ${field} is required`, WriteOkSchema, (({ [field]: _drop, ...rest }) => rest)(writeOk));
}
parses("WriteOk (private, never published)", WriteOkSchema, { ...writeOk, visibility: "private", published_version: null });
rejects("WriteOk: script_profile is required", WriteOkSchema, (({ script_profile: _drop, ...rest }) => rest)(writeOk));

const versionRow = {
  version_no: 2,
  created_at: "2026-06-04T00:00:00.000Z",
  size_bytes: 1024,
  source_size_bytes: null,
  sanitizer_v: "1.2.3",
  source_format: "markdown",
  script_profile: "static",
  title: "v2",
  is_current: true,
  source_present: false,
  // Migration 0018 / issue #43. `is_published` is what the manage table and the
  // app mark the live row with, and `source_sha256` is what a byte-exact publisher
  // matches a repo file against — deliberately DIVERGENT from `is_current` here,
  // because the interesting state is a version that is current but not yet
  // published (v2 is current, v1 is what the world sees).
  is_published: false,
  source_sha256: null,
  author_kind: "agent",
  author_id: "agent-uuid",
  author_name: "my-app",
  // Issue #63 / migration 0019: the Door A case — an agent write that arrived
  // through a specific OAuth client. This is the value that makes two clients
  // bound to one agent distinguishable, so the fixture carries a real one
  // rather than the null every other author shape reduces to.
  author_client_id: "client-abc123",
};

const sourceOk = {
  ok: true,
  source: "## My document\n\nbody",
  source_format: "markdown",
  script_profile: "static",
  version_no: 3,
  sanitizer_v: "1.2.3",
  source_sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  stripped: [],
  will_not_render: [],
  title: "My document",
  description: null,
  tags: [],
  slug: null,
  status: "deprecated",
  superseded_by: "hdbOcFnhL1y9fe0tWpBvXA",
};

const revokeOk ={ ok: true, public_id: "hdbOcFnhL1y9fe0tWpBvXA", r2_objects_purged: 3 };

// ----- 1. schema fidelity ---------------------------------------------------

parses("DocumentListing (live)", DocumentListingSchema, listing);
parses("DocumentListing (revoked — nulls allowed)", DocumentListingSchema, revokedListing);
parses("SearchHit", SearchHitSchema, hit);
parses("WriteOk", WriteOkSchema, writeOk);
parses("VersionListing", VersionListingSchema, versionRow);
parses("ReadSourceOk", ReadSourceOkSchema, sourceOk);
parses("RevokeOk", RevokeOkSchema, revokeOk);
parses("ListVersionsOk", ListVersionsOkSchema, {
  ok: true,
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  current_ver: 2,
  versions: [versionRow],
});

// Link graph (migration 0016 / issue #40).
const outboundLink = {
  kind: "slug",
  value: "my-doc",
  state: "live",
  target_public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  title: "My document",
};
parses("OutboundLink (live)", OutboundLinkSchema, outboundLink);
parses("OutboundLink (missing — nulls)", OutboundLinkSchema, {
  kind: "public_id",
  value: "AAAAAAAAAAAAAAAAAAAAAA",
  state: "missing",
  target_public_id: null,
  title: null,
});
parses("DocumentLinksOk", DocumentLinksOkSchema, {
  ok: true,
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  backlinks: [listing],
  outbound: [outboundLink],
});
parses("DocumentLinksResponse (wire — no ok tag)", DocumentLinksResponseSchema, {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  backlinks: [],
  outbound: [],
});
// --- version diff -----------------------------------------------------------
const diffSide = {
  version: 1,
  title: "Doc",
  description: null,
  source_format: "markdown",
  script_profile: "static",
  sanitizer_v: "ammonia-v1.8",
};
const diffStats = {
  identical: false,
  markup_only: false,
  unshown_markup: false,
  unified: "--- v1\n+++ v2\n@@ -1 +1 @@\n-a\n+b\n",
  added: 1,
  removed: 1,
  truncated: false,
  truncated_by: [],
};
const documentDiff = {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  representation: "source",
  unsanitized: true,
  format: "markdown",
  from: diffSide,
  to: { ...diffSide, version: 2, script_profile: "scripted" },
  current_version: 2,
  published_version: null,
  converter_v: null,
  tags: [],
  slug: null,
  status: "active",
  superseded_by: null,
  ...diffStats,
};
parses("DocumentDiffResponse (source)", DocumentDiffResponseSchema, documentDiff);
parses("DocumentDiffResponse (nothing computed)", DocumentDiffResponseSchema, {
  ...documentDiff, unified: "", added: null, removed: null, truncated: true, truncated_by: ["input_too_large"],
});
rejects("DocumentDiffResponse: truncated_by is a closed enum", DocumentDiffResponseSchema, {
  ...documentDiff,
  truncated_by: ["other"],
});
// read_document with diff_from: `diff` instead of `content`.
parses("McpReadDocumentResponse (diff read)", McpReadDocumentResponseSchema, {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  representation: "rendered",
  format: "markdown",
  version: 2,
  diff: { from: diffSide, ...diffStats },
});

rejects("OutboundLink: state is a closed enum", OutboundLinkSchema, {
  ...outboundLink,
  state: "broken",
});

// Malformed — the schema must reject these, or codegen-derived clients lie.
rejects("DocumentListing: visibility must be enum", DocumentListingSchema, {
  ...listing,
  visibility: "secret",
});
rejects("DocumentListing: status is a closed enum", DocumentListingSchema, {
  ...listing,
  status: "draft",
});
rejects("DocumentListing: superseded_by required (nullable, not omittable)", DocumentListingSchema, (() => {
  const { superseded_by, ...rest } = listing;
  return rest;
})());
rejects("DocumentListing: tags must be present (not null)", DocumentListingSchema, {
  ...listing,
  tags: null,
});
// The modification-time axis is only useful if a client can rely on it being
// there: `updated_at` is NOT NULL in the DB (migration 0017) and must be
// non-nullable + required on the wire, while `current_version_at` is nullable
// (the revoked-doc join miss) but still required.
rejects("DocumentListing: updated_at must not be null", DocumentListingSchema, {
  ...listing,
  updated_at: null,
});
rejects("DocumentListing: updated_at required", DocumentListingSchema, (() => {
  const { updated_at, ...rest } = listing;
  return rest;
})());
rejects("DocumentListing: current_version_at required (nullable, not omittable)", DocumentListingSchema, (() => {
  const { current_version_at, ...rest } = listing;
  return rest;
})());
// Issue #58: current_author_kind is nullable (revoked-doc join miss) but must
// still be REQUIRED — same "not omittable" discipline as current_version_at,
// since an absent field and a null value mean different things to a codegen'd
// client (one is "field doesn't exist", the other is "we checked, no author").
rejects("DocumentListing: current_author_kind required (nullable, not omittable)", DocumentListingSchema, (() => {
  const { current_author_kind, ...rest } = listing;
  return rest;
})());
rejects("DocumentListing: current_author_kind is a closed enum", DocumentListingSchema, {
  ...listing,
  current_author_kind: "human",
});
// Issue #63: same discipline for the client attribution — nullable (operator
// write, Door B write, revoked doc, pre-0019 version) but never omittable, so a
// codegen'd client can tell "no client wrote this" from "this server doesn't
// report clients".
rejects("DocumentListing: current_author_client_id required (nullable, not omittable)", DocumentListingSchema, (() => {
  const { current_author_client_id, ...rest } = listing;
  return rest;
})());
rejects("VersionListing: author_client_id required (nullable, not omittable)", VersionListingSchema, (() => {
  const { author_client_id, ...rest } = versionRow;
  return rest;
})());
rejects("DocumentListing: public_id required", DocumentListingSchema, (() => {
  const { public_id, ...rest } = listing;
  return rest;
})());
rejects("WriteOk: ok must be the literal true", WriteOkSchema, { ...writeOk, ok: false });
// `unchanged` is REQUIRED, not an optional flag that means false when absent:
// a collapsed no-op returns `version` = the version already there, so a consumer
// that never sees the field would read a stale number as a fresh write.
parses("WriteOk (collapsed no-op)", WriteOkSchema, { ...writeOk, unchanged: true });
rejects("WriteOk: unchanged required", WriteOkSchema, (() => {
  const { unchanged, ...rest } = writeOk;
  return rest;
})());
rejects("SearchHit: matched_field is a closed enum", SearchHitSchema, {
  ...hit,
  matched_field: "tags",
});
rejects("VersionListing: source_format closed enum", VersionListingSchema, {
  ...versionRow,
  source_format: "pdf",
});

// SearchHit must be a strict superset of DocumentListing.
const listingKeys = Object.keys(DocumentListingSchema.shape);
const hitKeys = new Set(Object.keys(SearchHitSchema.shape));
check(
  "SearchHit carries every DocumentListing field",
  listingKeys.every((k) => hitKeys.has(k)),
);
check(
  "SearchHit adds score/matched_field/snippet",
  ["score", "matched_field", "snippet"].every((k) => hitKeys.has(k)),
);

// ----- 1b. wire response shapes (Phase 2) -----------------------------------
// The handlers strip the internal `ok` tag (revoke renames it `revoked`); these
// are the on-the-wire variants the OpenAPI components are generated from.

const { ok: _writeOk, ...writeWire } = writeOk;
parses("WriteResponse (no `ok` tag)", WriteResponseSchema, writeWire);

parses("RevokeResponse", RevokeResponseSchema, {
  revoked: true,
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  r2_objects_purged: 2,
});

const { ok: _srcOk, ...srcWire } = sourceOk;
parses("ReadSourceResponse (adds unsanitized:true)", ReadSourceResponseSchema, {
  ...srcWire,
  unsanitized: true,
});
rejects("ReadSourceResponse: unsanitized must be literal true", ReadSourceResponseSchema, {
  ...srcWire,
  unsanitized: false,
});

parses("ListDocumentsResponse (cursor nullable)", ListDocumentsResponseSchema, {
  documents: [listing, revokedListing],
  next_cursor: null,
});
parses("SearchDocumentsResponse (no next_cursor)", SearchDocumentsResponseSchema, {
  documents: [hit],
});

// ----- 1b'. context-pack envelope (issue #21) ---------------------------------

const packDoc = {
  ...listing,
  content: "# My document\n\nbody",
  format: "markdown",
  converter_v: "1.0.0",
  version: 3,
  score: 1.5,
  matched_field: "title",
  snippet: "[My] document",
  tier: null,
  hint: null,
};
parses("PackDocument (query-pack member)", PackDocumentSchema, packDoc);
parses("PackDocument (manifest member — null attribution, tier+hint)", PackDocumentSchema, {
  ...packDoc,
  score: null,
  matched_field: null,
  snippet: null,
  tier: "optional",
  hint: "how semantic ranking works",
});
rejects("PackDocument: format must be the literal markdown", PackDocumentSchema, {
  ...packDoc,
  format: "html",
});

parses("PackOmitted (budget, with size)", PackOmittedSchema, {
  ref: "hdbOcFnhL1y9fe0tWpBvXA",
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  title: "Too big",
  reason: "budget",
  size_bytes: 300000,
  superseded_by: null,
  hint: null,
});
parses("PackOmitted (unresolvable manifest ref — null public_id)", PackOmittedSchema, {
  ref: "no-such-slug",
  public_id: null,
  title: null,
  reason: "unavailable",
  size_bytes: null,
  superseded_by: null,
  hint: "background reading",
});
rejects("PackOmitted: reason is a closed enum", PackOmittedSchema, {
  ref: "x",
  public_id: "x",
  title: null,
  reason: "too_boring",
  size_bytes: null,
  superseded_by: null,
  hint: null,
});

parses("PackResponse (query pack)", PackResponseSchema, {
  pack: {
    source: "query",
    query: "how does search work",
    root: null,
    budget_bytes: 65536,
    max_documents: 8,
    used_bytes: 41200,
  },
  documents: [packDoc],
  omitted: [
    {
      ref: "aaaaaaaaaaaaaaaaaaaaaa",
      public_id: "aaaaaaaaaaaaaaaaaaaaaa",
      title: "Old design",
      reason: "deprecated",
      size_bytes: 2048,
      superseded_by: "hdbOcFnhL1y9fe0tWpBvXA",
      hint: null,
    },
  ],
});
parses("PackResponse (manifest pack with root prose)", PackResponseSchema, {
  pack: {
    source: "manifest",
    query: null,
    root: {
      public_id: "hdbOcFnhL1y9fe0tWpBvXA",
      slug: "pack-slopcafe",
      title: "Slopcafe starter pack",
      content: "Read these in order.",
      format: "markdown",
    },
    budget_bytes: 65536,
    max_documents: 8,
    used_bytes: 10,
  },
  documents: [],
  omitted: [],
});

// The three discovery pointers are REQUIRED — they have ridden this response
// since the discovery block shipped, and `2.3.0` is where the schema stopped
// pretending otherwise (it declared `additionalProperties: false` while the
// handler sent them, so the generated spec was wrong, not merely incomplete).
parses("HealthzResponse", HealthzResponseSchema, {
  ok: true,
  service: "slopcafe",
  sanitizer_version: "1.2.3",
  storage_cap_bytes: 2147483648,
  openapi: "https://slopcafe.com/openapi.json",
  docs: "https://slopcafe.com/docs/http-api-quickstart",
  mcp: "https://slopcafe.com/mcp",
  llms: "https://slopcafe.com/llms.txt",
  cors: {
    enabled: true,
    allowed_origin_count: 2,
    request_origin: "https://app.example",
    request_origin_allowed: true,
  },
  content_origin: {
    mode: "multi",
    reason: null,
    app_origin: "https://slopcafe.com",
    content_origin: "https://slopcafe.tech",
    document_scripts: true,
  },
  d1: { documents: 12, agents: 3 },
  r2: { bucket_reachable: true, sample_object_count: 1 },
});
// The common shape for a caller with no Origin header at all (every agent, every
// curl): CORS off, nothing to report about a request origin that wasn't sent.
parses("HealthzResponse (null d1 counts on a fresh deploy, CORS off)", HealthzResponseSchema, {
  ok: true,
  service: "slopcafe",
  sanitizer_version: "1.2.3",
  storage_cap_bytes: 2147483648,
  openapi: "https://slopcafe.com/openapi.json",
  docs: "https://slopcafe.com/docs/http-api-quickstart",
  mcp: "https://slopcafe.com/mcp",
  llms: "https://slopcafe.com/llms.txt",
  cors: {
    enabled: false,
    allowed_origin_count: 0,
    request_origin: null,
    request_origin_allowed: false,
  },
  content_origin: { mode: "single", reason: null, app_origin: null, content_origin: null, document_scripts: false },
  d1: { documents: null, agents: null },
  r2: { bucket_reachable: true, sample_object_count: 0 },
});
// The `cors` block is not optional: a handler that stopped emitting it would
// leave a browser client with no way to tell "misconfigured" from "excluded".
rejects("HealthzResponse WITHOUT the cors block is rejected", HealthzResponseSchema, {
  ok: true,
  service: "slopcafe",
  sanitizer_version: "1.2.3",
  storage_cap_bytes: 2147483648,
  openapi: "https://slopcafe.com/openapi.json",
  docs: "https://slopcafe.com/docs/http-api-quickstart",
  mcp: "https://slopcafe.com/mcp",
  llms: "https://slopcafe.com/llms.txt",
  d1: { documents: 12, agents: 3 },
  r2: { bucket_reachable: true, sample_object_count: 1 },
});

// The content_origin block (QL-871): invalid mode carries a code, never a value;
// an unknown mode is rejected so the enum stays the documented three.
parses("HealthzResponse (content origin misconfigured)", HealthzResponseSchema, {
  ok: true,
  service: "slopcafe",
  sanitizer_version: "1.2.3",
  storage_cap_bytes: 2147483648,
  openapi: "https://slopcafe.com/openapi.json",
  docs: "https://slopcafe.com/docs/http-api-quickstart",
  mcp: "https://slopcafe.com/mcp",
  llms: "https://slopcafe.com/llms.txt",
  cors: { enabled: false, allowed_origin_count: 0, request_origin: null, request_origin_allowed: false },
  content_origin: { mode: "invalid", reason: "missing_label_key", app_origin: null, content_origin: null, document_scripts: false },
  d1: { documents: 1, agents: 1 },
  r2: { bucket_reachable: true, sample_object_count: 1 },
});
rejects("HealthzResponse with an unknown content_origin mode is rejected", HealthzResponseSchema, {
  ok: true,
  service: "slopcafe",
  sanitizer_version: "1.2.3",
  storage_cap_bytes: 2147483648,
  openapi: "https://slopcafe.com/openapi.json",
  docs: "https://slopcafe.com/docs/http-api-quickstart",
  mcp: "https://slopcafe.com/mcp",
  llms: "https://slopcafe.com/llms.txt",
  cors: { enabled: false, allowed_origin_count: 0, request_origin: null, request_origin_allowed: false },
  content_origin: { mode: "dual", reason: null, app_origin: null, content_origin: null, document_scripts: false },
  d1: { documents: 1, agents: 1 },
  r2: { bucket_reachable: true, sample_object_count: 1 },
});

// DeleteOAuthClient is a union (bound vs unbound teardown).
parses("DeleteOAuthClientResponse (bound)", DeleteOAuthClientResponseSchema, {
  revoked: true,
  client_id: "c",
  agent_id: "a",
});
parses("DeleteOAuthClientResponse (unbound)", DeleteOAuthClientResponseSchema, {
  revoked: true,
  client_id: "c",
  unbound: true,
});

// ----- 1d. MCP tool output envelopes (design §7 — outputSchema) --------------
// These back the registerTool outputSchema/structuredContent in src/mcp-tools/*.ts;
// the SDK hard-fails a tool call whose structuredContent doesn't validate, so
// fixture drift here means a broken tool in production.

// read_document shape 1: the document envelope (rendered markdown read with
// history attached — the maximal common case).
parses("McpReadDocumentResponse (rendered + history)", McpReadDocumentResponseSchema, {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  representation: "rendered",
  content: "# My document\n\nbody",
  format: "markdown",
  version: 3,
  sanitizer_v: "1.2.3",
  converter_v: "0.3.0",
  title: "My document",
  description: null,
  tags: ["metrics"],
  slug: "north-island-report",
  status: "active",
  superseded_by: null,
  current_author_kind: "agent",
  current_author_id: "agent-uuid",
  current_author_name: "my-app",
  current_author_client_id: "client-abc123",
  current_version: 3,
  history: [
    {
      version: 3,
      created_at: "2026-06-04T00:00:00.000Z",
      size_bytes: 2048,
      source_format: "markdown",
      script_profile: "static",
      title: "My document",
      is_current: true,
      author_kind: "agent",
      author_id: "agent-uuid",
      author_name: "my-app",
      author_client_id: "client-abc123",
    },
  ],
});
// read_document shape 1, source representation (unsanitized + advisories).
parses("McpReadDocumentResponse (source read)", McpReadDocumentResponseSchema, {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  representation: "source",
  unsanitized: true,
  content: "## My document\n\nbody",
  format: "markdown",
  source_format: "markdown",
  source_sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  stripped: [],
  will_not_render: [],
  version: 3,
  sanitizer_v: "1.2.3",
  converter_v: null,
  title: "My document",
  description: null,
  tags: [],
  slug: null,
  status: "deprecated",
  superseded_by: "hdbOcFnhL1y9fe0tWpBvXA",
});
// read_document shape 2: the unfollowed retired-slug redirect report.
parses("McpReadDocumentResponse (redirect report)", McpReadDocumentResponseSchema, {
  redirected: true,
  from_slug: "old-name",
  redirect_target: { public_id: "hdbOcFnhL1y9fe0tWpBvXA", slug: "new-name", title: "Doc" },
  message: "this slug is retired and now redirects to another document",
});
rejects("McpReadDocumentResponse: redirected must be literal true", McpReadDocumentResponseSchema, {
  redirected: false,
  from_slug: "old-name",
});
rejects("McpReadDocumentResponse: history rows are typed", McpReadDocumentResponseSchema, {
  history: [{ version: "three" }],
});

// view_document (MCP Apps): one flat envelope — no redirect-report shape.
const viewEnvelope = {
  public_id: "hdbOcFnhL1y9fe0tWpBvXA",
  url: "https://slopcafe.com/d/hdbOcFnhL1y9fe0tWpBvXA",
  title: "My document",
  description: null,
  tags: ["metrics"],
  slug: "north-island-report",
  status: "active",
  superseded_by: null,
  // The interesting fixture is the one the tool exists to surface: a PRIVATE
  // doc that renders in-app for the user while its URL 404s logged-out.
  visibility: "private",
  published_version: null,
  version: 3,
  script_profile: "static",
  content: "<h1>My document</h1>",
  format: "html",
  sanitizer_v: "1.2.3",
};
parses("McpViewDocumentResponse (private doc)", McpViewDocumentResponseSchema, viewEnvelope);
// QL-871 PR 3: a scripted version is never shipped to the viewer — `content` is
// the empty string (still a string, so the shape is one object) and the
// template shows the metadata card.
parses("McpViewDocumentResponse (scripted — body withheld)", McpViewDocumentResponseSchema, {
  ...viewEnvelope,
  script_profile: "scripted",
  content: "",
  sanitizer_v: "ammonia-scripted-v1.1",
});
rejects("McpViewDocumentResponse: script_profile must be the enum", McpViewDocumentResponseSchema, {
  ...viewEnvelope,
  script_profile: "module",
});
rejects("McpViewDocumentResponse: script_profile required", McpViewDocumentResponseSchema, (() => {
  const { script_profile: _p, ...rest } = viewEnvelope;
  return rest;
})());
// visibility is the optional echo (absent only when the row can't be re-read).
parses("McpViewDocumentResponse (visibility absent)", McpViewDocumentResponseSchema, (() => {
  const { visibility, ...rest } = viewEnvelope;
  return rest;
})());
rejects("McpViewDocumentResponse: visibility must be enum", McpViewDocumentResponseSchema, {
  ...viewEnvelope,
  visibility: "secret",
});
rejects("McpViewDocumentResponse: format must be the literal html", McpViewDocumentResponseSchema, {
  ...viewEnvelope,
  format: "markdown",
});
rejects("McpViewDocumentResponse: content required", McpViewDocumentResponseSchema, (() => {
  const { content, ...rest } = viewEnvelope;
  return rest;
})());
// published_version is REQUIRED (nullable, not omittable) — same posture as
// the write envelopes: an agent must always be able to compare it to version.
rejects("McpViewDocumentResponse: published_version required", McpViewDocumentResponseSchema, (() => {
  const { published_version, ...rest } = viewEnvelope;
  return rest;
})());

// search_documents: plain hits and the include_bodies pack are ONE schema.
parses("McpSearchDocumentsResponse (plain hits)", McpSearchDocumentsResponseSchema, {
  documents: [hit],
});
parses("McpSearchDocumentsResponse (include_bodies pack)", McpSearchDocumentsResponseSchema, {
  documents: [packDoc],
  pack: {
    source: "query",
    query: "how does search work",
    root: null,
    budget_bytes: 65536,
    max_documents: 8,
    used_bytes: 41200,
  },
  omitted: [],
});
rejects("McpSearchDocumentsResponse: documents rows keep the listing shape", McpSearchDocumentsResponseSchema, {
  documents: [{ ...hit, public_id: undefined }],
});

parses("CreatePublishCredentialResponse", CreatePublishCredentialResponseSchema, {
  key: "awh_secret",
  key_id: "key-uuid",
  expires_at: "2026-06-04T00:15:00.000Z",
  host: "https://slopcafe.com",
  publish_endpoint: "https://slopcafe.com/d",
  update_endpoint: "https://slopcafe.com/d/<public_id>",
  recipe: "curl -X POST ...",
  note: "Short-lived secret",
});
rejects("CreatePublishCredentialResponse: key is required", CreatePublishCredentialResponseSchema, {
  key_id: "key-uuid",
  expires_at: "2026-06-04T00:15:00.000Z",
  host: "https://slopcafe.com",
  publish_endpoint: "https://slopcafe.com/d",
  update_endpoint: "https://slopcafe.com/d/<public_id>",
  recipe: "curl -X POST ...",
  note: "Short-lived secret",
});

// ----- 1c. ErrorBody discriminates on `error` -------------------------------
// One member per ErrorCode; context-free codes are just {error, message},
// context-bearing codes require their extra fields.

parses("ErrorBody: context-free code", ErrorBodySchema, { error: "not_found", message: "no such document" });
parses("ErrorBody: slug_taken carries slug", ErrorBodySchema, {
  error: "slug_taken",
  message: "in use",
  slug: "north-island",
});
parses("ErrorBody: precondition_failed carries version context", ErrorBodySchema, {
  error: "precondition_failed",
  message: "current version is v3",
  current_version: 3,
  expected: 2,
});
parses("ErrorBody: slug_redirected nests a RedirectTarget", ErrorBodySchema, {
  error: "slug_redirected",
  message: "moved",
  slug: "old-name",
  redirect_to: { public_id: "hdbOcFnhL1y9fe0tWpBvXA", slug: "new-name", title: "Moved doc" },
  hint: "retry with ?follow_redirects=true",
});
parses("ErrorBody: integrity_mismatch carries the hashes", ErrorBodySchema, {
  error: "integrity_mismatch",
  message: "truncated",
  expected_sha256: "a".repeat(64),
  actual_sha256: "b".repeat(64),
  received_bytes: 17,
});

// The 2.0 version_not_found split (ledger entry 7): the discriminator for "no
// such version of it" moved from a field's PRESENCE on `not_found` to the
// `error` field itself. Pin both halves — the new arm requires `version`, and
// the old arm no longer tolerates it.
parses("ErrorBody: version_not_found carries version", ErrorBodySchema, {
  error: "version_not_found",
  message: "this document has no version v3",
  version: 3,
});
rejects("ErrorBody: version_not_found WITHOUT version is rejected", ErrorBodySchema, {
  error: "version_not_found",
  message: "x",
});
// `not_found` no longer DECLARES `version`. Zod strips unknown keys rather than
// rejecting them, so the assertion is that the field does not survive the parse
// — the strict half is `additionalProperties: false` in the emitted JSON Schema,
// which is what makes a stray `version` illegal for a codegen'd consumer.
check(
  "ErrorBody: not_found no longer declares version (stripped on parse)",
  !("version" in ErrorBodySchema.parse({ error: "not_found", message: "x", version: 3 })),
);
parses("ErrorBody: source_unavailable may carry version", ErrorBodySchema, {
  error: "source_unavailable",
  message: "v2 predates source retention",
  version: 2,
});

// Discrimination must be on `error`: a code's context is enforced, and an
// unknown discriminant is rejected outright.
rejects("ErrorBody: slug_taken WITHOUT slug is rejected", ErrorBodySchema, {
  error: "slug_taken",
  message: "in use",
});
rejects("ErrorBody: precondition_failed WITHOUT version context is rejected", ErrorBodySchema, {
  error: "precondition_failed",
  message: "x",
});
rejects("ErrorBody: unknown error code is rejected", ErrorBodySchema, {
  error: "teapot",
  message: "x",
});
check(
  "ErrorBody has one member per ErrorCode",
  ErrorBodySchema.options.length === ErrorCodeSchema.options.length,
);

// ----- 2. error-code vocabulary ---------------------------------------------

const EXPECTED_CODES = [
  "bad_cursor",
  "bad_integrity_header",
  "bad_json",
  "bad_limit",
  "bad_query",
  "bad_request",
  "bad_slug",
  "bad_status",
  "bad_target",
  "client_exists",
  "csrf_failed",
  "empty_body",
  "gone",
  "integrity_mismatch",
  "internal",
  "invalid_note",
  "invalid_slug",
  "invalid_status",
  "invalid_visibility",
  "misconfigured",
  "not_found",
  "note_already_resolved",
  "note_not_found",
  "notes_full",
  "precondition_failed",
  "precondition_required",
  "reserved_document",
  "scripted_version_requires_promote",
  "scripts_disabled",
  "slug_locked",
  "slug_redirected",
  "slug_retired",
  "slug_taken",
  "source_unavailable",
  "storage_cap_exceeded",
  "too_deep",
  "too_large",
  "unsupported_media_type",
  "unauthorized",
  "version_not_found",
];
const enumCodes = new Set(ErrorCodeSchema.options);
check(
  "ErrorCode enum == documented vocabulary",
  enumCodes.size === EXPECTED_CODES.length && EXPECTED_CODES.every((c) => enumCodes.has(c)),
);
check("ErrorCode accepts a known code", ErrorCodeSchema.safeParse("slug_taken").success);
check("ErrorCode rejects an unknown code", !ErrorCodeSchema.safeParse("teapot").success);

// ----- 3. drift net: every literally-emitted code is in the enum ------------
// Scans src/ for codes passed as a string literal to jsonError()/operatorError()
// or set as `error: "..."` in a Response.json. The dynamic `params.code` calls
// are covered by `jsonError(code: ErrorCode)` typing instead, so they're not
// scanned here. A new literal code added without updating the enum fails here.

const srcDir = fileURLToPath(new URL("../src", import.meta.url));
const emitted = new Set();
const patterns = [
  /jsonError\(\s*\d+\s*,\s*"([a-z_]+)"/g,
  /operatorError\(\s*\d+\s*,\s*"([a-z_]+)"/g,
  /error:\s*"([a-z_]+)"/g, // direct Response.json({ error: "..." })
];
for (const name of readdirSync(srcDir)) {
  if (!name.endsWith(".ts")) continue;
  const text = readFileSync(`${srcDir}/${name}`, "utf8");
  for (const re of patterns) {
    for (const m of text.matchAll(re)) emitted.add(m[1]);
  }
}
const orphanCodes = [...emitted].filter((c) => !enumCodes.has(c)).sort();
check(
  `every emitted error code is in ErrorCode (${emitted.size} scanned)`,
  orphanCodes.length === 0,
);
if (orphanCodes.length > 0) {
  console.log(`  emitted but not in ErrorCode enum: ${orphanCodes.join(", ")}`);
}

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} contract test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall contract tests passed");
}
