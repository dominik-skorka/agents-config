#!/usr/bin/env bash
# Usage: build-agents-md.sh <project-name> <repo-dir>
# Sources:
#   general  = <agents-config>/shared/AGENTS.md and <agents-config>/shared/skills/*
#   project  = <repo-dir>/agents/AGENTS.<project-name>.md and <repo-dir>/agents/skills/* (optional)
# Writes into <repo-dir>:
#   AGENTS.md       = general rules + project part
#   .agents/skills/ = general skills + project skills
#   .claude/skills  = symlink to ../.agents/skills
# Edit only the sources; the generated files in the repository are overwritten.
set -euo pipefail

root="${AGENTS_CONFIG_DIR:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)}"
name="${1:-}"
repo="${2:-}"
[[ -n "$name" && -d "$repo" ]] || { echo "Usage: $0 <project-name> <repo-dir>" >&2; exit 1; }
general="$root/shared/AGENTS.md"
project="$repo/agents/AGENTS.$name.md"
for f in "$general" "$project"; do
  [[ -f "$f" ]] || { echo "Missing: $f" >&2; exit 1; }
done

{ cat "$general"; echo; cat "$project"; } > "$repo/AGENTS.md"
size=$(wc -c < "$repo/AGENTS.md")
(( size <= 32768 )) || echo "WARNING: AGENTS.md is $size bytes, above the Codex default limit of 32768." >&2
echo "Built: $repo/AGENTS.md ($size bytes)"

skills_out="$repo/.agents/skills"
rm -rf "$skills_out"
mkdir -p "$skills_out"
count=0
for dir in "$root/shared/skills" "$repo/agents/skills"; do
  [[ -d "$dir" ]] || continue
  for skill in "$dir"/*/; do
    [[ -f "$skill/SKILL.md" ]] || continue
    target="$skills_out/$(basename "$skill")"
    [[ ! -e "$target" ]] || { echo "Duplicate skill name: $(basename "$skill")" >&2; exit 1; }
    cp -R "$skill" "$target"
    count=$((count + 1))
  done
done

mkdir -p "$repo/.claude"
if [[ -e "$repo/.claude/skills" && ! -L "$repo/.claude/skills" ]]; then
  echo "WARNING: $repo/.claude/skills exists and is not a symlink; left unchanged." >&2
else
  ln -sfn ../.agents/skills "$repo/.claude/skills"
fi
echo "Skills: $count in $skills_out (.claude/skills -> ../.agents/skills)"
