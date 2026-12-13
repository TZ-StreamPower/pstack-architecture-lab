#!/usr/bin/env bash
# Validate template/: every SKILL.md and agent has name+description frontmatter,
# every relative markdown link resolves, and every script is executable and passes bash -n.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
t="$root/template"
fail=0

for f in "$t"/.claude/skills/*/SKILL.md "$t"/.claude/agents/*.md; do
  head -1 "$f" | grep -qx -- '---' || { echo "no frontmatter: ${f#$root/}"; fail=1; continue; }
  fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")
  for key in name description; do
    printf '%s\n' "$fm" | grep -q "^$key: ." || { echo "missing $key: ${f#$root/}"; fail=1; }
  done
  dir=$(basename "$(dirname "$f")")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name: //p')
  if [ "$(basename "$f")" = SKILL.md ] && [ "$name" != "$dir" ]; then
    echo "name '$name' != folder '$dir': ${f#$root/}"; fail=1
  fi
done

while IFS= read -r f; do
  while IFS= read -r link; do
    target="${link%%#*}"
    case "$target" in http*|"") continue ;; esac
    [ -e "$(dirname "$f")/$target" ] || { echo "dead link $link in ${f#$root/}"; fail=1; }
  done < <(grep -o '](\([^)]*\))' "$f" | sed 's/^](//; s/)$//')
done < <(find "$t" "$root/docs" "$root/README.md" -name '*.md')

for s in "$t"/scripts/*.sh "$root"/scripts/*.sh; do
  [ -x "$s" ] || { echo "not executable: ${s#$root/}"; fail=1; }
  bash -n "$s" || fail=1
done

[ $fail -eq 0 ] && echo "template OK"
exit $fail
