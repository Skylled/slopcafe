#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of scripted documents (QL-871 implementation PR 4a,
# docs/design/content-domain-design.md §9–§10), against a running Worker.
#
# MODE-AWARE. It reads /healthz first:
#   - rung 3 OFF (single-domain, or multi without ALLOW_DOCUMENT_SCRIPTS): the
#     operator door REFUSES `script_profile: "scripted"` (409), static writes
#     echo `script_profile: "static"`, the `?script_profile=` filter validates,
#     and no COOP is sent — then it stops. scripts/run-e2e.sh runs it this way
#     in phases 1 and 2.
#   - rung 3 ON (multi + ALLOW_DOCUMENT_SCRIPTS=true, phase 3): the full flow —
#     operator scripted create/update/inherit, an agent switch to static, the
#     409 → promote → public sequence, the scripted shell (sandbox, bridge
#     attributes, badge, reset item, COOP), the framed scripted render (CSP,
#     doctype-first prelude, stored script kept), the opaque /v/:n preview, the
#     reset route, Markdown ordering, the console filter + badge, no COOP on
#     /login, and the agent face (what /text, MCP and search see of a tool).
#
# NOT covered (real browsers only — the PR's staging checklist): that script
# actually runs / is blocked, user-activation propagation (Safari), the confirm
# bar, storage persistence and isolation, Clear-Site-Data taking effect.
#
# USAGE (local only — never point this at production):
#   E2E_ORIGIN_LABEL_KEY=<key> PORT=8787 bash test/e2e/scripted-docs.sh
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
has() { case "$3" in *"$2"*) ck "$1" yes yes ;; *) ck "$1" "contains: $2" "${3:0:300}" ;; esac; }
lacks() { case "$3" in *"$2"*) ck "$1" "lacks: $2" "${3:0:300}" ;; *) ck "$1" yes yes ;; esac; }
hdr() { # hdr <name> [curl args…] url
  local n="$1"; shift
  curl -sS -o /dev/null -D - "$@" | tr -d '\r' | awk -v n="$(echo "$n" | tr A-Z a-z)" '{ split($0,a,": "); if (tolower(a[1])==n) { sub(/^[^:]*: /,""); print; exit } }'
}
opjson() { # opjson <METHOD> <path> <json> → body (status in $TMP/st)
  curl -sS -o "$TMP/body" -w '%{http_code}' -X "$1" "$B$2" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d "$3" > "$TMP/st"
  cat "$TMP/body"
}
st() { cat "$TMP/st"; }

HZ=$(curl -sS "$B/healthz")
MODE=$(echo "$HZ" | jq -r '.content_origin.mode')
SCRIPTS=$(echo "$HZ" | jq -r '.content_origin.document_scripts')
echo "== mode=$MODE document_scripts=$SCRIPTS =="
ck "0. /healthz reports document_scripts as a boolean" yes "$( [ "$SCRIPTS" = true ] || [ "$SCRIPTS" = false ] && echo yes || echo no)"

# ------------------------------------------------------------------------------
# Rung 3 OFF: refusal + inert surfaces.
# ------------------------------------------------------------------------------
if [ "$SCRIPTS" != true ]; then
  R=$(opjson POST /admin/documents '{"content":"<p>x</p><script>1</script>","format":"html","script_profile":"scripted"}')
  ck "off. operator scripted create → 409" 409 "$(st)"
  ck "off. error code scripts_disabled" scripts_disabled "$(echo "$R" | jq -r '.error')"
  R=$(opjson POST /admin/documents '{"content":"<p>static e2e</p><script>1</script>","format":"html"}')
  ck "off. static create → 201" 201 "$(st)"
  ck "off. write echoes script_profile static" static "$(echo "$R" | jq -r '.script_profile')"
  SID=$(echo "$R" | jq -r '.public_id')
  R=$(opjson PUT "/admin/documents/$SID" '{"content":"<p>static e2e 2</p>","format":"html","script_profile":"scripted"}')
  ck "off. operator update to scripted → 409" 409 "$(st)"
  R=$(opjson PUT "/admin/documents/$SID" '{"content":"<p>static e2e 2</p>","format":"html","script_profile":"module"}')
  ck "off. unknown profile → 400" 400 "$(st)"
  ck "off. ?script_profile=bogus → 400" 400 "$(curl -sS -o /dev/null -w '%{http_code}' -H "authorization: Bearer $OP" "$B/admin/documents?script_profile=bogus")"
  ck "off. ?script_profile=static → 200" 200 "$(curl -sS -o /dev/null -w '%{http_code}' -H "authorization: Bearer $OP" "$B/admin/documents?script_profile=static")"
  ck "off. ?script_profile=scripted lists nothing" 0 "$(curl -sS -H "authorization: Bearer $OP" "$B/admin/documents?script_profile=scripted" | jq '.documents | length')"
  ck "off. reset route is not an app route" 404 "$(curl -sS -o /dev/null -w '%{http_code}' "$B/d/$SID/reset")"
  ck "off. shell sends no COOP" "" "$(hdr cross-origin-opener-policy -H "authorization: Bearer $OP" "$B/admin/console")"
  has "off. /shell.js still carries the (inert) bridge" "Leaving Slopcafe" "$(curl -sS "$B/shell.js")"
  echo
  echo "scripted-docs (rung 3 off): $pass passed, $fail failed"
  [ "$fail" -eq 0 ]; exit $?
fi

# ------------------------------------------------------------------------------
# Rung 3 ON.
# ------------------------------------------------------------------------------
LABEL_KEY="${E2E_ORIGIN_LABEL_KEY:-}"
[ -n "$LABEL_KEY" ] || { echo "FATAL: set E2E_ORIGIN_LABEL_KEY to the dev server's ORIGIN_LABEL_KEY"; exit 1; }
APP=$(echo "$HZ" | jq -r '.content_origin.app_origin')
label() {
  LABEL_KEY="$LABEL_KEY" node -e '
    const { createHmac } = require("node:crypto");
    const mac = createHmac("sha256", process.env.LABEL_KEY).update("awh-doc-origin/v1:" + process.argv[1]).digest().subarray(0, 16);
    const A = "abcdefghijklmnopqrstuvwxyz234567";
    let bits = ""; for (const b of mac) bits += b.toString(2).padStart(8, "0"); bits += "00";
    let out = ""; for (let i = 0; i < bits.length; i += 5) out += A[parseInt(bits.slice(i, i + 5), 2)];
    process.stdout.write(out);
  ' -- "$1"
}
dochost() { echo "$(label "$1").localhost:$PORT"; }
iframe_src() { sed -n 's/.*<iframe[^>]* src="\([^"]*\)".*/\1/p' | head -1; }
FR=(-H 'sec-fetch-dest: iframe')

curl -sS -o /dev/null -c "$TMP/jar" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
[ -s "$TMP/jar" ] || { echo "FATAL: login failed"; exit 1; }
AG=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"name":"e2e-871-4a"}')
AGID=$(echo "$AG" | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }

# --- 1. operator scripted create (private) ------------------------------------
BODY1='<h1>Calc</h1><p>SCRIPTED ONE</p><button id="b">go</button><script>document.getElementById("b").addEventListener("click",function(){});</script>'
R=$(opjson POST /admin/documents "$(jq -n --arg c "$BODY1" '{content:$c,format:"html",visibility:"private",script_profile:"scripted"}')")
ck "1. scripted create → 201" 201 "$(st)"
ck "1. echoes script_profile scripted" scripted "$(echo "$R" | jq -r '.script_profile')"
ck "1. sanitizer stamp is the scripted one" true "$(echo "$R" | jq -r '.sanitizer_v | startswith("ammonia-scripted")')"
D=$(echo "$R" | jq -r '.public_id')
H=$(dochost "$D")
echo "== doc D=$D on $H =="

# --- 2. filters ------------------------------------------------------------------
has "2. operator list ?script_profile=scripted includes D" "$D" "$(curl -sS -H "authorization: Bearer $OP" "$B/admin/documents?script_profile=scripted" | jq -r '.documents[].public_id')"
lacks "2. operator list ?script_profile=static excludes D" "$D" "$(curl -sS -H "authorization: Bearer $OP" "$B/admin/documents?script_profile=static&limit=200" | jq -r '.documents[].public_id')"
has "2. agent GET /d ?script_profile=scripted includes D" "$D" "$(curl -sS -H "authorization: Bearer $KEY" "$B/d?script_profile=scripted" | jq -r '.documents[].public_id')"
ck "2. bad filter value → 400" 400 "$(curl -sS -o /dev/null -w '%{http_code}' -H "authorization: Bearer $KEY" "$B/d?script_profile=yes")"

# --- 3. no implicit publish of script ----------------------------------------------
R=$(opjson POST "/admin/documents/$D/visibility" '{"visibility":"public"}')
ck "3. flip public with nothing published → 409" 409 "$(st)"
ck "3. code scripted_version_requires_promote" scripted_version_requires_promote "$(echo "$R" | jq -r '.error')"
ck "3. carries the current version" 1 "$(echo "$R" | jq -r '.version')"
ck "3. still private" private "$(curl -sS -H "authorization: Bearer $OP" "$B/admin/documents/$D" | jq -r '.visibility')"

# --- 4. the scripted shell (operator cookie, private) -------------------------------
SH=$(curl -sS -b "$TMP/jar" "$B/d/$D")
has "4. scripted sandbox on the iframe" 'sandbox="allow-scripts allow-same-origin"' "$SH"
has "4. data-doc-origin = D's origin" "data-doc-origin=\"http://$H\"" "$SH"
has "4. named frame" 'name="docframe"' "$SH"
has "4. Scripted document strip" "Scripted document" "$SH"
has "4. strip names the operator as author" "authored by <b>the operator</b>" "$SH"
has "4. Reset saved data item" "http://$H/d/$D/reset\" target=\"docframe\" data-reset>Reset saved data" "$SH"
ck "4. COOP on the shell" same-origin "$(hdr cross-origin-opener-policy -b "$TMP/jar" "$B/d/$D")"
SRC=$(echo "$SH" | iframe_src)
P="${SRC#http://$H}"

# --- 5. the framed scripted render -----------------------------------------------------
c() { local h="$1" p="$2"; shift 2; curl -sS -H "Host: $h" "$@" "http://127.0.0.1:$PORT$p"; }
CSP=$(curl -sS -o /dev/null -D - -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT$P" | tr -d '\r' | grep -i '^content-security-policy:')
has "5. script-src 'unsafe-inline'" "script-src 'unsafe-inline';" "$CSP"
has "5. connect-src 'none'" "connect-src 'none'" "$CSP"
has "5. worker-src 'none'" "worker-src 'none'" "$CSP"
has "5. webrtc 'block'" "webrtc 'block'" "$CSP"
has "5. frame-ancestors = app" "frame-ancestors $APP;" "$CSP"
has "5. live sandbox allow-scripts allow-same-origin" "sandbox allow-scripts allow-same-origin" "$CSP"
lacks "5. no unsafe-eval" "unsafe-eval" "$CSP"
lacks "5. no wasm-unsafe-eval" "wasm-unsafe-eval" "$CSP"
CA=$(curl -sS -o /dev/null -D - -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT$P" | tr -d '\r' | awk 'tolower($1)=="connection-allowlist:"{print $2}')
ck "5. connection-allowlist closes WebRTC and connection hints" "(response-origin)" "$CA"
XP=$(curl -sS -o /dev/null -D - -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT$P" | tr -d '\r' | awk 'tolower($1)=="x-script-profile:"{print $2}')
ck "5. x-script-profile scripted" scripted "$XP"
RAW=$(c "$H" "$P" "${FR[@]}")
ck "5. body begins <!doctype html> + the prelude" "<!doctype html>" "$(echo "$RAW" | head -1)"
ck "5. line 2 opens the prelude script" "<script>(function(){" "$(echo "$RAW" | sed -n 2p | cut -c1-20)"
has "5. stored inline script kept" 'addEventListener("click"' "$RAW"
has "5. stored button kept" '<button id="b">' "$RAW"
has "5. prelude names the app origin" "var VIEWER = \"$APP\";" "$RAW"

# --- 6. reset route -----------------------------------------------------------------------
ck "6. framed reset → 200" 200 "$(curl -sS -o /dev/null -w '%{http_code}' -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT/d/$D/reset")"
ck "6. Clear-Site-Data storage" '"storage"' "$(hdr clear-site-data -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT/d/$D/reset")"
ck "6. top-level reset → 404" 404 "$(curl -sS -o /dev/null -w '%{http_code}' -H "Host: $H" -H 'sec-fetch-dest: document' "http://127.0.0.1:$PORT/d/$D/reset")"
OTHER=$(dochost "AAAAAAAAAAAAAAAAAAAAAA")
ck "6. reset on another doc's host → 404" 404 "$(curl -sS -o /dev/null -w '%{http_code}' -H "Host: $OTHER" "${FR[@]}" "http://127.0.0.1:$PORT/d/$D/reset")"

# --- 7. inheritance + an agent switching to static (agent doors: scripted-agents.sh) --------
R=$(opjson PUT "/admin/documents/$D" "$(jq -n --arg c "${BODY1/ONE/TWO}" '{content:$c,format:"html"}')")
ck "7. operator update, profile omitted → inherits scripted" scripted "$(echo "$R" | jq -r '.script_profile')"
ck "7. … as v2" 2 "$(echo "$R" | jq -r '.version')"
R=$(curl -sS -X PUT "$B/d/$D" -H "authorization: Bearer $KEY" -H 'content-type: text/html' -H 'if-match: *' -H 'x-doc-script-profile: static' --data-binary "${BODY1/ONE/THREE}")
ck "7. agent update sending static explicitly → stored static" static "$(echo "$R" | jq -r '.script_profile')"
ck "7. … as v3" 3 "$(echo "$R" | jq -r '.version')"
has "7. … and the stripped script is reported" "script" "$(echo "$R" | jq -c '.stripped')"
R=$(opjson PUT "/admin/documents/$D" "$(jq -n --arg c "${BODY1/ONE/FOUR}" '{content:$c,format:"html",script_profile:"scripted"}')")
ck "7. operator switches back explicitly → scripted v4" "scripted 4" "$(echo "$R" | jq -r '"\(.script_profile) \(.version)"')"

# --- 8. promote, then public --------------------------------------------------------------
R=$(opjson POST "/admin/documents/$D/promote" '{"version":4}')
ck "8. promote v4 → 200" 200 "$(st)"
R=$(opjson POST "/admin/documents/$D/visibility" '{"visibility":"public"}')
ck "8. now the flip succeeds" 200 "$(st)"
ASH=$(curl -sS "$B/d/$D")
has "8. anonymous shell is scripted" 'sandbox="allow-scripts allow-same-origin"' "$ASH"
has "8. anonymous sees the badge" "Scripted document" "$ASH"
ARAW=$(c "$H" "/d/$D/raw" "${FR[@]}")
has "8. anonymous framed render serves the promoted v4" "SCRIPTED FOUR" "$ARAW"
ck "8. anonymous framed render runs scripted" "<!doctype html>" "$(echo "$ARAW" | head -1)"

# The Bearer byte fail-safe in the mode that actually runs scripts: the app
# origin withholds from a credential, by id and by slug, and the content origin
# (above) does not.
BR=$(curl -sS -D "$TMP/h" "$B/d/$D" -H "authorization: Bearer $KEY")
lacks "8. Bearer read of the live scripted doc → no <script>" "<script" "$BR"
has "8. … it names the viewer" "href=\"$APP/d/$D\"" "$BR"
has "8. … and is marked" "x-script-withheld: 1" "$(tr -d '\r' < "$TMP/h" | tr A-Z a-z)"
has "8. … under the bare CSP sandbox" "sandbox" "$(grep -i '^content-security-policy:' "$TMP/h")"
has "8. Bearer read that opts in → the stored bytes" 'addEventListener("click"' "$(curl -sS "$B/d/$D" -H "authorization: Bearer $KEY" -H 'x-accept-script-profile: scripted')"

# --- 9. the opaque history preview ------------------------------------------------------------
VSH=$(curl -sS -b "$TMP/jar" "$B/d/$D/v/1")
has "9. /v/1 iframe is opaque (allow-scripts only)" 'sandbox="allow-scripts" src=' "$VSH"
lacks "9. /v/1 has no bridge attributes" "data-doc-origin" "$VSH"
has "9. /v/1 isolation note" "isolated from the live document" "$VSH"
VSRC=$(echo "$VSH" | iframe_src); VP="${VSRC#http://$H}"
VCSP=$(curl -sS -o /dev/null -D - -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT$VP" | tr -d '\r' | grep -i '^content-security-policy:')
has "9. /v/1 raw: opaque CSP sandbox" "sandbox allow-scripts" "$VCSP"
lacks "9. /v/1 raw: never allow-same-origin" "allow-same-origin" "$VCSP"
V3SH=$(curl -sS -b "$TMP/jar" "$B/d/$D/v/3")
lacks "9. /v/3 (the agent's static version) is not scripted" "Scripted document" "$V3SH"

# --- 10. Markdown scripted: doctype, prelude, then the theme ----------------------------------
MDB=$'# Md tool\n\nMARKDOWN SCRIPTED\n\n<script>var x = 1;</script>\n'
R=$(opjson POST /admin/documents "$(jq -n --arg c "$MDB" '{content:$c,format:"markdown",visibility:"private",script_profile:"scripted"}')")
M=$(echo "$R" | jq -r '.public_id'); HM=$(dochost "$M")
MSRC=$(curl -sS -b "$TMP/jar" "$B/d/$M" | iframe_src); MP="${MSRC#http://$HM}"
MRAW=$(c "$HM" "$MP" "${FR[@]}")
ck "10. markdown: one doctype" 1 "$(echo "$MRAW" | grep -o -i '<!doctype' | wc -l | tr -d ' ')"
ck "10. markdown: doctype first" "<!doctype html>" "$(echo "$MRAW" | head -1)"
ck "10. markdown: prelude, then the theme style" yes "$(echo "$MRAW" | awk '/<\/script>/ && !s {s=NR} /<style>/ && !t {t=NR} END{print (s && t && s<t) ? "yes" : "no"}')"

# --- 11. console, manage, COOP placement ------------------------------------------------------------
CON=$(curl -sS -b "$TMP/jar" "$B/admin/console/documents?script_profile=scripted")
has "11. console filter lists D" "$D" "$CON"
has "11. console scripted badge" 'badge scripted' "$CON"
has "11. console profile select" 'name="script_profile"' "$CON"
ck "11. console sends COOP" same-origin "$(hdr cross-origin-opener-policy -b "$TMP/jar" "$B/admin/console")"
MAN=$(curl -sS -b "$TMP/jar" "$B/d/$D/manage")
has "11. manage history has a Profile column" "<th>Profile</th>" "$MAN"
has "11. manage labels scripted publish" "Publish scripted" "$MAN"
ck "11. manage sends COOP" same-origin "$(hdr cross-origin-opener-policy -b "$TMP/jar" "$B/d/$D/manage")"
ck "11. /login sends NO COOP (OAuth popup opener)" "" "$(hdr cross-origin-opener-policy "$B/login")"
ck "11. /authorize sends NO COOP" "" "$(hdr cross-origin-opener-policy "$B/authorize?client_id=x")"
has "11. /shell.js carries the bridge" "Leaving Slopcafe" "$(curl -sS "$B/shell.js")"

# --- 12. the agent face: data, logic and controls in the text channel (awh-md-v4) ------------------
TOOL='<h1>Loan calculator</h1><p>Monthly payment for a fixed-rate loan.</p>
<p>Amount <input type="number" id="loan_amount" min="1000" step="1000" value="200000"></p>
<p>Term <select id="term"><option value="15">15 years</option><option value="30" selected>30 years</option></select></p>
<button id="go">Calculate</button>
<script type="application/json" id="rates">{"15": 5.9, "30": 6.5}</script>
<script>
// Monthly payment for principal p, yearly rate r (%), n years.
function zzpayment(p, r, n) { return p * r / n; }
</script>'
WANT='# Loan calculator

Monthly payment for a fixed-rate loan.

Amount [input number #loan_amount min=1000 step=1000 default=200000]

Term [select #term options: "15 years"=15, "30 years"=30 (default)]

[button #go "Calculate"]

```json #rates
{"15": 5.9, "30": 6.5}
```

```js
// Monthly payment for principal p, yearly rate r (%), n years.
function zzpayment(p, r, n) { return p * r / n; }
```'
mkscripted() { opjson POST /admin/documents "$(jq -n --rawfile c "$1" '{content:$c,format:"html",visibility:"private",script_profile:"scripted"}')"; }
mcp() { # mcp <tool> <args json> → the structuredContent
  curl -sS "$B/mcp" -H "authorization: Bearer $KEY" -H 'content-type: application/json' -H 'accept: application/json, text/event-stream' \
    -d "$(jq -n --arg t "$1" --argjson a "$2" '{jsonrpc:"2.0",id:1,method:"tools/call",params:{name:$t,arguments:$a}}')" \
    | sed 's/^data: //' | grep '^{' | jq '.result.structuredContent'
}
printf '%s' "$TOOL" > "$TMP/tool.html"
R=$(mkscripted "$TMP/tool.html"); T=$(echo "$R" | jq -r '.public_id')
ck "12. a tool with static content gets no advisory" "[]" "$(echo "$R" | jq -c '.will_not_render')"
ck "12. /text carries prose, controls, data and logic" "$WANT" "$(curl -sS "$B/d/$T/text" -H "authorization: Bearer $KEY")"
ck "12. x-converter-version" awh-md-v4 "$(hdr x-converter-version "$B/d/$T/text" -H "authorization: Bearer $KEY")"
RD=$(mcp read_document "$(jq -n --arg d "$T" '{public_id:$d}')")
ck "12. MCP read_document returns the same text" "$WANT" "$(echo "$RD" | jq -r '.content')"
ck "12. … under the scripted profile" "scripted awh-md-v4" "$(echo "$RD" | jq -r '"\(.script_profile) \(.converter_v)"')"
ck "12. an identifier in the code is found by keyword search" "$T" "$(curl -sS "$B/d/search?q=zzpayment&mode=keyword" -H "authorization: Bearer $KEY" | jq -r '.documents[0].public_id')"
ck "12. an underscored control id is found too" "$T" "$(curl -sS "$B/d/search?q=loan_amount%20calculator&mode=keyword" -H "authorization: Bearer $KEY" | jq -r '.documents[0].public_id')"

{ printf '<p>Before</p><script id="lib">'; head -c 40000 /dev/zero | tr '\0' 'x'; printf '</script><p>After</p>'; } > "$TMP/big.html"
R=$(mkscripted "$TMP/big.html"); BIG=$(echo "$R" | jq -r '.public_id')
ck "12. an oversize block is elided with its size" 'Before

[js block #lib elided: 40000 bytes; full body via format:"html" or representation:"source"]

After' "$(curl -sS "$B/d/$BIG/text" -H "authorization: Bearer $KEY")"
ck "12. … and format:html really has the full body" true "$(mcp read_document "$(jq -n --arg d "$BIG" '{public_id:$d,format:"html"}')" | jq '.content | length > 40000')"

printf '<div id="app"></div><script>app.innerHTML = "<h1>Built</h1><p>All of it</p>";</script>' > "$TMP/built.html"
R=$(mkscripted "$TMP/built.html"); BUILT=$(echo "$R" | jq -r '.public_id')
has "12. a body built by script gets the advisory" "body built by script (NO static text" "$(echo "$R" | jq -r '.will_not_render[]')"
ck "12. … and its code is not taken for a title" null "$(curl -sS "$B/admin/documents/$BUILT" -H "authorization: Bearer $OP" | jq -r '.title')"

# --- 13. a response the document composed → a note (document-notes-design.md) ------------------
OPS=$(curl -sS -b "$TMP/jar" "$B/d/$D"); ANS=$(curl -sS "$B/d/$D")
OPCSP=$(hdr content-security-policy -b "$TMP/jar" "$B/d/$D")
RV=$(echo "$OPS" | sed -n 's/.*data-version="\([0-9]*\)".*/\1/p')
has "13. operator shell names the respond route" "data-respond=\"/d/$D/respond\"" "$OPS"
has "13. operator shell may POST to that ONE URL" "connect-src $APP/d/$D/respond" "$OPCSP"
lacks "13. ...never to the whole app origin" "connect-src 'self'" "$OPCSP"
lacks "13. anonymous shell has no respond attribute" "data-respond" "$ANS"
lacks "13. anonymous shell may fetch nothing" "connect-src" "$(hdr content-security-policy "$B/d/$D")"
lacks "13. an opaque version preview can't respond" "data-respond" "$VSH"
lacks "13. ...nor fetch" "connect-src" "$(hdr content-security-policy -b "$TMP/jar" "$B/d/$D/v/1")"
has "13. the document itself still has no network" "connect-src 'none'" "$(curl -sS -o /dev/null -D - -H "Host: $H" "${FR[@]}" "http://127.0.0.1:$PORT/d/$D/raw" | tr -d '\r' | grep -i '^content-security-policy:')"
CS=$(awk '$6=="awh_csrf"{print $7}' "$TMP/jar")
respond() { curl -sS -o "$TMP/body" -w '%{http_code}' -X POST "$B/d/$D/respond" -H 'content-type: application/json' "$@"; }
RB=$(jq -n --argjson v "${RV:-0}" '{version:$v,body:"Option B",data:{pick:"B"}}')
ck "13. no session → 401" 401 "$(respond -d "$RB")"
ck "13. session without the CSRF nonce → 403" 403 "$(respond -b "$TMP/jar" -d "$RB")"
ck "13. a Bearer key can't claim a document response" 401 "$(respond -H "authorization: Bearer $OP" -d "$RB")"
ck "13. what the bar sends → 201" 201 "$(respond -b "$TMP/jar" -H "x-csrf-token: $CS" -d "$RB")"
ck "13. saved as the operator's, via the document, about that version" "operator document $RV B" "$(jq -r '.note | "\(.author_kind) \(.via) \(.version) \(.data.pick)"' "$TMP/body")"

echo
echo "scripted-docs (rung 3): $pass passed, $fail failed"
[ "$fail" -eq 0 ]
