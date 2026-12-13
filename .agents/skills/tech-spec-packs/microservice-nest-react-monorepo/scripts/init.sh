#!/usr/bin/env bash
# Project env bootstrap for agents/humans.
# Does not start Docker or run Prisma migrations (needs Docker / can be destructive).
# Follow-up after init (see ARCHITECTURE.md):
#   docker compose -f infra/docker-compose.yml up -d
#   pnpm turbo run build
#   pnpm --filter @repo/iam-service prisma:migrate
#   pnpm --filter @repo/merchant-service prisma:migrate
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "=== [init.sh] Checking project environment ==="

mkdir -p artifacts/proofs

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: node not found. Install Node.js >= 20 then re-run."
  exit 1
fi

NODE_MAJOR="$(node -p "process.versions.node.split('.')[0]")"
if [[ "$NODE_MAJOR" -lt 20 ]]; then
  echo "ERROR: Node.js >= 20 required (found $(node -v))."
  exit 1
fi

if ! command -v pnpm >/dev/null 2>&1; then
  echo "ERROR: pnpm not found. Enable via corepack (pnpm@9.15.0) or install pnpm 9.15.0."
  exit 1
fi

echo "[1/2] pnpm install"
pnpm install

copy_env_if_missing() {
  local example="$1"
  local target="$2"
  if [[ -f "$example" && ! -f "$target" ]]; then
    cp "$example" "$target"
    echo "  created $target from $(basename "$example")"
  elif [[ -f "$target" ]]; then
    echo "  keep existing $target"
  fi
}

echo "[2/2] copy missing .env from .env.example"
copy_env_if_missing "apps/iam-service/.env.example" "apps/iam-service/.env"
copy_env_if_missing "apps/merchant-service/.env.example" "apps/merchant-service/.env"
copy_env_if_missing "apps/gateway/.env.example" "apps/gateway/.env"
copy_env_if_missing "apps/web/.env.example" "apps/web/.env"
copy_env_if_missing ".env.example" ".env"

echo "=== [init.sh] Environment ready ==="
echo "Next (optional local run): docker compose -f infra/docker-compose.yml up -d"
echo "Then build, prisma:migrate, and pnpm --filter @repo/<app> dev — see ARCHITECTURE.md."
