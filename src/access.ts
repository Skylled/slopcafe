// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Document access control — the single-tenant `can_access` primitive.
 *
 * This is the named chokepoint for "may this principal READ this document on
 * the public surface," introduced with the visibility feature (GitHub issue #7)
 * so the decision lives in one pure function instead of scattered inline checks.
 * It is the deliberately-collapsed descendant of the multi-tenant
 * `can_access(principal, document, level)` in
 * docs/design/agent-knowledge-host-spec-PLATFORM-v2.md §4.1 — same shape (top-down,
 * first-match-wins), with everything single-tenant strips away removed:
 *
 *   - no shares table / `explicit` grants (one operator, no cross-operator reads)
 *   - no projects / project grants
 *   - no soft-delete `deleted_at` gate (revoke is a hard kill, handled by the
 *     row lookup returning nothing — we keep a `revoked` belt-and-suspenders arg)
 *   - no owner-suspension / pending-deletion darkening (there is one operator)
 *
 * What's left is a two-axis model: an authenticated principal (operator OR any
 * active agent key — the whole "inner circle") reads everything; an anonymous
 * caller reads a document only if it is `public`. That is the entire policy.
 *
 * DELIBERATELY NOT FOLDED IN: write authority and visibility-CHANGE authority.
 * Those stay separate operator checks (requireOperator in src/session.ts),
 * mirroring how the platform keeps admin authz OUT of `can_access` (§13.4). This
 * function governs READ on the public surface and nothing else — keep it that
 * way; when sharing/ACLs eventually grow, they extend `canRead`'s branch list,
 * they don't migrate write/admin authority into it.
 */

import { authenticateAgent, authenticateOperator } from "./auth.js";
import type { Env } from "./env.js";
import { authenticateOperatorRequest } from "./session.js";

/** The per-document public/private axis (migration 0011, documents.visibility). */
export type Visibility = "public" | "private";

/**
 * Who is asking. Resolved from the request by `resolvePrincipal`. The operator
 * and any active agent are both "inner circle" and read everything; `anonymous`
 * is the open-web browser caller the visibility gate actually constrains.
 */
export type Principal =
  | { kind: "operator" }
  | { kind: "agent"; agentId: string }
  | { kind: "anonymous" };

/**
 * Who AUTHORED a write — the same principal vocabulary as `Principal`, narrowed
 * to the kinds that can actually write (anonymous cannot). The write path in
 * src/document-write.ts takes this instead of a bare `agentId: string`, so the operator is
 * recorded as the distinct, tableless principal it is rather than being smuggled
 * through as a fake agent id (which is exactly what `restoreVersionCore` used to
 * do with the literal string "operator"). Storage maps it: an `agent` author
 * sets documents.created_by / versions.author_agent_id and author_kind 'agent';
 * an `operator` author leaves those agent FKs NULL and sets the kind 'operator'
 * (migration 0013). Multi-operator is the deferred seam — when it arrives this
 * widens to `{ kind: "operator"; operatorId: string }`, nothing else here moves.
 *
 * It is NOT `Exclude<Principal, {kind:"anonymous"}>` any more (migration 0019 /
 * issue #63): an agent AUTHOR may additionally carry the OAuth `clientId` that
 * minted its grant, stamped onto `versions.author_client_id` so two clients
 * bound to one agent are distinguishable in the audit trail. `Principal`
 * deliberately does NOT gain the field — `resolvePrincipal` reads an HTTP
 * request, where no client_id exists (Door B bearer, cookie, or nothing), and a
 * field that is structurally always-null on the read path would be a lie. So
 * the two types diverge exactly where their inputs do: a Principal is resolved
 * from a request, an Author is resolved from a WRITE's credential chain.
 *
 * `clientId` is OPTIONAL, so every existing `{kind:"agent", agentId}` literal
 * (the HTTP doors, which have no client) still satisfies it and means the same
 * thing it always did: no client to attribute. It is attribution only — it
 * grants nothing, gates nothing, and appears in no access decision. `canRead`
 * takes a `Principal` and never sees it.
 */
export type Author =
  | { kind: "operator" }
  | { kind: "agent"; agentId: string; clientId?: string | null };

/**
 * The access decision — pure, no env, no I/O, so it's unit-testable in
 * test/access.test.mjs. Top-down, first-match-wins (PLATFORM §4.1 order):
 *
 *   1. revoked      → false   (defense-in-depth; live lookups already exclude
 *                              revoked rows, so callers usually never reach here
 *                              with revoked=true)
 *   2. operator     → true    (the single-tenant analogue of the owner shortcut)
 *   3. agent        → true    (whole-fleet trust model: any active key reads all)
 *   4. anonymous    → visibility === "public"
 *
 * The anonymous branch is the ONLY place visibility matters. Deny on the public
 * surface must be rendered as the same opaque 404 a missing/revoked document
 * gives (the caller's job — see src/serve-policy.ts), never a 401, so a private
 * document is indistinguishable from a nonexistent one (no existence oracle).
 */
export function canRead(
  principal: Principal,
  doc: { visibility: Visibility; revoked: boolean },
): boolean {
  if (doc.revoked) return false;
  if (principal.kind === "operator") return true;
  if (principal.kind === "agent") return true;
  return doc.visibility === "public";
}

/**
 * Resolve the requesting principal from a Request. Order is operator → agent →
 * anonymous, and the order is load-bearing for both correctness and intent:
 *
 *   - Operator first (cookie OR bearer, via authenticateOperatorRequest): the
 *     operator's browser carries the `awh_session` cookie, which reaches the
 *     same-origin iframe subresource at `/d/:id/raw` (SameSite=Lax only strips
 *     CROSS-site requests; the iframe is same-origin), so the operator can view
 *     a private document in the browser. A pasted operator Bearer also resolves
 *     here.
 *   - Agent next (bearer, via authenticateAgent): a programmatic caller hitting
 *     `/d/:id/raw` (or the slug surface) with its `awh_` key.
 *   - Else anonymous.
 *
 * The two credential spaces can't collide: `authenticateOperator` is a
 * constant-time compare against OPERATOR_TOKEN, while `authenticateAgent`
 * requires the `awh_` prefix + an HMAC-under-pepper match against a stored key
 * row — so trying operator first never spuriously matches an agent key (and
 * vice versa) unless the operator deliberately sets OPERATOR_TOKEN to a live
 * agent key, a self-inflicted misconfig. For the read decision the
 * operator-vs-agent distinction doesn't even change the answer (both → true);
 * the order is about who we ATTRIBUTE the request to and keeping it cheap.
 */
export async function resolvePrincipal(req: Request, env: Env): Promise<Principal> {
  const op = await authenticateOperatorRequest(req, env);
  if (op.ok) return { kind: "operator" };
  const agent = await authenticateAgent(req, env);
  if (agent) return { kind: "agent", agentId: agent.agentId };
  return { kind: "anonymous" };
}

/**
 * `resolvePrincipal` restricted to the `Authorization: Bearer` door: operator
 * token or agent key, NEVER the browser session cookie. Used by the app-origin
 * byte routes once per-document content origins are on (QL-871 rung 2), where
 * `/d/:id/raw` and `/d/:id/v/:n/raw` on the app origin are API reads only — a
 * browser renders bytes solely on the document's own origin, so a cookie must
 * not unlock them here.
 */
export async function resolveBearerPrincipal(req: Request, env: Env): Promise<Principal> {
  if (authenticateOperator(req, env)) return { kind: "operator" };
  const agent = await authenticateAgent(req, env);
  if (agent) return { kind: "agent", agentId: agent.agentId };
  return { kind: "anonymous" };
}

/**
 * Normalize an arbitrary string to a `Visibility`, defaulting to `"private"` on
 * anything that isn't exactly `"public"`. Used for the free-form
 * `DEFAULT_DOCUMENT_VISIBILITY` [var] and for validating the operator endpoint's
 * input. Strict on the value, lenient on the failure direction: an unrecognized
 * config value falls back to the SAFER (private) posture rather than throwing.
 */
export function parseVisibility(s: string | null | undefined): Visibility {
  return s === "public" ? "public" : "private";
}

/**
 * Birth visibility for newly published documents, read from the
 * `DEFAULT_DOCUMENT_VISIBILITY` deploy-time toggle (default "private"). Clamped
 * via `parseVisibility` so a typo (`"publik"`) can never bind an out-of-set
 * value into the documents row and 500 every publish against the 0011 CHECK
 * constraint. The write path calls this once per publish and binds the result
 * EXPLICITLY, so the column's own DEFAULT 'public' only ever covers legacy rows.
 */
export function defaultDocumentVisibility(env: Env): Visibility {
  return parseVisibility(env.DEFAULT_DOCUMENT_VISIBILITY);
}

/**
 * A new document's birth visibility (QL-871 design §9.1, the Round 9
 * born-private rule). One pure copy, called by `publishDocumentCore`:
 *   - an AGENT publishing a `scripted` version → ALWAYS `private`, ignoring
 *     both `DEFAULT_DOCUMENT_VISIBILITY` and any override. Anonymous readers
 *     only ever see operator-promoted bytes, and a scripted v1 born public would
 *     skip that review entirely (the "born-public bypass").
 *   - the OPERATOR publishing a `scripted` version → `private` unless the
 *     operator EXPLICITLY asked for `public` in the same call (`override`).
 *     The deploy default never makes script public: a born-public v1 is
 *     published at birth, and script reaches the open web only by a deliberate
 *     act on that version (the same rule the 409 on the visibility flip keeps).
 *   - otherwise → the operator-only `override` when given (POST
 *     /admin/documents), else the deploy default.
 * The profile type is spelled inline so this module keeps its import list.
 */
export function birthVisibility(
  env: Env,
  author: Author,
  scriptProfile: "static" | "scripted",
  override?: Visibility,
): Visibility {
  if (scriptProfile === "scripted") return author.kind === "agent" ? "private" : (override ?? "private");
  return override ?? defaultDocumentVisibility(env);
}
