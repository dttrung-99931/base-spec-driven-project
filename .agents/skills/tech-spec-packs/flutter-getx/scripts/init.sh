#!/usr/bin/env bash
# Project env bootstrap for agents/humans.
# Cursor Agent Shell: run unsandboxed — `required_permissions: ["all"]`.
# Flutter’s Dart VM aborts in the default sandbox (cpuinfo_macos / Abort trap 6).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "=== [init.sh] Checking project environment ==="

mkdir -p artifacts/proofs

if ! command -v fvm >/dev/null 2>&1; then
  echo "ERROR: fvm not found. Install from https://fvm.app then re-run."
  exit 1
fi

if [ ! -f ".fvmrc" ]; then
  echo "ERROR: .fvmrc missing."
  exit 1
fi

flutter_sandbox_hint() {
  echo "ERROR: fvm flutter failed (exit ${1:-$?})."
  echo "If the log shows Abort trap / cpuinfo_macos / unreachable code, the"
  echo "Cursor Agent Shell sandbox blocked the Dart VM."
  echo "Fix: re-run \`bash scripts/init.sh\` with Shell required_permissions: [\"all\"]."
  echo "Same rule for scripts/verify.sh and any fvm flutter … command."
}

# Catch sandbox Abort traps as a clear message (set -e alone is cryptic).
run_flutter() {
  set +e
  fvm flutter "$@"
  local ec=$?
  set -e
  if [ "$ec" -ne 0 ]; then
    flutter_sandbox_hint "$ec"
    exit "$ec"
  fi
}

echo "[1/2] Flutter via fvm ($(tr -d '\n' < .fvmrc | sed -n 's/.*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'))"
run_flutter --version

echo "[2/2] pub get"
run_flutter pub get

echo "=== [init.sh] Environment ready ==="
