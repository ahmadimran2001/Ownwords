#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if command -v python3 >/dev/null 2>&1; then
  exec python3 "$ROOT/scripts/install.py" "$@"
fi

if command -v python >/dev/null 2>&1; then
  exec python "$ROOT/scripts/install.py" "$@"
fi

echo "Python 3 is required for install.sh. Install Python, then run this script again."
exit 1
