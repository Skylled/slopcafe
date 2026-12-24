#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of the per-version script profile (QL-871 PR 3, migration
# 0022) on a deployment with document scripts OFF, where every write door
# refuses to store a new "scripted" version. The one path that can still produce a scripted version there is a
# format-v2 backup restore, which re-renders the record's source under the
# record's profile. That's enough to prove, against live D1 + R2 + the WASM
# sanitizer:
#
#   - every read surface reports the profile (listing, history, /text JSON,
#     /source, x-script-profile / x-doc-current-script-profile headers);
#   - a scripted re-render really uses the scripted allowlist (inline <script>
#     + <button> kept, on*= still stripped, the text channel shows both);
#   - an update that would INHERIT "scripted" is refused too, for an agent and
#     the operator, over HTTP and MCP, and writes nothing (scripted-agents.sh
#     proves inheritance itself, with scripts on);
#   - the ETag of a withheld read is refused as an `If-Match`;
#   - the profile is part of the no-op collapse key (restoring a static version
#     whose source is byte-identical to the scripted current one WRITES a new
#     version rather than collapsing);
#   - x-script-profile names the SERVED version and x-doc-current-script-profile
#     the CURRENT one, which is credentialed-only;
#   - the render wall is unchanged: /raw's CSP still grants no script;
#   - a profile change is audited (`script_profile_written`).
#
# USAGE (two terminals, local only — never point B at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/script-profile.sh
# (scripts/run-e2e.sh runs it in phase 1.) Reads OPERATOR_TOKEN from .dev.vars,
# mints a throwaway agent + key, writes to the LOCAL D1/R2 only.
B=http://localhost:${PORT:-8787}
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi
}
q() { # q <sql selecting one column aliased v>
  npx wrangler d1 execute META --local ${E2E_PERSIST_TO:+--persist-to "$E2E_PERSIST_TO"} --json --command "$1" 2>/dev/null | jq -r '.[0].results[0].v'
}
hdr() { # hdr <name> <file> — a response header's value, CR stripped, lowercased name match
  grep -i "^$1:" "$2" | head -n1 | cut -d: -f2- | tr -d '\r' | sed -E 's/^ +//'
}

WORK=$(mktemp -d "${TMPDIR:-/tmp}/slopcafe-script-profile-e2e.XXXXXX")
[ -n "$WORK" ] && [ -d "$WORK" ] || { echo "FATAL: mktemp failed"; exit 1; }
trap 'rm -rf "$WORK"' EXIT

# --- credentials --------------------------------------------------------------
AG=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{"name":"e2e-script-profile"}')
AGID=$(echo "$AG" | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != "null" ] || { echo "FATAL: key mint failed: $AG"; exit 1; }

# --- one document, three versions: X (v1), Y (v2), X again (v3) ---------------
# v1 and v3 carry byte-identical source, so restoring v1 later differs from the
# (scripted) current v3 ONLY in profile — the collapse-key probe.
X='<h1>E2E script profile</h1><p>A pangolin counts the moons in prose that is long enough to clear the sparse-text threshold comfortably.</p><button onclick="go()">Go</button><script>window.zzScriptedMarker = 1;</script>'
Y='<h1>E2E script profile</h1><p>an intermediate version</p>'
PUB=$(curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/html' --data-binary "$X")
D=$(echo "$PUB" | jq -r '.public_id')
[ -n "$D" ] && [ "$D" != "null" ] || { echo "FATAL: publish failed: $PUB"; exit 1; }
curl -sS -X PUT "$B/d/$D" -H "authorization: Bearer $KEY" -H 'content-type: text/html' -H 'If-Match: "v1"' --data-binary "$Y" >/dev/null
V3=$(curl -sS -X PUT "$B/d/$D" -H "authorization: Bearer $KEY" -H 'content-type: text/html' -H 'If-Match: "v2"' --data-binary "$X")
ck "setup: third write is v3 (not collapsed — Y sat between)" "3/false" "$(echo "$V3" | jq -r '"\(.version)/\(.unchanged)"')"

# =============================================================================
# 1. A fresh document is static everywhere
# =============================================================================
ck "static: write response stamps the static sanitizer" "true" "$(echo "$PUB" | jq -r '.sanitizer_v | startswith("ammonia-v")')"
ck "static: a static <script> is still stripped (reported)" "true" "$(echo "$PUB" | jq -r '[.stripped[] | test("script")] | any')"
ck "static: D1 rows are all static" "3" "$(q "select count(*) as v from versions v join documents d on d.id = v.document_id where d.public_id = '$D' and v.script_profile = 'static'")"
ROW=$(curl -sS "$B/d?limit=200" -H "authorization: Bearer $KEY" | jq -c --arg d "$D" '.documents[] | select(.public_id==$d)')
ck "static: listing current_script_profile / published_script_profile" "static/null" "$(echo "$ROW" | jq -r '"\(.current_script_profile)/\(.published_script_profile)"')"
curl -sS -D "$WORK/h_raw" -o /dev/null "$B/d/$D/raw" -H "authorization: Bearer $KEY"
ck "static: Bearer /raw x-script-profile" "static" "$(hdr x-script-profile "$WORK/h_raw")"
ck "static: Bearer /raw x-doc-current-script-profile" "static" "$(hdr x-doc-current-script-profile "$WORK/h_raw")"
curl -sS -D "$WORK/h_src" "$B/d/$D/source" -H "authorization: Bearer $KEY" > "$WORK/src.json"
ck "static: /source envelope + header" "static/static" "$(jq -r '.script_profile' "$WORK/src.json")/$(hdr x-script-profile "$WORK/h_src")"
ck "static: /text JSON envelope" "static" "$(curl -sS "$B/d/$D/text" -H "authorization: Bearer $KEY" -H 'accept: application/json' | jq -r '.script_profile')"
ck "static: version history rows" "static,static,static" \
  "$(curl -sS "$B/admin/documents/$D/versions" -H "authorization: Bearer $OP" | jq -r '[.versions[].script_profile] | join(",")')"

# =============================================================================
# 2. Export, mark v3 scripted in the file, restore — the only scripted door today
# =============================================================================
: > "$WORK/all.ndjson"; CURSOR=""; PAGES=0
while :; do
  URL="$B/admin/backup?limit=200"; [ -n "$CURSOR" ] && URL="$URL&cursor=$CURSOR"
  curl -sS "$URL" -H "authorization: Bearer $OP" > "$WORK/page.ndjson"
  PAGES=$((PAGES+1))
  cat "$WORK/page.ndjson" >> "$WORK/all.ndjson"
  CURSOR=$(tail -n1 "$WORK/page.ndjson" | jq -r '.next_cursor')
  [ "$CURSOR" != "null" ] || break
  [ "$PAGES" -lt 2000 ] || { echo "FATAL: export never terminated"; exit 1; }
done
ck "export: header is format v3" "3" "$(jq -r 'select(.kind=="header") | .version' "$WORK/all.ndjson")"
DID=$(jq -r --arg d "$D" 'select(.kind=="document" and .public_id==$d) | .id' "$WORK/all.ndjson")
ck "export: every version record carries script_profile" "static,static,static" \
  "$(jq -r --arg id "$DID" 'select(.kind=="version" and .document_id==$id) | .script_profile' "$WORK/all.ndjson" | paste -sd, -)"
jq -c --arg d "$D" --arg id "$DID" '
  select((.kind=="document" and .public_id==$d) or (.kind=="version" and .document_id==$id) or (.kind=="document_link" and .src_doc_id==$id))
  | if .kind=="version" and .version_no==3 then .script_profile="scripted" else . end' \
  "$WORK/all.ndjson" > "$WORK/d.ndjson"
# A v1-shaped record (no script_profile) must still verify — restored as static.
jq -c 'if .kind=="version" and .version_no==1 then del(.script_profile) else . end' "$WORK/d.ndjson" > "$WORK/d_v1shape.ndjson"
VV1=$(curl -sS -X POST "$B/admin/restore?mode=verify&on_conflict=replace" -H "authorization: Bearer $OP" --data-binary @"$WORK/d_v1shape.ndjson")
ck "restore: a version record without script_profile still verifies" "replace" \
  "$(echo "$VV1" | jq -r --arg k "$D#v1" '[.outcomes[] | select(.kind=="version" and .key==$k)][0].action // empty')"
AR=$(curl -sS -X POST "$B/admin/restore?mode=apply&on_conflict=replace" -H "authorization: Bearer $OP" --data-binary @"$WORK/d.ndjson")
ck "restore: apply reported no failure" "0" "$(echo "$AR" | jq -r '[.outcomes[] | select(.action=="failed" or .action=="rejected" or .action=="invalid")] | length')"

# =============================================================================
# 3. The scripted version: stored, rendered and reported under its own profile
# =============================================================================
ck "scripted: D1 v3 script_profile" "scripted" "$(q "select v.script_profile as v from versions v join documents d on d.id = v.document_id where d.public_id = '$D' and v.version_no = 3")"
ck "scripted: D1 v3 sanitizer_v is the scripted stamp" "ammonia-scripted-v1.1" "$(q "select v.sanitizer_v as v from versions v join documents d on d.id = v.document_id where d.public_id = '$D' and v.version_no = 3")"
ck "scripted: D1 v1/v2 untouched (static)" "static,static" "$(q "select group_concat(v.script_profile) as v from versions v join documents d on d.id = v.document_id where d.public_id = '$D' and v.version_no < 3")"
OPT='x-accept-script-profile: scripted'
curl -sS -D "$WORK/h_raw3" "$B/d/$D/raw" -H "authorization: Bearer $KEY" -H "$OPT" > "$WORK/raw3.html"
ck "scripted: inline <script> survives the scripted re-render" "true" "$(grep -q '<script>window.zzScriptedMarker = 1;</script>' "$WORK/raw3.html" && echo true || echo false)"
ck "scripted: <button> survives" "true" "$(grep -q '<button>Go</button>' "$WORK/raw3.html" && echo true || echo false)"
ck "scripted: on*= is still stripped" "false" "$(grep -q 'onclick' "$WORK/raw3.html" && echo true || echo false)"
ck "scripted: Bearer /raw x-script-profile (private: served = current)" "scripted" "$(hdr x-script-profile "$WORK/h_raw3")"
ck "scripted: Bearer /raw x-doc-current-script-profile" "scripted" "$(hdr x-doc-current-script-profile "$WORK/h_raw3")"
CSP=$(hdr content-security-policy "$WORK/h_raw3")
ck "render wall unchanged: /raw CSP grants no script" "false" "$(echo "$CSP" | grep -qiE "script-src|allow-scripts" && echo true || echo false)"
ck "render wall unchanged: /raw CSP is still default-src 'none'" "true" "$(echo "$CSP" | grep -q "default-src 'none'" && echo true || echo false)"

# The Bearer byte fail-safe (src/script-withhold.ts): no opt-in → placeholder.
ck "opt-in: no withheld marker, plain ETag" '/"v3"' "$(hdr x-script-withheld "$WORK/h_raw3")/$(hdr etag "$WORK/h_raw3")"
for P in "/d/$D/raw" "/d/$D"; do
  curl -sS -D "$WORK/h_wh" "$B$P" -H "authorization: Bearer $KEY" > "$WORK/wh.html"
  ck "withheld $P: marker + profile + ETag" '1/scripted/"v3-withheld"' "$(hdr x-script-withheld "$WORK/h_wh")/$(hdr x-script-profile "$WORK/h_wh")/$(hdr etag "$WORK/h_wh")"
  ck "withheld $P: no <script>, no document bytes" "0" "$(grep -ciE '<script|zzScriptedMarker|pangolin' "$WORK/wh.html")"
  ck "withheld $P: names the viewer URL" "1" "$(grep -c "href=\"$B/d/$D\"" "$WORK/wh.html")"
  ck "withheld $P: writer preflight intact" "3/scripted" "$(hdr x-doc-current-version "$WORK/h_wh")/$(hdr x-doc-current-script-profile "$WORK/h_wh")"
done
ck "withheld: Vary names the opt-in header" "true" "$(grep -i '^vary:' "$WORK/h_wh" | grep -qi 'x-accept-script-profile' && echo true || echo false)"
# $WORK/h_wh is now the /d/:id response, a URL the Markdown twin negotiates on
# too: both features write Vary there, and neither may drop the other's names.
ck "withheld /d/:id: Vary keeps Accept beside the opt-in header" "true" "$(grep -i '^vary:' "$WORK/h_wh" | tr -d '\r' | cut -d: -f2- | tr ',' '\n' | grep -qix ' *accept *' && echo true || echo false)"
ck "withheld: CSP is still the byte wall" "$CSP" "$(hdr content-security-policy "$WORK/h_wh")"
c304() { curl -sS -o /dev/null -w '%{http_code}' "$B/d/$D/raw" -H "authorization: Bearer $KEY" "$@"; }
ck "304: a cached REAL copy is not validated without the opt-in" "200" "$(c304 -H 'If-None-Match: "v3"')"
ck "304: the placeholder validates against its own tag" "304" "$(c304 -H 'If-None-Match: "v3-withheld"')"
ck "304: real bytes validate with the opt-in" "304" "$(c304 -H "$OPT" -H 'If-None-Match: "v3"')"
ck "304: a cached placeholder is not validated once opted in" "200" "$(c304 -H "$OPT" -H 'If-None-Match: "v3-withheld"')"
curl -sS -D "$WORK/h_vw" "$B/d/$D/v/3/raw" -H "authorization: Bearer $OP" > "$WORK/vw.html"
ck "/v/3/raw withheld from a Bearer read too" "1/0" "$(hdr x-script-withheld "$WORK/h_vw")/$(grep -c '<script' "$WORK/vw.html")"
ck "/v/3/raw placeholder names its own viewer" "1" "$(grep -c "href=\"$B/d/$D/v/3\"" "$WORK/vw.html")"
ck "/v/3/raw with the opt-in → real bytes" "1" "$(curl -sS "$B/d/$D/v/3/raw" -H "authorization: Bearer $OP" -H "$OPT" | grep -c '<script>window.zzScriptedMarker')"
curl -sS -D "$WORK/h_v1" "$B/d/$D/v/1/raw" -H "authorization: Bearer $OP" > "$WORK/v1.html"
ck "static version: real bytes, no marker, plain ETag" '1//"v1"' "$(grep -c pangolin "$WORK/v1.html")/$(hdr x-script-withheld "$WORK/h_v1")/$(hdr etag "$WORK/h_v1")"
ck "static version: no Vary on the opt-in header" "0" "$(grep -ci 'x-accept-script-profile' "$WORK/h_v1")"
PRE=$(curl -sS -D - -o /dev/null -X OPTIONS "$B/d/$D/raw" -H 'origin: https://app.example' -H 'access-control-request-method: GET' -H 'access-control-request-headers: authorization,x-accept-script-profile')
if echo "$PRE" | grep -qi '^access-control-allow-origin:'; then
  ck "CORS: preflight allows the opt-in header" "true" "$(echo "$PRE" | grep -i '^access-control-allow-headers:' | grep -qi 'x-accept-script-profile' && echo true || echo false)"
  ck "CORS: the marker is readable cross-origin" "true" "$(curl -sS -D - -o /dev/null "$B/d/$D/raw" -H "authorization: Bearer $KEY" -H 'origin: https://app.example' | grep -i '^access-control-expose-headers:' | grep -qi 'x-script-withheld' && echo true || echo false)"
fi
TXT=$(curl -sS "$B/d/$D/text" -H "authorization: Bearer $KEY" -H 'accept: application/json')
ck "scripted: /text JSON reports the profile" "scripted" "$(echo "$TXT" | jq -r '.script_profile')"
ck "scripted: the text channel fences the script" "1" "$(echo "$TXT" | jq -r '.text' | grep -A1 '^```js$' | grep -c '^window.zzScriptedMarker = 1;$')"
ck "scripted: the text channel shows the button" "true" "$(echo "$TXT" | jq -r '.text' | grep -qF '[button "Go"]' && echo true || echo false)"
ck "static: v1 of the same source reads without either" "false" "$(curl -sS "$B/mcp" -H "authorization: Bearer $KEY" -H 'content-type: application/json' -H 'accept: application/json, text/event-stream' \
  -d "$(jq -n --arg d "$D" '{jsonrpc:"2.0",id:1,method:"tools/call",params:{name:"read_document",arguments:{public_id:$d,version:1}}}')" | grep -qE 'zzScriptedMarker|\[button' && echo true || echo false)"
ck "scripted: the text channel keeps the prose" "true" "$(echo "$TXT" | jq -r '.text' | grep -q 'pangolin' && echo true || echo false)"
SRC=$(curl -sS "$B/d/$D/source" -H "authorization: Bearer $KEY")
ck "scripted: /source reports the profile + scripted stamp" "scripted/ammonia-scripted-v1.1" "$(echo "$SRC" | jq -r '"\(.script_profile)/\(.sanitizer_v)"')"
ck "scripted: /source advisories no longer call the kept <script> stripped" "false" "$(echo "$SRC" | jq -r '[.stripped[] | test("<script>")] | any')"
ck "scripted: history mixes profiles" "scripted,static,static" \
  "$(curl -sS "$B/admin/documents/$D/versions" -H "authorization: Bearer $OP" | jq -r '[.versions[].script_profile] | join(",")')"

# =============================================================================
# 4. Inheritance + the collapse key
# =============================================================================
# Scripts are OFF, so nothing may store a new scripted version, whether the
# profile is sent or inherited, and whoever sends it.
put_agent() { # put_agent <if-match> <body> [curl args…] → "<status> <error>"
  local m="$1" b="$2"; shift 2
  curl -sS -o "$WORK/put" -w '%{http_code}' -X PUT "$B/d/$D" -H "authorization: Bearer $KEY" \
    -H 'content-type: text/html' -H "If-Match: $m" "$@" --data-binary "$b" > "$WORK/put_st"
  echo "$(cat "$WORK/put_st") $(jq -r '.error' "$WORK/put")"
}
put_op() { # put_op <if-match> → "<status> <error>"
  curl -sS -o "$WORK/put" -w '%{http_code}' -X PUT "$B/admin/documents/$D" -H "authorization: Bearer $OP" \
    -H 'content-type: application/json' -H "If-Match: $1" \
    --data-binary '{"content":"<p>operator edit</p>","format":"html"}' > "$WORK/put_st"
  echo "$(cat "$WORK/put_st") $(jq -r '.error' "$WORK/put")"
}
tool_error() { # tool_error <tool> <arguments-json> → the structured error code
  local body out
  body=$(jq -nc --arg n "$1" --argjson a "$2" '{jsonrpc:"2.0",id:1,method:"tools/call",
    params:{name:$n,arguments:$a,"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}')
  out=$(curl -sS -X POST "$B/mcp" -H "authorization: Bearer $KEY" -H 'content-type: application/json' \
    -H 'accept: application/json, text/event-stream' -H 'MCP-Protocol-Version: 2026-07-28' \
    -H 'Mcp-Method: tools/call' -H "Mcp-Name: $1" --data-binary "$body")
  case "$out" in "{"*) echo "$out" ;; *) echo "$out" | sed -n 's/^data: //p' | tail -n1 ;; esac \
    | jq -r '"\(.result.isError) \(.result.structuredContent.error)"'
}
# The tag a withheld read handed back is no base for a write, on either PUT door.
ck "withheld tag as If-Match: refused on PUT /d/:id" "400 bad_request" "$(put_agent '"v3-withheld"' "$X")"
ck "withheld tag: the message names the two ways out" "true" \
  "$(jq -r '.message | (contains("X-Accept-Script-Profile") or contains("x-accept-script-profile")) and (ascii_downcase | contains("x-doc-current-version"))' "$WORK/put")"
ck "withheld tag as If-Match: refused on the operator door" "400 bad_request" "$(put_op '"v3-withheld"')"
ck "scripts off: an agent update inheriting scripted is refused" "409 scripts_disabled" "$(put_agent '"v3"' '<p>agent edit</p>')"
ck "scripts off: … even with identical content" "409 scripts_disabled" "$(put_agent '"v3"' "$X")"
ck "scripts off: … and the operator's" "409 scripts_disabled" "$(put_op '"v3"')"
ck "scripts off: … and MCP update_document" "true scripts_disabled" \
  "$(tool_error update_document "$(jq -nc --arg d "$D" '{public_id:$d,content:"<p>agent edit</p>",format:"html"}')")"
ck "scripts off: … and MCP edit_document" "true scripts_disabled" \
  "$(tool_error edit_document "$(jq -nc --arg d "$D" '{public_id:$d,edits:[{old_string:"pangolin",new_string:"aardvark"}]}')")"
ck "scripts off: none of them stored a version" "3" "$(q "select current_ver as v from documents where public_id = '$D'")"

# Make it public: published_ver := v3 (scripted). Since QL-871 PR 4a the flip
# alone is refused (409 scripted_version_requires_promote — nothing published,
# scripted current), so promote v3 explicitly first.
VS=$(curl -sS -o /dev/null -w '%{http_code}' -X POST "$B/admin/documents/$D/visibility" -H "authorization: Bearer $OP" \
  -H 'content-type: application/json' -d '{"visibility":"public"}')
ck "promote gate: flipping public onto an unpublished scripted v3 → 409" "409" "$VS"
curl -sS -X POST "$B/admin/documents/$D/promote" -H "authorization: Bearer $OP" \
  -H 'content-type: application/json' -d '{"version":3}' >/dev/null
curl -sS -X POST "$B/admin/documents/$D/visibility" -H "authorization: Bearer $OP" \
  -H 'content-type: application/json' -d '{"visibility":"public"}' >/dev/null

# Restore v1: SAME source bytes as v3, same title — only the profile differs.
# Without the profile in the key this would collapse; with it, a version lands.
RS=$(curl -sS -X POST "$B/admin/documents/$D/restore" -H "authorization: Bearer $OP" \
  -H 'content-type: application/json' -d '{"version":1}')
ck "collapse key: restoring a static twin of the scripted current WRITES v4" "4/false" "$(echo "$RS" | jq -r '"\(.version)/\(.unchanged)"')"
ck "collapse key: v4 is static (restore carries v1's profile)" "static" "$(q "select v.script_profile as v from versions v join documents d on d.id = v.document_id where d.public_id = '$D' and v.version_no = 4")"
R2=$(curl -sS -X PUT "$B/d/$D" -H "authorization: Bearer $KEY" -H 'content-type: text/html' -H 'If-Match: "v4"' --data-binary "$X")
ck "collapse key: an identical static re-push still collapses" "4/true" "$(echo "$R2" | jq -r '"\(.version)/\(.unchanged)"')"

# =============================================================================
# 5. Served vs current: the two headers diverge on a public doc mid-stage
# =============================================================================
curl -sS -D "$WORK/h_pub" -o /dev/null "$B/d/$D/raw" -H "authorization: Bearer $KEY"
ck "served vs current: x-script-profile names the PUBLISHED v3" "scripted" "$(hdr x-script-profile "$WORK/h_pub")"
ck "served vs current: x-doc-current-script-profile names current v4" "static" "$(hdr x-doc-current-script-profile "$WORK/h_pub")"
curl -sS -D "$WORK/h_anon" -o /dev/null "$B/d/$D/raw"
ck "anonymous: /raw (the single-domain iframe's load) is never withheld" "" "$(hdr x-script-withheld "$WORK/h_anon")"
# Nothing but headers governs these bytes when they are opened top-level on the app's own
# origin, so a scripted version also carries the iframe's own sandbox, as a CSP directive.
SBX="; sandbox allow-popups allow-popups-to-escape-sandbox"
curl -sS -D "$WORK/h_v1b" -o /dev/null "$B/d/$D/v/1/raw" -H "authorization: Bearer $OP"
STATIC_CSP=$(hdr content-security-policy "$WORK/h_v1b")
ck "sandbox: a static version's CSP has none" "false" "$(echo "$STATIC_CSP" | grep -q sandbox && echo true || echo false)"
ck "sandbox: anonymous /raw of a scripted version adds it" "$STATIC_CSP$SBX" "$(hdr content-security-policy "$WORK/h_anon")"
ck "sandbox: … Bearer /raw and the placeholder too" "$STATIC_CSP$SBX/$STATIC_CSP$SBX" "$CSP/$(hdr content-security-policy "$WORK/h_wh")"
curl -sS -D "$WORK/h_v3b" -o /dev/null "$B/d/$D/v/3/raw" -H "authorization: Bearer $OP" -H "$OPT"
ck "sandbox: … and /v/3/raw" "$STATIC_CSP$SBX" "$(hdr content-security-policy "$WORK/h_v3b")"
ck "anonymous: /raw serves the published version's profile" "scripted" "$(hdr x-script-profile "$WORK/h_anon")"
ck "anonymous: no x-doc-current-script-profile (staged work isn't disclosed)" "" "$(hdr x-doc-current-script-profile "$WORK/h_anon")"
ck "anonymous: no x-doc-current-version either" "" "$(hdr x-doc-current-version "$WORK/h_anon")"
ETAG=$(hdr etag "$WORK/h_pub")
CODE=$(curl -sS -D "$WORK/h_304" -o /dev/null -w '%{http_code}' "$B/d/$D/raw" -H "authorization: Bearer $KEY" -H "If-None-Match: $ETAG")
ck "304: still carries both profile headers" "304/scripted/static" "$CODE/$(hdr x-script-profile "$WORK/h_304")/$(hdr x-doc-current-script-profile "$WORK/h_304")"
ROW=$(curl -sS "$B/d?limit=200" -H "authorization: Bearer $KEY" | jq -c --arg d "$D" '.documents[] | select(.public_id==$d)')
ck "listing: current static, published scripted" "static/scripted" "$(echo "$ROW" | jq -r '"\(.current_script_profile)/\(.published_script_profile)"')"
curl -sS -D "$WORK/h_v3" -o /dev/null "$B/d/$D/v/3/raw" -H "authorization: Bearer $OP"
ck "/v/3/raw names THAT version's profile" "scripted" "$(hdr x-script-profile "$WORK/h_v3")"

# =============================================================================
# 6. Audit: the restore that changed the profile is on the ledger
# =============================================================================
EV=""
for i in $(seq 1 20); do
  EV=$(curl -sS "$B/admin/audit?kind=script_profile_written&document_id=$D&limit=50" -H "authorization: Bearer $OP")
  [ "$(echo "$EV" | jq '.events | length')" -gt 0 ] && break
  sleep 0.5
done
ck "audit: script_profile_written for the scripted→static restore" "4/static/scripted" \
  "$(echo "$EV" | jq -r '[.events[] | select(.detail.version==4)][0] | "\(.detail.version)/\(.detail.script_profile)/\(.detail.previous_script_profile)"')"
ck "audit: the refused and collapsed re-pushes wrote no event" "1" "$(echo "$EV" | jq '.events | length')"

curl -sS -X DELETE "$B/d/$D" -H "authorization: Bearer $OP" >/dev/null

echo
echo "script-profile e2e: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
