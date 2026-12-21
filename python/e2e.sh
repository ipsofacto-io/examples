#!/usr/bin/env bash
# Verifies the Python canonical decisions against compliant sources and violating copies.
# ipso, import-linter, grimp, and semgrep must be on PATH at the releases ipso pins.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

run_check() {
  local want="$1" text="$2" got=0 output
  shift 2
  output="$("$@" 2>&1)" || got=$?
  printf '%s\n' "$output"
  [ "$got" -eq "$want" ] || fail "$*: exit ${got}, want ${want}"
  case "$output" in
    *"$text"*) ;;
    *) fail "$*: output does not contain \"${text}\"" ;;
  esac
}

echo "== validate and compile decisions"
ipso check
ipso compile

echo "== compliant shop packages pass both checks"
run_check 0 "shop-import-boundaries: checks[0] (block): pass" ipso check importlinter .
run_check 0 "no-pickle: checks[0] (block): pass" ipso check semgrep shop

echo "== violating copy fails both checks"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R .ipso docs shop .importlinter "$tmp/"
printf 'from shop.infra import connect\n' >> "${tmp}/shop/domain/__init__.py"
printf 'import pickle\n\ndef load(blob):\n    return pickle.loads(blob)\n' > "${tmp}/shop/infra/cache.py"
(
  cd "$tmp"
  ipso compile
  run_check 1 "shop-import-boundaries: checks[0] (block):" ipso check importlinter .
  run_check 1 "no-pickle: checks[0] (block):" ipso check semgrep shop
)

echo "PASS: Python import boundaries and the pickle ban hold on the sample and fail on a violating copy"
