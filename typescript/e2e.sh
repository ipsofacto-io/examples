#!/usr/bin/env bash
# Verifies the TypeScript canonical decisions against compliant sources and violating copies.
# ipso, dependency-cruiser, semgrep, and eslint must be on PATH at the releases ipso pins.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# run_check <wanted exit> <expected substring> <cmd...>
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

echo "== compliant services pass all three checks"
run_check 0 "service-import-boundaries: checks[0] (block): pass" ipso check depcruise services
run_check 0 "no-eval: checks[0] (block): pass" ipso check semgrep services
run_check 0 "no-floating-promises: checks[0] (block): pass" ipso check eslint services

echo "== violating copy fails all three checks"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R .ipso docs rules tsconfig.json services "$tmp/"

cat > "${tmp}/services/orders/index.ts" <<'EOF'
import { chargeOrder } from "../billing/index";
import { recordEntry } from "../billing/internal/ledger";
import { calculateTotalCents } from "./internal/pricing";

export async function placeOrder(orderId: string, unitCents: number, quantity: number, formula: string): Promise<number> {
  const adjusted = Number(eval(formula));
  const totalCents = calculateTotalCents(unitCents, quantity) + adjusted;
  recordEntry({ orderId, amountCents: totalCents });
  chargeOrder(orderId, totalCents);
  return totalCents;
}
EOF

(
  cd "$tmp"
  ipso compile
  run_check 1 "service-import-boundaries: checks[0] (block):" ipso check depcruise services
  run_check 1 "no-eval: checks[0] (block):" ipso check semgrep services
  run_check 1 "no-floating-promises: checks[0] (block):" ipso check eslint services
)

echo "PASS: TypeScript canonical decisions pass on compliant code and block every violation"
