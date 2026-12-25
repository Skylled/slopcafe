#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# End-to-end proof of document notes (migration 0023): the return path from a
# document's readers to whoever opens it next, over the real wire.
#
# WHY THIS EXISTS AS A SCRIPT. test/notes.test.mjs runs the core and handlers
# against real SQLite, but it never executes route dispatch, the OAuth wrap, the
# MCP transport or a browser form. The trust claims are about exactly those: an
# anonymous caller learns nothing, a cookie alone writes nothing, provenance
# can't be claimed, and revoke takes the notes with it.
#
# USAGE (two terminals, local only, never point B at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/notes.sh
#
# Reads OPERATOR_TOKEN from .dev.vars and mints a throwaway agent + key. Writes
# LOCAL D1/R2 only, and never echoes a secret.
set -uo pipefail
B=http://localhost:${PORT:-8787}
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: $2"; echo "       got:  $3"; fail=$((fail+1)); fi
}
has() { case "$3" in *"$2"*) ck "$1" yes yes ;; *) ck "$1" "contains: $2" "${3:0:400}" ;; esac; }
lacks() { case "$3" in *"$2"*) ck "$1" "lacks: $2" "found it" ;; *) ck "$1" yes yes ;; esac; }
J='content-type: application/json'
req() { # req <who: op|agent|anon|cookie> <METHOD> <path> [json] [extra curl args…] → body; status in $TMP/st
  local who="$1" m="$2" p="$3" d="${4:-}"; shift 3; [ $# -gt 0 ] && shift
  local -a a=(-X "$m")
  case "$who" in
    op) a+=(-H "authorization: Bearer $OP") ;;
    agent) a+=(-H "authorization: Bearer $KEY") ;;
    cookie) a+=(-b "$TMP/jar") ;;
  esac
  [ -n "$d" ] && a+=(-H "$J" --data-binary "$d")
  curl -sS -o "$TMP/body" -w '%{http_code}' "${a[@]}" "$@" "$B$p" > "$TMP/st"; cat "$TMP/body"
}
st() { cat "$TMP/st"; }
d1() { npx wrangler d1 execute META --local ${E2E_PERSIST_TO:+--persist-to "$E2E_PERSIST_TO"} --json --command "$1" 2>/dev/null | jq -r '.[0].results[0].v'; }

AGID=$(req op POST /admin/agents '{"name":"e2e-notes"}' | jq -r '.agent_id // .id')
KEY=$(req op POST "/admin/agents/$AGID/keys" '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }
curl -sS -o /dev/null -c "$TMP/jar" -X POST "$B/login" --data-urlencode "operator_token=$OP" --data-urlencode "next=/"
CSRF=$(awk '$6 == "awh_csrf" { print $7 }' "$TMP/jar")
[ -n "$CSRF" ] || { echo "FATAL: login failed"; exit 1; }

DOC=$(req op POST /admin/documents '{"content":"# Plan\n\nOptions A and B.","format":"markdown","visibility":"public"}')
D=$(echo "$DOC" | jq -r '.public_id')
row() { req op GET "/admin/documents/$D" | jq -r "$1"; }

# --- 1. before anything: what an anonymous reader sees -------------------------
curl -sS "$B/d/$D" > "$TMP/shell0"; curl -sS -D "$TMP/raw0h" "$B/d/$D/raw" > "$TMP/raw0"
ck "1. a new document has no notes waiting" "0 0 null" "$(row '"\(.open_notes_for_agent) \(.open_notes_for_operator) \(.last_note_at)"')"

# --- 2. operator → agent ---------------------------------------------------------
U0=$(row .updated_at)
R=$(req op POST "/d/$D/notes" '{"body":"Go with option B","data":{"choice":"B"}}')
ck "2. operator adds a note → 201" 201 "$(st)"
ck "2. provenance: via operator, at the current version" "operator operator null 1" "$(echo "$R" | jq -r '.note | "\(.via) \(.author_kind) \(.author_id) \(.version)"')"
N1=$(echo "$R" | jq -r '.note.id')
ck "2. the listing counts it for the agent" "1 0" "$(row '"\(.open_notes_for_agent) \(.open_notes_for_operator)"')"
ck "2. updated_at moved, version did not" "true 1" "$(row "\"\\(.updated_at > \"$U0\") \\(.current_ver)\"")"
has "2. GET /d?open_notes=for_agent finds it" "$D" "$(req agent GET '/d?open_notes=for_agent&limit=200' | jq -r '.documents[].public_id')"
lacks "2. ...and for_operator does not" "$D" "$(req agent GET '/d?open_notes=for_operator&limit=200' | jq -r '.documents[].public_id')"
has "2. GET /admin/documents takes the filter" "$D" "$(req op GET '/admin/documents?open_notes=for_agent&limit=200' | jq -r '.documents[].public_id')"
has "2. keyword search takes the filter" "$D" "$(req agent GET '/d/search?q=options&mode=keyword&open_notes=for_agent' | jq -r '.documents[].public_id')"
req agent GET '/d?open_notes=mine' >/dev/null; ck "2. an unknown filter value → 400" 400 "$(st)"
R=$(req agent GET "/d/$D/notes")
ck "2. the agent reads it, data intact" "Go with option B B" "$(echo "$R" | jq -r '.notes[0] | "\(.body) \(.data.choice)"')"

# --- 3. agent → operator ---------------------------------------------------------
R=$(req agent POST "/d/$D/notes" "{\"body\":\"Done.\",\"resolves\":\"$N1\"}")
ck "3. the agent answers → 201, attributed" "201 agent $AGID e2e-notes" "$(st) $(echo "$R" | jq -r '.note | "\(.via) \(.author_id) \(.author_name)"')"
N2=$(echo "$R" | jq -r '.note.id')
ck "3. the question closed, the answer waits for the operator" "0 1" "$(row '"\(.open_notes_for_agent) \(.open_notes_for_operator)"')"
ck "3. state=all links the pair" "$N2" "$(req op GET "/d/$D/notes?state=all" | jq -r ".notes[] | select(.id == \"$N1\") | .resolved_by")"
ck "3. the default state is open" "$N2" "$(req op GET "/d/$D/notes" | jq -r '[.notes[].id] | join(",")')"
R=$(req agent POST "/d/$D/notes" "{\"body\":\"again\",\"resolves\":\"$N1\"}")
ck "3. answering a closed note → 409" "409 note_already_resolved" "$(st) $(echo "$R" | jq -r .error)"
P1=$(req op GET "/d/$D/notes?state=all&limit=1")
P2=$(req op GET "/d/$D/notes?state=all&limit=1&cursor=$(echo "$P1" | jq -r .next_cursor)")
ck "3. pages walk newest first and end" "$N2 $N1 null" "$(echo "$P1" | jq -r '.notes[0].id') $(echo "$P2" | jq -r '"\(.notes[0].id) \(.next_cursor)"')"

# --- 4. limits are loud -----------------------------------------------------------
BIG=$(head -c 8193 /dev/zero | tr '\0' a)
R=$(req agent POST "/d/$D/notes" "{\"body\":\"$BIG\"}"); ck "4. body over 8 KiB → 413 with the limit" "413 too_large 8192" "$(st) $(echo "$R" | jq -r '"\(.error) \(.limit)"')"
R=$(req agent POST "/d/$D/notes" "{\"body\":\"x\",\"data\":[\"$BIG$BIG\"]}"); ck "4. data over 16 KiB → 413" "413 16384" "$(st) $(echo "$R" | jq -r .limit)"
R=$(req agent POST "/d/$D/notes" '{"body":"x","data":"scalar"}'); ck "4. scalar data → 422" "422 invalid_note" "$(st) $(echo "$R" | jq -r .error)"
R=$(req agent POST "/d/$D/notes" '{"body":"  "}'); ck "4. blank body → 422" "422 invalid_note" "$(st) $(echo "$R" | jq -r .error)"
R=$(req agent POST "/d/$D/notes" '{"body":"\u200b\u2800"}'); ck "4. a body that displays as nothing → 422" "422 invalid_note" "$(st) $(echo "$R" | jq -r .error)"
R=$(req agent POST "/d/$D/notes" '{"body":"a\u202eb"}'); ck "4. a direction override → 422, named" "422 invalid_note true" "$(st) $(echo "$R" | jq -r '"\(.error) \(.message | contains("direction-control"))"')"
R=$(req agent POST "/d/$D/notes" '{"body":"x","data":{"k\udb40\udc41":1}}'); ck "4. a tag character in a data key → 422" "422 invalid_note" "$(st) $(echo "$R" | jq -r .error)"
R=$(req agent POST "/d/$D/notes" '{"body":"x","version":9}'); ck "4. unknown version → 404" "404 version_not_found" "$(st) $(echo "$R" | jq -r .error)"
R=$(req agent POST "/d/$D/notes" '{"body":"x","via":"operator"}'); ck "4. via can't be claimed → 400" "400 bad_request" "$(st) $(echo "$R" | jq -r .error)"
ck "4. none of that stored anything" 2 "$(d1 "select count(*) as v from document_notes n join documents d on d.id = n.document_id where d.public_id = '$D'")"

# --- 5. who may write ---------------------------------------------------------------
req anon GET "/d/$D/notes" >/dev/null; ck "5. anonymous read → 401" 401 "$(st)"
A1=$(cat "$TMP/body"); req anon GET "/d/AAAAAAAAAAAAAAAAAAAAAA/notes" >/dev/null
ck "5. ...byte-identical for a document that doesn't exist" "$A1" "$(cat "$TMP/body")"
req anon POST "/d/$D/notes" '{"body":"spam"}' >/dev/null; ck "5. anonymous write → 401" 401 "$(st)"
R=$(req cookie POST "/d/$D/notes" '{"body":"forged"}'); ck "5. a session cookie without the nonce → 403" "403 csrf_failed" "$(st) $(echo "$R" | jq -r .error)"
R=$(req cookie POST "/d/$D/notes" '{"body":"from the browser"}' -H "x-csrf-token: $CSRF"); ck "5. with the nonce → 201" "201 operator" "$(st) $(echo "$R" | jq -r .note.via)"
N3=$(echo "$R" | jq -r .note.id)
req cookie POST "/d/$D/notes" '{"body":"x"}' -H "x-csrf-token: $CSRF" -H 'authorization: Bearer awh_bad.key' >/dev/null
ck "5. a bad key beside a good cookie → 401, not the operator" 401 "$(st)"
req op POST "/d/$D/respond" '{"body":"x","version":1}' >/dev/null; ck "5. /respond refuses a Bearer caller" 401 "$(st)"
req cookie POST "/d/$D/respond" '{"body":"x","version":1}' -H "x-csrf-token: $CSRF" >/dev/null
ck "5. /respond is not there while the instance runs no scripts" 404 "$(st)"

# --- 6. the operator's own acts -------------------------------------------------------
req agent POST "/admin/documents/$D/notes/$N2/resolve" >/dev/null; ck "6. an agent can't dismiss" 401 "$(st)"
req agent DELETE "/admin/documents/$D/notes/$N2" >/dev/null; ck "6. an agent can't delete" 401 "$(st)"
R=$(req op POST "/admin/documents/$D/notes/$N2/resolve"); ck "6. the operator dismisses" "200 0" "$(st) $(echo "$R" | jq -r .open_notes_for_operator)"
ck "6. a dismissed note is answered by nothing" "null" "$(req op GET "/d/$D/notes?state=all" | jq -r ".notes[] | select(.id == \"$N2\") | .resolved_by")"
req cookie DELETE "/admin/documents/$D/notes/$N2" >/dev/null; ck "6. cookie delete without the nonce → 403" 403 "$(st)"
R=$(req op DELETE "/admin/documents/$D/notes/$N2"); ck "6. the operator deletes" "200 true" "$(st) $(echo "$R" | jq -r .deleted)"
R=$(req op DELETE "/admin/documents/$D/notes/$N2"); ck "6. twice → 404" "404 note_not_found" "$(st) $(echo "$R" | jq -r .error)"
LEDGER=$(req op GET "/admin/audit?kind=document_note_deleted&document_id=$D")
ck "6. the ledger says which note, and whose" "$N2 agent agent $AGID" "$(echo "$LEDGER" | jq -r '.events[0].detail | "\(.note_id) \(.via) \(.author_kind) \(.author_agent_id)"')"
lacks "6. ...and never its text" "Done." "$LEDGER"

# --- 7. nothing anonymous changed ------------------------------------------------------
curl -sS "$B/d/$D" > "$TMP/shell1"; curl -sS -D "$TMP/raw1h" "$B/d/$D/raw" > "$TMP/raw1"
ck "7. the public shell is byte-identical with a note waiting" "$(cksum < "$TMP/shell0")" "$(cksum < "$TMP/shell1")"
ck "7. so are the public bytes" "$(cksum < "$TMP/raw0")" "$(cksum < "$TMP/raw1")"
lacks "7. no response header mentions notes" "note" "$(tr A-Z a-z < "$TMP/raw1h")"

# --- 8. the MCP door, both directions ---------------------------------------------------
mcp() { # mcp <tool> <args-json> → the tool result
  local body out
  body=$(jq -nc --arg n "$1" --argjson a "$2" '{jsonrpc:"2.0",id:1,method:"tools/call",
    params:{name:$n,arguments:$a,"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}')
  out=$(curl -sS -X POST "$B/mcp" -H "authorization: Bearer $KEY" -H "$J" -H 'accept: application/json, text/event-stream' \
    -H 'MCP-Protocol-Version: 2026-07-28' -H 'Mcp-Method: tools/call' -H "Mcp-Name: $1" --data-binary "$body")
  case "$out" in "{"*) ;; *) out=$(printf '%s\n' "$out" | sed -n 's/^data: //p' | tail -n1) ;; esac
  printf '%s' "$out" | jq -c '.result'
}
R=$(mcp list_documents '{"open_notes":"for_agent","limit":200}')
has "8. list_documents open_notes finds the waiting document" "$D" "$(echo "$R" | jq -r '.structuredContent.documents[].public_id')"
R=$(mcp read_document "{\"public_id\":\"$D\"}")
ck "8. a plain read reports what waits, and carries no note" "1 0 null" "$(echo "$R" | jq -r '.structuredContent | "\(.open_notes_for_agent) \(.open_notes_for_operator) \(.notes)"')"
R=$(mcp read_document "{\"public_id\":\"$D\",\"include_notes\":\"open\"}")
ck "8. include_notes:open carries it, with provenance" "from the browser operator 1 0" "$(echo "$R" | jq -r '.structuredContent | "\(.notes[0].body) \(.notes[0].via) \(.notes[0].version) \(.notes_omitted)"')"
ck "8. ...and says in-band that note text is untrusted" "true" "$(echo "$R" | jq -r '.structuredContent.notes_untrusted')"
ck "8. a read without notes carries no such marker" "null" "$(mcp read_document "{\"public_id\":\"$D\"}" | jq -r '.structuredContent.notes_untrusted')"
ck "8. a boolean true is taken as open" 1 "$(mcp read_document "{\"public_id\":\"$D\",\"include_notes\":true}" | jq -r '.structuredContent.notes | length')"
R=$(mcp add_document_note "{\"public_id\":\"$D\",\"body\":\"Handled.\",\"resolves\":\"$N3\",\"data\":{\"version\":1}}")
ck "8. add_document_note answers it" "agent $AGID $N3 0 1 public" "$(echo "$R" | jq -r '.structuredContent | "\(.note.via) \(.note.author_id) \(.note.resolves) \(.open_notes_for_agent) \(.open_notes_for_operator) \(.visibility)"')"
ck "8. include_notes:all shows the pair" 1 "$(mcp read_document "{\"public_id\":\"$D\",\"include_notes\":\"all\"}" | jq -r "[.structuredContent.notes[] | select(.id == \"$N3\" and .resolved_by != null)] | length")"
ck "8. a second answer is a coded error" "true note_already_resolved" "$(mcp add_document_note "{\"public_id\":\"$D\",\"body\":\"x\",\"resolves\":\"$N3\"}" | jq -r '"\(.isError) \(.structuredContent.error)"')"
ck "8. both identities → bad_request" bad_request "$(mcp add_document_note "{\"public_id\":\"$D\",\"slug\":\"x\",\"body\":\"x\"}" | jq -r '.structuredContent.error')"
ck "8. a claimed via is refused" true "$(mcp add_document_note "{\"public_id\":\"$D\",\"body\":\"x\",\"via\":\"operator\"}" | jq -r '.isError')"
# Each note is legal, together they exceed one read's budget: whole notes, and a
# count of the rest.
FILL=$(head -c 16000 /dev/zero | tr '\0' b)
for _ in 1 2 3 4 5; do req agent POST "/d/$D/notes" "{\"body\":\"big\",\"data\":[\"$FILL\"]}" >/dev/null; done
ck "8. a read carries whole notes up to its budget and counts the rest" "4 2" "$(mcp read_document "{\"public_id\":\"$D\",\"include_notes\":\"open\"}" | jq -r '.structuredContent | "\(.notes | length) \(.notes_omitted)"')"
N4=$(req op POST "/d/$D/notes" '{"body":"Stop and ask first"}' | jq -r .note.id)
for _ in 1 2 3 4; do req agent POST "/d/$D/notes" "{\"body\":\"big\",\"data\":[\"$FILL\"]}" >/dev/null; done
ck "8. the operator's open note leads, whatever agents wrote after it" "$N4 5 6" "$(mcp read_document "{\"public_id\":\"$D\",\"include_notes\":\"open\"}" | jq -r '.structuredContent | "\(.notes[0].id) \(.notes | length) \(.notes_omitted)"')"

# --- 9. the Manage page and the console ----------------------------------------------------
form() { # form <jar|token|none> <fields…> → page; status in $TMP/st
  local who="$1"; shift; local -a a=()
  case "$who" in
    jar) a=(-b "$TMP/jar" --data-urlencode "csrf_token=$CSRF") ;;
    nocsrf) a=(-b "$TMP/jar") ;;
    token) a=(--data-urlencode "operator_token=$OP") ;;
  esac
  for f in "$@"; do a+=(--data-urlencode "$f"); done
  curl -sS -D "$TMP/fh" -o "$TMP/body" -w '%{http_code}' -X POST "${a[@]}" "$B/d/$D/manage/notes" > "$TMP/st"; cat "$TMP/body"
}
P=$(curl -sS -b "$TMP/jar" "$B/d/$D/manage")
has "9. the Manage page says how many wait" "10 notes are waiting for you" "$P"
has "9. ...and names the agent" "Agent <b>e2e-notes</b>" "$P"
lacks "9. logged out, the page mentions no notes" "waiting" "$(curl -sS "$B/d/$D/manage")"
P=$(form jar action=add "body=<script>x</script>" version=1); ck "9. the add form saves" 200 "$(st)"
has "9. ...rendered as text" "&lt;script&gt;x&lt;/script&gt;" "$P"
has "9. ...under the page's CSP" "default-src 'none'" "$(cat "$TMP/fh")"
form nocsrf action=add body=forged version=1 >/dev/null; ck "9. a cookie without the nonce → 403" 403 "$(st)"
form none action=add body=forged version=1 >/dev/null; ck "9. no credential → 401" 401 "$(st)"
form token action=add body=pasted version=1 >/dev/null; ck "9. a pasted token works" 200 "$(st)"
NID=$(req op GET "/d/$D/notes" | jq -r '[.notes[] | select(.via == "agent")][0].id')
form jar action=resolve "note_id=$NID" >/dev/null; ck "9. dismiss" 200 "$(st)"
form jar action=delete "note_id=$NID" >/dev/null; ck "9. delete" 200 "$(st)"
form jar action=delete "note_id=$NID" >/dev/null; ck "9. deleting it twice says so" 404 "$(st)"
has "9. the dashboard links to what waits" "/admin/console/documents?open_notes=for_operator" "$(curl -sS -b "$TMP/jar" "$B/admin/console")"
has "9. the console list takes the filter" "$D" "$(curl -sS -b "$TMP/jar" "$B/admin/console/documents?open_notes=for_operator")"

# --- 10. revoke takes the notes with it --------------------------------------------------
req op DELETE "/d/$D" >/dev/null; ck "10. revoke" 200 "$(st)"
ck "10. its notes are gone from D1" 0 "$(d1 "select count(*) as v from document_notes n join documents d on d.id = n.document_id where d.public_id = '$D'")"
ck "10. and the counters read zero" "0 0 null" "$(row '"\(.open_notes_for_agent) \(.open_notes_for_operator) \(.last_note_at)"')"
req op POST "/d/$D/notes" '{"body":"too late"}' >/dev/null; ck "10. a revoked document takes no more" 404 "$(st)"

echo
echo "==== $pass passed, $fail failed ===="
[ "$fail" -eq 0 ] || exit 1
