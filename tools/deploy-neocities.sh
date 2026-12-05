#!/usr/bin/env bash
# Builds the site and mirrors ./site to Neocities (uploads new/changed files, deletes the rest).
# Usage: tools/deploy-neocities.sh [--dry-run]
# API key: ~/.config/neocities/api_key (chmod 600) or $NEOCITIES_API_KEY. Never commit it.
set -euo pipefail

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

if [ "$DRY" = 0 ] && ! { command -v jq >/dev/null && command -v curl >/dev/null; }; then
  exec nix shell nixpkgs#jq nixpkgs#curl --command bash "$0" "$@"
fi

cd "$(dirname "$0")/.."
bash tools/build-site.sh

API=https://neocities.org/api
KEY="${NEOCITIES_API_KEY:-}"
if [ -z "$KEY" ] && [ -r "$HOME/.config/neocities/api_key" ]; then
  KEY=$(tr -d '[:space:]' < "$HOME/.config/neocities/api_key")
fi
if [ "$DRY" = 0 ] && [ -z "$KEY" ]; then
  echo "No API key. Put it in ~/.config/neocities/api_key" >&2
  exit 1
fi

mapfile -t local_files < <(cd site && find . -type f | sed 's#^\./##' | sort)
echo "local files: ${#local_files[@]}"

if [ "$DRY" = 1 ]; then
  printf 'would upload: %s\n' "${local_files[@]}" | head -n 15
  echo "... (dry run: nothing sent)"
  exit 0
fi

auth=(-H "Authorization: Bearer $KEY")

# upload in batches of 20
i=0
while [ "$i" -lt "${#local_files[@]}" ]; do
  args=()
  for f in "${local_files[@]:$i:20}"; do
    args+=(-F "$f=@site/$f")
  done
  res=$(curl -sS "${auth[@]}" "${args[@]}" "$API/upload")
  echo "upload: $(printf '%s' "$res" | jq -r '.result // .')"
  i=$((i + 20))
done

# delete remote files that are not part of this build (this also removes any old site)
mapfile -t remote_files < <(curl -sS "${auth[@]}" "$API/list" | jq -r '.files[] | select(.is_directory == false) | .path')
stale=()
for r in "${remote_files[@]}"; do
  keep=0
  for f in "${local_files[@]}"; do [ "$f" = "$r" ] && { keep=1; break; }; done
  [ "$keep" = 0 ] && stale+=("$r")
done
echo "stale remote files: ${#stale[@]}"
if [ "${#stale[@]}" -gt 0 ]; then
  args=()
  for r in "${stale[@]}"; do args+=(--data-urlencode "filenames[]=$r"); done
  res=$(curl -sS "${auth[@]}" "${args[@]}" "$API/delete")
  echo "delete: $(printf '%s' "$res" | jq -r '.result // .')"
fi
echo "done"
