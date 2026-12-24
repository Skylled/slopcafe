#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# Orchestrates running the end-to-end test suite (test/e2e/*.sh) against a
# running local Worker dev server. Usable both locally and in CI.
#
# SAFETY: If .dev.vars or wrangler.toml already exist (as in local development),
# they are NEVER overwritten or modified. Temporary files are synthesized only
# when missing (such as on fresh checkouts or in CI runners) and are cleaned
# up automatically on exit.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

CLEANUP_DEV_VARS=0
CLEANUP_WRANGLER_TOML=0
CLEANUP_PERSIST=0
WRANGLER_PID=""
WRANGLER_LOG="/tmp/slopcafe-e2e-wrangler-$$.log"
PORT="${PORT:-8787}"
export PORT
# wrangler's devtools inspector defaults to 9229 for every instance, so two runs
# on one machine collide there even on different PORTs. Derive it from PORT
# (8787 → 9229, the usual default) unless the caller pins one.
INSPECTOR_PORT="${INSPECTOR_PORT:-$((PORT + 442))}"

# Every run gets its OWN local D1/R2/KV state. The suites assert on absolute
# corpus facts ("no scripted document exists yet"), so a second run against the
# state a first run left behind fails for reasons that have nothing to do with
# the code under test — and a run against the developer's everyday
# `.wrangler/state` would fill it with test documents. E2E_PERSIST_TO is read
# by the suites' own `wrangler d1 execute` helpers, so they look at the same
# database the dev server writes. Set it yourself to keep the state afterwards.
if [ -z "${E2E_PERSIST_TO:-}" ]; then
  E2E_PERSIST_TO="$(mktemp -d "${TMPDIR:-/tmp}/slopcafe-e2e-state-XXXXXX")"
  CLEANUP_PERSIST=1
fi
export E2E_PERSIST_TO

# Launch the project's own wrangler binary directly when it is installed. A
# wrapper in between (`npx`) is one more process that has to forward the stop
# signal, and npm >= 11's does not.
if [ -x "$REPO_ROOT/node_modules/.bin/wrangler" ]; then
  WRANGLER=("$REPO_ROOT/node_modules/.bin/wrangler")
else
  WRANGLER=(npx wrangler)
fi

# Stop the dev server AND everything it spawned, then wait for the port to go
# quiet. Killing only the launcher PID is not enough when it does not forward
# the signal: the real server is orphaned and keeps the port, so the next
# phase's readiness probe is answered by the OLD process in the OLD mode (the
# multi-origin suite then fails its "mode = multi" check, or worse, passes
# vacuously against the wrong server).
stop_wrangler() {
  [ -n "$WRANGLER_PID" ] || return 0
  local pids="$WRANGLER_PID" frontier="$WRANGLER_PID" next p c
  while [ -n "$frontier" ]; do
    next=""
    for p in $frontier; do
      for c in $(pgrep -P "$p" 2>/dev/null || true); do next="$next $c"; done
    done
    pids="$pids$next"
    frontier="$next"
  done
  # shellcheck disable=SC2086 -- deliberate word splitting: a list of PIDs
  kill $pids 2>/dev/null || true
  wait "$WRANGLER_PID" 2>/dev/null || true
  WRANGLER_PID=""
  local i
  for i in $(seq 1 40); do
    if ! curl -s -o /dev/null "http://127.0.0.1:$PORT/healthz" 2>/dev/null \
      && ! curl -s -o /dev/null "http://localhost:$PORT/healthz" 2>/dev/null; then
      return 0
    fi
    sleep 0.5
  done
  echo "FATAL: port $PORT still answers after stopping wrangler dev"
  return 1
}

cleanup() {
  local exit_code=$?
  if [ -n "$WRANGLER_PID" ]; then
    echo "== stopping wrangler dev (pid $WRANGLER_PID) =="
    stop_wrangler || true
  fi
  if [ "$CLEANUP_DEV_VARS" = "1" ] && [ -f .dev.vars ]; then
    echo "== removing synthesized .dev.vars =="
    rm -f .dev.vars
  fi
  if [ "$CLEANUP_WRANGLER_TOML" = "1" ] && [ -f wrangler.toml ]; then
    echo "== removing synthesized wrangler.toml =="
    rm -f wrangler.toml
  fi
  if [ "$exit_code" -ne 0 ] && [ -f "$WRANGLER_LOG" ]; then
    echo "== wrangler dev log on failure ($WRANGLER_LOG) =="
    cat "$WRANGLER_LOG"
  fi
  rm -f "$WRANGLER_LOG"
  if [ "$CLEANUP_PERSIST" = "1" ]; then
    rm -rf "$E2E_PERSIST_TO"
  fi
  exit "$exit_code"
}
trap cleanup EXIT INT TERM

# 1. Synthesize .dev.vars only if missing (e.g. CI or fresh checkout)
if [ ! -f .dev.vars ]; then
  echo "== synthesizing temporary .dev.vars for testing =="
  cat << 'EOF' > .dev.vars
HMAC_PEPPER="ci-test-pepper-0123456789abcdef0123456789abcdef"
OPERATOR_TOKEN="ci-test-operator-token-0123456789abcdef0123456789abcdef"
EOF
  CLEANUP_DEV_VARS=1
fi

# 2. Synthesize wrangler.toml only if missing (e.g. CI or fresh checkout)
if [ ! -f wrangler.toml ]; then
  echo "== synthesizing temporary wrangler.toml for testing =="
  # Substitute placeholders, and comment out [ai] so wrangler dev does not
  # attempt a remote Cloudflare connection in unauthenticated environments.
  sed -e 's/<YOUR_CLOUDFLARE_ACCOUNT_ID>/ci-account/' \
      -e 's/<YOUR_D1_DATABASE_ID>/ci-db/' \
      -e 's/<YOUR_OAUTH_KV_NAMESPACE_ID>/ci-kv/' \
      wrangler.toml.example > wrangler.toml
  sed -i.bak -e '/^\[ai\]/,/^binding = "AI"/ s/^/# /' wrangler.toml
  rm -f wrangler.toml.bak
  CLEANUP_WRANGLER_TOML=1
fi

# 3. Apply local D1 database migrations
echo "== applying local D1 migrations =="
"${WRANGLER[@]}" d1 migrations apply META --local --persist-to "$E2E_PERSIST_TO"

# 4. Start wrangler dev in the background
echo "== starting wrangler dev on port $PORT =="
"${WRANGLER[@]}" dev --port "$PORT" --inspector-port "$INSPECTOR_PORT" --persist-to "$E2E_PERSIST_TO" --var CORS_ALLOWED_ORIGINS:https://app.example > "$WRANGLER_LOG" 2>&1 &
WRANGLER_PID=$!

# 5. Wait for the server to be ready
echo "== waiting for http://localhost:$PORT/healthz =="
READY=0
for i in $(seq 1 30); do
  if curl -s "http://localhost:$PORT/healthz" >/dev/null 2>&1; then
    READY=1
    break
  fi
  if ! kill -0 "$WRANGLER_PID" 2>/dev/null; then
    echo "FATAL: wrangler dev process exited unexpectedly before becoming ready"
    exit 1
  fi
  sleep 1
done

if [ "$READY" -ne 1 ]; then
  echo "FATAL: timed out waiting for wrangler dev to become healthy"
  exit 1
fi
echo "== wrangler dev is ready =="

# 6. Execute all E2E test suites in order
SCRIPTS=(
  test/e2e/published-version.sh
  test/e2e/markdown-twin.sh
  test/e2e/anonymous-surface.sh
  test/e2e/no-op-collapse.sh
  test/e2e/large-document.sh
  test/e2e/math.sh
  test/e2e/mcp-apps.sh
  test/e2e/mcp-toolset.sh
  test/e2e/cors.sh
  test/e2e/curation-and-detail.sh
  test/e2e/diff.sh
  test/e2e/backup-restore.sh
  test/e2e/script-profile.sh
  test/e2e/scripted-docs.sh
  test/e2e/scripted-agents.sh
  test/e2e/audit.sh
  test/e2e/notes.sh
  test/e2e/refusals.sh
  test/e2e/oauth.sh
)

for S in "${SCRIPTS[@]}"; do
  echo
  echo "================================================================================"
  echo "== RUNNING: $S =="
  echo "================================================================================"
  bash "$S"
done

# 7. Phase 2 — per-document content origins (QL-871). Every suite above ran in
# single-domain mode, which is itself the proof that CONTENT_ORIGIN unset
# changes nothing. Now restart the SAME dev server in multi-origin mode (the
# loopback dev pair from the design note) and run the content-domain suite.
# The label key is random per run; the script recomputes labels from it.
echo
echo "== restarting wrangler dev in multi-origin mode (QL-871) =="
stop_wrangler
E2E_ORIGIN_LABEL_KEY="$(node -e 'process.stdout.write(require("node:crypto").randomBytes(36).toString("base64url"))')"
export E2E_ORIGIN_LABEL_KEY
"${WRANGLER[@]}" dev --port "$PORT" --inspector-port "$INSPECTOR_PORT" --persist-to "$E2E_PERSIST_TO" \
  --var "APP_ORIGIN:http://127.0.0.1:$PORT" \
  --var "CONTENT_ORIGIN:http://localhost:$PORT" \
  --var "ORIGIN_LABEL_KEY:$E2E_ORIGIN_LABEL_KEY" > "$WRANGLER_LOG" 2>&1 &
WRANGLER_PID=$!
READY=0
for i in $(seq 1 30); do
  if curl -s "http://127.0.0.1:$PORT/healthz" >/dev/null 2>&1; then READY=1; break; fi
  if ! kill -0 "$WRANGLER_PID" 2>/dev/null; then
    echo "FATAL: multi-origin wrangler dev exited unexpectedly"; exit 1
  fi
  sleep 1
done
[ "$READY" -eq 1 ] || { echo "FATAL: timed out waiting for multi-origin wrangler dev"; exit 1; }

echo
echo "================================================================================"
echo "== RUNNING: test/e2e/content-domain.sh (multi-origin) =="
echo "================================================================================"
PORT="$PORT" bash test/e2e/content-domain.sh
echo
echo "== RUNNING: test/e2e/markdown-twin.sh (multi-origin) =="
PORT="$PORT" bash test/e2e/markdown-twin.sh
echo
echo "== RUNNING: test/e2e/anonymous-surface.sh (multi-origin) =="
PORT="$PORT" bash test/e2e/anonymous-surface.sh
echo
echo "== RUNNING: test/e2e/scripted-docs.sh (multi-origin, scripts OFF) =="
PORT="$PORT" bash test/e2e/scripted-docs.sh
echo "== RUNNING: test/e2e/scripted-agents.sh (multi-origin, scripts OFF) =="
PORT="$PORT" bash test/e2e/scripted-agents.sh

# 8. Phase 3 — scripted documents (QL-871 PR 4a). Same multi-origin pair plus
# ALLOW_DOCUMENT_SCRIPTS=true (rung 3). content-domain.sh runs again first: its
# static documents must be untouched by the third rung.
echo
echo "== restarting wrangler dev at rung 3 (ALLOW_DOCUMENT_SCRIPTS=true) =="
stop_wrangler
"${WRANGLER[@]}" dev --port "$PORT" --inspector-port "$INSPECTOR_PORT" --persist-to "$E2E_PERSIST_TO" \
  --var "APP_ORIGIN:http://127.0.0.1:$PORT" \
  --var "CONTENT_ORIGIN:http://localhost:$PORT" \
  --var "ORIGIN_LABEL_KEY:$E2E_ORIGIN_LABEL_KEY" \
  --var "ALLOW_DOCUMENT_SCRIPTS:true" > "$WRANGLER_LOG" 2>&1 &
WRANGLER_PID=$!
READY=0
for i in $(seq 1 30); do
  if curl -s "http://127.0.0.1:$PORT/healthz" >/dev/null 2>&1; then READY=1; break; fi
  if ! kill -0 "$WRANGLER_PID" 2>/dev/null; then
    echo "FATAL: rung-3 wrangler dev exited unexpectedly"; exit 1
  fi
  sleep 1
done
[ "$READY" -eq 1 ] || { echo "FATAL: timed out waiting for rung-3 wrangler dev"; exit 1; }
echo
echo "================================================================================"
echo "== RUNNING: test/e2e/content-domain.sh + scripted-docs.sh + scripted-agents.sh + diff.sh + anonymous-surface.sh + refusals.sh (rung 3) =="
echo "================================================================================"
PORT="$PORT" bash test/e2e/content-domain.sh
PORT="$PORT" bash test/e2e/scripted-docs.sh
PORT="$PORT" bash test/e2e/scripted-agents.sh
# Again with scripts on: the review page's scripted-version checks need rung 3.
PORT="$PORT" bash test/e2e/diff.sh
PORT="$PORT" bash test/e2e/anonymous-surface.sh
PORT="$PORT" bash test/e2e/refusals.sh

echo
echo "================================================================================"
echo "== ALL E2E SUITES PASSED =="
echo "================================================================================"
