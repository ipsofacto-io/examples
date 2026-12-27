#!/usr/bin/env bash
set -euo pipefail

python3 -m venv /opt/semgrep
/opt/semgrep/bin/pip install --require-hashes --no-deps -r /tmp/semgrep-requirements.txt
/opt/semgrep/bin/semgrep --version
