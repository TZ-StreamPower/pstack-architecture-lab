#!/usr/bin/env bash
# Append one decision row to a TSV audit log (pstack show-me-your-work format).
# Usage: scripts/log-decision.sh <logfile> <phase> <decision> <why> <evidence> <result>
set -euo pipefail

if [ $# -ne 6 ]; then
  echo "usage: $0 <logfile> <phase> <decision> <why> <evidence> <result>" >&2
  exit 2
fi

log=$1; shift
mkdir -p "$(dirname "$log")"
if [ ! -s "$log" ]; then
  printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' > "$log"
fi

clean() {
  # one line, no tabs; quote cells a spreadsheet would treat as formulas
  local v
  v=$(printf '%s' "$1" | tr '\t\r\n' '   ')
  case "$v" in [=+\-@]*) v="'$v" ;; esac
  printf '%s' "$v"
}

row=$(date -u +%Y-%m-%dT%H:%M:%SZ)
for cell in "$@"; do
  row="$row	$(clean "$cell")"
done
printf '%s\n' "$row" >> "$log"
