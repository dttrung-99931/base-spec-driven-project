#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

mkdir -p artifacts/proofs
LOG_FILE="artifacts/proofs/latest-verify.log"

FAST=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --fast)
      FAST=1
      shift
      ;;
    -h|--help)
      echo "Usage: bash scripts/verify.sh [--fast]"
      echo "  default  pnpm turbo run lint typecheck test && pnpm contracts:lint && check_specs"
      echo "  --fast   lint + typecheck + check_specs (skip unit tests and contracts:lint)"
      echo "BE integration/e2e need Docker — run explicitly:"
      echo "  pnpm --filter @repo/<service> test:int"
      echo "  pnpm --filter @repo/<service> test:e2e"
      echo "FE feature-int / Playwright e2e — run explicitly:"
      echo "  pnpm --filter @repo/web test:int"
      echo "  pnpm --filter @repo/web test:e2e"
      exit 0
      ;;
    *)
      echo "Unknown arg: $1 (see --help)"
      exit 1
      ;;
  esac
done

run_gate() {
  echo "=== [verify.sh] Starting verification gate ==="

  if [[ "$FAST" -eq 1 ]]; then
    echo "[1/2] lint + typecheck (--fast)"
    pnpm turbo run lint typecheck
    echo "[2/2] check_specs"
  else
    echo "[1/3] lint + typecheck + unit tests"
    pnpm turbo run lint typecheck test
    echo "[2/3] contracts:lint"
    pnpm contracts:lint
    echo "[3/3] check_specs"
  fi
  python3 scripts/check_specs.py

  echo "=== [verify.sh] ALL CHECKS PASSED ==="
  # Clear the stop-hook edit marker (scripts/hooks/verify_nudge.py). --fast skips tests, so it does not count.
  if [[ "$FAST" -eq 0 ]]; then rm -f artifacts/proofs/.verify-nudge-pending; fi
}

# Log while preserving the gate's exit code (pipefail is on).
run_gate 2>&1 | tee "$LOG_FILE"
exit "${PIPESTATUS[0]}"
