#!/usr/bin/env bash
# Verifies baselines, signed bundles, and offline evidence gates.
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

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp" .ipso/baseline.json bundle' EXIT

echo "== validate and compile decisions"
ipso check
ipso compile

echo "== a compliant plan passes and a public ACL fails"
run_check 0 "no-public-s3-acl: checks[0] (block): pass" ipso check plan plans/pass.json
run_check 1 "acl must not be public-read" ipso check plan plans/fail.json

echo "== a baseline absorbs the existing public ACL"
ipso baseline create plan plans/fail.json
ipso compile
run_check 0 "waived (baseline:" ipso check plan plans/fail.json
ipso baseline export 01MACW3J910JTEPHZK542WJKKK > "${tmp}/baseline-export.json"
grep -q . "${tmp}/baseline-export.json"

echo "== a signed bundle verifies and still evaluates the plan"
ipso bundle pack --layout bundle
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "${tmp}/private.pem"
openssl pkey -in "${tmp}/private.pem" -pubout -out "${tmp}/public.pem"
digest="$(ipso bundle sign --layout bundle --key "${tmp}/private.pem")"
ipso bundle verify --layout bundle --digest "$digest" --key "${tmp}/public.pem"
run_check 0 "no-public-s3-acl: checks[0] (block): pass" \
  ipso check plan plans/pass.json --bundle bundle --digest "$digest" --key "${tmp}/public.pem"

echo "== evidence gates pass, fail, and fail closed"
sha=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
run_check 0 "ci-job-bound: checks[0] (block): pass" ipso check ci evidence/ci-pass.json --sha "$sha"
run_check 1 "ci-job-bound: checks[0] (block):" ipso check ci evidence/ci-fail.json --sha "$sha"
run_check 1 "ci-job-bound: checks[0] (block):" ipso check ci evidence/ci-missing.json --sha "$sha"
run_check 0 "ssh-not-open: checks[0] (block): pass" ipso check checkov evidence/checkov-pass.json
run_check 1 "ssh-not-open: checks[0] (block):" ipso check checkov evidence/checkov-fail.json
run_check 0 "lodash-advisory-closed: checks[0] (block): pass" ipso check snyk evidence/snyk-pass.json
run_check 1 "lodash-advisory-closed: checks[0] (block):" ipso check snyk evidence/snyk-fail.json
run_check 1 "lodash-advisory-closed: checks[0]" ipso check snyk evidence/snyk-failed.json
run_check 0 "wiz-control-closed: checks[0] (block): pass" ipso check wiz evidence/wiz-pass.json
run_check 1 "wiz-control-closed: checks[0] (block):" ipso check wiz evidence/wiz-fail.json
run_check 0 "sonar-rule-closed: checks[0] (block): pass" ipso check sonarqube evidence/sonarqube-pass.json
run_check 1 "sonar-rule-closed: checks[0] (block):" ipso check sonarqube evidence/sonarqube-fail.json
run_check 0 "dependabot-alert-closed: checks[0] (block): pass" ipso check dependabot evidence/dependabot-pass.json
run_check 1 "dependabot-alert-closed: checks[0] (block):" ipso check dependabot evidence/dependabot-fail.json

echo "PASS: baseline, signed bundle, and evidence gates held on local fixtures"
