#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of per-document content origins (QL-871 implementation PR 2,
# docs/design/content-domain-design.md §4–§8), against a running Worker in
# MULTI-ORIGIN mode.
#
# WHY A SCRIPT. test/serve-content.test.mjs drives the dispatcher, the content
# branch and the shells against a stub D1, but `serveRaw` / `serveVersionRaw` /
# `serveBySlug` import the WASM sanitizer and can't load there, and only a real
# Worker proves the wrapper really sits outside the OAuth provider and CORS. So
# this covers, over HTTP: the app-origin shells framing each document's own
# origin (with a minted `?t=` for private docs and every history version),
# framed renders with `Sec-Fetch-Dest: iframe`, the top-level 302 that strips
# `?t=`, the missing-header 404, cross-document host/path mismatch, publication
# pinning (#43), instant revoke, opaque-404 parity, `If-None-Match` after the
# gate, Bearer-only app-origin `/raw` with a bare CSP sandbox, `/docs` staying on
# the app, link redirects, the apex, and unknown hosts.
#
# NOT covered (needs a real browser and/or the real zones — staging checklist in
# the PR / docs/cloudflare-setup.md): that a browser actually SENDS
# `Sec-Fetch-Dest: iframe`, third-party framing being refused by
# `frame-ancestors`, the homepage (`HOMEPAGE_PUBLIC_ID` is a deploy-time [var];
# the unit test covers its shell), and anything cookie-domain related
# (`*.localhost` is a public suffix, so those tests pass vacuously here).
#
# USAGE (local only — never point this at production). The dev server must run
# in multi mode, e.g. what scripts/run-e2e.sh does in its second phase:
#   npx wrangler dev --port 8787 \
#     --var APP_ORIGIN:http://127.0.0.1:8787 \
#     --var CONTENT_ORIGIN:http://localhost:8787 \
#     --var ORIGIN_LABEL_KEY:<the same value as E2E_ORIGIN_LABEL_KEY>
#   E2E_ORIGIN_LABEL_KEY=<key> bash test/e2e/content-domain.sh
#
# Content hosts are reached by sending `Host: <label>.localhost:<port>` to
# 127.0.0.1 — no DNS needed. Reads OPERATOR_TOKEN from .dev.vars, mints a
# throwaway agent + key, writes to LOCAL D1/R2 only, and never echoes a secret.
set -uo pipefail
PORT="${PORT:-8787}"
APP="http://127.0.0.1:$PORT"
B="$APP"
LABEL_KEY="${E2E_ORIGIN_LABEL_KEY:-}"
[ -n "$LABEL_KEY" ] || { echo "FATAL: set E2E_ORIGIN_LABEL_KEY to the dev server's ORIGIN_LABEL_KEY"; exit 1; }
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi
}
has() { # has <label> <needle> <haystack>
  case "$3" in *"$2"*) ck "$1" yes yes ;; *) ck "$1" "contains: $2" "$3" ;; esac
}

# The document label, computed INDEPENDENTLY of the Worker (node:crypto + a
# hand-rolled base32) — if the two disagree, every content check below 404s.
label() {
  LABEL_KEY="$LABEL_KEY" node -e '
    const { createHmac } = require("node:crypto");
    const mac = createHmac("sha256", process.env.LABEL_KEY).update("awh-doc-origin/v1:" + process.argv[1]).digest().subarray(0, 16);
    const A = "abcdefghijklmnopqrstuvwxyz234567";
    let bits = "";
    for (const b of mac) bits += b.toString(2).padStart(8, "0");
    bits += "00";
    let out = "";
    for (let i = 0; i < bits.length; i += 5) out += A[parseInt(bits.slice(i, i + 5), 2)];
    process.stdout.write(out);
  ' -- "$1"
}
dochost() { echo "$(label "$1").localhost:$PORT"; }

# c <host> <path> [curl args…] — request against 127.0.0.1 with an explicit Host.
c() { local h="$1" p="$2"; shift 2; curl -sS -H "Host: $h" "$@" "http://127.0.0.1:$PORT$p"; }
status() { local h="$1" p="$2"; shift 2; curl -sS -o /dev/null -w '%{http_code}' -H "Host: $h" "$@" "http://127.0.0.1:$PORT$p"; }
header() { # header <name> <host> <path> [curl args…]
  local n="$1" h="$2" p="$3"; shift 3
  curl -sS -o /dev/null -D - -H "Host: $h" "$@" "http://127.0.0.1:$PORT$p" | tr -d '\r' | awk -v n="$(echo "$n" | tr A-Z a-z)" 'BEGIN{IGNORECASE=1} { split($0,a,": "); if (tolower(a[1])==n) { sub(/^[^:]*: /,""); print; exit } }'
}
iframe_src() { sed -n 's/.*<iframe[^>]* src="\([^"]*\)".*/\1/p' | head -1; }
APPHOST="127.0.0.1:$PORT"

# --- 0. the server really is in multi mode ------------------------------------
MODE=$(curl -sS "$B/healthz" | jq -r '.content_origin.mode')
ck "0. /healthz content_origin.mode = multi (else this whole suite is vacuous)" multi "$MODE"
[ "$MODE" = multi ] || { echo "FATAL: dev server is not in multi-origin mode"; exit 1; }
ck "0. /healthz names the app origin" "$APP" "$(curl -sS "$B/healthz" | jq -r '.content_origin.app_origin')"

# --- credentials + documents --------------------------------------------------
AG=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"name":"e2e-871"}')
AGID=$(echo "$AG" | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
SLUG="e2e-871-$RANDOM$RANDOM"

publish() { # publish <body> [extra header] → public_id
  curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/markdown' ${2:+-H "$2"} --data-binary "$1" | jq -r '.public_id'
}
A=$(publish $'# A\n\nALPHA ONE\n')
BB=$(publish $'# B\n\nBRAVO PRIVATE\n')
S=$(publish $'# S\n\nSIERRA SLUG\n' "X-Doc-Slug: $SLUG")
[ "$A" != null ] && [ "$BB" != null ] && [ "$S" != null ] || { echo "FATAL: publish failed"; exit 1; }
HA=$(dochost "$A"); HB=$(dochost "$BB"); HS=$(dochost "$S")
echo "== docs: A=$A (private) B=$BB (private) S=$S (slug) =="

# Operator browser session (cookie jar) for the private shells.
curl -sS -o /dev/null -c "$TMP/jar" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
[ -s "$TMP/jar" ] || { echo "FATAL: login failed"; exit 1; }

# --- 1. private shell → tokened frame on the doc's own origin -----------------
SHELL=$(curl -sS -b "$TMP/jar" "$B/d/$A")
SRC=$(echo "$SHELL" | iframe_src)
has "1. private shell frames A's own origin with ?t=" "http://$HA/d/$A/raw?t=" "$SRC"
CSP=$(curl -sS -o /dev/null -D - -b "$TMP/jar" "$B/d/$A" | tr -d '\r' | grep -i '^content-security-policy:')
has "1. shell CSP frame-src is EXACTLY A's origin" "frame-src http://$HA;" "$CSP"
has "1. shell has the 'Document not loading?' entry" "Document not loading?" "$SHELL"
P="${SRC#http://$HA}"
ck "1. framed (Sec-Fetch-Dest: iframe) with the token → 200" 200 "$(status "$HA" "$P" -H 'sec-fetch-dest: iframe')"
has "1. framed body is A's bytes" "ALPHA ONE" "$(c "$HA" "$P" -H 'sec-fetch-dest: iframe')"
RAWCSP=$(header content-security-policy "$HA" "$P" -H 'sec-fetch-dest: iframe')
has "1. content CSP frame-ancestors = app origin" "frame-ancestors $APP;" "$RAWCSP"
has "1. content CSP has worker-src 'none'" "worker-src 'none'" "$RAWCSP"
has "1. content CSP has the static sandbox" "sandbox allow-popups allow-popups-to-escape-sandbox" "$RAWCSP"
ck "1. content Vary" "Sec-Fetch-Dest" "$(header vary "$HA" "$P" -H 'sec-fetch-dest: iframe')"
ck "1. content CORP" "same-origin" "$(header cross-origin-resource-policy "$HA" "$P" -H 'sec-fetch-dest: iframe')"
ck "1. content never sends x-doc-current-version" "" "$(header x-doc-current-version "$HA" "$P" -H 'sec-fetch-dest: iframe')"
ck "1. content never sets a cookie" "" "$(header set-cookie "$HA" "$P" -H 'sec-fetch-dest: iframe')"

# --- 2. the framed-only gate ---------------------------------------------------
ck "2. no Sec-Fetch-Dest (curl) → 404" 404 "$(status "$HA" "$P")"
ck "2. Sec-Fetch-Dest: empty → 404" 404 "$(status "$HA" "$P" -H 'sec-fetch-dest: empty')"
ck "2. HEAD → 404" 404 "$(status "$HA" "$P" -I -H 'sec-fetch-dest: iframe')"
ck "2. top-level (document) → 302" 302 "$(status "$HA" "$P" -H 'sec-fetch-dest: document')"
ck "2. top-level → viewer, ?t= stripped" "$APP/d/$A" "$(header location "$HA" "$P" -H 'sec-fetch-dest: document')"
ck "2. Service-Worker header → 404" 404 "$(status "$HA" "$P" -H 'sec-fetch-dest: iframe' -H 'service-worker: script')"

# --- 3. no token / wrong token / cross-document --------------------------------
NF=$(c "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')
ck "3. private without a token → 404" 404 "$(status "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')"
ck "3. …even with the operator Bearer (content hosts ignore credentials)" 404 "$(status "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe' -H "authorization: Bearer $OP")"
GHOST=ZZZZZZZZZZZZZZZZZZZZZ0
ck "3. ghost doc on its own host → same opaque body" "$NF" "$(c "$(dochost "$GHOST")" "/d/$GHOST/raw" -H 'sec-fetch-dest: iframe')"
TOKA="${P#*?t=}"
ck "3. A's token on B's path, on B's host → 404" 404 "$(status "$HB" "/d/$BB/raw?t=$TOKA" -H 'sec-fetch-dest: iframe')"
ck "3. cross-doc: B's path on A's host (iframe) → 404" 404 "$(status "$HA" "/d/$BB/raw" -H 'sec-fetch-dest: iframe')"
ck "3. cross-doc: B's path on A's host (document) → 404, not a redirect" 404 "$(status "$HA" "/d/$BB/raw" -H 'sec-fetch-dest: document')"

# --- 4. app-origin /raw is Bearer-only -----------------------------------------
ck "4. app /raw anonymous → 404" 404 "$(status "$APPHOST" "/d/$A/raw")"
ck "4. app /raw with only the session cookie → 404" 404 "$(status "$APPHOST" "/d/$A/raw" -b "$TMP/jar")"
ck "4. app /raw with the agent key → 200" 200 "$(status "$APPHOST" "/d/$A/raw" -H "authorization: Bearer $KEY")"
BCSP=$(header content-security-policy "$APPHOST" "/d/$A/raw" -H "authorization: Bearer $KEY")
ck "4. app Bearer /raw ends in a bare sandbox" sandbox "${BCSP##*; }"
BCSP2=$(header content-security-policy "$APPHOST" "/d/$A" -H "authorization: Bearer $KEY")
ck "4. credentialed /d/:id bytes branch has the bare sandbox too" sandbox "${BCSP2##*; }"
ck "4. writer preflight header still on Bearer /raw" 1 "$(header x-doc-current-version "$APPHOST" "/d/$A/raw" -H "authorization: Bearer $KEY")"

# --- 5. publication pinning (#43) on the content origin -----------------------
curl -sS -X POST "$B/admin/documents/$A/visibility" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"visibility":"public"}' >/dev/null
curl -sS -X PUT "$B/d/$A" -H "authorization: Bearer $KEY" -H 'If-Match: *' -H 'content-type: text/markdown' --data-binary $'# A\n\nALPHA TWO STAGED SECRET\n' >/dev/null
PSRC=$(curl -sS "$B/d/$A" | iframe_src)
ck "5. public shell (anonymous) frames the doc origin, no token" "http://$HA/d/$A/raw" "$PSRC"
PBODY=$(c "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')
has "5. public frame serves the PROMOTED v1" "ALPHA ONE" "$PBODY"
case "$PBODY" in *STAGED*) ck "5. staged v2 NOT served" no yes ;; *) ck "5. staged v2 NOT served" no no ;; esac
ck "5. a stale private token on a public doc is ignored (still v1)" yes "$(c "$HA" "$P" -H 'sec-fetch-dest: iframe' | grep -q 'ALPHA ONE' && echo yes)"
ck "5. If-None-Match on the served version → 304" 304 "$(status "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe' -H 'if-none-match: "v1"')"
ck "5. If-None-Match without the gate → 404, never 304" 404 "$(status "$HA" "/d/$A/raw" -H 'if-none-match: "v1"')"

# --- 6. history: version shell → version token --------------------------------
VSRC=$(curl -sS -H "authorization: Bearer $OP" "$B/d/$A/v/2" | iframe_src)
has "6. version shell frames /v/2/raw with ?t=" "http://$HA/d/$A/v/2/raw?t=" "$VSRC"
VP="${VSRC#http://$HA}"
has "6. framed history v2 (the staged version) is visible to the operator" "ALPHA TWO STAGED" "$(c "$HA" "$VP" -H 'sec-fetch-dest: iframe')"
ck "6. /v/2/raw without a token → 404 (public doc too)" 404 "$(status "$HA" "/d/$A/v/2/raw" -H 'sec-fetch-dest: iframe')"
ck "6. the v2 token doesn't open /v/1/raw" 404 "$(status "$HA" "/d/$A/v/1/raw?${VP#*\?}" -H 'sec-fetch-dest: iframe')"
ck "6. top-level history → /d/:id/v/:n, token stripped" "$APP/d/$A/v/2" "$(header location "$HA" "$VP" -H 'sec-fetch-dest: document')"
ck "6. app /v/:n/raw with the session cookie → 404" 404 "$(status "$APPHOST" "/d/$A/v/2/raw" -b "$TMP/jar")"
ck "6. app /v/:n/raw with the operator Bearer → 200" 200 "$(status "$APPHOST" "/d/$A/v/2/raw" -H "authorization: Bearer $OP")"

# --- 7. slug shell ---------------------------------------------------------------
curl -sS -X POST "$B/admin/documents/$S/visibility" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"visibility":"public"}' >/dev/null
SSRC=$(curl -sS "$B/s/$SLUG" | iframe_src)
ck "7. /s/:slug frames the slug doc's own origin" "http://$HS/d/$S/raw" "$SSRC"
has "7. framed slug doc renders" "SIERRA SLUG" "$(c "$HS" "/d/$S/raw" -H 'sec-fetch-dest: iframe')"
BSRC=$(curl -sS -b "$TMP/jar" "$B/s/$SLUG" | iframe_src)
ck "7. /s/:slug (public) carries no token even for the operator" "http://$HS/d/$S/raw" "$BSRC"

# --- 8. link redirects, /docs, apex, unknown hosts --------------------------------
ck "8. content /s/<slug> → 302 to the app" "$APP/s/$SLUG" "$(header location "$HA" "/s/$SLUG")"
ck "8. content /docs/http-api → 302 to the app" "$APP/docs/http-api" "$(header location "$HA" "/docs/http-api")"
ck "8. content /d/<id>/manage → 302 to the app" "$APP/d/$BB/manage" "$(header location "$HA" "/d/$BB/manage")"
ck "8. content /s//evil.example → 404" 404 "$(status "$HA" "/s//evil.example")"
ck "8. /docs/http-api stays served on the app origin" 200 "$(status "$APPHOST" "/docs/http-api")"
for p in /mcp /healthz /openapi.json /admin/console /login /authorize /.well-known/oauth-authorization-server /shell.js; do
  ck "8. content host $p → 404" 404 "$(status "$HA" "$p")"
done
ck "8. content host POST /mcp → 404" 404 "$(status "$HA" /mcp -X POST -H 'content-type: application/json' -d '{}')"
ck "8. content host POST /token → 404" 404 "$(status "$HA" /token -X POST)"
ck "8. content host OPTIONS → 404" 404 "$(status "$HA" "/d/$A/raw" -X OPTIONS -H 'origin: https://app.example' -H 'access-control-request-method: GET')"
ck "8. apex localhost → 302 to the app home" "$APP/" "$(header location "localhost:$PORT" /)"
ck "8. www.localhost → 404" 404 "$(status "www.localhost:$PORT" /)"
ck "8. a.b.localhost → 404" 404 "$(status "a.$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')"
ck "8. short label → 404" 404 "$(status "abc.localhost:$PORT" "/d/$A/raw" -H 'sec-fetch-dest: iframe')"
ck "8. unknown host → 404" 404 "$(status "agent-web-host.example.workers.dev" /healthz)"
ck "8. Cookie on a content host → Clear-Site-Data" '"cookies"' "$(header clear-site-data "$HA" /mcp -H 'cookie: stray=1')"

# --- 9. revoke is the kill switch ----------------------------------------------------
curl -sS -X DELETE "$B/d/$A" -H "authorization: Bearer $OP" >/dev/null
ck "9. revoked public doc → 404 on its origin" 404 "$(status "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')"
ck "9. revoked doc's history token → 404" 404 "$(status "$HA" "$VP" -H 'sec-fetch-dest: iframe')"
ck "9. revoked → same opaque body as a ghost" "$NF" "$(c "$HA" "/d/$A/raw" -H 'sec-fetch-dest: iframe')"

echo
echo "content-domain: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
