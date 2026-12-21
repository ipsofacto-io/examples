#!/usr/bin/env bash
# Verifies offline agent guardrails: rules files, hook events, and a stdio MCP session.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

echo "== validate, compile, and check generated rules"
ipso check
ipso compile
ipso rules generate
ipso rules check

echo "== hook simulator denies a float64 write"
bash hook-sim.sh

echo "== MCP client lists the decision and evaluates a violating diff"
python3 mcp-demo.py

echo "PASS: rules, hook events, and MCP tools stayed offline and enforced money-is-int64"
