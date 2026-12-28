#!/usr/bin/env bash
# Usage: upload-assets.sh <folder-name> <image>...
# Adds images to the pr-assets branch on origin without touching the working tree.
# Prints one permanent markdown-ready URL per image.
set -euo pipefail

[ $# -ge 2 ] || { echo "usage: $0 <folder-name> <image>..." >&2; exit 2; }
folder="$1"; shift
for f in "$@"; do [ -s "$f" ] || { echo "missing or empty: $f" >&2; exit 1; }; done

url="$(git remote get-url origin)"
repo="$(printf '%s' "$url" | sed -E 's#^(https://([^@/]*@)?github\.com/|(ssh://)?git@github\.com[:/])##; s#\.git$##')"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export GIT_INDEX_FILE="$tmp/index"

parent=""
if git ls-remote --exit-code origin refs/heads/pr-assets >/dev/null; then
  git fetch -q origin refs/heads/pr-assets
  parent="$(git rev-parse --verify FETCH_HEAD)"
  git read-tree "$parent"
else
  status=$?
  [ "$status" -eq 2 ] || { echo "cannot reach origin" >&2; exit 1; }
fi

for f in "$@"; do
  blob="$(git hash-object -w --no-filters -- "$f")"
  git update-index --add --cacheinfo "100644,$blob,$folder/$(basename "$f")"
done

tree="$(git write-tree)"
commit="$(git commit-tree "$tree" ${parent:+-p "$parent"} -m "Add images for $folder")"
[ -n "$commit" ] || { echo "no commit made" >&2; exit 1; }
git push -q origin "${commit}:refs/heads/pr-assets"

for f in "$@"; do
  path="$(printf '%s' "$folder/$(basename "$f")" | sed 's/%/%25/g; s/ /%20/g; s/#/%23/g; s/?/%3F/g; s/(/%28/g; s/)/%29/g')"
  echo "https://github.com/$repo/blob/$commit/$path?raw=true"
done
