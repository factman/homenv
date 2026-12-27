---
title: Coding agents
parent: Guides
nav_order: 12
---

# Coding agents

homenv is built so a coding agent can run a project without guessing, and without approving
anything for you.

## In short

- Every project gets `AGENTS.md`, `CLAUDE.md` and `.claude/settings.json`.
- An agent may start, stop, inspect and check without asking.
- Commands that delete data, publish or promote wait for your `homenv approve`.
- Only you approve a project or a risky setting, with `homenv trust` in your own terminal.
- Every command is recorded: `homenv audit --agents`.

## Files every project gets

| File | Purpose |
|---|---|
| `AGENTS.md` | The project's commands, facts and rules. Read by most coding agents |
| `CLAUDE.md` | One line that imports `AGENTS.md`, for Claude Code |
| `.claude/settings.json` | Sorts the homenv commands for Claude Code into allowed, ask first and denied |

## Install the skill

```bash
homenv skill install
```

The skill is copied, not linked. [`homenv update`](../commands/update.md) refreshes it.

## Your part

| When | You run, in your own terminal |
|---|---|
| A project is new to this machine, or agent files, `seed:`, `check:` or a risky setting changed | `homenv trust` |
| An agent's command stops with `This command waits for a person` (exit status 4) | `homenv approve`, then the agent runs the same command again |
| CI or your own scripts, where nobody can answer | `homenv setup --agent-confirm off`, once on that machine |

Commands that wait: `destroy`, `prune`, `promote`, `update`, `stop --global`, `down --global`,
`db restore`, `db copy`, `snapshot restore`, `snapshot delete`, `env remove`, `publish` and
`package --push`.

## Useful reads for an agent

| Command | Gives |
|---|---|
| [`homenv status --json`](../commands/status.md) | State and addresses of every service |
| [`homenv url --json`](../commands/url.md) | The addresses of the routed services |
| [`homenv validate`](../commands/validate.md) | Rule breaks, each with its fix |
| [`homenv check`](../commands/check.md) | One answer to "is this ready" |
| [`homenv env`](../commands/env.md) | The settings, and which `.env` files supply variables (no values) |

## Good to know

- An agent never runs `homenv trust` with an option, or `homenv approve`. It shows you what
  needs approval and asks you to run the command.
- An approval lasts 15 minutes, is used once, and is bound to the exact command and folder.
- A sandboxed agent shell often blocks the Docker socket. The agent then runs homenv outside
  the sandbox.
- `homenv run` and `homenv exec` stay pre-approved on `dev`, and a container holds the values
  of your `.env` files. `egress: none` in `homenv.yaml` stops a container from sending
  anything out.
- This is a speed bump plus a record, not a sandbox. Do not give an agent unrestricted shell
  access on a machine that matters.

## More detail

- [Coding agents in detail](../reference/coding-agents.md): the permission groups, what needs
  approval, what agents ask first and must never do.
- [Security](security.md), [`homenv trust`](../commands/trust.md),
  [`homenv approve`](../commands/approve.md), [`homenv audit`](../commands/audit.md).
- [Quick start with an agent](../quick-start/with-an-agent.md).

---

[← Your own templates](custom-templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Security →](security.md)
