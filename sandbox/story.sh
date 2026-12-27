#!/usr/bin/env bash
# story            lists the stories of this sandbox
# story <number>   walks through one: it prints each step, runs it when you press Enter, and says what the result means
# story --check    runs every story and fails unless the exit code and the output are the ones the story shows
#
# A story is a Markdown file. A bash block holds the commands of a step, and "exit=1" after "bash" is the exit code of
# the last one when it isn't 0. The text block after it holds lines that the output must contain.
set -uo pipefail

dir="${IPSO_STORIES:-/opt/ipso-sandbox/stories}"
output="$(mktemp)"
trap 'rm -f "$output"' EXIT

title() { sed -n '1s/^# //p' "$1"; }

prose() {
  local width
  width="$(tput cols 2>/dev/null)" || width=80
  [ "$width" -le 100 ] || width=100
  [[ "$1" != '#'* ]] || tput bold 2>/dev/null
  sed -E 's/^#+ //; s/\*\*|`//g' <<<"$1" | fold -s -w "$width"
  [[ "$1" != '#'* ]] || tput sgr0 2>/dev/null
}

# Runs in this shell, not in a child, so that a cd or an export still holds in the next step.
run() {
  eval "$1" >"$output" 2>&1 </dev/null
}

walk() {
  local file="$1" check="$2" line block="" part="prose" want=0 got=0 answer
  while IFS= read -r line <&3 || [ -n "$line" ]; do
    case "${part}:${line}" in
      'prose:```bash'*)
        part=bash block="" want=0
        [[ "$line" != *exit=* ]] || want="${line##*exit=}"
        ;;
      'prose:```text') part=text ;;
      'bash:```')
        part=prose
        if [ "$check" = no ]; then
          block="${block%$'\n'}"
          printf '    %s\n' "${block//$'\n'/$'\n'    }"
          read -r -p $'\nPress Enter to run it, or q to stop. ' answer || return 0
          [ "$answer" != q ] || return 0
        fi
        run "$block"
        got=$?
        if [ "$check" = no ]; then
          echo
          if [ -s "$output" ]; then cat "$output"; else echo "(no output)"; fi
        fi
        if [ "$got" -ne "$want" ]; then
          echo "This isn't the result we expected: exit ${got}, not ${want}." >&2
          [ "$check" = no ] || { cat "$output" >&2; return 1; }
        fi
        ;;
      'text:```') part=prose ;;
      bash:*) block+="${line}"$'\n' ;;
      text:*)
        if [ "$check" = yes ] && ! grep -qF -- "$line" "$output"; then
          echo "The output has no line with: ${line}" >&2
          cat "$output" >&2
          return 1
        fi
        ;;
      *) [ "$check" = yes ] || prose "$line" ;;
    esac
  done 3<"$file"
  [ "$check" = yes ] || printf '\nYour copy of the project is in %s. To try your own commands: cd %s\n' "$PWD" "$PWD"
}

case "${1:-}" in
  '')
    echo "Pick a problem you recognize:"
    echo
    for file in "$dir"/*.md; do
      number="${file##*/}"
      printf '  story %s  %s\n' "${number%%-*}" "$(title "$file")"
    done
    ;;
  --check)
    failed=0
    for file in "$dir"/*.md; do
      if (walk "$file" yes); then echo "PASS: $(title "$file")"; else echo "FAIL: ${file##*/}" >&2; failed=1; fi
    done
    exit "$failed"
    ;;
  *)
    file="$(compgen -G "${dir}/${1}-*.md")" || { echo "There's no story ${1}. Run story to see the list." >&2; exit 1; }
    walk "$file" no
    ;;
esac
