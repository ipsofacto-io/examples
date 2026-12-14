#!/usr/bin/env bash
# Verifies the Terraform canonical decisions against compliant and violating plans.
# ipso must be on PATH.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# run_check <wanted exit> <plan> <expected substrings...>
run_check() {
  local want="$1" plan="$2" got=0 output
  shift 2
  output="$(ipso check plan "$plan" 2>&1)" || got=$?
  printf '%s\n' "$output"
  [ "$got" -eq "$want" ] || fail "${plan}: exit ${got}, want ${want}"
  local text
  for text in "$@"; do
    case "$output" in
      *"$text"*) ;;
      *) fail "${plan}: output does not contain \"${text}\"" ;;
    esac
  done
}

echo "== validate and compile decisions"
ipso check
ipso compile

echo "== compliant plan passes all three decisions"
run_check 0 plans/pass.json \
  "no-public-s3-acl: checks[0] (block): pass" \
  "postgres-only: checks[0] (block): pass" \
  "approved-terraform-modules: checks[0] (block): pass"

echo "== current plan matches compliant state on main"
run_check 0 plans/current.json \
  "no-public-s3-acl: checks[0] (block): pass" \
  "postgres-only: checks[0] (block): pass" \
  "approved-terraform-modules: checks[0] (block): pass"

echo "== violating plan fails all three decisions"
run_check 1 plans/fail.json \
  "no-public-s3-acl: checks[0] (block):" \
  "postgres-only: checks[0] (block):" \
  "approved-terraform-modules: checks[0] (block):"

echo "PASS: Terraform canonical decisions pass on compliant plans and block every violation"
