// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for the MCP failure contract across the MCP source set.
//
// The problem this guards: every tool description advertises named error codes
// (`slug_taken`, `edit_not_unique`, `version_not_found`, `bad_query`) and an
// agent is expected to branch on them. MCP failures are `isError` results,
// which the SDK exempts from the tool's success outputSchema validation, so the
// shared constructor must supply both contracts itself: stable structured code
// for machines, and code-prefixed text for legacy clients and humans.
//
// The MCP modules import the SDK and the document cores (which import the WASM sanitizer),
// so they cannot be loaded under the strip-types runner. These checks therefore
// read the assembled source set as TEXT — deliberately, because that means they
// fail when the REAL handlers drift, not when a copy does. They pin properties:
//
//   1. textError() is the single dual-representation site: structural `error`
//      plus the legacy `${code}: ${text}`.
//   2. Every textError() CALL passes a code — a `*.code` expression or a
//      literal. This is the one that rots: a new failure branch is exactly where
//      someone forgets.
//   3. Every code that can reach the wire — literals at call sites, and every
//      `case` label in the translate* switches whose `err.code` is threaded
//      through — is in the known vocabulary (ErrorCodeSchema plus the
//      MCP-only codes core surfaces that have no HTTP twin). Combined with (1)
//      and (2), that IS "each translate* return is emitted prefixed with its
//      err.code".
//   4. No translate* message restates its own code (the "invalid_slug: invalid
//      slug: …" stutter), which is what makes the prefix readable.
//   5. Unexpected catches log only a literal tool name and one of two fixed
//      classification codes — never an arbitrary thrown value.
//
// Plus the visibility echo: the four MCP envelopes must carry `visibility`, and
// the write descriptions must say documents are born private and name the
// operator action. Documents are born private on this deployment, an agent key
// reads everything, and without that field + that sentence the default cold
// session ends by handing a human a URL that 404s.
//
// Plus the MCP Apps wiring (SEP-1865): view_document must carry BOTH `_meta`
// spellings of the tool→template link, and the ui:// template must be
// registered with the exact profile MIME — hosts key on those strings, and
// nothing else in the suite would notice them drifting.
//
// Plus tool annotations (GitHub issue #51): every registerTool call must
// declare `annotations`, and the readOnlyHint boundary must land on exactly
// the five read tools — a WRONG readOnlyHint on a write tool could get a
// host to auto-approve a mutation, so a new tool landing un-tiered (or
// mis-tiered) is a safety regression, not a style nit.

import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import {
  ErrorCodeSchema,
  McpEditResponseSchema,
  McpReadDocumentResponseSchema,
  McpViewDocumentResponseSchema,
  McpWriteResponseSchema,
} from "../src/contract.ts";
import { MCP_ONLY_ERROR_CODES, textError } from "../src/mcp-error-result.ts";
import { readMcpSource } from "./support/mcp-source.mjs";

let fails = 0;

function check(label, cond, detail) {
  console.log(`${cond ? "ok  " : "FAIL"} ${label}`);
  if (!cond) {
    if (detail) console.log(`  ${detail}`);
    fails++;
  }
}

const src = readMcpSource();

// Codes MCP emits that the HTTP door has no equivalent for: core-internal
// result codes the HTTP wrappers map onto status codes instead (version_conflict
// → 412 precondition_failed) or that only exist on the MCP-only surfaces
// (edit_document's find/replace codes). These are legitimate tokens for an agent
// to branch on, so they extend the vocabulary rather than failing the scan.
//
// `version_not_found` used to live here. It no longer does: the 2.0 window made
// it a first-class `ErrorCode` (ledger entry 7), emitted by the operator door's
// restore + promote routes, so it now arrives through ErrorCodeSchema.options.
const MCP_ONLY_CODES = new Set(MCP_ONLY_ERROR_CODES);
const VOCABULARY = new Set([...ErrorCodeSchema.options, ...MCP_ONLY_CODES]);

// ----- 1. textError is the single dual-representation site ------------------

for (const [label, code, message] of [
  ["validation", "invalid_slug", "may only contain lowercase letters"],
  ["conflict", "version_conflict", "current is v3"],
  ["edit recovery", "edit_not_unique", "old_string matches 2 times"],
]) {
  const result = textError(code, message);
  check(`${label} error keeps code-prefixed text`, result.content[0]?.text === `${code}: ${message}`);
  check(`${label} error carries the structural code`, result.structuredContent.error === code);
  check(`${label} error is marked isError`, result.isError === true);
  check(
    `${label} structured error carries no prose or submitted content`,
    Object.keys(result.structuredContent).join(",") === "error",
  );
}

// ----- 2. every call site passes a code --------------------------------------
// Matches `textError(` followed by its first argument. Two legal shapes: a
// dotted `.code` read off a Result/parse failure, or a bare snake_case literal.

// Comment lines mention `textError(code, text)`; drop them so only real call
// sites are scanned.
const codeOnly = src
  .split("\n")
  .filter((line) => {
    const t = line.trim();
    return !t.startsWith("//") && !t.startsWith("*") && !t.startsWith("/*");
  })
  .join("\n");

const CALL_RE = /textError\(\s*([^,)\n]+)\s*,/g;
const callArgs = [];
for (const m of codeOnly.matchAll(CALL_RE)) callArgs.push(m[1].trim());

check("found the textError call sites", callArgs.length >= 20, `found ${callArgs.length}`);

const literalCodes = new Set();
const badFirstArgs = [];
for (const arg of callArgs) {
  if (/^"[a-z][a-z0-9_]*"$/.test(arg)) {
    literalCodes.add(arg.slice(1, -1));
  } else if (/^[A-Za-z_$][\w$]*\.code$/.test(arg)) {
    // e.g. result.code / parsed.code / err.code — threaded from the Result.
  } else if (/^[\w$.]+\.code === "[a-z_]+" \? "[a-z_]+" : "[a-z_]+"$/.test(arg)) {
    // The one conditional remap (load_context_pack's root_retired → slug_retired).
    for (const m of arg.matchAll(/\? "([a-z_]+)" : "([a-z_]+)"/g)) {
      literalCodes.add(m[1]);
      literalCodes.add(m[2]);
    }
  } else {
    badFirstArgs.push(arg);
  }
}
check(
  "every textError call passes a contract code first",
  badFirstArgs.length === 0,
  badFirstArgs.length > 0 ? `not a code: ${badFirstArgs.join(" | ")}` : undefined,
);

const orphanLiterals = [...literalCodes].filter((c) => !VOCABULARY.has(c)).sort();
check(
  `every literal code at a call site is in the vocabulary (${literalCodes.size} scanned)`,
  orphanLiterals.length === 0,
  orphanLiterals.length > 0 ? `unknown: ${orphanLiterals.join(", ")}` : undefined,
);

// ----- 3. every translate* case label is a real code -------------------------
// The three switches are what `result.code` can be when threaded to textError,
// so their case labels are exactly the tokens an agent will see prefixed.

const TRANSLATORS = [
  "translatePublishError",
  "translateUpdateError",
  "translateEditError",
  "translateSetStatusError",
];
for (const name of TRANSLATORS) {
  const start = src.indexOf(`function ${name}(`);
  if (start === -1) {
    check(`${name} exists`, false);
    continue;
  }
  // Body runs to the next top-level `\n}` after the declaration.
  const end = src.indexOf("\n}", start);
  const body = src.slice(start, end);
  const cases = [...body.matchAll(/case "([a-z_]+)":/g)].map((m) => m[1]);
  check(`${name} has cases`, cases.length > 0, `found ${cases.length}`);
  const orphans = cases.filter((c) => !VOCABULARY.has(c)).sort();
  check(
    `${name}: every case label is in the vocabulary (${cases.length} cases)`,
    orphans.length === 0,
    orphans.length > 0 ? `unknown: ${orphans.join(", ")}` : undefined,
  );

  // 4. No message may restate its own code — textError already prefixes it, and
  // "invalid_slug: invalid slug: may only contain…" is how that reads.
  const stutters = [];
  for (const m of body.matchAll(/case "([a-z_]+)":\s*\n\s*return\s*\(?\s*[`"]([^`"\n]*)/g)) {
    const [, code, message] = m;
    const words = code.split("_").join(" ");
    if (message.toLowerCase().startsWith(`${code}:`) || message.toLowerCase().startsWith(`${words}:`)) {
      stutters.push(code);
    }
  }
  check(
    `${name}: no message restates its own code`,
    stutters.length === 0,
    stutters.length > 0 ? `stutters: ${stutters.join(", ")}` : undefined,
  );
}

// ----- 5. unexpected-throw logging ------------------------------------------
// An Error message/stack can contain document content, SQL, or another
// input-derived value. A thrown non-Error may itself be arbitrary user data.
// Every catch must therefore converge on the bounded logger, and the logger
// must not inspect or stringify the value beyond the non-invoking `typeof`
// classification pinned here.
const registeredToolNames = [...src.matchAll(/server\.registerTool\(\s*\n?\s*"([a-z_]+)"/g)].map(
  (m) => m[1],
);
const unexpectedLogCalls = [
  ...src.matchAll(/logUnexpectedMcpThrow\("([a-z_]+)",\s*err\);/g),
].map((m) => m[1]);

check(
  "every registered tool catch uses the bounded unexpected-throw logger",
  unexpectedLogCalls.length === registeredToolNames.length &&
    unexpectedLogCalls.every((name) => registeredToolNames.includes(name)) &&
    registeredToolNames.every((name) => unexpectedLogCalls.includes(name)),
  `registered: ${registeredToolNames.join(", ")}; logged: ${unexpectedLogCalls.join(", ")}`,
);
check(
  "unexpected catches never stringify the thrown value",
  !/String\(err\)/.test(src) && !/JSON\.stringify\(err\)/.test(src),
);

const loggerStart = src.indexOf("function logUnexpectedMcpThrow(");
const loggerEnd = src.indexOf("\n}", loggerStart);
const loggerBody = loggerStart === -1 ? "" : src.slice(loggerStart, loggerEnd + 2);
const fixedThrowCodes = new Set(
  [...loggerBody.matchAll(/"(internal_(?:object|primitive)_throw)"/g)].map((m) => m[1]),
);
check(
  "the bounded unexpected-throw logger exists and accepts only known tool names",
  /function logUnexpectedMcpThrow\(tool: McpToolName, thrown: unknown\): void/.test(src),
);
check(
  "the logger emits only the tool tag plus a fixed classification code",
  loggerBody.includes("console.error(`mcp.${tool}.threw`, code);") &&
    fixedThrowCodes.size === 2 &&
    fixedThrowCodes.has("internal_object_throw") &&
    fixedThrowCodes.has("internal_primitive_throw"),
);
check(
  "the logger never reads a property from or coerces the thrown value",
  !/thrown\s*(?:\.|\[)/.test(loggerBody) &&
    !/(?:String|JSON\.stringify)\(\s*thrown\s*\)/.test(loggerBody),
  loggerBody,
);

// ----- 6. the visibility echo ------------------------------------------------

for (const [label, schema] of [
  ["McpWriteResponse", McpWriteResponseSchema],
  ["McpEditResponse", McpEditResponseSchema],
  ["McpReadDocumentResponse", McpReadDocumentResponseSchema],
  ["McpViewDocumentResponse", McpViewDocumentResponseSchema],
]) {
  check(`${label} carries visibility`, "visibility" in schema.shape);
  const r = schema.safeParse({ visibility: "teapot" });
  check(`${label}.visibility rejects a non-visibility value`, r.success === false);
}

// A private doc's URL 404s for a logged-out human. The write descriptions are
// the only place a cold agent learns that, and the operator action is the half
// that stops it flailing for a tool parameter that deliberately doesn't exist.
for (const tool of ["publish_document", "update_document"]) {
  const start = src.indexOf(`"${tool}",`);
  const end = src.indexOf("inputSchema:", start);
  const decl = src.slice(start, end);
  check(`${tool} description says documents are born private`, /PRIVATE/.test(decl));
  check(
    `${tool} description names the operator action`,
    /\/manage/.test(decl) && /admin\/documents\/:id\/visibility/.test(decl),
  );
}

// Visibility is READ-ONLY to agents by operator decision — echoed, never set.
// Only the operator may publish a document to the world, so no tool may declare
// a `visibility` input that could REACH a document (which is what threading
// publishDocumentCore's visibilityOverride from here would require).
//
// The one legal occurrence is `list_documents`' FILTER, which narrows rows the
// agent already receives (every listing row has carried `visibility` since
// migration 0011) and cannot write anything. That distinction is the whole
// point, so the guard is keyed per-tool rather than "the token appears
// nowhere": a blanket ban would have to be relaxed by deleting the check, and
// the next person to relax it would relax it for a write tool.
const inputSchemaBlocks = new Map();
const INPUT_SCHEMA_RE = /inputSchema:\s*(?:z\.strictObject\()?\{/g;
for (const match of src.matchAll(INPUT_SCHEMA_RE)) {
  const i = match.index;
  // Walk back to the registerTool call this schema belongs to and read its name.
  const decl = src.lastIndexOf("server.registerTool(", i);
  const name = /server\.registerTool\(\s*\n?\s*"([a-z_]+)"/.exec(src.slice(decl, i))?.[1];
  inputSchemaBlocks.set(name ?? `unknown@${i}`, src.slice(i, src.indexOf("outputSchema:", i)));
}
check("found all twelve inputSchema blocks", inputSchemaBlocks.size === 12, `found ${inputSchemaBlocks.size}`);

// 3.0 makes `slug` the identity field on every document-addressing tool and
// moves the destructive rename to `new_slug`. The write-target schemas
// are strict specifically so a stale 2.x payload cannot have `document_slug`
// silently stripped and reinterpret its old rename-shaped `slug` as identity.
for (const tool of ["update_document", "edit_document", "set_document_tags", "set_document_status", "add_document_note"]) {
  const block = inputSchemaBlocks.get(tool) ?? "";
  check(`${tool} rejects unknown legacy identity fields`, block.startsWith("inputSchema: z.strictObject({"));
  check(`${tool} uses slug as identity`, /\bslug:\s*SLUG_IDENTITY_FIELD/.test(block));
  check(`${tool} does not advertise document_slug`, !/\bdocument_slug\s*:/.test(block));
}
for (const tool of ["update_document", "edit_document"]) {
  check(
    `${tool} separates rename as new_slug`,
    /\bnew_slug:\s*NEW_SLUG_FIELD_UPDATE/.test(inputSchemaBlocks.get(tool) ?? ""),
  );
}

// The script profile (QL-871 PR 4b): exactly the two whole-body writes select
// it. edit_document inherits, and no curation or read tool may take it.
check(
  "script_profile is an input of publish_document and update_document only",
  JSON.stringify([...inputSchemaBlocks].filter(([, b]) => /\bscript_profile\s*:/.test(b)).map(([n]) => n).sort()) ===
    JSON.stringify(["publish_document", "update_document"]),
);
check(
  "publish_document passes no visibility override alongside it",
  /undefined,\s*waitUntil,[^\n]*\n\s*false,[^\n]*\n\s*script_profile,/.test(src),
);

// Where a read-only classification FILTER is allowed. Nothing else may name it.
const VISIBILITY_FILTER_TOOLS = new Set(["list_documents"]);
const settableVisibility = [...inputSchemaBlocks]
  .filter(([name, b]) => !VISIBILITY_FILTER_TOOLS.has(name) && /\bvisibility\s*:/.test(b))
  .map(([name]) => name);
check(
  "no tool outside the read filter declares a visibility input",
  settableVisibility.length === 0,
  settableVisibility.length > 0 ? `declares visibility: ${settableVisibility.join(", ")}` : undefined,
);
// …and the one that does must be a filter over the two states, not a setter:
// it may not be threaded into a write core.
const listBlock = inputSchemaBlocks.get("list_documents") ?? "";
check(
  "list_documents' visibility input is an enum filter",
  /visibility:\s*VISIBILITY_FILTER_FIELD/.test(listBlock),
);
check(
  "the visibility filter field says it cannot set the field",
  /VISIBILITY_FILTER_FIELD = z[\s\S]{0,900}?cannot set the field/.test(src),
);

// The publication pointer is the same class of authority as visibility, and the
// curation tools (set_document_tags / set_document_status) are exactly the
// precedent someone would argue from to add a third classification input. There
// is no agent-reachable promote and none may be added — see migration 0018.
// `publication` (the pending/current read filter) is deliberately NOT this
// token: it selects rows by the pointer's relationship to current_ver and can
// name no version, so it cannot express a promote.
check(
  "no tool declares a published-version input",
  [...inputSchemaBlocks.values()].every((b) => !/\bpublished_(ver|version)\s*:/.test(b)),
);

// ----- 7. the MCP Apps wiring (SEP-1865) -------------------------------------
// Hosts key on exact strings here: the extension id, the ui:// URI, the
// profile MIME, and the two `_meta` spellings of the tool→template link (each
// generation of host reads only its own key — registerAppTool emits both).
// None of this is reachable by the type system, so pin it as text.

check(
  "UI_RESOURCE_URI is the ui:// template address",
  /const UI_RESOURCE_URI = "ui:\/\/slopcafe\/document-view\.html"/.test(src),
);
check(
  "UI_RESOURCE_MIME is exactly the SEP-1865 profile MIME",
  /const UI_RESOURCE_MIME = "text\/html;profile=mcp-app"/.test(src),
);
check(
  "the tool→template _meta carries BOTH spellings at the ui:// URI",
  /ui: \{ resourceUri: UI_RESOURCE_URI \}/.test(src) &&
    /"ui\/resourceUri": UI_RESOURCE_URI/.test(src),
);
// The template _meta rides `view_document` and NOTHING else. It used to ride
// the three content writes too (the post-publish inline preview); that was
// withdrawn because current UI hosts render a long document badly, so a write
// result must stay ordinary structured content. Both directions are pinned:
// view_document keeps the link, and the writes must not silently regain it.
// Each registration block runs from the tool name to its handler's arrow; the
// handler runs from there to the next registerTool.
const toolBlock = (name) => {
  const s = src.indexOf(`"${name}",`);
  if (s === -1) return null;
  const h = src.indexOf("async (", s);
  const next = src.indexOf("server.registerTool(", h);
  return { config: src.slice(s, h), handler: src.slice(h, next === -1 ? src.length : next) };
};
{
  const b = toolBlock("view_document");
  check(
    "view_document links the app template via the shared _meta constant",
    b !== null && /_meta: DOC_VIEW_TOOL_META/.test(b.config),
  );
}
for (const tool of ["publish_document", "update_document", "edit_document"]) {
  const b = toolBlock(tool);
  check(
    `${tool} does NOT carry the template _meta (no post-publish inline preview)`,
    b !== null && !/_meta: DOC_VIEW_TOOL_META/.test(b.config),
  );
}
check(
  "exactly one tool carries the template _meta (no drive-by additions)",
  (src.match(/_meta: DOC_VIEW_TOOL_META/g) ?? []).length === 1,
);
// Feature B (model-context split): view_document is the ONE tool whose
// model-facing text block slims to a summary (structuredOkAppSummary); the
// three write envelopes are small and agents parse them, so they must keep
// the full structuredOk mirror. (`structuredOk(` cannot match the slim
// helper's name — the next char there is "A".)
check(
  "view_document's success path uses the slim app-summary helper",
  /structuredOkAppSummary\(/.test(toolBlock("view_document")?.handler ?? ""),
);
for (const tool of ["publish_document", "update_document", "edit_document"]) {
  const h = toolBlock(tool)?.handler ?? "";
  check(
    `${tool} still mirrors its full envelope (plain structuredOk)`,
    /structuredOk\(/.test(h) && !/structuredOkAppSummary\(/.test(h),
  );
}
// The template resource itself: registered at the ui:// URI with the exact
// MIME on the listing config AND the read content item.
//
// The receiver is `mcpServer`, not `server`: since the ?tools= toolset gate
// (issue #59) `server` names a registration gate that wraps ONLY registerTool,
// so resources go on the real McpServer. That split is deliberate — a narrowed
// connection must still serve the ui:// template, since an Apps host may
// prefetch it (test/e2e/mcp-toolset.sh proves it does).
const rrStart = src.indexOf("mcpServer.registerResource(");
const rrBlock = rrStart === -1 ? "" : src.slice(rrStart, src.indexOf(");", rrStart));
check("the ui:// template resource is registered", rrStart !== -1);
check(
  "registerResource uses the ui:// URI and the profile MIME (listing + contents)",
  /"document-view",\s*\n\s*UI_RESOURCE_URI,/.test(rrBlock) &&
    (rrBlock.match(/mimeType: UI_RESOURCE_MIME/g) ?? []).length === 2,
);
// The capability advertisement: resources + the extension key.
check(
  "capabilities declare resources and the io.modelcontextprotocol/ui extension",
  /resources: \{\},\s*\n\s*extensions: \{ "io\.modelcontextprotocol\/ui": \{\} \}/.test(src),
);
// The template itself (read as text, like src above). Two one-token
// properties a refactor could drop silently, neither reachable by any other
// test: the nested document iframe must never gain script execution (the
// sandbox is the wall behind the sanitizer — an empty-ish sandbox is what
// lets us inject H at all), and the bridge must keep its parent-source gate
// (a hostile sibling iframe could otherwise forge a tool-result into the
// render path).
const tplPath = fileURLToPath(new URL("../src/mcp-app-template.html", import.meta.url));
const tpl = readFileSync(tplPath, "utf8");
check(
  "the template's doc iframe is sandboxed with exactly allow-same-origin",
  /<iframe id="doc"[^>]*sandbox="allow-same-origin"[^>]*>/.test(tpl),
);
check(
  "allow-scripts appears nowhere in the template",
  !/allow-scripts/.test(tpl),
);
check(
  "the bridge gates inbound messages on ev.source === window.parent",
  tpl.includes("if (ev.source !== window.parent) return;"),
);

// ----- 8. tool annotations (ToolAnnotations hints, GitHub issue #51) --------
// readOnlyHint/destructiveHint/idempotentHint/openWorldHint let a host reason
// about risk straight from tools/list, without parsing description prose.
// Pin three things: (a) all twelve registrations carry `annotations` at all —
// a new tool with none is silently un-tiered; (b)/(c) the readOnlyHint
// boundary lands on EXACTLY the five read tools, in both directions — a read
// tool missing it degrades a host's UX (unnecessary confirm prompts), but a
// WRITE tool wrongly claiming it is the dangerous direction: a host could
// auto-approve a mutation it should have gated. openWorldHint:false is
// checked on every tool alike — this server's domain is its own corpus,
// never an open external world (see the src/mcp.ts file header).
const READ_TOOLS = new Set([
  "read_document",
  "view_document",
  "list_documents",
  "search_documents",
  "load_context_pack",
]);
const ALL_TOOL_NAMES = [...inputSchemaBlocks.keys()].filter((n) => !n.startsWith("unknown@"));
check("resolved all twelve tool names from the inputSchema scan", ALL_TOOL_NAMES.length === 12, `found ${ALL_TOOL_NAMES.length}`);

let readOnlyCount = 0;
for (const tool of ALL_TOOL_NAMES) {
  const b = toolBlock(tool);
  const hasAnnotations = b !== null && /annotations:\s*\{/.test(b.config);
  check(`${tool} registers annotations`, hasAnnotations);
  if (!hasAnnotations) continue;

  const isReadOnly = /readOnlyHint:\s*true/.test(b.config);
  if (isReadOnly) readOnlyCount++;
  if (READ_TOOLS.has(tool)) {
    check(`${tool} (read tool) declares readOnlyHint: true`, isReadOnly);
  } else {
    check(`${tool} (write tool) does NOT declare readOnlyHint: true`, !isReadOnly);
  }

  check(`${tool} declares openWorldHint: false`, /openWorldHint:\s*false/.test(b.config));
}
check(
  "exactly the five read tools carry readOnlyHint: true (no more, no fewer)",
  readOnlyCount === READ_TOOLS.size,
  `found ${readOnlyCount}`,
);

// ----------------------------------------------------------------------------
// QL-871 PR 3: the view_document scripted guardrail + script_profile echoes.
// Two INDEPENDENT halves, each pinned: the server withholds a scripted body,
// and the template refuses to render a scripted envelope even if one arrives.
// ----------------------------------------------------------------------------
{
  const viewSrc = readFileSync(fileURLToPath(new URL("../src/mcp-tools/view-document.ts", import.meta.url)), "utf8");
  check(
    "view_document withholds the body of a scripted version",
    /content:\s*result\.script_profile === "scripted" \? "" : new TextDecoder\(\)\.decode\(result\.bytes\)/.test(viewSrc),
  );
  check("view_document echoes script_profile", /script_profile: result\.script_profile/.test(viewSrc));
  const onResult = tpl.slice(tpl.indexOf("function onToolResult"), tpl.indexOf("function onToolCancelled"));
  const scriptedAt = onResult.indexOf('envelope.script_profile === "scripted"');
  const contentAt = onResult.indexOf('typeof envelope.content === "string"');
  check(
    "template checks script_profile BEFORE rendering content (onToolResult)",
    scriptedAt !== -1 && contentAt !== -1 && scriptedAt < contentAt,
  );
  const fetchFn = tpl.slice(tpl.indexOf("function fetchAndRender"), tpl.indexOf("function showMetadataCard"));
  check(
    "template's proxied preview fetch also refuses a scripted envelope",
    fetchFn.indexOf('env.script_profile === "scripted"') !== -1 &&
      fetchFn.indexOf('env.script_profile === "scripted"') < fetchFn.indexOf("render(env)"),
  );
  const card = tpl.slice(tpl.indexOf("function showScriptedCard"), tpl.indexOf("// ---- document render"));
  check(
    "the scripted card never touches content / renderDocument / the fallback",
    card.length > 0 && !/content|renderDocument|renderFallback|innerHTML/.test(card.replace(/textContent/g, "")),
  );
  const readSrc = readFileSync(fileURLToPath(new URL("../src/mcp-tools/read-document.ts", import.meta.url)), "utf8");
  check(
    "read_document echoes script_profile on all three reads (source, html, markdown)",
    (readSrc.match(/script_profile: result\.script_profile/g) ?? []).length === 3,
  );
  check("read_document history rows carry script_profile", /script_profile: v\.script_profile/.test(readSrc));
}

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} mcp-error test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall mcp-error tests passed");
}
