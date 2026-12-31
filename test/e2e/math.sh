#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of math support: Markdown with `$…$` goes in, native MathML
# is what a browser is served, and the TeX is what an agent, search and the
# title get back. `npm run test:math` covers the same seams in-process; this
# proves the write core, R2, D1/FTS and the read routes carry them through.
#
# USAGE (local only — never point B at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/math.sh
#
# Reads OPERATOR_TOKEN from .dev.vars and mints a throwaway agent + key. It
# writes to the LOCAL D1/R2 only, and never echoes a secret.
B=http://localhost:${PORT:-8787}
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi
}
has() { grep -qF -- "$1" <<<"$2" && echo true || echo false; }

AG=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{"name":"e2e-math"}')
AGID=$(echo "$AG" | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != "null" ] || { echo "FATAL: key mint failed: $AG"; exit 1; }
A=(-H "authorization: Bearer $KEY")

# --- 1. Markdown math --------------------------------------------------------
BODY=$(cat <<'MD'
# Energy $E=mc^2$

Inline $\frac{a}{b}$ costs $5 to $10, or $5–$10.

$$
\sum_{i=1}^{n} \zzquark_i
$$

$$
\int_0^1 x^2 \, dx
$$
MD
)
R=$(curl -sS -X POST "$B/d" "${A[@]}" -H 'content-type: text/markdown' --data-binary "$BODY")
ID=$(echo "$R" | jq -r '.public_id')
[ "$ID" != "null" ] || { echo "FATAL: publish failed: $R"; exit 1; }
ck "write: sanitizer stamp" "ammonia-v1.10" "$(echo "$R" | jq -r '.sanitizer_v')"
ck "write: math alone is not 'modified'" "false" "$(echo "$R" | jq -r '.modified')"
ck "write: derived title carries the TeX once" 'Energy $E=mc^2$' "$(echo "$R" | jq -r '.title')"
ck "write: the unsupported formula is reported" "true" \
  "$(echo "$R" | jq -r '[.will_not_render[] | test("1 formula could not be typeset.*zzquark")] | any')"

HDRS=$(mktemp)
RAW=$(curl -sS -D "$HDRS" "$B/d/$ID/raw" "${A[@]}")
ck "render: inline MathML" "true" "$(has '<mfrac><mi>a</mi><mi>b</mi></mfrac>' "$RAW")"
ck "render: display MathML" "true" "$(has '<math display="block">' "$RAW")"
ck "render: TeX kept as an annotation" "true" "$(has '<annotation encoding="application/x-tex">\frac{a}{b}</annotation>' "$RAW")"
ck "render: dollar amounts are text" "true" "$(has 'costs $5 to $10, or $5–$10.' "$RAW")"
ck "render: unsupported formula is shown as TeX" "true" "$(has '$$\sum_{i=1}^{n} \zzquark_i$$</code>' "$RAW")"
CSP=$(grep -i '^content-security-policy:' "$HDRS")
ck "render wall unchanged: CSP present, no script granted" "true false" "$(has "default-src 'none'" "$CSP") $(has 'script-src' "$CSP")"
rm -f "$HDRS"

T=$(curl -sS "$B/d/$ID/text" "${A[@]}" -H 'accept: application/json')
TEXT=$(echo "$T" | jq -r '.text')
ck "text: converter stamp" "awh-md-v4" "$(echo "$T" | jq -r '.converter_v')"
ck "text: inline TeX back" "true" "$(has 'Inline $\frac{a}{b}$ costs $5 to $10' "$TEXT")"
ck "text: display TeX back" "true" "$(has '$$\int_0^1 x^2 \, dx$$' "$TEXT")"
ck "text: unsupported formula back as math" "true" "$(has '$$\sum_{i=1}^{n} \zzquark_i$$' "$TEXT")"
ck "search: finds the document by a TeX command" "$ID" \
  "$(curl -sS "$B/d/search?q=zzquark&mode=keyword" "${A[@]}" | jq -r '.documents[0].public_id')"

# Reading the text and writing it back is stable.
R2=$(curl -sS -X PUT "$B/d/$ID" "${A[@]}" -H 'If-Match: *' -H 'content-type: text/markdown' --data-binary "$TEXT")
ck "round trip: accepted as v2" "2" "$(echo "$R2" | jq -r '.version')"
ck "round trip: same text" "$TEXT" "$(curl -sS "$B/d/$ID/text" "${A[@]}")"

# --- 2. hand-written MathML --------------------------------------------------
H=$(curl -sS -X POST "$B/d" "${A[@]}" -H 'content-type: text/html' --data-binary \
  '<p>k</p><math href="javascript:alert(1)"><msup><mi onclick="x()">q</mi><mn>2</mn></msup><annotation-xml encoding="text/html"><img src=x onerror=alert(1)></annotation-xml></math>')
HID=$(echo "$H" | jq -r '.public_id')
ck "html: MathML kept, sinks gone" '<p>k</p><math><msup><mi>q</mi><mn>2</mn></msup></math>' "$(curl -sS "$B/d/$HID/raw" "${A[@]}")"
ck "html: linear text without an annotation" "true" "$(has 'q^2' "$(curl -sS "$B/d/$HID/text" "${A[@]}")")"
X=$(curl -sS -X POST "$B/d" "${A[@]}" -H 'content-type: text/html' --data-binary '<p>k</p><math><mtext><b>x</b></mtext></math>')
ck "html: HTML inside math removes the math" '<p>k</p>' "$(curl -sS "$B/d/$(echo "$X" | jq -r '.public_id')/raw" "${A[@]}")"
ck "html: ...and says so" "true" "$(echo "$X" | jq -r '[.stripped[] | test("<math> \\(removed with its content")] | any')"

echo; echo "== $pass passed, $fail failed =="
[ "$fail" -eq 0 ]
