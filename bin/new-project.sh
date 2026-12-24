#!/usr/bin/env bash
# Usage: new-project.sh <project-name>
# Creates ./<project-name> with our practices and a private GitHub repository.
set -euo pipefail

root="${AGENTS_CONFIG_DIR:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)}"

name="${1:-}"
if [[ ! "$name" =~ ^[a-z0-9][a-z0-9._-]*$ ]]; then
  echo "Usage: $0 <project-name>   (lowercase letters, digits, . _ -)" >&2
  exit 1
fi
for cmd in git gh; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done
gh auth status >/dev/null 2>&1 || { echo "Run first: gh auth login" >&2; exit 1; }
git config user.name >/dev/null && git config user.email >/dev/null \
  || { echo "Set git config user.name and user.email first" >&2; exit 1; }
[[ ! -e "$name" ]] || { echo "Already exists: $name" >&2; exit 1; }
for f in shared/AGENTS.md shared/pull_request_template.md bin/build-agents-md.sh; do
  [[ -f "$root/$f" ]] || { echo "Missing: $root/$f (set AGENTS_CONFIG_DIR)" >&2; exit 1; }
done

mkdir -p "$name/.claude" "$name/.github/ISSUE_TEMPLATE" "$name/agents"
cd "$name"

cat > README.md <<EOF
# $name

Purpose of the project.
EOF

cat > .gitignore <<'EOF'
.env
.env.*
!.env.example
secrets/
CLAUDE.local.md
.claude/settings.local.json
__pycache__/
.venv/
node_modules/
EOF

cat > "agents/AGENTS.$name.md" <<EOF
# Project: $name

## P1. Repository
- Default branch: \`main\`.
- Purpose: TODO

## P2. Commands
- Build: TODO
- Test: TODO
- Lint: TODO

## P3. Decisions and gotchas
- Not Applicable yet.
EOF
AGENTS_CONFIG_DIR="$root" bash "$root/bin/build-agents-md.sh" "$name" .

cat > .claude/settings.json <<'EOF'
{
  "permissions": {
    "ask": [
      "Bash(gh pr merge *)",
      "Bash(git push --force*)",
      "Bash(git push -f*)",
      "Bash(git push * --force*)",
      "Bash(git push * -f*)",
      "Bash(rm -rf *)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.local)",
      "Read(./secrets/**)",
      "Bash(gh repo delete *)"
    ]
  }
}
EOF

cat > .github/ISSUE_TEMPLATE/task.md <<'EOF'
---
name: Task
about: Feature, fix or change
---

## Problem
Current behaviour / expected behaviour.

## Out of scope

## Proposed solution
Trade-offs and risks. Metric, if we replace or optimise something.

## Data

## Assumptions and open questions

## Acceptance criteria
- [ ] <criterion> (verify: <command, test or screenshot>)

## Documentation
Write "Not Applicable" if a list is empty.

### Existing documents to update
- [ ] <path or link>: <what changes>

### New documents to create
- [ ] <path or link>: <purpose>

## How to verify
Steps and expected results, or "Not Applicable: <reason>".
EOF

cp "$root/shared/pull_request_template.md" .github/pull_request_template.md

git init -q -b main
git add -A
git commit -q -m "chore: initial project setup"

gh repo create "$name" --private --source=. --remote=origin --push

gh repo edit \
  --enable-squash-merge \
  --enable-merge-commit=false \
  --enable-rebase-merge=false \
  --delete-branch-on-merge \
  --squash-merge-commit-message pr-title

for size in S M L; do
  gh label create "size:$size" --color ededed --force
done

if ! gh api --method POST "repos/{owner}/{repo}/rulesets" --input - >/dev/null <<'EOF'
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": [],
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_approving_review_count": 0,
        "required_review_thread_resolution": true
      }
    }
  ]
}
EOF
then
  echo "WARNING: main is NOT protected. A private repository needs a paid plan (e.g. GitHub Pro)." >&2
fi

echo "Done: $(pwd)"
