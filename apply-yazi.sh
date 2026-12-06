#!/usr/bin/env bash
# Adds ./yazi.nix to home/default.nix imports (safe to run twice).
set -euo pipefail
cd "$(dirname "$0")"
F=home/default.nix
[ -f home/yazi.nix ] || { echo "home/yazi.nix missing" >&2; exit 1; }
grep -q 'cli-tools\.nix' "$F" || { echo "cli-tools import not found in $F, stopping" >&2; exit 1; }
if grep -q 'yazi\.nix' "$F"; then echo "already imported"; else
  sed -i '/\.\/cli-tools\.nix/a\    ./yazi.nix' "$F"; echo "imports now:"; grep -n -E 'cli-tools|yazi' "$F"
fi
