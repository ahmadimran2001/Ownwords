#!/usr/bin/env bash
set -euo pipefail

TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

echo "ownwords uninstaller"
echo "Downloading the uninstaller..."

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "https://github.com/ahmadimran2001/Ownwords/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP"
elif command -v wget >/dev/null 2>&1; then
  wget -qO- "https://github.com/ahmadimran2001/Ownwords/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP"
else
  echo "curl or wget is required."
  exit 1
fi

ROOT="$(find "$TMP" -maxdepth 1 -type d -name 'Ownwords-*' | head -n 1)"
if [[ -z "${ROOT}" ]]; then
  echo "The downloaded package did not contain the Ownwords folder."
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  python3 "$ROOT/scripts/install.py" --uninstall
elif command -v python >/dev/null 2>&1; then
  python "$ROOT/scripts/install.py" --uninstall
else
  echo "Python 3 is required."
  exit 1
fi
