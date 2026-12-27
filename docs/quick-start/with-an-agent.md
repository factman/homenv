---
title: With a coding agent
parent: Quick starts
nav_order: 6
---

# With a coding agent

For people who let a coding agent, such as Claude Code, run the project.

## 1. Install the skill

```bash
homenv skill install
```

It copies the homenv skill into `~/.claude/skills`. For another agent, name its folder:

```bash
homenv skill install --target ~/.codex/skills
```

## 2. Know what every project ships

`homenv new` and `homenv init` add three files:

| File | Purpose |
|---|---|
| `AGENTS.md` | The project's commands, facts and rules |
| `CLAUDE.md` | One line that imports `AGENTS.md`, for Claude Code |
| `.claude/settings.json` | Which homenv commands run without asking, which ask first, which are denied |

## 3. Who does what

| The agent, alone | You |
|---|---|
| `homenv up`, `stop`, `down`, `restart` | `homenv trust`: approve a project, or a change to its settings |
| `homenv status`, `url`, `logs`, `env`, `validate` | `homenv approve`: let a waiting command run |
| `homenv add`, `build`, `check`, `run`, `exec` | Anything in `~/.config/homenv` |

## 4. When the agent stops

| The agent reports | You run, in your own terminal |
|---|---|
| `nobody has approved this project on this machine yet` | `homenv trust` |
| `these settings are not approved` | `homenv trust`, after reading what it lists |
| `This command waits for a person:  homenv destroy --yes` | `homenv approve`, then the agent runs the command again |

Commands that wait for `homenv approve` include `destroy`, `prune`, `promote`, `update`,
`publish`, `db restore` and `snapshot restore`. An approval lasts 15 minutes and is used once.

The agent never approves anything itself. `homenv trust` takes its answer from a person only.

## 5. See what was run

```bash
homenv audit --agents
```

## Next

- [Coding agents](../guides/coding-agents.md): the full lists and their reasons.
- [Security](../guides/security.md): what this protects and what it does not.
- [`homenv skill`](../commands/skill.md), [`homenv trust`](../commands/trust.md), [`homenv approve`](../commands/approve.md), [`homenv audit`](../commands/audit.md)

---

[← Microservices](microservices.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Commands →](../commands/index.md)
