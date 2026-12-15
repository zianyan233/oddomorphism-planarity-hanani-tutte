#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
echo '$ python3 -I verification/check.py'
python3 -I verification/check.py
echo 'exit: 0'
