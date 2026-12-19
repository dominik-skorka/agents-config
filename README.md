# agents-config

Shared rules for working with coding agents (Claude Code, Codex and others) across Dominik's projects.

| Path | Content |
|---|---|
| `shared/AGENTS.md` | General collaboration rules (sections 1-9) |
| `shared/skills/<skill>/SKILL.md` | Shared skills (role procedures) |
| `shared/pull_request_template.md` | PR template copied into new projects |
| `bin/build-agents-md.sh` | Builds a project's `AGENTS.md` and `.agents/skills/` |
| `bin/new-project.sh` | Creates a new private project repository with these practices |

The project part lives in each project repository, not here:

| Path in the project repository | Content |
|---|---|
| `agents/AGENTS.<project>.md` | Project part (P1, P2, ...) |
| `agents/skills/<skill>/SKILL.md` | Optional project skills |
| `AGENTS.md`, `.agents/skills/`, `.claude/skills` | Generated; do not edit |

## Rebuild a project

```bash
~/path/to/agents-config/bin/build-agents-md.sh gomoku-rs ~/path/to/gomoku-rs
cd ~/path/to/gomoku-rs && git diff --stat
```

Commit the regenerated files in the project repository through the normal issue and PR process.

## New project

```bash
~/path/to/agents-config/bin/new-project.sh <project-name>
```
