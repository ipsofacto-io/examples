#!/usr/bin/env bash
set -euo pipefail

mkdir -p /opt/archunit-jars
while read -r name sum url; do
  case "$name" in
    "" | \#*) continue ;;
  esac
  curl -fsSL -o "/opt/archunit-jars/${name}" "$url"
  echo "${sum}  /opt/archunit-jars/${name}" | sha256sum -c -
done < /tmp/jars.lock
