# agents-config

Shared rules for working with coding agents (Claude Code, Codex and others) across Dominik's projects.

One project that uses them is [Gomoku](https://github.com/dominik-skorka/gomoku-deploy): start there for the map of its repositories and the documentation of the whole.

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

## Workflow diagrams

For people; agents follow the text in `shared/AGENTS.md`.

### Approval gates

```mermaid
flowchart TD
    A["Investigate and draft issue"] --> B{"Dominik accepts issue?"}
    B -->|No| A
    B -->|Yes| C{"Size?"}
    C -->|S| F["Implement within accepted scope"]
    C -->|"M / L sub-issue"| D["Prepare implementation plan"]
    D --> E{"Dominik accepts plan?"}
    E -->|No| D
    E -->|Yes| F
    F --> G["Add tests, update docs, open Draft PR"]
    G --> H{"Fresh pre-merge checks pass on up-to-date branch?"}
    H -->|No| F
    H -->|Yes| I["Independent review in a fresh agent session"]
    I --> J{"Blocking findings resolved?"}
    J -->|No| F
    J -->|Yes| K["Close issue items, write How to verify, mark PR ready"]
    K --> M{"Dominik accepts final PR revision?"}
    M -->|No| F
    M -->|Yes| N["Squash merge; Closes # closes the issue"]
    N --> O{"Fresh post-merge checks pass on the default branch?"}
    O -->|Yes| R["Done: record evidence in the issue"]
    O -->|No| P["Revert via PR, reopen the issue"]
    P --> F
```

### Example branch flow

Default branch shown as `main`; every merge is a squash merge of an accepted PR.

```mermaid
gitGraph
    commit id: "chore: initial setup" tag: "v0.1.0"
    branch feat/12-entry-statuses
    checkout feat/12-entry-statuses
    commit id: "test: statuses"
    commit id: "feat: statuses"
    checkout main
    branch fix/15-timezone
    checkout fix/15-timezone
    commit id: "test: timezone regression"
    commit id: "fix: timezone"
    checkout main
    merge feat/12-entry-statuses id: "squash #12"
    checkout fix/15-timezone
    merge main id: "update with main, rerun final tests"
    checkout main
    merge fix/15-timezone id: "squash #15"
    branch revert/15-timezone
    checkout revert/15-timezone
    commit id: "revert #15 (post-merge checks failed)"
    checkout main
    merge revert/15-timezone id: "squash revert"
    branch fix/15-timezone-retry
    checkout fix/15-timezone-retry
    commit id: "revert the revert"
    commit id: "fix: timezone edge case"
    checkout main
    merge fix/15-timezone-retry id: "squash #15 again" tag: "v0.2.0"
```

## License

[MIT](LICENSE)

## AI diligence statement

This project is developed with AI assistance. See the
[AI diligence statement of the project](https://github.com/dominik-skorka/gomoku-deploy#ai-diligence-statement).
