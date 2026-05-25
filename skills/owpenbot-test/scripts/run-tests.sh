#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${SKILL_DIR}/.env"
REPO_ROOT="$(cd "${SKILL_DIR}/../../.." && pwd)"

if [[ -f "${ENV_FILE}" ]]; then
  set -a
  # shellcheck disable=SC1090
  . "${ENV_FILE}"
  set +a
fi

require_var() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "Missing ${name}. Set it in ${ENV_FILE} or your environment." >&2
    exit 1
  fi
}

pick_latest_dir() {
  local dir="$1"
  local latest=""
  if [[ -d "${dir}" ]]; then
    latest=$(ls -td "${dir}"/* 2>/dev/null | head -n 1 || true)
  fi
  if [[ -n "${latest}" && -d "${latest}" ]]; then
    echo "${latest}"
    return 0
  fi
  return 1
}

if [[ -z "${OWPENBOT_DIR:-}" ]]; then
  if latest=$(pick_latest_dir "${REPO_ROOT}/_repos/owpenbot/_worktrees"); then
    OWPENBOT_DIR="${latest}"
  elif [[ -d "${REPO_ROOT}/_repos/owpenbot" ]]; then
    OWPENBOT_DIR="${REPO_ROOT}/_repos/owpenbot"
  fi
fi

if [[ -z "${UMBRALCOWORK_DIR:-}" ]]; then
  if latest=$(pick_latest_dir "${REPO_ROOT}/_repos/umbralcowork/_worktrees"); then
    UMBRALCOWORK_DIR="${latest}"
  elif [[ -d "${REPO_ROOT}/_repos/umbralcowork" ]]; then
    UMBRALCOWORK_DIR="${REPO_ROOT}/_repos/umbralcowork"
  fi
fi

require_var OWPENBOT_DIR
require_var UMBRALCOWORK_DIR
require_var OWPENBOT_TEST_TOKEN_ENV
require_var OWPENBOT_TEST_TOKEN_CLI

if [[ ! -d "${OWPENBOT_DIR}" ]]; then
  echo "OWPENBOT_DIR not found: ${OWPENBOT_DIR}" >&2
  exit 1
fi

if [[ ! -d "${UMBRALCOWORK_DIR}" ]]; then
  echo "UMBRALCOWORK_DIR not found: ${UMBRALCOWORK_DIR}" >&2
  exit 1
fi

echo "Running owpenbot tests..."
echo "Using owpenbot repo: ${OWPENBOT_DIR}"
pnpm -C "${OWPENBOT_DIR}" test:unit
pnpm -C "${OWPENBOT_DIR}" test:cli
pnpm -C "${OWPENBOT_DIR}" test:npx
pnpm -C "${OWPENBOT_DIR}" test:smoke

echo "Running umbralcwrk tests..."
echo "Using umbralcowork repo: ${UMBRALCOWORK_DIR}"
pnpm -C "${UMBRALCOWORK_DIR}" test:umbralcwrk
