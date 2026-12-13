#!/usr/bin/env bash
# Sparse-fetch pstack from cursor/plugins at the pinned commit into upstream/pstack.
# Usage: scripts/sync-upstream.sh [commit]   (default: the pinned commit below)
set -euo pipefail

PINNED=67f6abcbeaa4b549c30f7fd7074424b3f747dcab
ref=${1:-$PINNED}
here=$(cd "$(dirname "$0")/.." && pwd)
cache="$here/upstream/.cursor-plugins"

if [ ! -d "$cache/.git" ]; then
  mkdir -p "$here/upstream"
  git clone --quiet --filter=blob:none --no-checkout https://github.com/cursor/plugins.git "$cache"
  git -C "$cache" sparse-checkout set pstack
fi
git -C "$cache" fetch --quiet origin "$ref" 2>/dev/null || git -C "$cache" fetch --quiet origin
git -C "$cache" checkout --quiet "$ref"

rm -rf "$here/upstream/pstack"
cp -R "$cache/pstack" "$here/upstream/pstack"
echo "pstack @ $(git -C "$cache" rev-parse --short HEAD) → upstream/pstack ($(find "$here/upstream/pstack" -type f | wc -l | tr -d ' ') files)"
