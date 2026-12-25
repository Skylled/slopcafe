#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# Two whole-surface properties of the browser-facing routes, checked on the wire:
#
#   A. OPAQUE REFUSALS. To a caller without credentials, a private, a revoked, a
#      missing and a malformed document answer identically (status, headers,
#      body) on every document route, for GET, HEAD and a conditional GET; and
#      nothing on a public document's pages hints at a newer unpublished version.
#   B. NO METADATA BECOMES MARKUP. A document whose title, description and
#      author name are HTML renders them as text on every HTML page, the
#      operator's included.
#
# Works in every mode (single, multi, scripts on). Run through scripts/run-e2e.sh,
# or alone against `npm run dev`.
B=http://127.0.0.1:${PORT:-8787}
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi
}
op() { curl -sS -X "$1" "$B$2" -H "authorization: Bearer $OP" -H 'content-type: application/json' ${3:+-d "$3"}; }

HOSTILE='"'"'"'><img src=x onerror=zzPWN()></title></script><script>zzPWN()</script>'
AG=$(op POST /admin/agents "$(jq -nc --arg n "$HOSTILE" '{name:$n}')" | jq -r '.agent_id // .id')
KEY=$(op POST "/admin/agents/$AG/keys" '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
publish() { # publish <body> [curl args] -> public_id
  local body=$1; shift
  curl -sS -X POST "$B/d" -H "authorization: Bearer $KEY" -H 'content-type: text/html' "$@" --data-binary "$body" | jq -r '.public_id'
}

# --- A. opaque refusals ---------------------------------------------------------
PRIV=$(publish '<p>private</p>')
GONE=$(publish '<p>gone</p>')
op POST "/admin/documents/$GONE/visibility" '{"visibility":"public"}' >/dev/null
op DELETE "/d/$GONE" >/dev/null
MISSING=AAAAAAAAAAAAAAAAAAAAAA
# Same length as an id, one character outside the charset.
MALFORMED=AAAAAAAAAAAAAAAAAAAA.A

whole() { # whole <id> <path suffix> [curl args]: status, headers and body with the id and clock removed
  local id=$1 sfx=$2; shift 2
  curl -sS -i "$B/d/$id$sfx" "$@" | tr -d '\r' | grep -vi '^date:' | sed "s/$id/ID/g"
}
for sfx in "" .md /raw /v/1 /v/1/raw /text /source /links /manage /revoke; do
  for how in GET HEAD conditional; do
    args=()
    [ "$how" = HEAD ] && args=(-I)
    [ "$how" = conditional ] && args=(-H 'if-none-match: *')
    want=$(whole "$MISSING" "$sfx" "${args[@]}")
    same=yes
    [ "$(whole "$PRIV" "$sfx" "${args[@]}")" = "$want" ] || same="private differs"
    [ "$(whole "$GONE" "$sfx" "${args[@]}")" = "$want" ] || same="revoked differs"
    # /text, /source and /links explain a malformed id (from the caller's own
    # input) and /manage, /revoke refuse it as a non-route; only the rest must match.
    case "$sfx" in
      /text|/source|/links|/manage|/revoke) ;;
      *) [ "$(whole "$MALFORMED" "$sfx" "${args[@]}")" = "$want" ] || same="malformed differs" ;;
    esac
    ck "A. $how /d/:id$sfx: private = revoked = missing" yes "$same"
  done
done

# --- A2. staged work is invisible -------------------------------------------------
STAGED=$(publish '<p>first</p>' -H 'x-doc-title: First')
op POST "/admin/documents/$STAGED/visibility" '{"visibility":"public"}' >/dev/null
snap() { for sfx in "" .md /raw; do whole "$STAGED" "$sfx"; done; }
BEFORE=$(snap)
curl -sS -o /dev/null -X PUT "$B/d/$STAGED" -H "authorization: Bearer $KEY" -H 'content-type: text/html' \
  -H 'if-match: *' -H 'x-doc-title: Second' --data-binary '<p>second</p>'
ck "A. an unpublished v2 changes nothing an anonymous reader can see" yes "$([ "$BEFORE" = "$(snap)" ] && echo yes || echo no)"

# --- B. hostile metadata ------------------------------------------------------------
H=$(publish '<p>body</p>' -H "x-doc-title: $HOSTILE" -H "x-doc-description: $HOSTILE" -H 'x-doc-tags: zz,yy')
L=$(publish "<p><a href=\"/d/$H\">link</a></p>" -H "x-doc-title: $HOSTILE")
SLUG="e2e-hostile-$RANDOM$RANDOM"
op POST "/admin/documents/$H/slug" "{\"slug\":\"$SLUG-old\"}" >/dev/null
op POST "/admin/documents/$H/slug" "{\"slug\":\"$SLUG\"}" >/dev/null
op POST "/admin/documents/$H/visibility" '{"visibility":"public"}' >/dev/null
curl -sS -o /dev/null -c "$TMP/jar" --data-urlencode "operator_token=$OP" --data-urlencode 'next=/' "$B/login"

page() { # page <label> <path> [must-show]: 200/409-ish HTML, hostile text absent as markup, present as text
  curl -sS -b "$TMP/jar" -D "$TMP/h" "$B$2" -H 'accept: text/html' > "$TMP/p"
  local live shown csp
  live=$(grep -c '<img src=x\|<script>zzPWN' "$TMP/p")
  shown=$(grep -q 'zzPWN' "$TMP/p" && echo shown || echo absent)
  csp=$(grep -qi '^content-security-policy:' "$TMP/h" && echo csp || echo no-csp)
  ck "B. $1: metadata is text, page has a CSP" "0 ${3:-shown} csp" "$live $shown $csp"
}
page "shell" "/d/$H"
page "slug shell" "/s/$SLUG"
page "version shell" "/d/$H/v/1"
page "manage page (history, backlinks)" "/d/$H/manage"
page "manage page (outbound link)" "/d/$L/manage"
page "retired-slug interstitial" "/s/$SLUG-old"
page "console: documents" "/admin/console/documents"
page "console: search" "/admin/console/documents?q=$(jq -rn --arg q "$HOSTILE" '$q|@uri')"
page "console: agents" "/admin/console/agents"
page "console: agent detail" "/admin/console/agents/$AG"
page "console: audit" "/admin/console/audit" absent
page "revoke page" "/d/$H/revoke" absent

for X in "$PRIV" "$STAGED" "$H" "$L"; do op DELETE "/d/$X" >/dev/null; done
op DELETE "/admin/agents/$AG" >/dev/null
echo
echo "==== anonymous-surface: $pass passed, $fail failed ===="
[ "$fail" -eq 0 ]
