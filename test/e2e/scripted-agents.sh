#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of the AGENT scripted write doors (QL-871 PR 4b): HTTP
# `X-Doc-Script-Profile` on POST /d and PUT /d/:id, and the MCP `script_profile`
# input on publish_document / update_document.
#
# MODE-AWARE, like scripted-docs.sh. It reads /healthz first:
#   - document scripts OFF (phases 1 and 2): both doors refuse an explicit
#     "scripted" with `scripts_disabled` and store nothing; static writes are
#     untouched and the stripped-script advisory stays silent about opting in.
#   - ON (phase 3): publish (born private, nothing published), inherit on
#     update and edit, explicit switches both ways, the advisory hint, the audit
#     trail, and the boundary that matters most — an agent's scripted write to a
#     PUBLIC document changes nothing an anonymous reader gets until the
#     operator promotes it.
#
# USAGE (local only — never point this at production):
#   PORT=8787 bash test/e2e/scripted-agents.sh
# Reads OPERATOR_TOKEN from .dev.vars, writes to LOCAL D1/R2 only, never echoes
# a secret.
set -uo pipefail
PORT="${PORT:-8787}"
B="http://127.0.0.1:$PORT"
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1)); else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi; }
yn() { if "$@" >/dev/null 2>&1; then echo yes; else echo no; fi; }
opjson() { curl -sS -X "$1" "$B$2" -H "authorization: Bearer $OP" -H 'content-type: application/json' ${3:+-d "$3"}; }
# agent <METHOD> <path> <body> [curl args…] → body on stdout, status in $TMP/st
agent() {
  local m="$1" p="$2" b="$3"; shift 3
  curl -sS -o "$TMP/body" -w '%{http_code}' -X "$m" "$B$p" -H "authorization: Bearer $KEY" \
    -H 'content-type: text/html' "$@" --data-binary "$b" > "$TMP/st"
  cat "$TMP/body"
}
st() { cat "$TMP/st"; }
# tool <name> <arguments-json> → the tools/call result object
tool() {
  local body out
  body=$(jq -nc --arg n "$1" --argjson a "$2" '{jsonrpc:"2.0",id:1,method:"tools/call",
    params:{name:$n,arguments:$a,"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}')
  out=$(curl -sS -X POST "$B/mcp" -H "authorization: Bearer $KEY" -H 'content-type: application/json' \
    -H 'accept: application/json, text/event-stream' -H 'MCP-Protocol-Version: 2026-07-28' \
    -H 'Mcp-Method: tools/call' -H "Mcp-Name: $1" --data-binary "$body")
  case "$out" in "{"*) echo "$out" ;; *) echo "$out" | sed -n 's/^data: //p' | tail -n1 ;; esac | jq -c '.result'
}
who() { echo "$1" | jq -r '"\(.script_profile)/\(.visibility)/\(.published_version)/v\(.version)"'; }

SCRIPTS=$(curl -sS "$B/healthz" | jq -r '.content_origin.document_scripts')
AGID=$(opjson POST /admin/agents '{"name":"e2e-scripted-agent"}' | jq -r '.agent_id // .id')
KEY=$(opjson POST "/admin/agents/$AGID/keys" '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
SP='x-doc-script-profile: scripted'
ST='x-doc-script-profile: static'
body() { echo "<h1>Agent tool</h1><p>MARK-$1 with enough static prose around the control that the text channels have something to index.</p><button id=\"b\">go</button><script>window.agentTool = \"$1\";</script>"; }
echo "== document_scripts=$SCRIPTS =="

# --- both modes: the docs seeder promotes with no operator in the loop, so it must publish only
# what the BUILD says. The source hash alone doesn't show that: the same bytes can be stored as
# another format, under another title, or (rung 3) as a scripted version. Agents can't write to
# these documents at all (curation-and-detail.sh), so the operator's door stages each case.
opjson POST /admin/docs/seed >/dev/null
SEED=$(opjson GET "/admin/documents?slug=slopcafe-docs-http-api-quickstart" | jq -r '.documents[0].public_id')
curl -sS "$B/d/$SEED/source" -H "authorization: Bearer $KEY" | jq -j '.source' > "$TMP/seed.md"
# The control: a different body would be overwritten whatever the seeder checks.
ck "seed. the bytes under test ARE the bundled source" yes "$(yn cmp "$TMP/seed.md" "$(git rev-parse --show-toplevel)/src/generated/docs/http-api-quickstart.md")"
SEED_TWIN=$(curl -sS "$B/d/$SEED.md" | sed '/^version: /d')
reseed() { # reseed <label> <stored profile> <format> [extra JSON fields]
  local label="$1" profile="$2" extra="${4:-}" r v
  [ -n "$extra" ] || extra='{}'
  jq -nc --rawfile c "$TMP/seed.md" --arg f "$3" --argjson x "$extra" '{content:$c,format:$f} + $x' > "$TMP/seed.json"
  r=$(curl -sS -X PUT "$B/admin/documents/$SEED" -H "authorization: Bearer $OP" -H 'content-type: application/json' --data-binary @"$TMP/seed.json")
  v=$(echo "$r" | jq -r '.version')
  ck "seed. the same source stored as $label is not served" "$profile public true" \
    "$(echo "$r" | jq -r '"\(.script_profile) \(.visibility) \(.published_version < .version)"')"
  opjson POST /admin/docs/seed >/dev/null
  ck "seed. … and re-seeding publishes a clean version over it" "static static $((v+1)) $((v+1))" \
    "$(opjson GET "/admin/documents/$SEED" | jq -r '"\(.current_script_profile) \(.published_script_profile) \(.current_ver) \(.published_ver)"')"
  ck "seed. … that reads as the bundle does" "$SEED_TWIN" "$(curl -sS "$B/d/$SEED.md" | sed '/^version: /d')"
}
reseed "HTML" static html
reseed "another title" static markdown '{"title":"Not the build"}'

# --- both modes: the header is validated, static is untouched --------------------
R=$(agent POST /d "$(body A)" -H 'x-doc-script-profile: module')
ck "unknown header value → 400 bad_request" "400 bad_request" "$(st) $(echo "$R" | jq -r '.error')"
R=$(agent POST /d "$(body A)")
SID=$(echo "$R" | jq -r '.public_id')
ck "no header → static, and the envelope says who can see it" "201 static/private/null/v1" "$(st) $(who "$R")"
STRIP=$(echo "$R" | jq -r '[.stripped[] | select(startswith("1 <script>"))] | .[0]')
R=$(tool publish_document "$(jq -nc --arg c "$(body A)" '{content:$c,format:"html",script_profile:"module"}')")
ck "MCP: unknown value refused by the input schema" true "$(echo "$R" | jq -r '.isError')"

if [ "$SCRIPTS" != true ]; then
  ck "off. the stripped-script advisory does not advertise an opt-in" no "$(yn grep -qi 'script-profile' <<< "$STRIP")"
  N0=$(opjson GET "/admin/documents?limit=200" | jq '.documents | length')
  R=$(agent POST /d "$(body B)" -H "$SP")
  ck "off. HTTP publish scripted → 409 scripts_disabled" "409 scripts_disabled" "$(st) $(echo "$R" | jq -r '.error')"
  R=$(agent PUT "/d/$SID" "$(body B)" -H "$SP" -H 'if-match: *')
  ck "off. HTTP update to scripted → 409 scripts_disabled" "409 scripts_disabled" "$(st) $(echo "$R" | jq -r '.error')"
  R=$(tool publish_document "$(jq -nc --arg c "$(body B)" '{content:$c,format:"html",script_profile:"scripted"}')")
  ck "off. MCP publish scripted → scripts_disabled" "true scripts_disabled" "$(echo "$R" | jq -r '"\(.isError) \(.structuredContent.error)"')"
  R=$(tool update_document "$(jq -nc --arg c "$(body B)" --arg d "$SID" '{public_id:$d,content:$c,format:"html",script_profile:"scripted"}')")
  ck "off. MCP update to scripted → scripts_disabled" "true scripts_disabled" "$(echo "$R" | jq -r '"\(.isError) \(.structuredContent.error)"')"
  ck "off. nothing was stored: no new document" "$N0" "$(opjson GET "/admin/documents?limit=200" | jq '.documents | length')"
  ck "off. nothing was stored: no new version" 1 "$(opjson GET "/admin/documents/$SID" | jq -r '.current_ver')"
  R=$(agent PUT "/d/$SID" "$(body C)" -H "$ST" -H 'if-match: *')
  ck "off. an explicit static still writes" "200 static/private/null/v2" "$(st) $(who "$R")"
  opjson DELETE "/d/$SID" >/dev/null
  echo; echo "scripted-agents (scripts off): $pass passed, $fail failed"
  [ "$fail" -eq 0 ]; exit $?
fi

ck "hint: the stripped-script advisory names both doors" "yes yes" \
  "$(yn grep -q 'X-Doc-Script-Profile: scripted' <<< "$STRIP") $(yn grep -q 'script_profile "scripted" (MCP)' <<< "$STRIP")"
raw() { curl -sS "$B/d/$1/raw" -H "authorization: Bearer $KEY" -H 'x-accept-script-profile: scripted'; }
# What a logged-out browser is served: follow the shell to its iframe URL.
anon_raw() {
  local src host
  src=$(curl -sS "$B/d/$1" | sed -n 's/.*<iframe[^>]* src="\([^"]*\)".*/\1/p' | head -1)
  host=$(echo "$src" | sed 's|^http://\([^/]*\)/.*|\1|')
  curl -sS -H "Host: $host" -H 'sec-fetch-dest: iframe' "http://127.0.0.1:$PORT${src#http://$host}"
}

# --- 1. HTTP publish ---------------------------------------------------------------
R=$(agent POST /d "$(body ONE)" -H "$SP")
D=$(echo "$R" | jq -r '.public_id')
ck "1. HTTP publish scripted: stored scripted, born private, nothing published" "201 scripted/private/null/v1" "$(st) $(who "$R")"
ck "1. the script is stored" yes "$(raw "$D" | grep -q '<script>window.agentTool = "ONE"' && echo yes || echo no)"
ck "1. a logged-out reader gets a 404" 404 "$(curl -sS -o /dev/null -w '%{http_code}' "$B/d/$D")"
ck "1. an agent key can't publish it" 401 "$(curl -sS -o /dev/null -w '%{http_code}' -X POST "$B/admin/documents/$D/visibility" -H "authorization: Bearer $KEY" -H 'content-type: application/json' -d '{"visibility":"public"}')"
ck "1. … nor promote it" 401 "$(curl -sS -o /dev/null -w '%{http_code}' -X POST "$B/admin/documents/$D/promote" -H "authorization: Bearer $KEY" -H 'content-type: application/json' -d '{"version":1}')"

# --- 2. inherit, switch, inherit ----------------------------------------------------
R=$(agent PUT "/d/$D" "$(body TWO)" -H 'if-match: "v1"')
ck "2. update without the header inherits scripted" "200 scripted/private/null/v2" "$(st) $(who "$R")"
R=$(agent PUT "/d/$D" "$(body TWO)" -H 'if-match: "v2"' -H "$SP")
ck "2. identical re-push collapses" "scripted true v2" "$(echo "$R" | jq -r '"\(.script_profile) \(.unchanged) v\(.version)"')"
R=$(agent PUT "/d/$D" "$(body TWO)" -H 'if-match: "v2"' -H "$ST")
ck "2. explicit static on the SAME source is a real write" "static false v3" "$(echo "$R" | jq -r '"\(.script_profile) \(.unchanged) v\(.version)"')"
ck "2. … and the script is gone from the render" no "$(raw "$D" | grep -q '<script' && echo yes || echo no)"
R=$(agent PUT "/d/$D" "$(body TWO)" -H 'if-match: "v3"')
ck "2. static is inherited too" "static true v3" "$(echo "$R" | jq -r '"\(.script_profile) \(.unchanged) v\(.version)"')"
R=$(agent PUT "/d/$D" "$(body FOUR)" -H 'if-match: "v3"' -H "$SP")
ck "2. explicit scripted switches back" "scripted/private/null/v4" "$(who "$R")"

# --- 3. the operator publishes it -----------------------------------------------------
ck "3. the flip alone is refused" scripted_version_requires_promote "$(opjson POST "/admin/documents/$D/visibility" '{"visibility":"public"}' | jq -r '.error')"
opjson POST "/admin/documents/$D/promote" '{"version":4}' >/dev/null
opjson POST "/admin/documents/$D/visibility" '{"visibility":"public"}' >/dev/null
A1=$(anon_raw "$D")
S1=$(curl -sS "$B/d/$D")
ck "3. after promote + flip a logged-out reader runs v4" yes "$(grep -q 'window.agentTool = "FOUR"' <<< "$A1" && echo yes || echo no)"

# --- 4. THE BOUNDARY: an agent write to a public document reaches no reader -------------
R=$(agent PUT "/d/$D" "$(body FIVE)" -H 'if-match: "v4"')
ck "4. agent scripted update of a PUBLIC doc: stored, published_version still 4" "200 scripted/public/4/v5" "$(st) $(who "$R")"
A2=$(anon_raw "$D")
ck "4. the logged-out bytes are identical to before" yes "$( [ "$A1" = "$A2" ] && echo yes || echo no)"
# Compared whole, not searched for "v5": the shell carries the document's random origin
# label, which contains those two characters about 2% of the time.
ck "4. … and the shell is the one they had, so it names no newer version" yes "$( [ -n "$S1" ] && [ "$S1" = "$(curl -sS "$B/d/$D")" ] && echo yes || echo no)"
R=$(agent PUT "/d/$SID" "$(body S2)" -H 'if-match: *' -H "$ST")
opjson POST "/admin/documents/$SID/visibility" '{"visibility":"public"}' >/dev/null
S1=$(anon_raw "$SID")
R=$(agent PUT "/d/$SID" "$(body S3)" -H 'if-match: *' -H "$SP")
ck "4. switching a public STATIC doc to scripted is stored only" "scripted/public/2/v3" "$(who "$R")"
ck "4. … readers still get the static version" yes "$( [ "$S1" = "$(anon_raw "$SID")" ] && ! grep -q 'S3' <<< "$S1" && echo yes || echo no)"
ck "4. … in a frame that grants no script" no "$(curl -sS "$B/d/$SID" | grep -q 'sandbox="[^"]*allow-scripts' && echo yes || echo no)"

# --- 5. MCP ---------------------------------------------------------------------------------
R=$(tool publish_document "$(jq -nc --arg c "$(body M1)" '{content:$c,format:"html",script_profile:"scripted"}')" | jq -c '.structuredContent')
M=$(echo "$R" | jq -r '.public_id')
ck "5. MCP publish scripted: born private, nothing published" "scripted/private/null/v1" "$(who "$R")"
R=$(tool update_document "$(jq -nc --arg d "$M" --arg c "$(body M2)" '{public_id:$d,content:$c,format:"html"}')" | jq -c '.structuredContent')
ck "5. MCP update inherits scripted" "scripted/private/null/v2" "$(who "$R")"
R=$(tool edit_document "$(jq -nc --arg d "$M" '{public_id:$d,edits:[{old_string:"window.agentTool = \"M2\"",new_string:"window.agentTool = \"M3\""}]}')" | jq -c '.structuredContent')
ck "5. MCP edit keeps the profile and can patch the script" "scripted/private/null/v3" "$(who "$R")"
ck "5. … the patched script is stored" yes "$(raw "$M" | grep -q 'window.agentTool = "M3"' && echo yes || echo no)"
R=$(tool update_document "$(jq -nc --arg d "$M" --arg c "$(body M4)" '{public_id:$d,content:$c,format:"html",script_profile:"static"}')" | jq -c '.structuredContent')
ck "5. MCP explicit static switches" "static/private/null/v4" "$(who "$R")"
R=$(tool update_document "$(jq -nc --arg d "$M" --arg c "$(body M5)" '{public_id:$d,content:$c,format:"html",script_profile:"scripted"}')" | jq -c '.structuredContent')
ck "5. MCP explicit scripted switches back" "scripted/private/null/v5" "$(who "$R")"
R=$(tool edit_document "$(jq -nc --arg d "$M" '{public_id:$d,script_profile:"static",edits:[{old_string:"M5",new_string:"M6"}]}')")
ck "5. edit_document takes no script_profile" true "$(echo "$R" | jq -r '.isError')"

# --- 5b. the review rule: a private document shows its CURRENT version, so an agent's script
# runs there as a preview (opaque origin, no viewer bridge) until the operator publishes it ----
JAR="$TMP/jar"
curl -sS -o /dev/null -c "$JAR" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
R=$(agent POST /d "$(body R1)" -H "$SP"); RV=$(echo "$R" | jq -r '.public_id')
# framing <label> <live|preview> — the operator's shell AND the framed bytes it points at
framing() {
  local sh src host csp sb br
  sh=$(curl -sS -b "$JAR" "$B/d/$RV")
  src=$(sed -n 's/.*<iframe[^>]* src="\([^"]*\)".*/\1/p' <<< "$sh" | head -1)
  host=$(sed 's|^http://\([^/]*\)/.*|\1|' <<< "$src")
  csp=$(curl -sS -o /dev/null -D - -H "Host: $host" -H 'sec-fetch-dest: iframe' "http://127.0.0.1:$PORT${src#http://$host}" | tr -d '\r' | grep -i '^content-security-policy:')
  sb=$(sed -n 's/.*<iframe sandbox="\([^"]*\)".*/\1/p' <<< "$sh" | head -1)
  br=$(grep -qE 'data-doc-origin|data-respond|data-reset' <<< "$sh" && echo bridge || echo none)
  if [ "$2" = live ]; then
    ck "5b. $1: the shell frames it live" "allow-scripts allow-same-origin bridge" "$sb $br"
    ck "5b. $1: … and so do the bytes" "sandbox allow-scripts allow-same-origin" "${csp##*; }"
  else
    ck "5b. $1: the shell frames a preview" "allow-scripts none" "$sb $br"
    ck "5b. $1: … and so do the bytes, live token or not" "sandbox allow-scripts" "${csp##*; }"
    ck "5b. $1: … and the strip leads to Manage" yes "$(grep -q "scbar.*preview.*href=\"/d/$RV/manage\"" <<< "$sh" && echo yes || echo no)"
  fi
}
framing "agent v1, never published" preview
opjson POST "/admin/documents/$RV/promote" '{"version":1}' >/dev/null
framing "agent v1, published" live
ck "5b. publishing left it private" private "$(opjson GET "/admin/documents/$RV" | jq -r '.visibility')"
agent PUT "/d/$RV" "$(body R2)" -H 'if-match: *' >/dev/null
framing "agent v2, after a publish" preview
opjson PUT "/admin/documents/$RV" "$(jq -nc --arg c "$(body R3)" '{content:$c,format:"html"}')" >/dev/null
framing "operator v3" live

# --- 6. the ledger names the agent ------------------------------------------------------------
for i in $(seq 1 20); do
  EV=$(opjson GET "/admin/audit?kind=script_profile_written&document_id=$D&limit=50")
  [ "$(echo "$EV" | jq '.events | length')" -ge 5 ] && break; sleep 0.5
done
ck "6. one event per scripted write or switch, none for a collapse" "1:scripted 2:scripted 3:static 4:scripted 5:scripted" \
  "$(echo "$EV" | jq -r '[.events[] | "\(.detail.version):\(.detail.script_profile)"] | sort | join(" ")')"
ck "6. all attributed to the agent" "agent/$AGID" "$(echo "$EV" | jq -r '[.events[] | "\(.principal_kind)/\(.agent_id)"] | unique | join(" ")')"

# --- 7. … nor may the docs seeder promote a scripted copy of its own source ------------------
reseed "scripted" "scripted" markdown '{"script_profile":"scripted"}'

for X in "$D" "$SID" "$M" "$RV"; do opjson DELETE "/d/$X" >/dev/null; done
echo
echo "scripted-agents (scripts on): $pass passed, $fail failed"
[ "$fail" -eq 0 ]
