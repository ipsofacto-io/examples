#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

guide="/opt/ipso-sandbox/guide.md"
if [ -f "$guide" ]; then
  cat "$guide"
  printf '\n'
fi
echo "Free shell. The sample trees are under /work. Type exit to leave."
exec bash
