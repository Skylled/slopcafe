#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# The refusal matrix for the surfaces added in 4.0: the Markdown twin, the version
# diff and its review pages, and document notes. A caller without a (valid)
# credential must get the SAME response, status + headers + body, whether the
# document is private, revoked, nonexistent or (where the route doesn't refuse
# earlier on shape) malformed. The per-feature scripts check individual refusals;
# this one compares whole responses across every new route and document state, so
# a header, a hint or a validation error that answers "it exists" fails here.
#
# USAGE (two terminals, local only, never point B at production):
#   npm run db:migrate:local && npm run dev
#   bash test/e2e/refusals.sh
#
# Reads OPERATOR_TOKEN from .dev.vars and mints a throwaway agent + key. Writes
# LOCAL D1/R2 only, and never echoes a secret.
set -uo pipefail
B=http://127.0.0.1:${PORT:-8787}
OP=$(grep -E '^OPERATOR_TOKEN=' "$(git rev-parse --show-toplevel)/.dev.vars" | cut -d= -f2- | tr -d '"'"'"'')
[ -n "$OP" ] || { echo "FATAL: no OPERATOR_TOKEN in .dev.vars"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
ck() { # ck <label> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "ok   $1"; pass=$((pass+1));
  else echo "FAIL $1"; echo "       want: ${2:0:1500}"; echo "       got:  ${3:0:1500}"; fail=$((fail+1)); fi
}
J='content-type: application/json'
op() { curl -sS -X "$1" "$B$2" -H "authorization: Bearer $OP" ${3:+-H "$J" -d "$3"}; }

AGID=$(op POST /admin/agents '{"name":"e2e-refusals"}' | jq -r '.agent_id // .id')
KEY=$(op POST "/admin/agents/$AGID/keys" '{}' | jq -r '.key')
[ -n "$KEY" ] && [ "$KEY" != null ] || { echo "FATAL: key mint failed"; exit 1; }

RUN=$(openssl rand -hex 5)
mk() { op POST /admin/documents "{\"content\":\"# Secret $1\\n\\none\",\"format\":\"markdown\",\"visibility\":\"$2\",\"slug\":\"refusal-$1-$RUN\"}" | jq -r .public_id; }
two() { op PUT "/admin/documents/$1" '{"content":"# Secret\n\ntwo","format":"markdown"}' >/dev/null
  op POST "/d/$1/notes" '{"body":"a note"}' | jq -r .note.id; }
PRIV=$(mk priv private); NOTE=$(two "$PRIV")
DEAD=$(mk dead public); two "$DEAD" >/dev/null; op DELETE "/d/$DEAD" >/dev/null
PUB=$(mk pub public); two "$PUB" >/dev/null
GONE=$(openssl rand -base64 24 | tr '+/' '-_' | cut -c1-22)
for v in "$PRIV" "$DEAD" "$PUB" "$NOTE"; do
  [ -n "$v" ] && [ "$v" != null ] || { echo "FATAL: setup failed"; exit 1; }
done

# full <METHOD> <path> [curl args…] → status line, headers and body, without the
# date and with the requested address replaced, so only real differences remain.
full() {
  local m="$1" p="$2" id="$3"; shift 3
  if [ "$m" = HEAD ]; then set -- -I "$@"; else set -- -X "$m" "$@"; fi
  curl -sS -D "$TMP/h" -o "$TMP/b" "$@" "$B$p"
  { tr -d '\r' < "$TMP/h" | grep -viE '^date:' | sort; [ "$m" = HEAD ] || cat "$TMP/b"; } | sed "s/$id/ID/g"
}
# same <label> <METHOD> <path with ID> <want status> <ids…> -- [curl args…]
same() {
  local label="$1" m="$2" p="$3" want="$4"; shift 4
  local -a ids=(); while [ "$1" != -- ]; do ids+=("$1"); shift; done; shift
  local first=""
  for id in "${ids[@]}"; do
    local got; got=$(full "$m" "${p//ID/$id}" "$id" "$@")
    if [ -z "$first" ]; then
      first="$got"
      ck "$label: $m $p → $want" "$want" "$(awk 'toupper($1) ~ /^HTTP/ {print $2}' "$TMP/h")"
    else ck "$label: $m $p same for ${id:0:4}…" "$first" "$got"; fi
  done
}
BAD=not-an-id
WHO_ANON=(-H 'x-none: 1')
WHO_BADKEY=(-H 'authorization: Bearer awh_AAAAAAAA.nope')
WHO_BADCOOKIE=(-b 'awh_session=e30.AAAA; awh_csrf=x')

# --- 1. the Markdown twin: anonymous-readable, so refusals are the only signal ---
for q in "" "?x=1"; do for m in GET HEAD; do
  same "1. twin, anonymous" $m "/d/ID.md$q" 404 "$GONE" "$PRIV" "$DEAD" "$BAD" -- "${WHO_ANON[@]}"
done; done
same "1. twin, If-None-Match *" GET "/d/ID.md" 404 "$GONE" "$PRIV" "$DEAD" "$BAD" -- -H 'if-none-match: *'
same "1. twin, forged session" GET "/d/ID.md" 404 "$GONE" "$PRIV" "$DEAD" "$BAD" -- "${WHO_BADCOOKIE[@]}"
same "1. twin, bad key" GET "/d/ID.md" 401 "$GONE" "$PRIV" "$DEAD" "$PUB" "$BAD" -- "${WHO_BADKEY[@]}"
same "1. page negotiated to Markdown" GET "/d/ID" 404 "$GONE" "$PRIV" "$DEAD" -- -H 'accept: text/markdown'
same "1. slug twin" GET "/s/ID.md" 404 "refusal-none-$RUN" "refusal-priv-$RUN" -- "${WHO_ANON[@]}"
same "1. slug negotiated to Markdown" GET "/s/ID" 404 "refusal-none-$RUN" "refusal-priv-$RUN" -- -H 'accept: text/markdown'

# --- 2. credentialed routes: one refusal for everything, the PUBLIC document too --
ALL=("$GONE" "$PRIV" "$DEAD" "$PUB" "$BAD")
for who in ANON BADKEY BADCOOKIE; do
  declare -n W="WHO_$who"
  for p in "/d/ID/diff" "/d/ID/diff?from=1&to=99" "/d/ID/diff?from=zero&format=nope" \
           "/d/ID/notes" "/d/ID/notes?state=all&limit=x&cursor=x"; do
    same "2. $who" GET "$p" 401 "${ALL[@]}" -- "${W[@]}"
  done
  # A valid body and an unparseable one: refused before either is looked at.
  for d in '{"body":"x","version":1}' '{'; do
    same "2. $who" POST "/d/ID/notes" 401 "${ALL[@]}" -- "${W[@]}" -H "$J" -d "$d"
    same "2. $who" POST "/d/ID/respond" 401 "${ALL[@]}" -- "${W[@]}" -H "$J" -d "$d"
  done
  same "2. $who" POST "/admin/documents/ID/notes/$NOTE/resolve" 401 "${ALL[@]}" -- "${W[@]}"
  same "2. $who" DELETE "/admin/documents/ID/notes/$NOTE" 401 "${ALL[@]}" -- "${W[@]}"
  unset -n W
done

# --- 3. an agent has no operator door ----------------------------------------------
AK=(-H "authorization: Bearer $KEY")
same "3. agent" POST "/d/ID/respond" 401 "${ALL[@]}" -- "${AK[@]}" -H "$J" -d '{"body":"x","version":1}'
same "3. agent" POST "/admin/documents/ID/notes/$NOTE/resolve" 401 "${ALL[@]}" -- "${AK[@]}"
same "3. agent" DELETE "/admin/documents/ID/notes/$NOTE" 401 "${ALL[@]}" -- "${AK[@]}"
for p in manage/diff manage/source "manage/diff?from=1&to=2" "manage/source?version=99"; do
  same "3. agent" GET "/d/ID/$p" 404 "$GONE" "$PRIV" "$DEAD" "$PUB" -- "${AK[@]}"
done

# --- 4. the browser review pages: one sign-in card, whatever was asked for --------------
for who in ANON BADCOOKIE; do
  declare -n W="WHO_$who"
  for p in manage/diff manage/source "manage/diff?from=1&to=99" "manage/source?version=99&view=zzz"; do
    same "4. $who" GET "/d/ID/$p" 200 "$GONE" "$PRIV" "$DEAD" "$PUB" -- "${W[@]}"
  done
  same "4. $who" POST "/d/ID/manage/notes" 401 "$GONE" "$PRIV" "$DEAD" "$PUB" -- "${W[@]}" -d "action=delete&note_id=$NOTE"
  unset -n W
done
same "4. agent" POST "/d/ID/manage/notes" 401 "$GONE" "$PRIV" "$DEAD" "$PUB" -- "${AK[@]}" -d "action=delete&note_id=$NOTE"

# --- 5. a reader sees the same refusal for a dead document as for none ------------------
for p in diff notes "notes?state=all" "diff?from=1&to=2"; do
  same "5. agent reads" GET "/d/ID/$p" 404 "$GONE" "$DEAD" -- "${AK[@]}"
done
same "5. agent writes" POST "/d/ID/notes" 404 "$GONE" "$DEAD" -- "${AK[@]}" -H "$J" -d '{"body":"x"}'
ck "5. nothing above touched the note" "1 null" \
  "$(curl -sS "$B/d/$PRIV/notes?state=all" "${AK[@]}" | jq -r '"\(.notes | length) \(.notes[0].resolved_at)"')"

# --- 6. a note's text is reachable only through its own document's notes ------------------
# Written to the PUBLIC document, then looked for on every other surface.
MARK="notemark$RUN"
op POST "/d/$PUB/notes" "{\"body\":\"$MARK\",\"data\":{\"k\":\"$MARK\"}}" >/dev/null
mcp() { # mcp <tool> <json args> → the raw reply, text block and structured content alike
  curl -sS -X POST "$B/mcp?toolset=full" "${AK[@]}" -H "$J" -H 'accept: application/json, text/event-stream' \
    -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"$1\",\"arguments\":$2}}"
}
found() { # found <min length> <reply> → yes | no; an error or an empty reply is neither
  case "$2" in *'"isError":true'*) echo "tool error" ;; *"$MARK"*) echo yes ;; *) [ "${#2}" -gt "$1" ] && echo no || echo "empty reply" ;; esac; }
ck "6. the notes list has it" yes "$(found 20 "$(curl -sS "$B/d/$PUB/notes" "${AK[@]}")")"
ck "6. MCP include_notes has it" yes "$(found 20 "$(mcp read_document "{\"public_id\":\"$PUB\",\"include_notes\":\"open\"}")")"
for p in "/d/$PUB" "/d/$PUB/raw" "/d/$PUB.md" "/s/refusal-pub-$RUN.md" /llms.txt; do
  ck "6. anonymous $p does not" no "$(found 5 "$(curl -sS -i "$B$p")")"
done
for p in "/d/$PUB/text" "/d/$PUB/source" "/d/$PUB/links" "/d/$PUB/diff?from=1&to=2" "/d?limit=200" \
         "/d/pack?from=$PUB" "/d/search?q=$MARK&mode=keyword" "/d/search?q=secret&mode=keyword&include_bodies=true"; do
  ck "6. agent $p does not" no "$(found 5 "$(curl -sS "$B$p" "${AK[@]}" -H 'accept: application/json' | sed "s/\"query\": *\"$MARK\"//")")"
done
for c in "read_document|{\"public_id\":\"$PUB\"}" "view_document|{\"public_id\":\"$PUB\"}" \
         "load_context_pack|{\"from\":\"$PUB\"}" "list_documents|{\"open_notes\":\"for_agent\"}"; do
  ck "6. MCP ${c%%|*} does not" no "$(found 20 "$(mcp "${c%%|*}" "${c#*|}")")"
done
for p in "/admin/audit?limit=200" "/admin/documents/$PUB" "/admin/console/documents"; do
  ck "6. operator $p does not" no "$(found 20 "$(op GET "$p")")"
done

# --- 7. a form route handed something that is not a form ---------------------------
# These used to answer 500. The body is read before auth, so no credential is
# needed to see it, and the answer is the same for every id.
for p in manage/notes visibility slug tags status promote restore revoke; do
  ck "7. JSON to the /$p form is a 400, not a 500" "400 bad_request" \
    "$(curl -sS -o "$TMP/f7" -w '%{http_code}' -X POST "$B/d/$PUB/$p" -H "$J" -d '{"a":1}') $(jq -r '.error' "$TMP/f7" 2>/dev/null)"
done
ck "7. the same for an id that does not exist" "400 bad_request" \
  "$(curl -sS -o "$TMP/f7" -w '%{http_code}' -X POST "$B/d/$GONE/visibility" -H "$J" -d '{"a":1}') $(jq -r '.error' "$TMP/f7" 2>/dev/null)"
ck "7. ...and for a console form" "400 bad_request" \
  "$(curl -sS -o "$TMP/f7" -w '%{http_code}' -X POST "$B/admin/console/agents" -H "$J" -d '{"a":1}') $(jq -r '.error' "$TMP/f7" 2>/dev/null)"

echo
echo "== refusals.sh: $pass passed, $fail failed =="
[ "$fail" -eq 0 ]
