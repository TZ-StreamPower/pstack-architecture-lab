#!/usr/bin/env bash
# Create an isolated worktree + branch for one agent.
# Usage: scripts/agent-worktree.sh <agent-name> <task-slug> [base-ref]
# Prints the worktree path. Refuses to reuse an existing branch or path.
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <agent-name> <task-slug> [base-ref]" >&2
  exit 2
fi

agent=$1
task=$2
base=${3:-main}

case "$agent$task" in
  *[!a-zA-Z0-9._-]*) echo "agent and task may use only letters, digits, . _ -" >&2; exit 2 ;;
esac

root=$(git rev-parse --show-toplevel)
branch="agent/$agent/$task"
path="$(dirname "$root")/$(basename "$root")-wt/$agent-$task"

if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
  echo "branch $branch already exists; give the retry a new task slug" >&2
  exit 1
fi
if [ -e "$path" ]; then
  echo "path $path already exists" >&2
  exit 1
fi

git -C "$root" fetch --quiet origin "$base" 2>/dev/null || true
if git -C "$root" rev-parse --verify --quiet "origin/$base" >/dev/null; then
  start="origin/$base"
else
  start="$base"
fi

mkdir -p "$(dirname "$path")"
git -C "$root" worktree add --quiet -b "$branch" "$path" "$start"
echo "$path"
