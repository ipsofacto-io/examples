#!/usr/bin/env bash
set -euo pipefail

mkdir -p /opt/depcruise /opt/eslint
cp /tmp/depcruise/package.json /tmp/depcruise/package-lock.json /opt/depcruise/
cp /tmp/eslint/package.json /tmp/eslint/package-lock.json /opt/eslint/
(cd /opt/depcruise && npm ci --ignore-scripts)
(cd /opt/eslint && npm ci --ignore-scripts)
# ipso accepts eslint only as <dir>/node_modules/.bin/eslint, so PATH must name that directory.
ln -sf /opt/depcruise/node_modules/.bin/depcruise /usr/local/bin/depcruise
/opt/depcruise/node_modules/.bin/depcruise --version
/opt/eslint/node_modules/.bin/eslint --version
