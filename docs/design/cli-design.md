# CLI design note

**Status: BUILT — v4.0.0 (the CLI takes the contract's major since the 3.0 landing; 0.4.1 was the last independent number).** A Dart command-line client for the agent-key-reachable
HTTP surface, living in [`cli/`](../../cli/). The headless counterpart to the MCP
connector — for `claude` in headless mode, scripts, CI, and devices where a
single binary beats wiring an MCP server. Also makes **byte-exact publishing**
ergonomic wherever the CLI is installed.

Version history worth knowing, because each release closed a *class* of defect
rather than a feature gap: **0.2.x** made identifier resolution correct
(`Accept: */*` so Cloudflare stops stripping the `ETag`; live-slug-first
disambiguation of 22-char names). **0.3.0** confined file arguments to the
working directory. **0.4.0** made the *machine* contract real — structured error
codes, transport timeouts, and a uniform `--json` — on the premise that a CLI
driven by an agent is an API, and an API that answers in prose, without a
deadline, and in a different shape per command is not one. **0.4.1** kept the
`--if-match auto` preflight pointed at the right number when the backend split
*what a document is* from *what it publishes*: the `ETag` the preflight had been
reading became the **served** version, so an update to a public document with a
staged write began failing its own precondition. **4.0.0** makes the CLI aware
of scripted documents, closes the generator hole that made re-pinning past
contract 3.0.1 unsafe, and adds the release's agent-key features: keyless public
reads, document URLs as identifiers, `notes`, `diff`, and the note and
script-profile list filters.

## Scope

**Agent-key surface only**, deliberately — but the *whole* agent surface, so the
CLI is as capable as the MCP connector for a single agent:

- Writes: `POST /d` (publish), `PUT /d/:id` (update, with `If-Match` +
  `X-Content-SHA256`), and `edit` — a **client-side `edit_document`**: read the
  retained source, apply literal find/replace pairs, then `PUT` the result in the
  doc's own source format (`edit_document` has no HTTP route, so the CLI does the
  find/replace locally — mirroring the MCP tool's semantics: each `find` must
  match once unless `--replace-all`).
- Reads: `GET /d/:id/raw` (html), `/text` (markdown), `/source` (authored
  source), `/links` (link graph); `GET /s/:slug` and `/s/:slug/text`.
- **Discovery (added — full MCP parity):** `list` (`GET /d`), `search`
  (`GET /d/search`), and `pack` (`GET /d/pack`) — the agent-reachable HTTP twins
  of MCP `list_documents`/`search_documents`/`load_context_pack`. `find <slug>`
  prints a slug's `public_id` (the explicit slug→id resolver; the auto path is
  below). `pack <slug-or-id>` was the last missing verb (contract 1.5.0 added
  `GET /d/pack` for it): stdout is the pack as one markdown stream (root prose,
  then each member under a `---` separator with an HTML-comment header), the
  accounting + omitted-members menu go to stderr — so a boot prompt gets a
  one-call ingest and `--json` gets the raw `PackResponse` envelope. `from` is
  resolved server-side (live-slug-first), so `pack` skips `resolveDocId`.
- **Public reads:** `read` without a key (or with `--public`) uses the Markdown
  twin, `GET /d/:id.md` / `GET /s/:slug.md`.
- **Review:** `diff` (`GET /d/:id/diff`), `notes list` and `notes add`
  (`GET`/`POST /d/:id/notes`). Dismissing and deleting notes are operator doors
  and stay out.
- Meta: `GET /healthz`, `GET /openapi.json`; a key-acceptance probe (`whoami`)
  — which verifies it is talking to a *Slopcafe* instance before sending the key,
  rather than reading any non-401 as success.

The "full MCP parity" claim above is true as of the 2.0 re-pin, and it has been
false twice — both times because the *server* moved and the CLI did not, which
is the failure mode to watch. 0.4.0 closed the first pair of gaps (`search`
gained the pack knobs `--include-bodies` / `--budget` / `--max-docs` /
`--include-deprecated`, so the query-rooted pack is reachable and not just the
document-rooted one; `edit` gained the metadata flags the write tools have).

The second was the classification writes. `PUT /d/:id/tags` and
`PUT /d/:id/status` were briefly somewhere the CLI could go *beyond* MCP; then
MCP grew `set_document_tags`/`set_document_status` over the same cores and the
CLI had neither, so for the length of the 2.0 branch this paragraph asserted a
parity that did not exist. The `tags` and `status` commands close it. They are
agent-reachable for the one reason that governs this whole axis: **neither field
reaches an anonymous surface**, so a key that already replaces a document's
entire content grants strictly more. `visibility`, revoke and promotion sit on
the far side of that line and stay operator-only — the CLI holds an agent key
and must never grow a verb for any of them.

Parity here means parity with the MCP *tools*, i.e. the agent surface. It is not
a claim about `/admin/*`.

**Every document command takes a `public_id` *or* a slug interchangeably.** The
identifier is auto-detected by shape (`looksLikePublicId` — 22 base64url chars)
and a slug is resolved to its `public_id` via `GET /d?slug=` (`client.resolveDocId`)
before hitting an id-only route (`PUT /d/:id`, `/source`, `/links`). A 22-char
*lowercase* name is ambiguous — it is BOTH a well-formed `public_id` and a
well-formed slug (`isAmbiguousDocIdentifier`; `zenyatta-shared-memory` bit
exactly this way, misrouting to `/d/:id` and 404ing "stale") — so since 0.2.3
`resolveDocId` disambiguates **live-slug-first**: probe `GET /d?slug=`, fall
back to the `public_id` reading on a miss (the same order the server uses for
`GET /d/pack?from=`); keyless callers skip the credentialed probe and keep the
assume-id guess, and `read --slug` still forces the slug reading. This closed
the original gap (the feedback that motivated this work): `update` and
`read --as source` were id-only and there was no agent-reachable slug→id lookup,
so a headless agent that knew only a `proj-*` slug couldn't edit the doc. The
server side of the fix is small — `GET /d` and `GET /d/search` are `requireReader`
-gated (agent key OR operator) wrappers over the *same* `listDocumentsCore` /
`searchDocumentsCore` the operator `/admin/documents*` routes use, so the only
difference from the admin twins is the auth door. Consistent with the
single-tenant trust model: an agent key already reads every doc by id, so
enumeration discloses nothing new.

Out of scope (operator-only over HTTP): the `/admin/*` management surface,
`DELETE`, and operator-only historical-version reads (`/d/:id/v/:n`). This keeps
the CLI a *single-principal* tool — one agent key, one trust level — and avoids
re-implementing the operator console.

## Language: Dart

Chosen so the client shares the **Flutter operator app's** language and, more
importantly, its **code-generation pipeline**. `dart compile exe` yields a
single static binary (the "drop on a headless box" story); `dart run` works for
iteration; `dart pub global activate` puts `slopcafe` on the PATH.

## The reuse win: generate the model layer from `openapi.json`

The Flutter app (`slopcafe_ui`) already has a bespoke, **pure-Dart** generator
(`tool/generate_api.dart`) that reads the backend's OpenAPI 3.1 spec and emits
freezed/json_serializable models with **correct 3.1 nullability** (the
case that crashes naive generators on revoked docs), plus the
`ErrorCode` enum from the `ErrorBody` `oneOf`. None of it touches Flutter.

**Nullability has two spellings, and the generator must know both.** Up to
contract 3.0.1 every nullable was `anyOf: [T, {type: "null"}]`. A dependency bump
in 3.0.2 re-spelled most of them `type: ["string", "null"]` and left the rest
(enums, `$ref`s, inline objects) as `anyOf`. The generator as vendored read
`type` as a string, so about 40 fields fell through to `required dynamic`. That
compiles, so nothing failed. Both spellings now resolve through one path, and a
shape the generator can't map **aborts the run** (allowlist: `_dynamicProps`), so
the next re-spelling is loud.

**A property can also break the generated code by its name.** `identical`, on the
diff response, shadowed the `dart:core` function freezed calls, and the models
stopped compiling. `dart analyze` stayed green because generated files are
excluded; only `dart test` showed it. Such names now get a `Value` suffix in Dart
and keep their wire name. The Flutter app's original generator needs both changes
before its own re-pin.

Rather than extract a shared package (which would mean refactoring the working
app and coordinating a third repo), the CLI **vendors the generator** and
regenerates its own client from **this repo's** `openapi.json` — so the CLI's
models always match the backend this repo builds, and the CLI stays fully
self-contained for the eventual repo split. When split out, it carries its own
pinned `tool/openapi.json` + `tool/CONTRACT_VERSION`, exactly as `slopcafe_ui`
does today.

**The pin tracks the *stable* contract, and re-pinning is a deliberate act.** It
is not automatically bumped when this repo's `openapi.json` moves: a contract
version becomes stable when it lands on `main`, and until then the CLI keeps
building against the last one that did. (`cli/tool/CONTRACT_VERSION` therefore
lags on purpose whenever a contract change is in flight on a branch. The 4.0
window is the exception: the CLI was re-pinned mid-window, on the integration
branch, to prove the fixed generator, and is re-pinned again when the contract
is final.) Re-pin with
`cp openapi.json cli/tool/openapi.json`, update `cli/tool/CONTRACT_VERSION` and
`contractVersion` in `cli/lib/src/runner.dart`, then
`dart run tool/generate_api.dart && dart run build_runner build`. The pin is also
what makes forward-compat a *decision* rather than a bug: a wire error code newer
than the pinned contract passes through the error envelope verbatim instead of
being flattened into a client-side "bad response."

The only hand-written piece reused verbatim is `api_error.dart` (the dio-typed
envelope glue, ~90 lines).

Alternative considered — a shared `slopcafe_api` package depended on by both the
app and the CLI — is the right move *if/when* a single source of truth across
both is wanted. It was rejected for v1 as more coordination than the lift saves.

## Architecture

```
cli/
  tool/generate_api.dart + openapi.json + CONTRACT_VERSION   # vendored generator + pinned spec
  lib/api/        # GENERATED model layer (+ api_error.dart, api.dart barrel)
  lib/src/
    config.dart        # pure precedence merge + config-file I/O (0600)
    format.dart        # format inference, ETag/If-Match parsing, ASCII-header guard
    client.dart        # dio wrapper: auth, X-Content-SHA256, X-Doc-*, If-Match,
                       #   the three transport budgets; → CliException
    output.dart        # human vs --json; stdout=result, stderr=notes; emitJson/emitBody honour -o
    paths.dart         # path confinement: file args must resolve under CWD/SLOPCAFE_PATH_ROOT
    errors.dart        # CliException (errorCode/status/fields/retryable), the CliErrorCodes
                       #   vocabulary for client-side failures, exit codes, JSON error envelope
    read_envelope.dart # the one-call read envelope: body + version/title/tags/status metadata
    script_profile.dart # script-profile header names, values, and every message about them (pure)
    command_base.dart  # shared base: globals, config, client, input reading, intOption;
                       #   HasCommandIo, the runner-scoped stdout/stderr seam
    entrypoint.dart    # the single error funnel: every throw → one CliException → one render
    runner.dart        # CommandRunner + global flags; stashes GlobalOptions so a throw can see --json
    commands/*.dart    # publish, update, edit, read, get, list, search, pack, find, links, health, whoami, spec, config
                       #   doc_render.dart      — shared listing/hit row formatters AND the pack renderers
                       #   metadata_args.dart   — the shared --title/--description/--tags/--slug/--script-profile
                       #                          flag set + the post-write profile report
  bin/slopcafe.dart    # thin main(): delegates to entrypoint.dart
```

Design choices worth recording:

- **Config precedence is a single pure function** (`mergeConfig`) separated from
  I/O, so it's exhaustively unit-tested. Flag → `SLOPCAFE_*` env → `AWH_*` env
  (compat with the repo's publishing scripts) → config-file profile → default base.
- **The write body is sent as a `Stream`, never a `List<int>`.** dio's default
  transformer would `toString()` a byte list (corrupting it); a stream with an
  explicit `content-length` is passed through raw — load-bearing for byte-exact.
- **`--if-match auto`** (the default) resolves the expected version without the
  caller tracking versions; `--force` sends `*`. `update` preflights via a
  bodyless `HEAD /d/:id/raw`, reading **`X-Doc-Current-Version` first and the
  `ETag` only as a fallback**. The order is the whole point: since the backend
  separated what a document currently *is* from what it *publishes*, `/raw`'s
  `ETag` names the version being **served**, which on a public document is the
  published one and lags the newest for as long as an agent has written
  something the operator hasn't published. Guarding the served version would
  `412` every update to a document with staged work, single-writer or not — the
  header carries the newest version and is the only correct precondition. The
  fallback is not optional-in-name-only, so it stays: the header rides only
  credentialed responses from a server new enough to have the split, and in
  every case where it is missing the `ETag` already *is* the current version (a
  private document always serves its current version; an older backend never
  served anything else). `edit` instead reuses the version it **already read**
  via `GET /d/:id/source` and guards THAT — so a concurrent write between the
  source read and the republish 412s (re-read and retry) rather than silently
  clobbering the newer version with stale-source edits, and `edit` never touches
  the preflight at all (the source read is a current-version read, so the
  published/current split leaves it untouched).
- **Errors are machine-readable, not just human-readable** (since 0.4.0). The
  backend returns a fully typed error body and the generated layer models it, so
  throwing that structure away at the CLI boundary left an agent parsing prose.
  `CliException` now carries `errorCode` / `status` / `fields` / `retryable`, and
  under `--json` a single funnel (`entrypoint.dart` → `Output.fatal`) emits an
  envelope on **stderr**:

  ```json
  {"ok": false, "error": "slug_taken", "message": "…", "status": 409,
   "exit_code": 1, "retryable": false, "slug": "q3-report"}
  ```

  `error`/`message`/`exit_code`/`retryable` are always present; the server's
  context fields (the `slug` above, the two hashes on `integrity_mismatch`, the
  version context on `precondition_failed`) spread in alongside but can never
  overwrite a reserved key. A wire code newer than the pinned contract passes
  through verbatim rather than being flattened to `cli_bad_response` — that
  forward-compat case is why `CONTRACT_VERSION` exists. Human output is
  unchanged.

- **Exit codes are coarse; the envelope carries the detail.** `0` ok · `1`
  failure · `64` usage (**argv only** — never "the server said 404") · `66`
  not-found · `75` temp-fail · `77` no-permission. `slug_taken` and
  `precondition_failed` both exit `1`; `error` is how a caller tells them apart.
  Retry policy is explicit: `408`/`429`/`5xx` and a refused/reset connection are
  `75` + `retryable: true` (the flaps worth riding out), but a **failed DNS
  lookup is `1` + `retryable: false`** — an unresolvable host is a
  misconfiguration, and marking it retryable would send a harness into an
  infinite loop over a typo'd `--base`.

- **The two transport budgets are not symmetric, and that is load-bearing.**
  Verified against dio's `IOHttpClientAdapter`: `receiveTimeout` is an
  *inactivity* bound, but `sendTimeout` wraps `addStream(body)` and so caps
  **total upload duration** — a healthy but slow uplink aborts at the deadline
  while bytes are still flowing. They therefore get separate defaults (receive
  60 s, send 300 s, connect 15 s). Sharing one 60 s budget would demand ~87 KB/s
  to publish a 5 MiB document and would break byte-exact publishing, the CLI's
  headline feature, on exactly the large files it exists to serve. `--timeout`
  can only ever *lower* a budget.
- **`--json` is a uniform contract, not a per-command courtesy** (since 0.4.0).
  It was honored by 6 of 14 commands, and inconsistently *within* one — `read
  --as source` returned JSON while `--as text` returned a raw body — and `-o`
  was silently a no-op in JSON mode. The rule now: **every** command in `--json`
  emits exactly one JSON object, to stdout or to `-o`; every failure emits
  exactly one error envelope (above) to stderr; `-o` always means "write the
  payload here." This is the CLI's headless contract, so it belongs in the
  design note and not only the README — a harness that has to special-case which
  verbs speak JSON is a harness that will eventually parse prose.
- **Testability is designed in, in two places that look like over-engineering
  and are not.** (1) I/O capture is a **runner-scoped** `HasCommandIo` seam
  rather than `IOOverrides` or a static: both of those are process-global, so
  two concurrent test suites would interleave into each other's buffers. (2)
  **One Dio per invocation** — dio refuses requests after `close()`, and every
  command closes in a `finally`, so a shared long-lived client would work in
  production and fail on the second test in a file. Neither is a "simplify me"
  target.
- **Script profiles: report what happened, not what should happen.** The server
  isolates a scripted document with response headers (CSP, `sandbox`), and the
  CLI's job is to take bytes away from those headers, so it has to say what the
  bytes are. Four choices:
  - *A write reports the response's `script_profile`,* never a prediction from
    the flag. Whether an agent key may write `scripted`, and whether an omitted
    profile inherits, are server policy that has already changed between
    releases; an older server ignores `X-Doc-Script-Profile` outright. Comparing
    requested, previous and stored covers every one of those servers with no
    version check.
  - *`--accept-scripted` is a separate flag, off by default.* Sending
    `X-Accept-Script-Profile` on every HTML read would defeat the fail-safe it
    belongs to. It is rejected without `--as html`, where it could mean nothing.
  - *A withheld placeholder is a failure, not a body.* It arrives as a `200` with
    valid HTML, so passing it through would write a "view this elsewhere" page
    under the document's name and exit 0. It is raised in `client.readRaw`, so no
    caller can forget the check. Detection is the presence of
    `X-Script-Withheld`, so a server without the feature behaves exactly as it
    did.
  - *The live-script warning survives `--accept-scripted`.* The flag speaks for
    whoever ran the command, not for whoever opens the file later.
- **A write reports the publication gap from its own response.** Contract 4.0.0
  puts `visibility` and `published_version` on every write, so "stored as v8,
  readers still see v4" is now a statement of fact. It replaces a comparison of
  the preflight's two version numbers, which `--force`, `--if-match` and `edit`
  never ran, and which could not see the most common case: the first unpublished
  write to a fully published document.
- **Two markdown reads, always labelled.** The keyless twin serves the
  *published* version and `/text` the *current* one. Keyed `read` stays on
  `/text`, since an agent about to write needs what it is writing onto; a note
  on stderr and `version_kind` under `--json` say which one was returned. A
  rejected key is an error, never a fall-back: silently swapping current for
  published is the one mistake here a caller could not detect. The twin's
  version comes from its front matter, because its `ETag` is an opaque validator
  whose format has already changed once.
- **A URL is an identifier, and the key stays home** (`doc_ref.dart`). Commands
  accept `/d/…` and `/s/…` links on the configured base. For any other origin,
  `read` builds a client that has no key, and everything else is a usage error.
  Sending the key to whatever host a pasted link names would hand the whole
  corpus to it. Redirects are reported rather than followed for the same reason.
  The refusal names no flag: whoever wrote the link chose that host, so advice
  on how to reach it with a key would be advice on their behalf.
- **A key is bound to the origin it was configured for** (`mergeConfig`). Base
  and key used to resolve independently, so redirecting the base took the stored
  key along. Now a key's origin is the base that applies when only its own source
  and the ones below it are consulted (environment → profile → default), and the
  key is withheld when the base in effect is anywhere else. The rule covers a
  base from the environment over a profile's key as well as `--base`, since both
  redirect one invocation. `--key` is exempt: it was typed next to the base it is
  for. The cost is that a profile with a key and no base belongs to the default
  deployment, so a self-hoster needs `config set base`; the error says so by
  naming both origins. A withheld key is a usage error (`64`), not `77`: the
  credential is fine, the command line doesn't match it.
- **Another host's words are not the CLI's.** When a keyless read of a foreign
  link fails, the CLI prints fixed text with the HTTP status, under one code
  (`cli_foreign_host`), and never exits `77`. An agent reads an error message, a
  `hint` field or "you need a key" as coming from its own tool, so none of that
  may be written by a server the user never configured. A successful read passes
  the document on, labelled with its `origin`.
- **Other people's text is defused for a terminal, never for a program**
  (`terminal.dart`). Titles, snippets, notes and diffs are written by whoever
  holds a key. `Output.result` and the stderr helpers replace control and bidi
  characters with `<U+001B>`-style markers, so a new command gets this without
  asking. `diff` also marks zero-width characters, because it is what someone
  approves a change from; elsewhere they are left alone, since emoji and
  right-to-left text need them. Document bodies get the same treatment when
  stdout is a terminal (`Output.body`) and are byte-exact to a pipe or `-o`.
  `--json` is the exact text, with DEL, C1 and bidi controls as `\u` escapes,
  which `dart:convert` leaves raw. Each line of a note sits behind a `|` gutter,
  so a body can't imitate the next note's header, and the payload line has a
  different one (`=`), so a body can't imitate that either.
- **Terminal detection for the filter uses `stdioType`, not `hasTerminal`.** The
  latter is false on a terminal that reports no window size, which many
  pseudo-terminals in CI and agent harnesses are.
- **`diff` says what its text leaves out.** Truncation, a markup-only change, a
  changed title or script profile, and the markdown view's omission of large
  scripts all go to stderr. It exits `0` on a difference: in this CLI a non-zero
  code means failure, and a third meaning for `1` would break callers.
- **No `visibility`/`publication` list filters**, though `GET /d` accepts them
  from an agent key. They are harmless reads, but the rule that the CLI never
  grows a visibility flag is easier to keep whole than to qualify; `--json` rows
  carry both fields. A test walks every command and flag for the banned verbs.
- **A 2xx that doesn't decode is explained, and a write says it happened.** The
  generated models treat every required field as present, so a server older than
  the pin used to surface as `type 'Null' is not a subtype of type 'String'`.
  On a write that error is dangerous as well as opaque, because the document is
  already stored and a retried `publish` makes a second one: the envelope is
  `cli_bad_response` with `stored: true`, the `public_id` and the version.
- **A keyless 404 on `/raw` mentions the key.** In multi-origin mode the server
  requires a key on app-origin `/raw` even for public documents, and refuses with
  the same opaque 404 as a missing one. The CLI adds the one fact it holds, that
  it sent no key; it can't and doesn't claim which case applies.
- **File arguments are path-confined** (`paths.dart`, since 0.3.0). Every
  user-supplied file path (`publish`/`update <file>`, `-o <file>`) must resolve
  — **after symlink resolution** — under a single allowed root: the CWD, or
  `SLOPCAFE_PATH_ROOT` when set (must exist; canonicalized). Sandboxed agents
  drive this CLI and their harness can't see inside the process, so without the
  guard `slopcafe publish ~/.ssh/id_rsa` exfiltrates anything the process can
  read. There is deliberately **no off-switch**: the initial build registered
  `--unsafe-paths` + `SLOPCAFE_UNSAFE_PATHS=1`, but both were commented out
  before release (operator decision) — a built-in disable is a free escape
  hatch for exactly the callers the guard targets. The commented plumbing in
  `runner.dart` / `command_base.dart` / `paths.dart` is the re-add seam if a
  real need appears; if restored, the hatches must not become config-file
  settings (a stored knob is invisible at call time). `SLOPCAFE_PATH_ROOT` is
  itself hardened so the widening knob can't be spelled into an off-switch
  (`pathRootRejection`): the root must be an **ancestor or descendant of the
  CWD** (no unrelated subtrees), never the filesystem root, and must not
  contain `$HOME` — on a dev machine `~/Repos` is grantable but `~` (and
  `~/.ssh` with it) is not. Still not a hard security boundary — argv/env
  control ultimately implies running arbitrary code — but the residual widening
  is bounded (along the CWD's lineage, below home) and every use is an
  explicit, visible act in the invocation a harness permission prompt or audit
  log shows, never the silent default. Both chokepoints (`readInput`/`emitBody` in
  `command_base.dart`) read/write the *canonical* path the check approved, so a
  symlink can't split "what was checked" from "what was opened". An output target
  that is itself a link is refused outright, because a dangling one resolves to
  nothing that could be checked. Internal CLI
  paths (the XDG config file) are not confined — only command-line values.
  stdin/stdout (`-`) always pass.

## The dart:io header limitation (a real constraint)

The backend reads `X-Doc-*` metadata as **UTF-8** (issue #31) because browsers
and `curl` send raw bytes. **`dart:io`'s `HttpClient` rejects any header-value
byte ≥ 0x80** (a `FormatException`), so a Dart process *cannot* transmit a
non-ASCII title/description via a header at all — the latin1 round-trip trick
that works elsewhere is impossible here. The CLI therefore validates metadata up
front and **fails with actionable guidance** instead of an opaque transport
error: for a non-ASCII title, author it as the document's H1 and omit `--title`
(the server derives it); the document **body** is unaffected (it's a byte
stream). `--tags`/`--slug` are ASCII-only by the backend's own charset rules, so
only title/description are touched. A custom raw-socket dio adapter could lift
this, but it's not worth the fragility for v1.

This is **working-as-intended** in the Dart SDK, not a bug we can wait out:
[dart-lang/sdk#53914](https://github.com/dart-lang/sdk/issues/53914) (closed —
the maintainers' stance: header field values "do not define any encoding… it is
the user's responsibility to encode" non-ASCII), with the history in
[#41688](https://github.com/dart-lang/sdk/issues/41688) (a 2020 change made the
validator strict; Dart *used* to pass header bytes through as Latin-1) and the
open RFC 5987 request [#55156](https://github.com/dart-lang/sdk/issues/55156).
Verified empirically on Dart 3.12.1: the outgoing validator throws on **every**
byte ≥ 0x80 — even a single Latin-1 code unit (`0xE9`) — so the
`latin1.decode(utf8.encode(value))` round-trip a maintainer once suggested no
longer passes validation either. (The same wall applies to the Flutter app if it
ever sets a non-ASCII `X-Doc-*` via a `dio`/`HttpClient` header.)

## The missing-`Accept` header (why the client sends `Accept: */*`)

`dart:io`'s `HttpClient` sends **no `Accept` header** by default (unlike `curl`,
which sends `Accept: */*`, or a browser). Cloudflare treats a request with no
`Accept` header differently: it serves `/d/:id/raw` (and `/text`, `/source`) via
a chunked/transform path that **strips the strong `ETag`** the Worker set — the
version signal simply vanishes before the response reaches the client. The Worker
is not involved and not at fault (verified: an authed `HEAD` from `curl` returns
`ETag: "v<n>"`; the identical request from `dart:io` comes back with no `ETag`,
and replaying `dart:io`'s exact header set from `curl` — same `Accept`-less
request — reproduces the strip).

Because the CLI reads a version out of that `ETag` (the `currentVersion`
fallback behind `update --if-match auto` — the preferred source is now the
`X-Doc-Current-Version` header, per the `--if-match auto` note above — and the
`version` field on every read), the missing header made `update --if-match auto`
fail with **"no ETag" even for a single writer**, and left every read's reported
version silently `null`. The fix is a one-liner: the client sends `Accept: */*`
on every request (see `client.dart` `BaseOptions.headers`) — exactly what
`curl`/browsers send. With it present the
tag survives (Cloudflare weakens it to `W/"v<n>"` under gzip, which
`parseVersionTag` already handles; the CLI re-synthesizes a fresh strong
`"v<n>"` for the outgoing `If-Match`, so the server's strong-only rule is met).
Note `Accept: text/html` did **not** restore the tag in testing — only `*/*` —
so keep it broad. (`edit --if-match auto` sidesteps this entirely by reusing the
source-read version, per the `--if-match auto` note above; the header still
matters for `update`'s `ETag` fallback — the case where a private document or an
older backend is the one being written — and for the reported read version.)

## Testing

- **Unit** (`test/format_test.dart`, `test/config_test.dart`): format inference,
  ETag/If-Match parsing, the ASCII-header guard, the full config precedence
  matrix, config round-trip, key redaction.
- **Mock-HTTP** (`test/client_test.dart`): a capturing dio `HttpClientAdapter`
  asserts exact request *shape* — method, path, `Authorization`,
  `X-Content-SHA256` = `sha256(body)`, content-length, `X-Doc-*` three-state,
  `If-Match`, the `--if-match auto` preflight preferring `X-Doc-Current-Version`
  over the `ETag` (and still falling back to the `ETag` rather than failing when
  the header is absent), the discovery query params (`GET /d` +
  `GET /d/search`), the `resolveDocId` id-passthrough / ambiguous-probe /
  slug-lookup branches, and error-envelope → `CliException`/exit-code mapping —
  with no network.
- **Path guard** (`test/paths_test.dart`): the pure containment check (the
  `/a/bc`-vs-`/a/b` prefix trap, trailing-separator root, case-insensitive
  mode), root resolution (`SLOPCAFE_PATH_ROOT` canonicalized + must-exist; a
  pin that the disabled `SLOPCAFE_UNSAFE_PATHS` off-switch is *ignored*), the
  pure `pathRootRejection` matrix (fs-root / unrelated-subtree / contains-home
  rejections, ancestor widening, Windows drive-root case-insensitivity), and
  real-filesystem escapes against temp dirs — `../` traversal, symlinks
  pointing out of the root (input, existing output, and
  new-output-under-a-symlinked-parent, a link as the target), and the reserved null-root passthrough.
- **Edit logic** (`test/edit_test.dart`): the pure `applyEdits` find/replace
  (unique-or-`--replace-all`, missing/empty/non-unique rejection, literal
  replacement), the `--find`/`--replace` parser (comma-bearing values stay a
  single verbatim value — `addMultiOption` is `splitCommas: false`, otherwise a
  comma in a replacement over-splits into a phantom pair and the counts mismatch),
  and `looksLikePublicId` shape detection (`looksLikeSlug` + the
  `isAmbiguousDocIdentifier` 22-char-overlap cases live in
  `test/format_test.dart`).
- **Command output contract** (`test/commands_test.dart`) and **failure
  contract** (`test/cli_errors_test.dart`), over the injected-Dio harness in
  `test/support/` (`cli_harness.dart` + `fixtures.dart`). This layer had **zero**
  coverage through 0.3.x — and it is the exact seam every 0.4.0 defect lived in
  (the `--json`/`-o` inconsistencies, the prose-only errors). The `-o` and
  `--json` assertions are mutation-checked, so they fail if the behavior is
  reverted rather than merely passing by construction.
- **Read envelope** (`test/read_envelope_test.dart`) and **pack rendering**
  (`test/pack_render_test.dart`): the two pure shapes the discovery verbs emit.
- **Generator** (`test/generate_api_test.dart`): schema shape → Dart type over
  miniature specs (both nullable spellings, arrays, inline objects, `$ref`s, the
  abort on an unmappable shape), plus `DocumentListing` from the real pinned spec.
- **Script profiles** (`test/script_profile_test.dart`): every read/write message
  against both kinds of server (returns scripted HTML / withholds it; honours the
  profile header / ignores it), including that stdout is never touched.
- **Public reads and links** (`test/public_read_test.dart`): above all that no
  request to another origin carries the key (from a link, `--base` or the
  environment), that a foreign host's words don't reach the output, and which
  version each read reports. `test/config_test.dart` has the full matrix of where
  the key and the base came from.
- **Notes, diff and terminal safety** (`test/notes_diff_test.dart`).
- **Version drift** (`test/version_test.dart`): pins `runner.dart`'s `cliVersion`
  to `pubspec.yaml`'s `version:` — they once read 0.3.0 and 0.1.0, so neither
  `--version` nor `dart pub global list` could tell an operator which build was
  installed — and `contractVersion` to `tool/CONTRACT_VERSION`, so the CLI can't
  claim a contract its generated models weren't built from.
- **Live** (`cli/tool/live_check.sh`): every command against a local Worker the
  script starts itself, in single-origin mode, with per-document origins and
  scripts on, and with scripts switched off over the same corpus. Run it after a
  re-pin: the fixtures can only confirm what we believe the server says. It is
  not in CI, and has no option to target a deployment.

## Not bundled, not mirrored

This note is repo-only (it presumes repo access), like `cloudflare-setup.md` —
**not** mirrored on Slopcafe. The CLI is a *consumer* of the HTTP API and adds no
API surface, so it triggers none of the wire/spec sync obligations; `cli/`'s own
README is the user-facing doc and travels with the future repo split.

## Deferred

- Extract a shared `slopcafe_api` package if a single model source across the app
  and CLI becomes worthwhile.
- A custom dio adapter for raw (UTF-8) header bytes, if non-ASCII metadata over
  the CLI ever matters more than the H1-derive workaround.
- Operator-token mode (would unlock list/search/delete) — only if the CLI's
  single-principal scope proves too narrow.
