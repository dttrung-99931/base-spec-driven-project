#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

mkdir -p artifacts/proofs
LOG_FILE="artifacts/proofs/latest-verify.log"

INTEGRATION_FILE=""
DEVICE_ID=""
FAST=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --integration)
      INTEGRATION_FILE="${2:-}"
      shift 2
      ;;
    -d|--device)
      DEVICE_ID="${2:-}"
      shift 2
      ;;
    --fast)
      FAST=1
      shift
      ;;
    -h|--help)
      echo "Usage: bash scripts/verify.sh [--fast] [--integration <path>] [-d <device-id>]"
      echo "  --fast   analyze + check_specs only (skip flutter test)"
      exit 0
      ;;
    *)
      echo "Unknown arg: $1"
      exit 1
      ;;
  esac
done

run_gate() {
  echo "=== [verify.sh] Starting verification gate ==="

  echo "[1/3] flutter analyze (errors fatal; infos/warnings reported)"
  # Repo currently has legacy infos/warnings; fail only on analyzer errors.
  fvm flutter analyze --no-fatal-infos --no-fatal-warnings

  if [[ "$FAST" -eq 0 ]]; then
    echo "[2/3] flutter test"
    fvm flutter test
  else
    echo "[2/3] flutter test SKIPPED (--fast)"
  fi

  echo "[3/3] check_specs"
  python3 scripts/check_specs.py

  if [[ -n "$INTEGRATION_FILE" ]]; then
    if [[ -z "$DEVICE_ID" ]]; then
      echo "ERROR: --integration requires -d <device-id>"
      exit 1
    fi
    echo "[extra] integration_test: $INTEGRATION_FILE on $DEVICE_ID"
    fvm flutter test -d "$DEVICE_ID" "$INTEGRATION_FILE"
  fi

  echo "=== [verify.sh] ALL CHECKS PASSED ==="
  # Clear the stop-hook edit marker (scripts/hooks/verify_nudge.py). --fast skips tests, so it does not count.
  if [[ "$FAST" -eq 0 ]]; then rm -f artifacts/proofs/.verify-nudge-pending; fi
}

# Log while preserving the gate's exit code (pipefail is on).
run_gate 2>&1 | tee "$LOG_FILE"
exit "${PIPESTATUS[0]}"
