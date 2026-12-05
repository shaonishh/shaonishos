#!/usr/bin/env bash
# Builds ./site from the git-tracked files only (untracked files are never published).
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=site
REPO_URL="${REPO_URL:-https://github.com/shaonishh/shaonishos}"

rm -rf "$OUT"
mkdir -p "$OUT/repo"
cp site-src/index.html site-src/style.css site-src/app.js "$OUT/"

esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

entries=()
while IFS= read -r -d '' f; do
  case "$f" in
    *\"*|*\\*) echo "skip (odd file name): $f" >&2; continue ;;
  esac
  [ -f "$f" ] || continue
  size=$(wc -c < "$f" | tr -d ' ')
  bin=false
  if [ "$size" -gt 0 ] && ! grep -Iq . "$f"; then bin=true; fi
  if [ "$bin" = false ]; then
    mkdir -p "$OUT/repo/$(dirname "$f")"
    cp "$f" "$OUT/repo/$f.txt"
  fi
  entries+=("    {\"path\": \"$f\", \"size\": $size, \"bin\": $bin}")
done < <(git ls-files -z)

[ "${#entries[@]}" -gt 0 ] || { echo "no tracked files found" >&2; exit 1; }

hash=$(git log -1 --format=%h)
date=$(git log -1 --format=%cI)
author=$(git log -1 --format=%an)
msg=$(git log -1 --format=%s)

{
  printf '{\n  "repo": "%s",\n' "$(esc "$REPO_URL")"
  printf '  "commit": {"hash": "%s", "date": "%s", "author": "%s", "message": "%s"},\n' \
    "$hash" "$date" "$(esc "$author")" "$(esc "$msg")"
  printf '  "files": [\n'
  last=$(( ${#entries[@]} - 1 ))
  for i in "${!entries[@]}"; do
    if [ "$i" -lt "$last" ]; then printf '%s,\n' "${entries[$i]}"; else printf '%s\n' "${entries[$i]}"; fi
  done
  printf '  ]\n}\n'
} > "$OUT/tree.json"

echo "built $OUT/: ${#entries[@]} files from commit $hash"
