#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
# SPDX-License-Identifier: Apache-2.0
#
# Real-browser checks for the document viewer (test/browser/): starts a hermetic
# local Worker in each mode, drives Chromium against it, stops what it started,
# and exits non-zero if any check fails.
#
#   npm run test:browser
#   ONLY=bridge SHOTS_DIR=/tmp/shots PORT=8805 bash scripts/run-browser-checks.sh
#
# OPTIONAL by design: Playwright is not a dependency of this repository. Without
# it this prints SKIP and exits 0 (REQUIRE_BROWSER=1 makes that a failure). Any
# Playwright that `require("playwright")` finds will do; NODE_PATH is honoured.
# Not part of `npm test` or scripts/run-e2e.sh.
#
# Environment: PORT (default 8790), CANARY_PORT (PORT+10), MODES (default all
# three), ONLY (regex of suite names), SHOTS_DIR (save screenshots there).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if ! node -e 'require("playwright")' 2>/dev/null; then
  echo "SKIP: Playwright is not installed; the browser checks did not run."
  [ "${REQUIRE_BROWSER:-0}" = "1" ] && exit 1
  exit 0
fi

export PORT="${PORT:-8790}"
export CANARY_PORT="${CANARY_PORT:-$((PORT + 10))}"
# A fixed inspector port collides when another dev server is already running.
INSPECTOR_PORT="${INSPECTOR_PORT:-$((PORT + 442))}"
MODES="${MODES:-scripts content-origin single-domain}"
STATE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/slopcafe-browser-XXXXXX")"
export STATE_DIR
LOG="$STATE_DIR/wrangler.log"
WRANGLER_PID=""
MADE_DEV_VARS=0
MADE_WRANGLER_TOML=0
if [ -x node_modules/.bin/wrangler ]; then WRANGLER=(node_modules/.bin/wrangler); else WRANGLER=(npx wrangler); fi

# Kill the whole process tree, then wait for the port: see scripts/run-e2e.sh.
stop_worker() {
  [ -n "$WRANGLER_PID" ] || return 0
  local pids="$WRANGLER_PID" frontier="$WRANGLER_PID" next p c i
  while [ -n "$frontier" ]; do
    next=""
    for p in $frontier; do for c in $(pgrep -P "$p" 2>/dev/null || true); do next="$next $c"; done; done
    pids="$pids$next"
    frontier="$next"
  done
  # shellcheck disable=SC2086 -- a list of PIDs
  kill $pids 2>/dev/null || true
  wait "$WRANGLER_PID" 2>/dev/null || true
  WRANGLER_PID=""
  for i in $(seq 1 40); do
    curl -sk -o /dev/null "https://127.0.0.1:$PORT/healthz" 2>/dev/null || return 0
    sleep 0.5
  done
  echo "FATAL: port $PORT still answers after stopping wrangler dev"
  return 1
}

cleanup() {
  local code=$?
  stop_worker || true
  if [ "$code" -ne 0 ] && [ -f "$LOG" ]; then echo "== wrangler dev log (tail) =="; tail -40 "$LOG"; fi
  [ "$MADE_DEV_VARS" = "1" ] && rm -f .dev.vars
  [ "$MADE_WRANGLER_TOML" = "1" ] && rm -f wrangler.toml
  rm -rf "$STATE_DIR"
  exit "$code"
}
trap cleanup EXIT INT TERM

if [ ! -f .dev.vars ]; then
  MADE_DEV_VARS=1
  printf 'HMAC_PEPPER="%s"\nOPERATOR_TOKEN="%s"\n' \
    "browser-checks-pepper-0123456789abcdef0123456789" "browser-checks-operator-0123456789abcdef0123456789" > .dev.vars
fi
if [ ! -f wrangler.toml ]; then
  MADE_WRANGLER_TOML=1
  sed -e 's/<YOUR_CLOUDFLARE_ACCOUNT_ID>/ci-account/' -e 's/<YOUR_D1_DATABASE_ID>/ci-db/' \
      -e 's/<YOUR_OAUTH_KV_NAMESPACE_ID>/ci-kv/' -e '/^\[ai\]/,/^binding = "AI"/ s/^/# /' \
      wrangler.toml.example > wrangler.toml
fi
OPERATOR_TOKEN="$(grep -E '^OPERATOR_TOKEN=' .dev.vars | cut -d= -f2- | tr -d '"'"'"'')"
export OPERATOR_TOKEN

echo "== applying migrations to a throwaway database =="
"${WRANGLER[@]}" d1 migrations apply META --local --persist-to "$STATE_DIR/db" > "$LOG" 2>&1

# The scripted fixtures can only be written where scripts are on; the other modes
# then read the same stored versions. So that mode always goes first.
case "$MODES" in scripts*) ;; *) MODES="scripts $MODES" ;; esac

LABEL_KEY="$(node -e 'process.stdout.write(require("node:crypto").randomBytes(36).toString("base64url"))')"
FAILED=""
for MODE in $MODES; do
  VARS=()
  if [ "$MODE" != "single-domain" ]; then
    VARS+=(--var APP_ORIGIN:https://slopcafe.example --var CONTENT_ORIGIN:https://slopcafe-docs.example --var "ORIGIN_LABEL_KEY:$LABEL_KEY")
  fi
  [ "$MODE" = "scripts" ] && VARS+=(--var ALLOW_DOCUMENT_SCRIPTS:true)
  echo
  echo "== starting the Worker: $MODE =="
  "${WRANGLER[@]}" dev --port "$PORT" --inspector-port "$INSPECTOR_PORT" --local-protocol https --persist-to "$STATE_DIR/db" ${VARS[@]+"${VARS[@]}"} > "$LOG" 2>&1 &
  WRANGLER_PID=$!
  READY=0
  for _ in $(seq 1 60); do
    if curl -sfk -H 'Host: slopcafe.example' -o /dev/null "https://127.0.0.1:$PORT/healthz" 2>/dev/null; then READY=1; break; fi
    kill -0 "$WRANGLER_PID" 2>/dev/null || break
    sleep 1
  done
  [ "$READY" = "1" ] || { echo "FATAL: wrangler dev did not become ready ($MODE)"; exit 1; }
  # -k: a wedged browser makes Node sit on SIGTERM.
  timeout -k 10 900 node test/browser/main.mjs "$MODE" || FAILED="$FAILED $MODE"
  stop_worker
done

echo
if [ -n "$FAILED" ]; then echo "BROWSER CHECKS FAILED:$FAILED"; exit 1; fi
echo "ALL BROWSER CHECKS PASSED ($MODES)"
