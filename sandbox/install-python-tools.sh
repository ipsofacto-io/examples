#!/usr/bin/env bash
set -euo pipefail

python3 -m venv /opt/importlinter
/opt/importlinter/bin/pip install --require-hashes --no-deps -r /tmp/importlinter-requirements.txt
# Keep the venv interpreter on PATH as `python`. A symlink in /usr/local/bin loses pyvenv.cfg.
/opt/importlinter/bin/python -c 'import importlinter, grimp; print(importlinter.__version__, grimp.__version__)'
