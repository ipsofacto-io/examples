#!/usr/bin/env bash
# Feeds documented hook events to ipso hook. No coding-agent session starts.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

root="$(pwd)"
deny_content='package pay
var amount float64
'
allow_content='package pay
var amount int64
'

echo "== a float64 write is denied"
out="$(printf '%s' "{\"hook_event_name\":\"PreToolUse\",\"cwd\":\"${root}\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"services/pay.go\",\"content\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$deny_content")}}" | ipso hook claude-code PreToolUse)"
printf '%s\n' "$out"
case "$out" in
  *'"permissionDecision":"deny"'*) ;;
  *) fail "claude-code did not deny the float64 write" ;;
esac

echo "== an int64 write is not denied"
out="$(printf '%s' "{\"hook_event_name\":\"PreToolUse\",\"cwd\":\"${root}\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"services/pay.go\",\"content\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$allow_content")}}" | ipso hook claude-code PreToolUse)"
printf '%s\n' "$out"
case "$out" in
  *deny*) fail "claude-code denied a compliant write" ;;
esac

echo "== cursor sees the same deny"
out="$(printf '%s' "{\"hook_event_name\":\"preToolUse\",\"cwd\":\"${root}\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"services/pay.go\",\"contents\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$deny_content")}}" | ipso hook cursor preToolUse)"
printf '%s\n' "$out"
case "$out" in
  *'"permission":"deny"'*) ;;
  *) fail "cursor did not deny the float64 write" ;;
esac

echo "== codex sees the same deny"
patch=$'*** Begin Patch\n*** Update File: services/pay.go\n@@\n package pay\n \n-var amount int64\n+var amount float64\n*** End Patch'
out="$(printf '%s' "{\"hook_event_name\":\"PreToolUse\",\"cwd\":\"${root}\",\"tool_name\":\"apply_patch\",\"tool_input\":{\"command\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$patch")}}" | ipso hook codex PreToolUse)"
printf '%s\n' "$out"
case "$out" in
  *'"permissionDecision":"deny"'*) ;;
  *) fail "codex did not deny the float64 write" ;;
esac

echo "== copilot sees the same deny"
args="$(python3 -c 'import json,sys; print(json.dumps({"path":"services/pay.go","file_text":sys.argv[1]}))' "$deny_content")"
out="$(printf '%s' "{\"cwd\":\"${root}\",\"toolName\":\"create\",\"toolArgs\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$args")}" | ipso hook copilot preToolUse)"
printf '%s\n' "$out"
case "$out" in
  *'"permissionDecision":"deny"'*) ;;
  *) fail "copilot did not deny the float64 write" ;;
esac

echo "== kiro refuses the float64 write"
set +e
out="$(printf '%s' "{\"hook_event_name\":\"PreToolUse\",\"cwd\":\"${root}\",\"tool_name\":\"fs_write\",\"tool_input\":{\"command\":\"create\",\"path\":\"services/pay.go\",\"file_text\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$deny_content")}}" | ipso hook kiro PreToolUse 2>&1)"
code=$?
set -e
printf '%s\n' "$out"
[ "$code" -eq 2 ] || fail "kiro exit ${code}, want 2"
case "$out" in
  *float*|*money*) ;;
  *) fail "kiro did not report the violation" ;;
esac
