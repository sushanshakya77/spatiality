#!/bin/bash
# Packs build/Spatiality.app into build/Spatiality.dmg. Needs uv (brew install uv).
set -euo pipefail
cd "$(dirname "$0")/.."

[[ -d build/Spatiality.app ]] || { echo "Run scripts/build.sh first." >&2; exit 1; }
rm -f build/Spatiality.dmg
uvx --quiet dmgbuild@2.0.0 -s Resources/DiskImage/settings.py Spatiality build/Spatiality.dmg
echo "Packed build/Spatiality.dmg"
