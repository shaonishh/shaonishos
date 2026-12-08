#!/usr/bin/env bash
# shaonishos Neocities mirror builder (v3, Forgejo layout).
# Reads the git repo it lives in and writes a static site into ./site
# Needs only: bash, git, sed, awk, wc, grep (no jq, no python, no node).
set -euo pipefail
cd "$(dirname "$0")/.."

OWNER="shaonishh"
NAME="shaonishos"
DESC="A comfy, cozy and soothing NixOS system. Niri and Hyprland with Noctalia."
TOPICS="flake nix nixos"
GH="https://github.com/$OWNER/$NAME"
OUT="site"
MAXBYTES=600000

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

rm -rf "$OUT"
mkdir -p "$OUT/repo"

HEAD_HASH="$(git rev-parse --short HEAD)"
HEAD_META="$(git log -1 --format='%s%x09%ct%x09%h')"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"

# published name: every file gets .txt, a leading dot in any path part becomes dot-
pub() { printf '%s' "$1" | sed -E 's#(^|/)\.#\1dot-#g'; printf '.txt'; }
# escape for a JS double-quoted string
esc() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\r//g'; }
jstr() { printf '"%s"' "$(printf '%s' "$1" | esc)"; }

# ---- files -----------------------------------------------------------------
: > "$TMP/files.tsv"
while IFS= read -r -d '' f; do
  [ -f "$f" ] || continue
  case "$f" in site/*) continue ;; esac
  sz="$(wc -c < "$f" | tr -d ' ')"
  if [ "$sz" -gt 0 ]; then grep -Iq . "$f" || continue; fi   # skip binaries
  [ "$sz" -le "$MAXBYTES" ] || continue
  p="$(pub "$f")"
  mkdir -p "$OUT/repo/$(dirname "$p")"
  cp "$f" "$OUT/repo/$p"
  meta="$(git log -1 --format='%s%x09%ct%x09%h' -- "$f" 2>/dev/null || true)"
  [ -n "$meta" ] || meta="$HEAD_META"
  printf '%s\t%s\t%s\t%s\n' "$f" "$sz" "$meta" "$p" >> "$TMP/files.tsv"
done < <(git ls-files -z)

NFILES="$(wc -l < "$TMP/files.tsv" | tr -d ' ')"

# ---- directories -----------------------------------------------------------
cut -f1 "$TMP/files.tsv" | awk -F/ '{p=""; for(i=1;i<NF;i++){p=(p?p"/":"") $i; print p}}' | sort -u > "$TMP/dirs.txt"
: > "$TMP/dirs.tsv"
while IFS= read -r d; do
  [ -n "$d" ] || continue
  meta="$(git log -1 --format='%s%x09%ct%x09%h' -- "$d" 2>/dev/null || true)"
  [ -n "$meta" ] || meta="$HEAD_META"
  printf '%s\t%s\n' "$d" "$meta" >> "$TMP/dirs.tsv"
done < "$TMP/dirs.txt"

# ---- history ---------------------------------------------------------------
git log -n 300 --format='%h%x09%ct%x09%an%x09%s' > "$TMP/log.tsv"

# contributors: commit authors plus Co-authored-by trailers, counted per name (like GitHub)
{
  git log --format='%an'
  git log --format='%(trailers:key=Co-authored-by,valueonly)' | sed -E 's/[[:space:]]*<[^>]*>[[:space:]]*$//' | sed '/^[[:space:]]*$/d'
} | sort | uniq -c | sort -rn -k1,1 | sed -E 's/^[[:space:]]*([0-9]+)[[:space:]]+/\1\t/' > "$TMP/contrib.tsv"

COMMITS="$(git rev-list --count HEAD)"
BRANCHES="$(git for-each-ref refs/heads | wc -l | tr -d ' ')"
TAGS="$(git tag | wc -l | tr -d ' ')"
SIZE="$(git count-objects -v | awk '/^size:|^size-pack:/{s+=$2} END{print (s+0)*1024}')"
FIRST="$(git log --format=%ct | tail -1)"
HEAD_AUTHOR="$(git log -1 --format=%an)"
BUILT="$(date +%s)"

# optional images: drop site-src/avatar.(png|jpg|jpeg|webp|gif|svg) and site-src/repo-icon.(same) to use them
AVATAR=""; ICON=""
for e in png jpg jpeg webp gif svg; do
  if [ -z "$AVATAR" ] && [ -f "site-src/avatar.$e" ]; then cp "site-src/avatar.$e" "$OUT/"; AVATAR="avatar.$e"; fi
  if [ -z "$ICON" ] && [ -f "site-src/repo-icon.$e" ]; then cp "site-src/repo-icon.$e" "$OUT/"; ICON="repo-icon.$e"; fi
done

TOPICS_JS=""
for t in $TOPICS; do TOPICS_JS="$TOPICS_JS\"$t\","; done

{
  printf 'window.REPO = {\n'
  printf 'owner:%s,name:%s,desc:%s,gh:%s,branch:%s,\n' "$(jstr "$OWNER")" "$(jstr "$NAME")" "$(jstr "$DESC")" "$(jstr "$GH")" "$(jstr "$BRANCH")"
  printf 'topics:[%s],commits:%s,branches:%s,tags:%s,size:%s,first:%s,built:%s,\n' "$TOPICS_JS" "$COMMITS" "$BRANCHES" "$TAGS" "$SIZE" "${FIRST:-0}" "$BUILT"
  printf 'head:%s,author:%s,avatar:%s,icon:%s,\n' "$(jstr "$HEAD_HASH")" "$(jstr "$HEAD_AUTHOR")" "$(jstr "$AVATAR")" "$(jstr "$ICON")"
  printf 'files:[\n'
  esc < "$TMP/files.tsv" | awk -F'\t' '{printf "[\"%s\",%s,\"%s\",%s,\"%s\",\"%s\"],\n",$1,$2,$3,$4,$5,$6}'
  printf '],\ndirs:[\n'
  esc < "$TMP/dirs.tsv" | awk -F'\t' '{printf "[\"%s\",\"%s\",%s,\"%s\"],\n",$1,$2,$3,$4}'
  printf '],\nlog:[\n'
  esc < "$TMP/log.tsv" | awk -F'\t' '{printf "[\"%s\",%s,\"%s\",\"%s\"],\n",$1,$2,$3,$4}'
  printf '],\ncontrib:[\n'
  esc < "$TMP/contrib.tsv" | awk -F'\t' '{printf "[\"%s\",%s],\n",$2,$1}'
  printf ']};\n'
} > "$OUT/data.js"

# ---- static assets ---------------------------------------------------------
sed "s/__V__/$HEAD_HASH-$BUILT/g" site-src/index.html > "$OUT/index.html"
cp site-src/style.css "$OUT/style.css"
cp site-src/app.js "$OUT/app.js"

echo "built site/: $NFILES files from commit $HEAD_HASH"
