// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** MCP registration for `add_document_note` — leave or answer a note on a document (no bytes, no version). */

import { z } from "zod";

import { McpAddNoteResponseSchema } from "../contract.js";
import { addDocumentNoteCore } from "../document-notes.js";
import { currentEcho, resolveWriteTarget } from "../mcp-document-target.js";
import { textError } from "../mcp-error-result.js";
import { leanOutputSchema } from "../mcp-lean-schema.js";
import { PUBLIC_ID_IDENTITY_FIELD, SLUG_IDENTITY_FIELD } from "../mcp-tool-fields.js";
import { coerceInt } from "../mcp-tool-input.js";
import { logUnexpectedMcpThrow, structuredOk } from "../mcp-tool-result.js";
import { DOC_NOT_FOUND_TEXT } from "../mcp-write-errors.js";
import { MAX_NOTE_BODY_BYTES, MAX_NOTE_DATA_BYTES, noteErrorText } from "../note-input.js";
import type { McpToolContext, ToolRegistrar } from "../mcp-tool-context.js";

/** Register `add_document_note` on the request's gated server. */
export function registerAddDocumentNoteTool(
  server: ToolRegistrar,
  { env, agentId, clientId }: McpToolContext,
): void {
  // No `via` input and no "resolve without answering" input, both on purpose:
  // the door decides provenance, and an agent closes a note only in a way that
  // leaves its name on the answer (src/document-notes.ts).
  server.registerTool(
    "add_document_note",
    {
      description:
        "Leave a note on a document, for the operator or the next agent to open it. " +
        "The return channel that lives WITH the document: answer the operator's " +
        "feedback, ask a question, record what you verified. " +
        "WHEN YOU HAVE HANDLED A NOTE, answer it: pass its id as `resolves` and say " +
        "what you did (\"done in v8\"); that closes it, and your answer waits for the " +
        "operator. An agent cannot close a note any other way, or delete one. " +
        "Read notes with read_document include_notes:\"open\"; find waiting ones with " +
        "list_documents open_notes:\"for_agent\". " +
        "A NOTE CHANGES NOTHING ELSE: not content, version, visibility or status. To " +
        "change the document, use edit_document or update_document. " +
        "Notes are never public, but every agent and the operator can read them: no " +
        "secrets. " +
        "Identify the doc by EITHER `public_id` OR `slug` — exactly one. " +
        "ERRORS are code-prefixed (\"<code>: <message>\"): not_found; note_not_found " +
        "(`resolves` names no note on this doc); note_already_resolved; " +
        "version_not_found; invalid_note; too_large; notes_full (only the operator can " +
        "free space); slug_retired; invalid_slug; bad_request (both or neither of " +
        "public_id/slug).",
      inputSchema: z.strictObject({
        public_id: PUBLIC_ID_IDENTITY_FIELD,
        slug: SLUG_IDENTITY_FIELD,
        body: z
          .string()
          .describe(
            `The note, as plain text (no Markdown or HTML rendering). Max ${MAX_NOTE_BODY_BYTES} ` +
              "bytes; over that is refused, never truncated. Needs a visible character; " +
              "direction-override and tag characters are refused, here and in `data`.",
          ),
        data: z
          .union([z.record(z.string(), z.unknown()), z.array(z.unknown())])
          .optional()
          .describe(
            `Optional structured payload: a JSON object or array, max ${MAX_NOTE_DATA_BYTES} ` +
              "bytes serialized.",
          ),
        resolves: z
          .string()
          .optional()
          .describe("Optional. Id of the open note on this same document that this one answers and closes."),
        version: coerceInt(
          z.number().int().positive().optional(),
          "Optional. The document version you are writing about; default the current one.",
        ),
      }),
      outputSchema: leanOutputSchema(McpAddNoteResponseSchema),
      annotations: {
        title: "Add Document Note",
        readOnlyHint: false,
        destructiveHint: false, // append-only; an answered note is closed, not lost
        idempotentHint: false, // a repeat adds a second note
        openWorldHint: false,
      },
    },
    async ({ public_id, slug, body, data, resolves, version }) => {
      try {
        const target = await resolveWriteTarget(env, public_id, slug);
        if (!target.ok) return target.error;
        const result = await addDocumentNoteCore(
          env,
          target.publicId,
          { body, data, resolves, version },
          { kind: "agent", agentId, clientId },
        );
        if (!result.ok) {
          return textError(result.code, result.code === "not_found" ? DOC_NOT_FOUND_TEXT : noteErrorText(result));
        }
        const { ok: _ok, ...rest } = result;
        return structuredOk({
          public_id: target.publicId,
          ...rest,
          // No published_version: a note moves no bytes (see set_document_tags).
          visibility: (await currentEcho(env, target.publicId)).visibility,
        });
      } catch (err) {
        logUnexpectedMcpThrow("add_document_note", err);
        return textError("internal", "internal error adding a note");
      }
    },
  );
}
