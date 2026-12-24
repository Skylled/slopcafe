#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof that a document near the input cap publishes. The write
# batch carries the search-index row, and D1 refuses any value over 2,000,000
# bytes (SQLITE_TOOBIG), so a text-heavy document between ~2 MB and the 5 MiB
# input cap used to fail as a 500. The index now holds a bounded head of the
# text (`ftsBodyText`, src/search.ts); the document itself is stored whole.
#
# USAGE (local only — never point B at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/large-document.sh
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

AG=$(curl -sS -X POST "$B/admin/agents" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{"name":"e2e-large-document"}')
AGID=$(echo "$AG" | jq -r '.agent_id // .id')
KEY=$(curl -sS -X POST "$B/admin/agents/$AGID/keys" -H "authorization: Bearer $OP" \
      -H 'content-type: application/json' -d '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != "null" ] || { echo "FATAL: key mint failed: $AG"; exit 1; }
A=(-H "authorization: Bearer $KEY")
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

# ~3.2 MB of ordinary prose in paragraphs: a head marker, filler, a tail marker.
{
  printf '<h1>Large document</h1>\n<p>zzheadmarker opens the text.</p>\n'
  for i in $(seq 1 40000); do
    printf '<p>Paragraph %d of the long report repeats a plain sentence to add bulk.</p>\n' "$i"
  done
  printf '<p>zztailmarker closes the text.</p>\n'
} > "$TMP/big.html"
SIZE=$(wc -c < "$TMP/big.html")
ck "the fixture is between 2 MB and the 5 MiB input cap" "yes" "$([ "$SIZE" -gt 2500000 ] && [ "$SIZE" -lt 5242880 ] && echo yes || echo "no ($SIZE)")"

# --- 1. publish ---------------------------------------------------------------
CODE=$(curl -sS -o "$TMP/pub.json" -w '%{http_code}' -X POST "$B/d" "${A[@]}" -H 'content-type: text/html' --data-binary @"$TMP/big.html")
ck "1. a ~3 MB document publishes" "201" "$CODE"
ID=$(jq -r '.public_id // empty' "$TMP/pub.json")
[ -n "$ID" ] || { echo "FATAL: no public_id: $(head -c 300 "$TMP/pub.json")"; echo "==== $pass passed, $((fail+1)) failed ===="; exit 1; }

# --- 2. the document is whole, the index is a head of it ------------------------
curl -sS "$B/d/$ID/text" "${A[@]}" > "$TMP/text.md"
TLEN=$(wc -c < "$TMP/text.md")
# The precondition for the old failure: the text itself is over D1's value limit.
ck "2. its text is larger than D1's 2,000,000-byte value limit" "yes" "$([ "$TLEN" -gt 2000000 ] && echo yes || echo "no ($TLEN)")"
ck "2. /text carries the whole document, tail included" "1" "$(grep -c 'zztailmarker' "$TMP/text.md")"
ck "2. keyword search finds the head of the text" "$ID" \
  "$(curl -sS "$B/d/search?q=zzheadmarker&mode=keyword" "${A[@]}" | jq -r '.documents[0].public_id // "none"')"
ck "2. the tail is beyond the indexed head (documented limit)" "none" \
  "$(curl -sS "$B/d/search?q=zztailmarker&mode=keyword" "${A[@]}" | jq -r '.documents[0].public_id // "none"')"

# --- 3. update and edit ride the same path ---------------------------------------
sed 's/zzheadmarker/zzsecondmarker/' "$TMP/big.html" > "$TMP/big2.html"
CODE=$(curl -sS -o "$TMP/upd.json" -w '%{http_code}' -X PUT "$B/d/$ID" "${A[@]}" -H 'content-type: text/html' -H 'if-match: "v1"' --data-binary @"$TMP/big2.html")
ck "3. updating it works too" "200 2" "$CODE $(jq -r '.version' "$TMP/upd.json")"
ck "3. the index follows the update" "$ID" \
  "$(curl -sS "$B/d/search?q=zzsecondmarker&mode=keyword" "${A[@]}" | jq -r '.documents[0].public_id // "none"')"

echo
echo "==== large-document: $pass passed, $fail failed ===="
[ "$fail" -eq 0 ]
