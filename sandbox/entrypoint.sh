#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

cat <<'EOF'
Each story here is a problem that a team at an online shop runs into. You see who is involved, what goes wrong,
and what ipso does about it. You run the commands yourself, one step at a time.

EOF
story
cat <<'EOF'

Start with: story 1
Or use the shell as you like: the sample projects are under /work. Type exit to leave.
EOF
exec bash
