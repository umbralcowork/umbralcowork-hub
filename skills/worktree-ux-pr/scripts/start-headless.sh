#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${REPO_ROOT:-/Users/benjaminshafii/umbralcowork-enterprise/_repos/umbralcowork}"
WORKSPACE_PATH="${UMBRALCOWORK_HEADLESS_WORKSPACE:-/tmp/umbralcowork-headless-test}"

cd "$REPO_ROOT"

pnpm --filter umbralcowork-server build:bin

pnpm --filter umbralcwrk dev -- start \
  --workspace "$WORKSPACE_PATH" \
  --allow-external \
  --umbralcowork-server-bin "$REPO_ROOT/packages/server/dist/bin/umbralcowork-server" \
  --no-owpenbot \
  > /tmp/umbralcwrk-headless.log 2>&1 &

echo "Headless UmbralCowork started. Logs: /tmp/umbralcwrk-headless.log"
