Title: QL-871: Flutter/Dart client audit gating PR 4b (docs only)

Docs-only. Adds `docs/audits/ql-871-flutter-audit.md`, the audit the QL-871 plan makes a hard gate before PR 4b opens agent scripted writes. No code changes.

## Verdict

**4b is blocked as gated. It can proceed after either of these:**
- **Path A (recommended):** a server-side fail-safe PR. Bearer `/d/:id`, `/s/:slug`, `/d/:id/raw` and `/d/:id/v/:n/raw` withhold a scripted served version's bytes (they return a static placeholder) unless the client opts in with a new request header. Contract 3.4.0, so 4b becomes 3.5.0.
- **Path B:** an audit of `slopcafe_ui`'s renderer against the checklist in §5 of the report.

## Key findings

- **F1 (blocker):** `slopcafe_ui` wasn't found on this guest, and GitHub reads are refused here, so its renderer could not be audited.
- **F2 (high):** Bearer byte reads return stored scripted HTML verbatim, live `<script>` included, even with the kill switch off. The only protections are `X-Script-Profile` and a CSP `sandbox` header, and neither reaches an in-app renderer (`loadHtmlString`, HTML widgets, share-as-file, offline cache). The app that fetches these bytes is the operator app.
- **F4 (medium):** since 3.0.2, `openapi.json` encodes nullables as `type: [T, "null"]`. The CLI's generator turns about 40 fields into `required dynamic`. A re-pin to 3.3.0 still builds `lib/` but 25 test compile errors appear. `slopcafe_ui`'s generator, which the CLI's was copied from, very probably has the same gap.
- **F5 (medium):** the CLI at 3.0.1 decodes 3.3.0 fine (forward-compat probe 6/6, baseline 189/189), but it drops `script_profile` and the profile headers, including from `--json` output.
- **OK:** the CLI never renders, launches, caches or shares HTML, and it cannot move a document from static to scripted. `insight_web_server`, Earshot and Pocket Ace don't render document HTML.

The fix list (sized PRs 1–4) is in §4 of the report.

## Validation

- Docs-only. The new file isn't in the docs bundle or the lockstep surface.
- The CLI checks ran in a scratch copy, which wasn't committed: `dart test`, a forward-compat probe, and a 3.3.0 regenerate with `dart analyze`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMAQm93jHefro1tumic
