#!/usr/bin/env bash
# Starts one local sandbox family, or the interactive Atlantis stack.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
family="${1:-core}"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

compose() {
  if docker compose version >/dev/null 2>&1; then
    docker compose "$@"
  elif podman compose version >/dev/null 2>&1; then
    podman compose "$@"
  else
    fail "need docker compose or podman compose"
  fi
}

case "$family" in
  core | typescript | jvm | python | iac)
    cd "$root"
    compose -f sandbox/compose.yaml --profile "$family" run --rm "$family"
    ;;
  atlantis)
    bash "${root}/sandbox/atlantis-up.sh"
    ;;
  *)
    fail "usage: sandbox/launch.sh core|typescript|jvm|python|iac|atlantis"
    ;;
esac
