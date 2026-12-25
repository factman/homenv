---
title: Coding agents
parent: Guides
nav_order: 12
---

# Coding agents

homenv is built so a coding agent can run a project without guessing.

## Files every project gets

| File | Purpose |
|---|---|
| `AGENTS.md` | The project's commands, facts and rules. Read by most coding agents |
| `CLAUDE.md` | One line that imports `AGENTS.md`, for Claude Code |
| `.claude/settings.json` | Pre-approves the non-destructive homenv commands in Claude Code. `destroy` and `seed` are left out on purpose, and `trust` is on the list of commands Claude Code asks about |

## The skill

A portable Agent Skill with references on scaffolding, layouts, compose editing, routing,
branching and troubleshooting.

```bash
homenv skill install
```

```bash
homenv skill install --target ~/.codex/skills
```

The repository is also laid out as a Claude Code plugin.

## Commands made for agents

| Command | Gives the agent |
|---|---|
| [`homenv status --json`](../commands/status.md) | State and addresses of every service |
| [`homenv list --json`](../commands/list.md) | Every environment on the machine, with memory use |
| [`homenv env list --json`](../commands/env.md) | The project's environments, their branches and states |
| [`homenv url --json`](../commands/url.md) | The addresses of the routed services |
| [`homenv publish list`](../commands/publish.md) | What is published on this machine |
| [`homenv validate`](../commands/validate.md) | Rule breaks, each with its fix |
| [`homenv check`](../commands/check.md) | One answer to "is this ready" |
| [`homenv env`](../commands/env.md) | The settings, and which `.env` files supply variables (no values) |

Agents have no terminal to answer questions on, so they pass flags and `--yes`.

## Commands that run on your machine

The `seed:` and `check:` lines in `homenv.yaml` run on your machine, as you. An agent can edit
`homenv.yaml`, so homenv does not let a pre-approved command run lines you have not seen:

| What the agent does | What homenv does |
|---|---|
| Edits a `seed:` or `check:` line | The approval no longer matches the lines |
| Runs `homenv up` | Starts the environment, skips seeding and warns |
| Runs `homenv check` or `homenv seed` | Refuses, prints the commands and the hint `homenv trust --yes` |
| Runs `homenv trust` | Claude Code asks you first, because the command is on the `ask` list |

The rule for agents, also written in `AGENTS.md` and in the skill: never run
`homenv trust --yes` on your own. Show the user the commands and ask. Approvals are stored in
`~/.config/homenv/trust/`, outside the project, so editing project files cannot grant one. See
[`homenv trust`](../commands/trust.md).

## What agents should ask first

| Ask before | Why |
|---|---|
| `homenv destroy`, `homenv env remove` | They remove containers, images or an environment |
| `homenv trust --yes` | It lets the project's `seed:` and `check:` commands run on the machine. Only the user approves them |
| `homenv seed` | It runs commands on the machine. It is not pre-approved in Claude Code |
| `homenv snapshot restore`, `homenv db restore`, `homenv db copy` | They replace data |
| `homenv publish`, in any form that opens a link | It puts a service on the internet, with no password. Never with `--expire 0` |
| `homenv package --push` | It uploads images to a registry |
| `homenv promote` into `prod` | It changes what prod runs |
| Changes through `homenv setup`, and `git push` | They reach beyond the project |
| Anything that weakens a safeguard | `no_new_privileges: false`, removing the `.env` lines from `.dockerignore`, `privileged`, host networking, or mounting the Docker socket |

Safe without asking: `homenv publish list`, `homenv publish stop`, `homenv snapshot save`,
`homenv snapshot list`, and every `--json` read.

---

[← Your own templates](custom-templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Security →](security.md)
