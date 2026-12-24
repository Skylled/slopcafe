// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// GENERATED FILE — DO NOT EDIT. Regenerate with `npm run build:docs`
// (scripts/build-docs.mjs), which `predeploy` runs. Edits here are overwritten
// and will fail the freshness gate in test/docs-bundle.test.mjs.
//
// The bundled platform-documentation corpus: for each mapped repo doc, its
// link-rewritten Markdown source and the sanitized HTML render, both produced
// at build time by the same WASM sanitizer the Worker runs at write time.
// Serving these from `/docs/…` is what makes an instance's documentation match
// its own deployed build by construction (GitHub issue #4).

/** Sanitizer version the bundled HTML was rendered with, for diagnostics. */
export const DOCS_SANITIZER_VERSION = "ammonia-v1.8";

export type PlatformDoc = {
  /** Route segment: `/docs/<name>`. Unique across the corpus. */
  name: string;
  /** Source path in the repo — the thing this doc is generated FROM. */
  path: string;
  /** Derived from the doc's first H1, as the platform derives document titles. */
  title: string;
  description: string | null;
  tags: string[];
  /** Whether this doc is also seeded into the corpus as a Document. */
  seed: boolean;
  markdownBytes: number;
  htmlBytes: number;
  /** sha256 of `markdown` — the bytes the seeder publishes. */
  sourceSha256: string;
  /** Link-rewritten Markdown source (S). */
  markdown: string;
  /** Sanitized render (H). */
  html: string;
};

import md_action_plan_v1 from "./docs/action-plan-v1.md";
import html_action_plan_v1 from "./docs/action-plan-v1.html";
import md_api_contract_design from "./docs/api-contract-design.md";
import html_api_contract_design from "./docs/api-contract-design.html";
import md_api_contract_phase2_routes from "./docs/api-contract-phase2-routes.md";
import html_api_contract_phase2_routes from "./docs/api-contract-phase2-routes.html";
import md_backlinks_design from "./docs/backlinks-design.md";
import html_backlinks_design from "./docs/backlinks-design.html";
import md_byte_exact_publish_design from "./docs/byte-exact-publish-design.md";
import html_byte_exact_publish_design from "./docs/byte-exact-publish-design.html";
import md_content_domain_design from "./docs/content-domain-design.md";
import html_content_domain_design from "./docs/content-domain-design.html";
import md_context_packs_design from "./docs/context-packs-design.md";
import html_context_packs_design from "./docs/context-packs-design.html";
import md_dcr_design from "./docs/dcr-design.md";
import html_dcr_design from "./docs/dcr-design.html";
import md_document_notes_design from "./docs/document-notes-design.md";
import html_document_notes_design from "./docs/document-notes-design.html";
import md_feature_roadmap from "./docs/feature-roadmap.md";
import html_feature_roadmap from "./docs/feature-roadmap.html";
import md_font_support_design from "./docs/font-support-design.md";
import html_font_support_design from "./docs/font-support-design.html";
import md_for_agents from "./docs/for-agents.md";
import html_for_agents from "./docs/for-agents.html";
import md_http_api from "./docs/http-api.md";
import html_http_api from "./docs/http-api.html";
import md_http_api_quickstart from "./docs/http-api-quickstart.md";
import html_http_api_quickstart from "./docs/http-api-quickstart.html";
import md_librarian_design from "./docs/librarian-design.md";
import html_librarian_design from "./docs/librarian-design.html";
import md_mcp_apps_design from "./docs/mcp-apps-design.md";
import html_mcp_apps_design from "./docs/mcp-apps-design.html";
import md_publishing_guide from "./docs/publishing-guide.md";
import html_publishing_guide from "./docs/publishing-guide.html";
import md_security_model from "./docs/security-model.md";
import html_security_model from "./docs/security-model.html";
import md_source_retention_design from "./docs/source-retention-design.md";
import html_source_retention_design from "./docs/source-retention-design.html";
import md_spec_platform from "./docs/spec-platform.md";
import html_spec_platform from "./docs/spec-platform.html";
import md_spec_solo from "./docs/spec-solo.md";
import html_spec_solo from "./docs/spec-solo.html";
import md_style_support_design from "./docs/style-support-design.md";
import html_style_support_design from "./docs/style-support-design.html";
import md_vector_search_design from "./docs/vector-search-design.md";
import html_vector_search_design from "./docs/vector-search-design.html";
import md_viewer_help from "./docs/viewer-help.md";
import html_viewer_help from "./docs/viewer-help.html";

/** Every bundled doc, ordered by `name`. */
export const PLATFORM_DOCS: readonly PlatformDoc[] = [
  {
    name: "action-plan-v1",
    path: "docs/design/action-plan-v1.md",
    title: "Agent Content Host — Action Plan (v1)",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 9093,
    htmlBytes: 10441,
    sourceSha256: "ec10f395dd22554fdffe4809d0b7d47d1491ff8f75246be3b7fc5c2755d16e5b",
    markdown: md_action_plan_v1,
    html: html_action_plan_v1,
  },
  {
    name: "api-contract-design",
    path: "docs/design/api-contract-design.md",
    title: "Formalizing the API contract (code-first OpenAPI + codegen) — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 37590,
    htmlBytes: 45254,
    sourceSha256: "3c6c38ad93f1bf51c21ff3f8347e13b84470b606bc683a793e93b26670d92fbf",
    markdown: md_api_contract_design,
    html: html_api_contract_design,
  },
  {
    name: "api-contract-phase2-routes",
    path: "docs/design/api-contract-phase2-routes.md",
    title: "Phase 2 route table (the OpenAPI `paths` source)",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 28063,
    htmlBytes: 34131,
    sourceSha256: "b353bf704245b106f47d7ac9eacc5ec78ea3ec68e7b1a0fbb5cbf69aa563be62",
    markdown: md_api_contract_phase2_routes,
    html: html_api_contract_phase2_routes,
  },
  {
    name: "backlinks-design",
    path: "docs/design/backlinks-design.md",
    title: "Wiki-style backlinks: the document link graph",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 11422,
    htmlBytes: 13202,
    sourceSha256: "b71a49eebe1a89f206ee67afafbcbefc9c50cf167764d3eaa2962e09c10b23a1",
    markdown: md_backlinks_design,
    html: html_backlinks_design,
  },
  {
    name: "byte-exact-publish-design",
    path: "docs/design/byte-exact-publish-design.md",
    title: "Byte-exact publishing — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 14080,
    htmlBytes: 16134,
    sourceSha256: "1388aaff43ce3e59b00bb312729a5133d2150641a91361282d26ed77916f0345",
    markdown: md_byte_exact_publish_design,
    html: html_byte_exact_publish_design,
  },
  {
    name: "content-domain-design",
    path: "docs/design/content-domain-design.md",
    title: "Separate content domain (+ per-document origins & scripted documents) — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 267983,
    htmlBytes: 328642,
    sourceSha256: "07cf26578df785878faf5e5ba830a05ccee66a2f708e1b3c31f099ce519a2d2b",
    markdown: md_content_domain_design,
    html: html_content_domain_design,
  },
  {
    name: "context-packs-design",
    path: "docs/design/context-packs-design.md",
    title: "Context Packs — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 27186,
    htmlBytes: 32581,
    sourceSha256: "2764d40f41378463b1ccd6d23be22cb6460f19629e9329345eeff2c4de008c13",
    markdown: md_context_packs_design,
    html: html_context_packs_design,
  },
  {
    name: "dcr-design",
    path: "docs/design/dcr-design.md",
    title: "Dynamic Client Registration (DCR) — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 14400,
    htmlBytes: 18014,
    sourceSha256: "3dd580422e1ee0d37d018527c606404cd295508f1cff993b84590a311e5f1a42",
    markdown: md_dcr_design,
    html: html_dcr_design,
  },
  {
    name: "document-notes-design",
    path: "docs/design/document-notes-design.md",
    title: "Document notes: a way back from the reader",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 7534,
    htmlBytes: 8876,
    sourceSha256: "638df12b22136041cea69e4f31e66b007673a5e48ac6e83d5ce10fbb66b475fb",
    markdown: md_document_notes_design,
    html: html_document_notes_design,
  },
  {
    name: "feature-roadmap",
    path: "docs/feature-roadmap.md",
    title: "Slopcafe — Feature Roadmap",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 15231,
    htmlBytes: 18878,
    sourceSha256: "9b878acc94b6bc25dce9902483cdabed90a93184aecee77e4e384cb215b013b7",
    markdown: md_feature_roadmap,
    html: html_feature_roadmap,
  },
  {
    name: "font-support-design",
    path: "docs/design/font-support-design.md",
    title: "Supporting a curated font library — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 20143,
    htmlBytes: 24390,
    sourceSha256: "15a8387e5703d83f0c0d92c4a01074df743898cfa294001fe3fac6984496156e",
    markdown: md_font_support_design,
    html: html_font_support_design,
  },
  {
    name: "for-agents",
    path: "docs/for-agents.md",
    title: "Slopcafe for agents",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 17363,
    htmlBytes: 21727,
    sourceSha256: "eb7dda8ecafaf134ccd1c7a5bdee6183169cfed4d433373b00cc66e8efd52610",
    markdown: md_for_agents,
    html: html_for_agents,
  },
  {
    name: "http-api",
    path: "docs/http-api.md",
    title: "Slopcafe HTTP API reference",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 250399,
    htmlBytes: 332787,
    sourceSha256: "2b8f7db6fe69bff0dc6874468ba6d1250de2aa7a5332c5b3b483d72d14fa2019",
    markdown: md_http_api,
    html: html_http_api,
  },
  {
    name: "http-api-quickstart",
    path: "docs/http-api-quickstart.md",
    title: "Slopcafe HTTP API quickstart",
    description: "The five-minute HTTP on-ramp: base URL, the auth header, and the four routes a script needs to publish, update, read and list documents without the MCP tools. Companion to the byte-exact curl path.",
    tags: ["slopcafe", "guide", "http", "api"],
    seed: true,
    markdownBytes: 13112,
    htmlBytes: 16578,
    sourceSha256: "fd49dfa5001a170b610c444dc0ac5b96d6a41c15892659354ae9f7993c05b7e3",
    markdown: md_http_api_quickstart,
    html: html_http_api_quickstart,
  },
  {
    name: "librarian-design",
    path: "docs/design/librarian-design.md",
    title: "Librarian — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 21036,
    htmlBytes: 24089,
    sourceSha256: "852113e2d3e15ab5d258d1485b6cb546696d90cf96ce34071c1b933aaaf9ac60",
    markdown: md_librarian_design,
    html: html_librarian_design,
  },
  {
    name: "mcp-apps-design",
    path: "docs/design/mcp-apps-design.md",
    title: "MCP Apps (SEP-1865) — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 17486,
    htmlBytes: 20141,
    sourceSha256: "739b1eda750f476f93ccb83c24f966da7bb14b85279d4b5190af051b5bf4dfa4",
    markdown: md_mcp_apps_design,
    html: html_mcp_apps_design,
  },
  {
    name: "publishing-guide",
    path: "skills/publishing.md",
    title: "Publishing HTML to Slopcafe",
    description: "The Slopcafe document authoring contract: what HTML/CSS/SVG survives sanitization (static-only, inline styles, inline SVG, the allowed tag/attribute list, the URL-scheme allowlist, and the table of what is silently stripped), plus the Markdown input path. Read before publishing anything with layout or visuals.",
    tags: ["slopcafe", "guide", "security", "publishing"],
    seed: true,
    markdownBytes: 118237,
    htmlBytes: 148223,
    sourceSha256: "1d01653473e6acf116ff0afa25a35bce52b26932ea625bba52acbcc9a992dc9e",
    markdown: md_publishing_guide,
    html: html_publishing_guide,
  },
  {
    name: "security-model",
    path: "docs/security-model.md",
    title: "Slopcafe security model — sanitize and sandbox",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 50478,
    htmlBytes: 61313,
    sourceSha256: "965b0c8a92df229519a623b071d410982c1898f21470caa0dd01bbe0022a739e",
    markdown: md_security_model,
    html: html_security_model,
  },
  {
    name: "source-retention-design",
    path: "docs/design/source-retention-design.md",
    title: "Source retention — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 30516,
    htmlBytes: 36202,
    sourceSha256: "c3024119fc1eefa56966157624bacc4954f0c18cbdf5638328da7d98e0aaa4f3",
    markdown: md_source_retention_design,
    html: html_source_retention_design,
  },
  {
    name: "spec-platform",
    path: "docs/design/agent-knowledge-host-spec-PLATFORM-v2.md",
    title: "Agent Knowledge Host — v1 Technical Specification",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 244368,
    htmlBytes: 275417,
    sourceSha256: "66235e3acc87dc965789fe6b321658693c9aae002106534d315925dc883c8321",
    markdown: md_spec_platform,
    html: html_spec_platform,
  },
  {
    name: "spec-solo",
    path: "docs/design/agent-knowledge-host-spec-SOLO-v1.md",
    title: "Agent Knowledge Host — Single-Operator Fork (SOLO v1)",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 115001,
    htmlBytes: 131234,
    sourceSha256: "dce708fe944daf0b12e016647a6fae97e08779072ac3f06b251130d6a62894b9",
    markdown: md_spec_solo,
    html: html_spec_solo,
  },
  {
    name: "style-support-design",
    path: "docs/design/style-support-design.md",
    title: "Supporting `<style>` blocks — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 24456,
    htmlBytes: 31602,
    sourceSha256: "747bd753d64e5f7b33ea539c13b04e111abb7608d8bbfbfacf5a402f054f221e",
    markdown: md_style_support_design,
    html: html_style_support_design,
  },
  {
    name: "vector-search-design",
    path: "docs/design/vector-search-design.md",
    title: "Semantic (vector) search — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 41715,
    htmlBytes: 48418,
    sourceSha256: "35726321c8e879ac53aaffecce6fdad15a41a7947140f72c5c6e3b6579edb2f8",
    markdown: md_vector_search_design,
    html: html_vector_search_design,
  },
  {
    name: "viewer-help",
    path: "docs/viewer-help.md",
    title: "Document not loading?",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 3655,
    htmlBytes: 4189,
    sourceSha256: "81d3553394b9cd7281a19ea9c515ad11443e4591567b2cb41b79c37e469b5d8f",
    markdown: md_viewer_help,
    html: html_viewer_help,
  },
];

/** Lookup by route segment. */
export const PLATFORM_DOCS_BY_NAME: ReadonlyMap<string, PlatformDoc> = new Map(
  PLATFORM_DOCS.map((d) => [d.name, d]),
);
