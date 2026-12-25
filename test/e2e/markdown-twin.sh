#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of the Markdown twin (src/serve-markdown.ts) and /llms.txt.
#
# WHY A SCRIPT. The twin puts document text on the anonymous surface, so three
# things must hold against a real Worker with real D1/R2: it serves the PROMOTED
# version and never a staged one (issue #43), it refuses with one opaque 404
# whatever the reason, and its body can never be treated as HTML by a browser.
# test/markdown-twin.test.mjs covers only the pure negotiation/ETag/header half.
#
# Runs in single-domain mode (phase 1 of scripts/run-e2e.sh) and in multi-origin
# mode (phase 2). It reads the mode from /healthz; in multi mode it also proves
# the twin lives on the APP origin alone, which needs E2E_ORIGIN_LABEL_KEY.
#
# USAGE (local only — never point this at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/markdown-twin.sh
#
# Reads OPERATOR_TOKEN from .dev.vars, mints a throwaway agent + key, writes to
# LOCAL D1/R2 only, and never echoes a secret.
set -uo pipefail
PORT="${PORT:-8787}"
B="http://127.0.0.1:$PORT"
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
hasnt() { # hasnt <label> <needle> <haystack>
  case "$3" in *"$2"*) ck "$1" "does not contain: $2" "$3" ;; *) ck "$1" yes yes ;; esac
}
status() { local p="$1"; shift; curl -sS -o /dev/null -w '%{http_code}' "$@" "$B$p"; }
header() { # header <name> <path> [curl args…]
  local n="$1" p="$2"; shift 2
  curl -sS -o /dev/null -D - "$@" "$B$p" | tr -d '\r' | awk -v n="$n" '{ split($0,a,": "); if (tolower(a[1])==n) { sub(/^[^:]*: /,""); print; exit } }'
}
# Status + every header (minus the clock) + body: what "byte-identical" means.
whole() { local p="$1"; shift; curl -sS -i "$@" "$B$p" | tr -d '\r' | grep -vi '^date:'; }

MODE=$(curl -sS "$B/healthz" | jq -r '.content_origin.mode')
echo "== content_origin.mode = $MODE =="

# --- credentials + documents ---------------------------------------------------
AGID=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{"name":"e2e-twin"}' | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
A=(-H "authorization: Bearer $KEY")
MD=(-H 'accept: text/markdown')
CHROME=(-H 'accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8')

publish() { # publish <body> [curl args…] → public_id
  local body="$1"; shift
  curl -sS -X POST "$B/d" "${A[@]}" -H 'content-type: text/markdown' "$@" --data-binary "$body" | jq -r '.public_id'
}
put() { # put <id> <body> [curl args…]
  local id="$1" body="$2"; shift 2
  curl -sS -o /dev/null -X PUT "$B/d/$id" "${A[@]}" -H 'If-Match: *' -H 'content-type: text/markdown' "$@" --data-binary "$body"
}
op() { # op <method> <path> [json]
  curl -sS -o /dev/null -X "$1" "$B$2" -H "authorization: Bearer $OP" ${3:+-H 'content-type: application/json' -d "$3"}
}
R="$RANDOM$RANDOM"
SLUG="e2e-twin-$R"; PSLUG="e2e-twin-priv-$R"
DOC=$(publish $'# Twin\n\nVERSION ONE BODY\n\n```html\n<script>alert(1)</script>\n```\n' -H "X-Doc-Slug: $SLUG" -H 'X-Doc-Title: Twin title one' -H 'X-Doc-Tags: secret-tag')
PRIV=$(publish $'# Private\n\nPRIVATE V1\n' -H "X-Doc-Slug: $PSLUG")
GONE=$(publish $'# Gone\n\nGONE BODY\n')
for d in "$DOC" "$PRIV" "$GONE"; do [ "$d" != null ] || { echo "FATAL: publish failed"; exit 1; }; done
op POST "/admin/documents/$DOC/visibility" '{"visibility":"public"}'
op POST "/admin/documents/$GONE/visibility" '{"visibility":"public"}'
ck "0. the doomed document was readable while live" 200 "$(status "/d/$GONE.md")"
op DELETE "/d/$GONE"
put "$DOC" $'# Twin\n\nVERSION TWO STAGED\n' -H 'X-Doc-Title: Twin title two'
put "$PRIV" $'# Private\n\nPRIVATE V2\n'

# --- 1. public: anonymous Markdown of the PROMOTED version -----------------------
T=$(curl -sS "$B/d/$DOC.md")
ck "1. anonymous .md on a public document" 200 "$(status "/d/$DOC.md")"
has "1. serves the published body" "VERSION ONE BODY" "$T"
hasnt "1. NEVER the staged body" "VERSION TWO STAGED" "$T"
hasnt "1. nor the staged title" "Twin title two" "$T"
has "1. header block: published title" 'title: "Twin title one"' "$T"
has "1. header block: page url" "url: \"$B/d/$DOC\"" "$T"
has "1. header block: served version" "version: 1" "$T"
ck "1. the header block opens the body" "---" "$(echo "$T" | head -1)"
hasnt "1. header block discloses no tag" "secret-tag" "$T"
hasnt "1. header block discloses no slug the caller did not use" "$SLUG" "$T"
CT=$(curl -sS "${A[@]}" "$B/d/$DOC.md")
ck "1. an agent key gets the same bytes (no principal term)" "$T" "$CT"
OT=$(curl -sS -H "authorization: Bearer $OP" "$B/d/$DOC.md")
ck "1. so does the operator" "$T" "$OT"
has "1. contrast: /text is the working copy" "VERSION TWO STAGED" "$(curl -sS "${A[@]}" "$B/d/$DOC/text")"
ck "1. contrast: /text still refuses anonymous" 401 "$(status "/d/$DOC/text")"

# --- 2. a browser can never treat it as HTML -----------------------------------
ck "2. content-type" "text/markdown; charset=utf-8" "$(header content-type "/d/$DOC.md")"
ck "2. nosniff" "nosniff" "$(header x-content-type-options "/d/$DOC.md")"
CSP=$(header content-security-policy "/d/$DOC.md")
has "2. CSP default-src 'none'" "default-src 'none'" "$CSP"
has "2. CSP frame-ancestors 'none'" "frame-ancestors 'none'" "$CSP"
ck "2. CSP ends in a bare sandbox" "sandbox" "${CSP##*; }"
ck "2. no-store" "no-store" "$(header cache-control "/d/$DOC.md")"
ck "2. no-referrer" "no-referrer" "$(header referrer-policy "/d/$DOC.md")"
has "2. noindex" "noindex" "$(header x-robots-tag "/d/$DOC.md")"
ck "2. a browser's own Accept still gets Markdown from .md" "text/markdown; charset=utf-8" "$(header content-type "/d/$DOC.md" "${CHROME[@]}")"

# --- 3. refusals are one response ------------------------------------------------
N404=$(whole "/d/AAAAAAAAAAAAAAAAAAAAAA.md")
has "3. missing → 404" "404" "$(echo "$N404" | head -1)"
ck "3. private = missing, byte for byte" "$N404" "$(whole "/d/$PRIV.md")"
ck "3. revoked = missing" "$N404" "$(whole "/d/$GONE.md")"
ck "3. malformed = missing" "$N404" "$(whole "/d/not-an-id.md")"
ck "3. private slug = missing" "$N404" "$(whole "/s/$PSLUG.md")"
ck "3. unknown slug = missing" "$N404" "$(whole "/s/e2e-never-claimed-$R.md")"
ck "3. malformed slug = missing" "$N404" "$(whole "/s/Not_A_Slug-.md")"
ck "3. negotiated private = missing" "$N404" "$(whole "/d/$PRIV" "${MD[@]}")"
ck "3. negotiated missing = missing" "$N404" "$(whole "/d/AAAAAAAAAAAAAAAAAAAAAA" "${MD[@]}")"
ck "3. If-None-Match: * on a private document is no oracle" "$N404" "$(whole "/d/$PRIV.md" -H 'if-none-match: *')"
ck "3. HEAD on a private document" 404 "$(status "/d/$PRIV.md" -I)"
# The page's own 404 is not touched by any of this.
ck "3. browser 404 page: private = missing" "$(whole "/d/$PRIV" | sed "s/$PRIV/X/g")" "$(whole "/d/AAAAAAAAAAAAAAAAAAAAAA" | sed 's/AAAAAAAAAAAAAAAAAAAAAA/X/g')"
hasnt "3. browser 404 page advertises no twin" "text/markdown" "$(whole "/d/$PRIV")"

# --- 4. credentialed private → current -------------------------------------------
has "4. agent reads the private document's CURRENT version" "PRIVATE V2" "$(curl -sS "${A[@]}" "$B/d/$PRIV.md")"
has "4. operator too" "PRIVATE V2" "$(curl -sS -H "authorization: Bearer $OP" "$B/d/$PRIV.md")"
curl -sS -o /dev/null -c "$TMP/jar" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
has "4. operator session cookie too (the shell's own menu link)" "PRIVATE V2" "$(curl -sS -b "$TMP/jar" "$B/d/$PRIV.md")"
ck "4. a bad credential is a 401, on a public document" 401 "$(status "/d/$DOC.md" -H 'authorization: Bearer awh_nope')"
ck "4. …identically on a missing one" "$(whole "/d/$DOC.md" -H 'authorization: Bearer awh_nope')" "$(whole "/d/AAAAAAAAAAAAAAAAAAAAAA.md" -H 'authorization: Bearer awh_nope')"

# --- 5. negotiation on the page's own URL ------------------------------------------
ck "5. Accept: text/markdown = .md" "$T" "$(curl -sS "${MD[@]}" "$B/d/$DOC")"
ck "5. browser Accept keeps the shell" "text/html; charset=utf-8" "$(header content-type "/d/$DOC" "${CHROME[@]}")"
ck "5. wildcard keeps the shell" "text/html; charset=utf-8" "$(header content-type "/d/$DOC")"
ck "5. key + wildcard keeps the HTML bytes" "text/html; charset=utf-8" "$(header content-type "/d/$DOC" "${A[@]}")"
ck "5. key + Accept: text/markdown" "$T" "$(curl -sS "${A[@]}" "${MD[@]}" "$B/d/$DOC")"
for u in "/d/$DOC.md" "/d/$DOC" "/s/$SLUG"; do
  has "5. Vary on $u" "Accept, Authorization, Cookie" "$(header vary "$u")"
done
ck "5. /d/search is not a document" 401 "$(status "/d/search?q=x" "${MD[@]}")"
ck "5. /d/pack is not a document" 401 "$(status "/d/pack?from=x" "${MD[@]}")"
ck "5. PUT to a .md address is not a write" 404 "$(status "/d/$DOC.md" -X PUT "${A[@]}" -H 'If-Match: *' -H 'content-type: text/markdown' --data-binary 'WRITTEN VIA TWIN')"
ck "5. … and stores nothing" 2 "$(curl -sS "${A[@]}" "$B/d?slug=$SLUG" | jq -r '.documents[0].current_ver')"

# --- 6. validators ---------------------------------------------------------------
E=$(header etag "/d/$DOC.md")
has "6. the twin's own ETag" "\"md1-$DOC-v1-" "$E"
ck "6. If-None-Match → 304" 304 "$(status "/d/$DOC.md" -H "if-none-match: $E")"
ck "6. the 304 has no body" 0 "$(curl -sS -H "if-none-match: $E" "$B/d/$DOC.md" | wc -c | tr -d ' ')"
ck "6. the HTML's tag does not match here" 200 "$(status "/d/$DOC.md" -H 'if-none-match: "v1"')"
ck "6. nor the twin's tag on /raw" 200 "$(status "/d/$DOC/raw" "${A[@]}" -H "if-none-match: $E")"
ck "6. as If-Match on a write it is refused" 400 "$(curl -sS -o /dev/null -w '%{http_code}' -X PUT "$B/d/$PRIV" "${A[@]}" -H "If-Match: $E" -H 'content-type: text/markdown' --data-binary '# x')"
ck "6. staged work is not announced by header" "" "$(header x-doc-current-version "/d/$DOC.md" "${A[@]}")"
ck "6. HEAD mirrors GET" "$E" "$(curl -sS -I "$B/d/$DOC.md" | tr -d '\r' | awk 'tolower($1)=="etag:"{print $2}')"

# --- 7. slugs, live and retired ------------------------------------------------------
ST=$(curl -sS "$B/s/$SLUG.md")
has "7. by slug: published body" "VERSION ONE BODY" "$ST"
hasnt "7. by slug: never staged" "VERSION TWO STAGED" "$ST"
has "7. by slug: the url is the slug's page" "url: \"$B/s/$SLUG\"" "$ST"
ck "7. negotiated by slug" "$ST" "$(curl -sS "${MD[@]}" "$B/s/$SLUG")"
has "7. agent reads the private slug" "PRIVATE V2" "$(curl -sS "${A[@]}" "$B/s/$PSLUG.md")"
NEW="$SLUG-new"; PNEW="$PSLUG-new"
op POST "/admin/documents/$DOC/slug" "{\"slug\":\"$NEW\"}"
op POST "/admin/documents/$PRIV/slug" "{\"slug\":\"$PNEW\"}"
RB=$(curl -sS "$B/s/$SLUG.md")
ck "7. renamed slug → 409, not followed" 409 "$(status "/s/$SLUG.md")"
ck "7. …naming the readable target" "slug_redirected $DOC" "$(echo "$RB" | jq -r '.error + " " + .redirect_to.public_id')"
hasnt "7. …without its text" "VERSION ONE BODY" "$RB"
hasnt "7. …nor the staged title" "Twin title two" "$RB"
has "7. follow_redirects=true serves the target" "VERSION ONE BODY" "$(curl -sS "$B/s/$SLUG.md?follow_redirects=true")"
# Re-pointed at another document that is also at v1: the old tag must not validate it.
OTHER=$(publish $'# Other\n\nOTHER BODY\n')
op POST "/admin/documents/$OTHER/visibility" '{"visibility":"public"}'
RE=$(header etag "/s/$SLUG.md?follow_redirects=true")
op POST "/admin/slugs/$SLUG/redirect" "{\"target_public_id\":\"$OTHER\"}"
has "7. a re-pointed redirect serves the new target" "OTHER BODY" "$(curl -sS "$B/s/$SLUG.md?follow_redirects=true")"
ck "7. …and the old target's ETag gets no 304" 200 "$(status "/s/$SLUG.md?follow_redirects=true" -H "if-none-match: $RE")"
PB=$(whole "/s/$PSLUG.md")
has "7. redirect to a PRIVATE target → 410 for anonymous" "410" "$(echo "$PB" | head -1)"
hasnt "7. …which never names the target id" "$PRIV" "$PB"
hasnt "7. …nor its slug" "$PNEW" "$PB"
ck "7. …even when asked to follow" "$PB" "$(whole "/s/$PSLUG.md?follow_redirects=true")"
ck "7. an agent is told" 409 "$(status "/s/$PSLUG.md" "${A[@]}")"

# --- 8. discoverability ------------------------------------------------------------
SH=$(curl -sS "${CHROME[@]}" "$B/s/$NEW")
TW="$B/s/$NEW.md"
has "8. shell <link rel=alternate>" "<link rel=\"alternate\" type=\"text/markdown\" href=\"$TW\">" "$SH"
has "8. shell menu entry" "role=\"menuitem\" href=\"$TW\">Markdown</a>" "$SH"
has "8. shell HTTP Link header" "<$TW>; rel=\"alternate\"; type=\"text/markdown\"" "$(header link "/s/$NEW")"
FIRST=$(echo "$SH" | sed -n '/<body>/,$p' | sed -e 's/<[^>]*>//g' | grep -m1 '[^[:space:]]')
ck "8. the page's first text says where the Markdown is" "Read this document as Markdown: $TW" "$FIRST"
ck "8. and that address works" 200 "$(status "/s/$NEW.md")"

# --- 9. promote moves the twin -------------------------------------------------------
op POST "/admin/documents/$DOC/promote" '{"version":2}'
has "9. after promote: v2" "VERSION TWO STAGED" "$(curl -sS "$B/d/$DOC.md")"
ck "9. the old validator no longer matches" 200 "$(status "/d/$DOC.md" -H "if-none-match: $E")"
op POST "/admin/documents/$DOC/visibility" '{"visibility":"private"}'
ck "9. made private: opaque 404 again" "$N404" "$(whole "/d/$DOC.md")"
ck "9. …for the old validator too" "$N404" "$(whole "/d/$DOC.md" -H "if-none-match: $E")"

# --- 10. /llms.txt -------------------------------------------------------------------
L=$(curl -sS "$B/llms.txt")
ck "10. /llms.txt" 200 "$(status /llms.txt)"
ck "10. type" "text/plain; charset=utf-8" "$(header content-type /llms.txt)"
has "10. built from the request origin" "$B/s/<slug>.md" "$L"
ck "10. /healthz points at it" "$B/llms.txt" "$(curl -sS "$B/healthz" | jq -r .llms)"

# --- 11. multi-origin: the twin is on the app origin only -------------------------------
if [ "$MODE" = multi ]; then
  [ -n "${E2E_ORIGIN_LABEL_KEY:-}" ] || { echo "FATAL: set E2E_ORIGIN_LABEL_KEY in multi mode"; exit 1; }
  op POST "/admin/documents/$DOC/visibility" '{"visibility":"public"}'
  HOST=$(node -e '
    const mac = require("node:crypto").createHmac("sha256", process.env.E2E_ORIGIN_LABEL_KEY).update("awh-doc-origin/v1:" + process.argv[1]).digest().subarray(0, 16);
    let bits = ""; for (const b of mac) bits += b.toString(2).padStart(8, "0"); bits += "00";
    let out = ""; for (let i = 0; i < bits.length; i += 5) out += "abcdefghijklmnopqrstuvwxyz234567"[parseInt(bits.slice(i, i + 5), 2)];
    process.stdout.write(out);' -- "$DOC").localhost:$PORT
  # The control: this host really is the document's, so the checks below mean something.
  ck "11. control: the doc host serves the framed bytes" 200 "$(status "/d/$DOC/raw" -H "Host: $HOST" -H 'sec-fetch-dest: iframe')"
  ck "11. doc host: .md redirects to the app" "302 $B/d/$DOC.md" "$(status "/d/$DOC.md" -H "Host: $HOST") $(header location "/d/$DOC.md" -H "Host: $HOST")"
  ck "11. doc host: Accept: text/markdown on /raw is refused" 404 "$(status "/d/$DOC/raw" -H "Host: $HOST" "${MD[@]}")"
  ck "11. doc host: no /llms.txt" 404 "$(status /llms.txt -H "Host: $HOST")"
fi

echo
echo "== markdown-twin ($MODE): $pass passed, $fail failed =="
[ "$fail" -eq 0 ]
