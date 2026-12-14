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

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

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

echo "== violating plan fails all three decisions with specific violations"
run_check 1 plans/fail.json \
  "no-public-s3-acl: checks[0] (block): aws_s3_bucket.artifacts: aws_s3_bucket_acl.artifacts acl must not be public-read" \
  "postgres-only: checks[0] (block): aws_db_instance.orders: aws_db_instance.orders engine must be postgres" \
  "approved-terraform-modules: checks[0] (block): module.network: module.network uses unapproved module source \"github.com/untrusted-org/terraform-aws-vpc\""

echo "== path traversal and nested unapproved module calls are blocked"
cat > "${tmp}/nested-and-traversal.json" <<'EOF'
{
  "format_version": "1.2",
  "configuration": {
    "root_module": {
      "module_calls": {
        "escaped": {
          "source": "./modules/../../untrusted-org/vpc"
        },
        "wrapper": {
          "source": "./modules/wrapper",
          "module": {
            "module_calls": {
              "child_untrusted": {
                "source": "github.com/untrusted-org/child-module"
              }
            }
          }
        }
      }
    }
  },
  "resource_changes": []
}
EOF
run_check 1 "${tmp}/nested-and-traversal.json" \
  "approved-terraform-modules: checks[0] (block): module.escaped: module.escaped uses unapproved module source \"./modules/../../untrusted-org/vpc\"" \
  "approved-terraform-modules: checks[0] (block): module.child_untrusted: module.child_untrusted uses unapproved module source \"github.com/untrusted-org/child-module\""

echo "PASS: Terraform canonical decisions pass on compliant plans and block every violation"
