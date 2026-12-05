#!/usr/bin/env bash
# Builds the site and mirrors ./site to Neocities:
#   1. uploads only new/changed files (SHA-1 check, as Neocities asks)
#   2. deletes remote folders and files that are not part of this build (removes any old site)
# Usage: tools/deploy-neocities.sh [--dry-run]
# API key: ~/.config/neocities/api_key (chmod 600) or $NEOCITIES_API_KEY. Never commit it.
# Neocities asks for at most one deploy per ten minutes.
set -euo pipefail

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

if [ "$DRY" = 0 ] && ! { command -v jq >/dev/null && command -v curl >/dev/null; }; then
  exec nix shell nixpkgs#jq nixpkgs#curl --command bash "$0" "$@"
fi

cd "$(dirname "$0")/.."
bash tools/build-site.sh

API="${NEOCITIES_API:-https://neocities.org/api}"
KEY="${NEOCITIES_API_KEY:-}"
if [ -z "$KEY" ] && [ -r "$HOME/.config/neocities/api_key" ]; then
  KEY=$(tr -d '[:space:]' < "$HOME/.config/neocities/api_key")
fi
if [ "$DRY" = 0 ] && [ -z "$KEY" ]; then
  echo "No API key. Save it to ~/.config/neocities/api_key" >&2
  exit 1
fi

mapfile -t local_files < <(cd site && find . -type f | sed 's#^\./##' | sort)
echo "local files: ${#local_files[@]}"

if [ "$DRY" = 1 ]; then
  printf 'would sync: %s\n' "${local_files[@]}" | head -n 12
  echo "... (dry run: nothing sent, nothing deleted)"
  exit 0
fi

auth=(-H "Authorization: Bearer $KEY")

check() { # check <label> <json>
  if [ "$(printf '%s' "$2" | jq -r '.result // "?"')" != "success" ]; then
    echo "$1 failed: $2" >&2
    exit 1
  fi
}

# 1) which files are new or changed?
hash_args=()
for f in "${local_files[@]}"; do
  h=$(sha1sum "site/$f" | cut -d' ' -f1)
  hash_args+=(--data-urlencode "$f=$h")
done
res=$(curl -sS "${auth[@]}" "${hash_args[@]}" "$API/upload_hash")
check "hash check" "$res"
mapfile -t changed < <(printf '%s' "$res" | jq -r '.files | to_entries[] | select(.value == false) | .key')
echo "new or changed: ${#changed[@]}"

# 2) upload them, 20 per request, one request at a time
i=0
while [ "$i" -lt "${#changed[@]}" ]; do
  args=()
  for f in "${changed[@]:$i:20}"; do args+=(-F "$f=@site/$f"); done
  res=$(curl -sS "${auth[@]}" "${args[@]}" "$API/upload")
  check "upload" "$res"
  echo "uploaded batch starting at $i"
  i=$((i + 20))
done

# 3) delete stale folders first (top-most only), then stale files
list=$(curl -sS "${auth[@]}" "$API/list")
check "list" "$list"
mapfile -t remote_dirs < <(printf '%s' "$list" | jq -r '.files[] | select(.is_directory == true) | .path')
mapfile -t local_dirs < <(
  for f in "${local_files[@]}"; do
    d=$(dirname "$f")
    while [ "$d" != "." ]; do echo "$d"; d=$(dirname "$d"); done
  done | sort -u
)
in_list() { local x="$1"; shift; local y; for y in "$@"; do [ "$x" = "$y" ] && return 0; done; return 1; }

stale_dirs=()
for d in "${remote_dirs[@]}"; do
  in_list "$d" "${local_dirs[@]}" || stale_dirs+=("$d")
done
top_dirs=()
for d in "${stale_dirs[@]}"; do
  in_list "$(dirname "$d")" "${stale_dirs[@]}" || top_dirs+=("$d")
done
if [ "${#top_dirs[@]}" -gt 0 ]; then
  args=(); for d in "${top_dirs[@]}"; do args+=(--data-urlencode "filenames[]=$d"); done
  res=$(curl -sS "${auth[@]}" "${args[@]}" "$API/delete")
  check "delete folders" "$res"
  echo "deleted old folders: ${top_dirs[*]}"
fi

list=$(curl -sS "${auth[@]}" "$API/list")
check "list" "$list"
mapfile -t remote_files < <(printf '%s' "$list" | jq -r '.files[] | select(.is_directory == false) | .path')
stale_files=()
for r in "${remote_files[@]}"; do
  in_list "$r" "${local_files[@]}" || stale_files+=("$r")
done
if [ "${#stale_files[@]}" -gt 0 ]; then
  args=(); for r in "${stale_files[@]}"; do args+=(--data-urlencode "filenames[]=$r"); done
  res=$(curl -sS "${auth[@]}" "${args[@]}" "$API/delete")
  check "delete files" "$res"
  echo "deleted old files: ${stale_files[*]}"
fi
echo "done"
