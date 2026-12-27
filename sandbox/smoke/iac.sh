#!/usr/bin/env bash
set -euo pipefail

# Before the scripts below, which write into the sample projects that the stories copy.
story --check

bash /work/adapters/e2e.sh
