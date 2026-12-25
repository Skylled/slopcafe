#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# Drives every CLI command against a REAL local Worker, in the three server
# configurations that answer differently:
#
#   1. single  no CONTENT_ORIGIN: one origin, document scripts off
#   2. rung3   per-document origins, ALLOW_DOCUMENT_SCRIPTS on
#   3. off     phase 2's corpus with scripts switched off again
#
# The unit tests feed the CLI fixtures; this proves the fixtures aren't fiction.
#
#   cli/tool/live_check.sh              # port 8811
#   PORT=8835 cli/tool/live_check.sh
#
# It only ever talks to the server it starts itself, on loopback, with throwaway
# state and secrets. There is deliberately no way to aim it at a deployment.
# Needs: dart, node, jq, curl, `npm ci`, and a built sanitizer/pkg.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PORT="${PORT:-8811}"
BASE="http://127.0.0.1:$PORT"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/slopcafe-cli-live-XXXXXX")"
CONFIG="$ROOT/wrangler.cli-live-$$.toml"
WRANGLER="$ROOT/node_modules/.bin/wrangler"
SERVER_PID=""
PASS=0
FAIL=0

for tool in dart node jq curl pgrep; do
  command -v "$tool" >/dev/null || { echo "FATAL: $tool not found"; exit 1; }
done
[ -x "$WRANGLER" ] || { echo "FATAL: run npm ci in $ROOT first"; exit 1; }
if curl -s -o /dev/null "$BASE/"; then
  echo "FATAL: something is already listening on port $PORT"; exit 1
fi

stop_server() {
  [ -n "$SERVER_PID" ] || return 0
  # Only our own process tree: wrangler doesn't reliably stop its children.
  local pids="$SERVER_PID" frontier="$SERVER_PID" next p
  while [ -n "$frontier" ]; do
    next=""
    for p in $frontier; do next="$next $(pgrep -P "$p" 2>/dev/null | tr '\n' ' ')"; done
    frontier="$(echo $next)"
    pids="$pids $frontier"
  done
  # shellcheck disable=SC2086 -- a list of PIDs
  kill $pids 2>/dev/null
  wait "$SERVER_PID" 2>/dev/null
  SERVER_PID=""
  for _ in $(seq 1 40); do
    curl -s -o /dev/null "$BASE/healthz" || return 0
    sleep 0.5
  done
  echo "FATAL: port $PORT still answers after stopping the server"; exit 1
}
cleanup() { stop_server; rm -f "$CONFIG"; rm -rf "$TMP"; }
trap cleanup EXIT
trap 'exit 130' INT TERM

rand() { node -e 'process.stdout.write(require("node:crypto").randomBytes(36).toString("base64url"))'; }
OP="$(rand)"
printf 'HMAC_PEPPER="%s"\nOPERATOR_TOKEN="%s"\nORIGIN_LABEL_KEY="%s"\n' "$(rand)" "$OP" "$(rand)" > "$TMP/secrets"
printf 'header = "Authorization: Bearer %s"\n' "$OP" > "$TMP/op.curlrc"
# Our own config, so a developer's wrangler.toml is neither read nor touched.
# [ai] is dropped: it would make `wrangler dev` want a Cloudflare login.
sed -e 's/<YOUR_CLOUDFLARE_ACCOUNT_ID>/ci-account/' -e 's/<YOUR_D1_DATABASE_ID>/ci-db/' \
  -e 's/<YOUR_OAUTH_KV_NAMESPACE_ID>/ci-kv/' -e '/^\[ai\]/,/^binding = "AI"/ s/^/# /' \
  "$ROOT/wrangler.toml.example" > "$CONFIG"

start_server() { # start_server [--var K:V …]
  (cd "$ROOT" && exec "$WRANGLER" dev -c "$CONFIG" --env-file "$TMP/secrets" --port "$PORT" \
    --inspector-port "$((PORT + 442))" --persist-to "$TMP/state" "$@") > "$TMP/server.log" 2>&1 &
  SERVER_PID=$!
  for _ in $(seq 1 60); do
    curl -s -o /dev/null "$BASE/healthz" && return 0
    kill -0 "$SERVER_PID" 2>/dev/null || break
    sleep 1
  done
  echo "FATAL: the server did not come up"; tail -30 "$TMP/server.log"; exit 1
}

op() { # op METHOD PATH [json]: a request as the operator, for state no agent may set
  curl -sS -K "$TMP/op.curlrc" -X "$1" "$BASE$2" -H 'content-type: application/json' ${3:+-d "$3"}
}

# --- the CLI under test ---------------------------------------------------

echo "== compiling the CLI =="
(cd "$ROOT/cli" && dart compile exe bin/slopcafe.dart -o "$TMP/slopcafe") >/dev/null || exit 1
mkdir "$TMP/work"
cd "$TMP/work" || exit 1

KEY=""
run() { # run ARGS… → $RC, $OUT, $ERR (stdin passes through)
  env -i PATH="$PATH" HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/home" SLOPCAFE_BASE="${AT:-$BASE}" \
    ${KEY:+SLOPCAFE_KEY="$KEY"} "$TMP/slopcafe" "$@" > "$TMP/out" 2> "$TMP/err"
  RC=$?
  OUT="$(cat "$TMP/out")"
  ERR="$(cat "$TMP/err")"
}
anon() { local KEY=""; run "$@"; }

ok() { PASS=$((PASS + 1)); echo "  ok    $1"; }
bad() {
  FAIL=$((FAIL + 1)); echo "  FAIL  $1"
  printf '        %s\n' "exit $RC" "stdout: ${OUT:0:600}" "stderr: ${ERR:0:600}"
}
exits() { if [ "$RC" = "$2" ]; then ok "$1"; else bad "$1 (expected exit $2)"; fi; }
out_has() { case "$OUT" in *"$2"*) ok "$1";; *) bad "$1 (stdout lacks: $2)";; esac; }
err_has() { case "$ERR" in *"$2"*) ok "$1";; *) bad "$1 (stderr lacks: $2)";; esac; }
# A jq predicate over the one JSON object a --json call prints.
json() { if [ "$RC" = 0 ] && jq -e "$2" "$TMP/out" >/dev/null 2>&1; then ok "$1"; else bad "$1 ($2)"; fi; }
# …and over the error envelope on stderr, skipping any notes printed before it.
fails() { # fails NAME EXIT PREDICATE
  if [ "$RC" = "$2" ] && sed -n '/^{/,$p' "$TMP/err" | jq -e "$3" >/dev/null 2>&1; then ok "$1"; else bad "$1 (exit $2, $3)"; fi
}
get() { jq -r "$1" "$TMP/out"; }

echo "== applying migrations =="
(cd "$ROOT" && "$WRANGLER" d1 migrations apply META --local -c "$CONFIG" --persist-to "$TMP/state") > "$TMP/migrate.log" 2>&1 \
  || { tail -20 "$TMP/migrate.log"; exit 1; }

# ===========================================================================
echo; echo "== phase 1: single origin, scripts off =="
start_server
AGENT="$(op POST /admin/agents '{"name":"cli-live"}' | jq -r '.agent_id // .id')"
KEY="$(op POST "/admin/agents/$AGENT/keys" '{}' | jq -r .key)"
case "$KEY" in awh_*) ;; *) echo "FATAL: could not mint an agent key"; exit 1;; esac

echo "-- service"
run --json health; json "health" '.content_origin.mode == "single" and .content_origin.document_scripts == false and (.llms | endswith("/llms.txt"))'
run --json whoami; exits "whoami accepts the key" 0
KEY=awh_wrong run --json whoami; exits "whoami rejects a wrong key" 77
run spec; json "spec is the pinned contract" ".info.version == \"$(cat "$ROOT/cli/tool/CONTRACT_VERSION")\""
run --json config list; exits "config" 0

echo "-- write"
printf '# Report\n\nalpha widget\n\nSee [helper](/s/live-helper).\n' > report.md
printf '# Helper\n\nhelper body\n' > helper.md
run --json publish helper.md --slug live-helper; HELPER="$(get .public_id)"
json "publish" '.version == 1 and .visibility == "private" and .published_version == null and .script_profile == "static"'
run --json publish report.md --slug live-report --tags live,cli; ID="$(get .public_id)"
json "publish with metadata" '.slug == "live-report" and .tags == ["live","cli"]'
printf '# Report\n\nbeta widget\n\nSee [helper](/s/live-helper).\n' > report.md
run --json update live-report report.md; json "update by slug (If-Match preflight)" '.version == 2 and .unchanged == false'
run --json update "$ID" report.md; json "an identical update writes nothing" '.version == 2 and .unchanged == true'
run --json update "$ID" report.md --if-match 1; fails "a stale If-Match" 1 '.error == "precondition_failed" and .status == 412 and .current_version == 2'
run --json edit "$BASE/s/live-report" -f 'beta' -r 'gamma'; json "edit by link" '.version == 3'
run --json tags "$ID" live,report; json "tags" '.tags == ["live","report"]'
run --json status live-helper deprecated --superseded-by "$ID"; json "status" '.status == "deprecated"'
run --json status live-helper active; json "status back" '.status == "active" and .superseded_by == null'

echo "-- discover"
run --json list --tag live --script-profile static; json "list, filtered" '.documents | length == 1 and .[0].open_notes_for_agent == 0'
run --json list --script-profile scripted; json "list --script-profile scripted is empty" '.documents == []'
run --json list --order updated --limit 1; json "list pages" '.next_cursor != null'
run list; exits "list for a human" 0
run --json search gamma; json "search" '.documents[0].slug == "live-report"'
run --json search gamma --include-bodies; json "search --include-bodies" '.documents[0].content | contains("gamma")'
run --json pack "$BASE/s/live-report"; json "pack by link" '[.documents[].slug] | index("live-helper") != null'
run find live-report; if [ "$OUT" = "$ID" ]; then ok "find"; else bad "find"; fi
run --json links live-helper; json "links" ".backlinks[0].public_id == \"$ID\""

echo "-- read, private document"
run --json read live-report; json "read is the current version" '.version == 3 and .version_kind == "current" and (.content | contains("gamma"))'
run --json read "$ID" --as source; json "read --as source" '.unsanitized == true and .version == 3'
run --json read "$ID" --as html; json "read --as html" '.version == 3 and .script_profile == "static"'
run get live-report; out_has "get" "gamma"
anon --json read "$ID"; fails "private and missing look alike without a key" 66 '.error == "not_found" and (.message | contains("may be private"))'

echo "-- publication"
op POST "/admin/documents/$ID/visibility" '{"visibility":"public"}' > /dev/null
printf '# Report\n\ndelta widget\n\nSee [helper](/s/live-helper).\n' > report.md
run update "$ID" report.md --force; err_has "an unpublished write says so" "stored as v4, but readers still see v3"
anon --json read "$BASE/s/live-report"
json "a keyless read is the PUBLISHED version" '.version == 3 and .version_kind == "published" and .title == "Report" and (.content | contains("gamma"))'
anon --json read "$ID"; json "…by id too" '.version == 3 and .version_kind == "published"'
run --json read "$ID"; json "…while a keyed read is the current one" '.version == 4 and .version_kind == "current"'
run --json read live-report --public; json "--public ignores the key" '.version == 3 and .version_kind == "published"'
KEY=awh_wrong run --json read "$ID"; exits "a wrong key is an error, not an anonymous read" 77
AT=http://127.0.0.1:9 run --json read "$BASE/d/$ID"; json "a link to another host is read without the key" '.version == 3 and .version_kind == "published"'
AT=http://127.0.0.1:9 run --json read "$BASE/d/$ID" --as source; exits "…and only as public markdown" 64
run --json update live-report report.md --slug renamed; fails "slug_locked" 1 '.error == "slug_locked"'

echo "-- diff"
run --json diff "$ID"; json "diff defaults to published → current" '.from.version == 3 and .to.version == 4 and .added == 1 and .removed == 1'
run diff "$ID"; out_has "diff for a human" "+delta widget"
run --json diff live-report --from v1 --to 2 --as source; json "diff --as source" '.unsanitized == true and .representation == "source"'
run --json diff "$ID" --as html; json "diff --as html" '.format == "html"'
run --json diff "$ID" --from 2 --to 2; json "a version against itself" '.identical == true and .unified == ""'
run --json diff "$ID" --to 99; fails "diff of a missing version" 66 '.error == "version_not_found"'

echo "-- notes"
run --json notes list "$ID"; json "no notes yet" '.notes == []'
NOTE="$(op POST "/d/$ID/notes" '{"body":"Which widget?"}' | jq -r .note.id)"
run --json list --open-notes agent; json "list --open-notes" ".documents | length == 1 and .[0].public_id == \"$ID\""
run --json search widget --open-notes agent; json "search --open-notes" '.documents | length == 1'
run list; out_has "a listing flags the waiting note" "notes: 1 open for agents"
run notes list live-report; out_has "notes list" "| Which widget?"
run --json notes add "$ID" "The delta one." --resolves "$NOTE" --data '[1,{"a":null}]'
json "notes add answers it" '.note.resolves != null and .note.data == [1,{"a":null}] and .open_notes_for_agent == 0 and .open_notes_for_operator == 1'
run --json notes add "$ID" again --resolves "$NOTE"; fails "answering twice" 1 '.error == "note_already_resolved"'
run --json notes add "$ID" x --resolves 00000000-0000-4000-8000-000000000000; fails "answering a note that doesn't exist" 66 '.error == "note_not_found"'
printf 'from stdin\n' | run --json notes add "$ID" - --doc-version 1
# A pipeline runs in a subshell, so read the result back instead.
run --json notes list "$ID" --all --limit 2; json "notes add from stdin; list --all pages" '.notes[0].body == "from stdin" and .notes[0].version == 1 and .next_cursor != null'
run --json notes list "$ID" --all --limit 2 --cursor "$(get .next_cursor)"; json "the next page" '.notes | length == 1 and .[0].resolved_at != null'
run --json notes add "$ID" "$(printf 'a\033[31mb')"; fails "the server refuses control characters" 1 '.error == "invalid_note"'

echo "-- scripts are off here"
printf '<h1>Tool</h1><p id=o>x</p><script>document.getElementById("o").textContent=1</script>\n' > tool.html
run --json publish tool.html --script-profile scripted; fails "asking for scripts" 1 '.error == "scripts_disabled" and .status == 409'
stop_server

# ===========================================================================
echo; echo "== phase 2: per-document origins, scripts on =="
start_server --var "APP_ORIGIN:$BASE" --var "CONTENT_ORIGIN:http://localhost:$PORT" --var ALLOW_DOCUMENT_SCRIPTS:true
run --json health; json "health" '.content_origin.mode == "multi" and .content_origin.document_scripts == true'
run --json publish tool.html --script-profile scripted --slug live-tool; TOOL="$(get .public_id)"
json "publish --script-profile scripted" '.script_profile == "scripted" and .visibility == "private"'
run --json list --script-profile scripted; json "list --script-profile scripted" ".documents | length == 1 and .[0].public_id == \"$TOOL\""
run --json read "$TOOL" --as html -o held.json; fails "HTML is withheld without the opt-in" 1 '.error == "cli_script_withheld"'
if [ ! -e held.json ]; then ok "…and nothing was written"; else bad "…and nothing was written"; fi
run --json read "$TOOL" --as html --accept-scripted; json "--accept-scripted" '.script_profile == "scripted" and (.content | contains("<script>"))'
run get live-tool --accept-scripted; out_has "get --accept-scripted" "<script>"
run read "$TOOL"; out_has "markdown shows the script as code" '```js'
run --json read "$TOOL" --as source; json "read --as source" '.script_profile == "scripted"'
sed 's/x</y</' tool.html > tool2.html
run --json update "$TOOL" tool2.html; json "update inherits scripted" '.version == 2 and .script_profile == "scripted"'
err_has "…and says so" "--script-profile static"
run --json edit "$TOOL" -f '>y<' -r '>z<' --script-profile static; json "edit --script-profile static" '.version == 3 and .script_profile == "static"'
run --json diff "$TOOL" --from 2 --to 3; json "diff across the profile change" '.from.script_profile == "scripted" and .to.script_profile == "static"'
run --json update "$TOOL" tool.html --script-profile scripted; json "back to scripted" '.version == 4 and .script_profile == "scripted"'
anon --json read "$BASE/d/$ID"; json "a public page still reads without a key" '.version == 3 and .version_kind == "published"'
anon --json read "$ID" --as html; exits "keyless HTML by id is a 404 with per-document origins" 66
stop_server

# ===========================================================================
echo; echo "== phase 3: the same corpus, scripts switched off =="
start_server
run --json read "$TOOL" --as html; fails "a stored scripted version is still withheld" 1 '.error == "cli_script_withheld"'
run --json read "$TOOL" --as html --accept-scripted; exits "it is still readable with the opt-in" 0
run --json read "$TOOL"; json "and as markdown" '.version == 4'
run --json update "$TOOL" tool2.html --script-profile scripted; fails "a new scripted write is refused" 1 '.error == "scripts_disabled"'
run --json update "$TOOL" tool2.html; json "an update that doesn't ask keeps the stored profile" '.version == 5 and .script_profile == "scripted"'

echo; echo "== $PASS passed, $FAIL failed =="
[ "$FAIL" = 0 ]
