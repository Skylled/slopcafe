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
export const DOCS_SANITIZER_VERSION = "ammonia-v1.10";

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
import md_agent_face_design from "./docs/agent-face-design.md";
import html_agent_face_design from "./docs/agent-face-design.html";
import md_agent_skill from "./docs/agent-skill.md";
import html_agent_skill from "./docs/agent-skill.html";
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
import md_math_support_design from "./docs/math-support-design.md";
import html_math_support_design from "./docs/math-support-design.html";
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
import md_version_diff_design from "./docs/version-diff-design.md";
import html_version_diff_design from "./docs/version-diff-design.html";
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
    name: "agent-face-design",
    path: "docs/design/agent-face-design.md",
    title: "The agent face of a scripted document",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 6500,
    htmlBytes: 7502,
    sourceSha256: "a596a76746fd38527246fdc4ca5725b7ff55daec0af8f3a37b217de4a8c64389",
    markdown: md_agent_face_design,
    html: html_agent_face_design,
  },
  {
    name: "agent-skill",
    path: "skills/slopcafe/SKILL.md",
    title: "Slopcafe",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 10898,
    htmlBytes: 14281,
    sourceSha256: "0b47549b893f64faeb220337bd384e3a271c6d990e9c9295283a686a6767d0f8",
    markdown: md_agent_skill,
    html: html_agent_skill,
  },
  {
    name: "api-contract-design",
    path: "docs/design/api-contract-design.md",
    title: "Formalizing the API contract (code-first OpenAPI + codegen) — design note",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 37622,
    htmlBytes: 45284,
    sourceSha256: "f574e3cd522e3e520aac93f27b587c4cda9f721f3944dc587ed44770e34a5720",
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
    markdownBytes: 280022,
    htmlBytes: 342387,
    sourceSha256: "26c8037679cbb010dd723f191eb343b94c1a3f3fc541e073b6f07384b47a7e0d",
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
    markdownBytes: 10567,
    htmlBytes: 12163,
    sourceSha256: "3a6d4b586b20cf9e74e9536379cc337c42acf65b17dac9b2c6f6c7799d527460",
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
    markdownBytes: 19526,
    htmlBytes: 24329,
    sourceSha256: "6655fff3e7275400c1a2e78f3387500fe5366bae89f8884d9a7a1164d3b045f3",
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
    markdownBytes: 21697,
    htmlBytes: 27234,
    sourceSha256: "9eaf259e1f23613b17dc6d67eb05d6abb56c0f706b379e17f81c6eab7e90ac82",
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
    markdownBytes: 281160,
    htmlBytes: 373315,
    sourceSha256: "fa2d72249f360481b49f553b76a6bd97f7c920d459873cb5ebc8123636c12372",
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
    markdownBytes: 14165,
    htmlBytes: 17838,
    sourceSha256: "b39a5ff4e323e273878a8d78c62fb491e3d8abba822f3e049b956ec5bc956a5f",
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
    name: "math-support-design",
    path: "docs/design/math-support-design.md",
    title: "Math support: native MathML, no script",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 9577,
    htmlBytes: 12047,
    sourceSha256: "565fdac4ba2e9a2d2c305ef4d371db52dd3c4773471e4c16a79aef46eb0790c7",
    markdown: md_math_support_design,
    html: html_math_support_design,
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
    markdownBytes: 138409,
    htmlBytes: 174250,
    sourceSha256: "c21e984f0a13ee92e945656fad9e7efed859d1cf808ed2930b1c8d74d7b52023",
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
    markdownBytes: 60473,
    htmlBytes: 72928,
    sourceSha256: "cb7828f4f48c4559d7f6d0e524365b07b81f2242a3bfb16b8b420a0f741e6f10",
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
    markdownBytes: 119214,
    htmlBytes: 135847,
    sourceSha256: "8c4a1d26b9d4553bb51adea8811e7b7dd918be3274e1f1dbae5ecf19f548497e",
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
    markdownBytes: 24581,
    htmlBytes: 31791,
    sourceSha256: "50e70e63d953c60a40babe02a008af038874dbc0de256d158cbceb0e97d177bd",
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
    markdownBytes: 42167,
    htmlBytes: 49000,
    sourceSha256: "97c7eb9c294a550cb4ddbf9287aec62a2f0ff61ef6874c91c1dcf8be447501bd",
    markdown: md_vector_search_design,
    html: html_vector_search_design,
  },
  {
    name: "version-diff-design",
    path: "docs/design/version-diff-design.md",
    title: "Version diff and source review",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 6941,
    htmlBytes: 7919,
    sourceSha256: "5a30cbf02370267b92c50c3daba5a29c54ccaf2f2d4eac2c17a94184c4ac910a",
    markdown: md_version_diff_design,
    html: html_version_diff_design,
  },
  {
    name: "viewer-help",
    path: "docs/viewer-help.md",
    title: "Document not loading?",
    description: null,
    tags: [],
    seed: false,
    markdownBytes: 4000,
    htmlBytes: 4570,
    sourceSha256: "0b12309b97502b8b42553025c3dae00e46ad54c394dd315d71b3936b4a6af40a",
    markdown: md_viewer_help,
    html: html_viewer_help,
  },
];

/** Lookup by route segment. */
export const PLATFORM_DOCS_BY_NAME: ReadonlyMap<string, PlatformDoc> = new Map(
  PLATFORM_DOCS.map((d) => [d.name, d]),
);
