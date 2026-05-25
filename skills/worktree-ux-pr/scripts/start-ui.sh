#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${REPO_ROOT:-/Users/benjaminshafii/umbralcowork-enterprise/_repos/umbralcowork}"
DEV_SERVER_PORT="${DEV_SERVER_PORT:-5173}"

cd "$REPO_ROOT"
if [[ ! -d "node_modules" ]]; then
  pnpm install
fi

pnpm --filter @different-ai/umbralcowork-ui dev --host 127.0.0.1 --port "$DEV_SERVER_PORT" \
  > /tmp/umbralcowork-dev-web.log 2>&1 &

echo "Vite dev server started on http://127.0.0.1:$DEV_SERVER_PORT"
