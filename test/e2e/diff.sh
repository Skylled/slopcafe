#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of the version diff (docs/design/version-diff-design.md):
#   1. GET /d/:id/diff — default base (previous, then PUBLISHED once a promote
#      lags), explicit pairs, both axes, `markup_only`, and every refusal.
#   2. MCP read_document `diff_from` — same diff, in place of the body.
#   3. The operator pages /d/:id/manage/{diff,source} — escaped, never rendered,
#      and closed to a logged-out browser and to an agent key.
#   4. Rung 3 only (ALLOW_DOCUMENT_SCRIPTS): a scripted version is announced,
#      and the default view is one that can show the script.
#
# WHY A SCRIPT. The diff algorithm has unit coverage (test/diff.test.mjs); the
# default-version rule, the gates and the wire shapes only exist over D1 + R2.
#
# USAGE (local only — never point this at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/diff.sh
# Reads OPERATOR_TOKEN from .dev.vars, writes to LOCAL D1/R2 only, never echoes
# a secret.
set -uo pipefail
B="http://127.0.0.1:${PORT:-8787}"
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1)); else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi; }
has() { case "$3" in *"$2"*) ck "$1" yes yes ;; *) ck "$1" "contains: $2" "${3:0:400}" ;; esac; }
lacks() { case "$3" in *"$2"*) ck "$1" "lacks: $2" "${3:0:400}" ;; *) ck "$1" yes yes ;; esac; }
code() { curl -sS -o /dev/null -w '%{http_code}' "$@"; }

AGID=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"name":"e2e-diff"}' | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
curl -sS -o /dev/null -c "$TMP/jar" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
[ -s "$TMP/jar" ] || { echo "FATAL: login failed"; exit 1; }

put() { # put <id> <content-type> <body>
  curl -sS -X PUT "$B/d/$1" -H "authorization: Bearer $KEY" -H "content-type: $2" -H 'If-Match: *' --data-binary "$3" | jq -r '.version'
}
ID=$(curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/markdown' --data-binary $'# Diff me\n\nalpha\n\nbravo\n' | jq -r '.public_id')
[ "$ID" != null ] || { echo "FATAL: publish failed"; exit 1; }
diff_() { curl -sS "$B/d/$ID/diff$1" -H "authorization: Bearer $KEY"; }
j() { echo "$1" | jq -r "$2"; }

# --- 1. HTTP: defaults --------------------------------------------------------
D=$(diff_ "")
ck "single version: compares with itself, empty diff, 200" "1/1/true//0/0" "$(j "$D" '"\(.from.version)/\(.to.version)/\(.identical)/\(.unified)/\(.added)/\(.removed)"')"

ck "v2 written" 2 "$(put "$ID" text/markdown $'# Diff me\n\nalpha\n\nBRAVO two\n')"
ck "v3 written" 3 "$(put "$ID" text/markdown $'# Diff me\n\nalpha\n\nBRAVO two\n\ncharlie\n')"
D=$(diff_ "")
ck "nothing published: base is the previous version" "2/3" "$(j "$D" '"\(.from.version)/\(.to.version)"')"
ck "  ...rendered markdown by default" "rendered/markdown" "$(j "$D" '"\(.representation)/\(.format)"')"
has "  ...unified text names the versions" $'--- v2\n+++ v3\n' "$(j "$D" .unified)"
has "  ...and carries the added line" "+charlie" "$(j "$D" .unified)"
ck "  ...no unsanitized marker on a rendered diff" null "$(j "$D" .unsanitized)"

# Publish v1, then the question becomes "what do readers not see yet?".
curl -sS -o /dev/null -X POST "$B/admin/documents/$ID/promote" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"version":1}'
curl -sS -o /dev/null -X POST "$B/admin/documents/$ID/visibility" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"visibility":"public"}'
D=$(diff_ "")
ck "a lagging promote: base is the PUBLISHED version" "1/3/1/3" "$(j "$D" '"\(.from.version)/\(.to.version)/\(.published_version)/\(.current_version)"')"
ck "from=to is an empty diff, not an error" "true/" "$(j "$(diff_ '?from=2&to=2')" '"\(.identical)/\(.unified)"')"
D=$(diff_ "?from=3&to=1")
has "a reverse diff works" "-charlie" "$(j "$D" .unified)"

D=$(diff_ "?from=0&to=2")
ck "from=0 is an empty document: everything is added" "0/2/0/true" "$(j "$D" '"\(.from.version)/\(.to.version)/\(.removed)/\(.unified | contains("+alpha"))"')"

# --- 1b. HTTP: representations ------------------------------------------------
D=$(diff_ "?from=1&to=2&representation=source")
ck "source: flagged unsanitized, in the authored language" "true/source/markdown" "$(j "$D" '"\(.unsanitized)/\(.representation)/\(.format)"')"
has "  ...diffs the submitted bytes" "+BRAVO two" "$(j "$D" .unified)"
has "html: diffs the sanitized HTML" "+<p>BRAVO two</p>" "$(j "$(diff_ '?from=1&to=2&format=html')" .unified)"

H=$(curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/html' --data-binary $'<h1>H</h1>\n<p style="color:red">same</p>\n' | jq -r '.public_id')
put "$H" text/html $'<h1>H</h1>\n<p style="color:blue">same</p>\n<script>alert(1)</script>\n' >/dev/null
D=$(curl -sS "$B/d/$H/diff" -H "authorization: Bearer $KEY")
ck "a styling-only change: identical markdown, but markup_only says so" "true/true/true" "$(j "$D" '"\(.identical)/\(.markup_only)/\(.unshown_markup)"')"
put "$H" text/html $'<h1>H</h1>\n<p style="display:none">same</p>\n<p>fixed</p>\n' >/dev/null
D=$(curl -sS "$B/d/$H/diff" -H "authorization: Bearer $KEY")
ck "a styling change beside a text change: unshown_markup says so" "false/false/true" "$(j "$D" '"\(.identical)/\(.markup_only)/\(.unshown_markup)"')"
D=$(curl -sS "$B/d/$H/diff?from=1&to=2&format=html" -H "authorization: Bearer $KEY")
has "  ...and format=html shows it" "color:blue" "$(j "$D" .unified)"
lacks "  ...without what the sanitizer stripped" "alert(1)" "$D"
has "  ...which only the source diff quotes" "alert(1)" "$(curl -sS "$B/d/$H/diff?from=1&to=2&representation=source" -H "authorization: Bearer $KEY")"

# --- 1c. HTTP: refusals -------------------------------------------------------
ck "anonymous → 401, even for a public document" 401 "$(code "$B/d/$ID/diff")"
ck "  ...byte-identical for a nonexistent id" "$(curl -sS "$B/d/$ID/diff")" "$(curl -sS "$B/d/AAAAAAAAAAAAAAAAAAAAAA/diff")"
ck "  ...and the same body as /source" "$(curl -sS "$B/d/$ID/source")" "$(curl -sS "$B/d/$ID/diff")"
ck "unknown id → the same opaque 404 as /links" "$(curl -sS "$B/d/AAAAAAAAAAAAAAAAAAAAAA/links" -H "authorization: Bearer $KEY")" \
  "$(curl -sS "$B/d/AAAAAAAAAAAAAAAAAAAAAA/diff" -H "authorization: Bearer $KEY")"
has "a slug in the id slot is told how to resolve it" "GET /d?slug=" "$(curl -sS "$B/d/some-slug/diff" -H "authorization: Bearer $KEY")"
ck "missing version → 404 version_not_found naming it" "404/version_not_found/99" \
  "$(code "$B/d/$ID/diff?from=99" -H "authorization: Bearer $KEY")/$(j "$(diff_ '?from=99')" '"\(.error)/\(.version)"')"
for Q in "to=0" "from=00" "to=x" "from=-1" "representation=raw" "format=pdf"; do
  ck "?$Q → 400 bad_request" "400/bad_request" "$(code "$B/d/$ID/diff?$Q" -H "authorization: Bearer $KEY")/$(j "$(diff_ "?$Q")" .error)"
done
has "errors carry the service-desc link" 'rel="service-desc"' "$(curl -sS -D - -o /dev/null "$B/d/$ID/diff?from=99" -H "authorization: Bearer $KEY")"
ck "the operator reads it too" 200 "$(code "$B/d/$ID/diff" -H "authorization: Bearer $OP")"
has "a stale PUT names the diff URL" "/d/$ID/diff?from=1&representation=source" \
  "$(curl -sS -X PUT "$B/d/$ID" -H "authorization: Bearer $KEY" -H 'content-type: text/markdown' -H 'If-Match: "v1"' --data-binary 'x' | jq -r .message)"

# --- 2. MCP read_document diff_from -------------------------------------------
call() { # call <tool> <arguments-json> → the tool result
  local body
  body=$(jq -nc --arg t "$1" --argjson a "$2" '{jsonrpc:"2.0",id:1,method:"tools/call",params:{name:$t,arguments:$a,
    "_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}')
  curl -sS -X POST "$B/mcp" -H "authorization: Bearer $KEY" -H 'content-type: application/json' \
    -H 'accept: application/json, text/event-stream' -H "MCP-Protocol-Version: 2026-07-28" \
    -H "Mcp-Method: tools/call" -H "Mcp-Name: $1" --data-binary "$body" \
    | sed 's/^data: //' | grep '^{' | tail -n1 | jq -c '.result'
}
R=$(call read_document "{\"public_id\":\"$ID\",\"diff_from\":1}")
ck "MCP: diff in place of the body" "false/true/3/1" "$(j "$R" '.structuredContent | "\(has("content"))/\(has("diff"))/\(.version)/\(.diff.from.version)"')"
has "  ...with the change" "+charlie" "$(j "$R" .structuredContent.diff.unified)"
ck "  ...and the usual envelope echoes" "public/1/active" "$(j "$R" '.structuredContent | "\(.visibility)/\(.published_version)/\(.status)"')"
R=$(call read_document "{\"public_id\":\"$ID\",\"diff_from\":1,\"version\":2,\"representation\":\"source\"}")
ck "MCP: version-pinned source diff is flagged unsanitized" "2/true/source/markdown" "$(j "$R" '.structuredContent | "\(.version)/\(.unsanitized)/\(.representation)/\(.source_format)"')"
R=$(call read_document "{\"public_id\":\"$ID\",\"diff_from\":0}")
ck "MCP: diff_from 0 shows the whole text as added" "0/3/0/false" "$(j "$R" '.structuredContent | "\(.diff.from.version)/\(.version)/\(.diff.removed)/\(.diff.unshown_markup)"')"
R=$(call read_document "{\"public_id\":\"$ID\",\"diff_from\":99}")
ck "MCP: missing base → version_not_found" "true/version_not_found" "$(j "$R" '"\(.isError)/\(.structuredContent.error)"')"
R=$(call read_document "{\"public_id\":\"$ID\"}")
ck "MCP: a plain read is unchanged" "true/false" "$(j "$R" '.structuredContent | "\(has("content"))/\(has("diff"))"')"
R=$(call update_document "{\"public_id\":\"$ID\",\"format\":\"markdown\",\"content\":\"x\",\"expected_version\":1}")
ck "MCP: version_conflict" version_conflict "$(j "$R" .structuredContent.error)"
has "  ...points at diff_from" 'diff_from:1' "$(j "$R" '.content[0].text')"

# --- 3. operator pages --------------------------------------------------------
page() { curl -sS -b "$TMP/jar" "$B$1"; }
P=$(page "/d/$ID/manage/diff?from=1&to=3")
has "diff page: renders the change" '+charlie</div>' "$P"
has "  ...labels the two versions" "(published)" "$P"
has "  ...names the writing agent" "agent e2e-diff" "$P"
has "  ...is served under a script-free CSP" "default-src 'none'" "$(curl -sS -b "$TMP/jar" -D - -o /dev/null "$B/d/$ID/manage/diff" | tr -d '\r' | grep -i '^content-security-policy')"
P=$(page "/d/$H/manage/diff?from=1&to=2")
has "a markup-only change is called out in the Markdown view" "the markup is not" "$P"
has "a markup change beside a text change is called out too" "not shown in this view" "$(page "/d/$H/manage/diff?from=2&to=3")"
P=$(page "/d/$H/manage/diff")
has "nothing published: the page shows the whole text as added" "Review changes: empty → v3" "$P"
has "  ...and goes back to Manage with the version it showed" "/d/$H/manage?reviewed=3\"" "$P"
has "  ...whose button names it" "Make public (publishes v3)" "$(page "/d/$H/manage?reviewed=3")"
P=$(page "/d/$H/manage/diff?to=2&view=source")
has "source view escapes script" "&lt;script&gt;alert(1)&lt;/script&gt;" "$P"
lacks "  ...and never emits it" "<script" "$P"
P=$(page "/d/$H/manage/source?version=2")
has "source page: escaped" "&lt;script&gt;alert(1)&lt;/script&gt;" "$P"
lacks "  ...never live" "<script" "$P"
lacks "source page, view=html: what readers get" "alert(1)" "$(page "/d/$H/manage/source?version=2&view=html")"
BIDI=$(curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/markdown' --data-binary $'a\xe2\x80\xaeb\n' | jq -r .public_id)
has "a bidi override is made visible" "U+202E" "$(page "/d/$BIDI/manage/source")"
ck "missing version → 404 card" 404 "$(code -b "$TMP/jar" "$B/d/$ID/manage/diff?from=99")"
has "manage page links the reviews" "/d/$ID/manage/diff?from=1&amp;to=3" "$(page "/d/$ID/manage")"
has "shell banner links the review" "/d/$ID/manage/diff?from=1&amp;to=3" "$(page "/d/$ID")"
lacks "  ...for the operator only" "manage/diff" "$(curl -sS "$B/d/$ID")"
for PG in diff source; do
  ck "$PG page: agent key → opaque 404" "404/Not Found" "$(code "$B/d/$ID/manage/$PG" -H "authorization: Bearer $KEY")/$(curl -sS "$B/d/$ID/manage/$PG" -H "authorization: Bearer $KEY")"
  L=$(curl -sS "$B/d/$ID/manage/$PG")
  has "$PG page: logged out → sign-in card" "/login?next=" "$L"
  lacks "  ...with no document text" "alpha" "$L"
  ck "  ...identical for a nonexistent id" "$(echo "$L" | sed "s/$ID/ID/g")" "$(curl -sS "$B/d/AAAAAAAAAAAAAAAAAAAAAA/manage/$PG" | sed 's/AAAAAAAAAAAAAAAAAAAAAA/ID/g')"
done

# --- 4. scripted versions (rung 3 only) ---------------------------------------
if [ "$(curl -sS "$B/healthz" | jq -r .content_origin.document_scripts)" = true ]; then
  opput() { curl -sS -X "$1" "$B$2" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d "$3"; }
  S=$(opput POST /admin/documents '{"format":"html","content":"<p>tool</p>\n"}' | jq -r .public_id)
  opput PUT "/admin/documents/$S" '{"format":"html","script_profile":"scripted","content":"<p>tool</p>\n<script>let n = 1;</script>\n"}' >/dev/null
  opput PUT "/admin/documents/$S" '{"format":"html","content":"<p>tool</p>\n<script>let n = 2;</script>\n"}' >/dev/null
  D=$(curl -sS "$B/d/$S/diff" -H "authorization: Bearer $KEY")
  # The text channel shows a scripted version's code (awh-md-v4), so a script
  # change IS a Markdown change: not markup_only, and the changed line is there.
  ck "scripted: a script-only change shows in the Markdown diff, with both profiles" "false/false/scripted/scripted" "$(j "$D" '"\(.identical)/\(.markup_only)/\(.from.script_profile)/\(.to.script_profile)"')"
  has "  ...as the changed line of code" "+let n = 2;" "$(j "$D" .unified)"
  P=$(page "/d/$S/manage/diff")
  has "scripted: the page opens on a view that SHOWS the script change" "+&lt;script&gt;let n = 2;&lt;/script&gt;" "$P"
  has "  ...and says publishing runs it" "<b>v3 is scripted.</b>" "$P"
  has "scripted: a profile change is announced" "The script profile changes" "$(page "/d/$S/manage/diff?from=1&to=2")"
  has "scripted: the Markdown view admits what it hides" "does not show every script change" "$(page "/d/$S/manage/diff?view=markdown")"
  has "review pages are COOP-isolated like the manage page" "same-origin" "$(curl -sS -b "$TMP/jar" -D - -o /dev/null "$B/d/$S/manage/diff" | grep -i '^cross-origin-opener-policy')"
fi

curl -sS -o /dev/null -X DELETE "$B/d/$ID" -H "authorization: Bearer $OP"
ck "revoked → 404" 404 "$(code "$B/d/$ID/diff" -H "authorization: Bearer $KEY")"

echo
echo "==== $pass passed, $fail failed ===="
[ "$fail" -eq 0 ] || exit 1
