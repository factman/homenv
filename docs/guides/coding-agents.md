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
| `.claude/settings.json` | Pre-approves the non-destructive homenv commands in Claude Code. `destroy` is left out on purpose |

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
| [`homenv validate`](../commands/validate.md) | Rule breaks, each with its fix |
| [`homenv check`](../commands/check.md) | One answer to "is this ready" |
| [`homenv env`](../commands/env.md) | The settings, and which `.env` files supply variables (no values) |

Agents have no terminal to answer questions on, so they pass flags and `--yes`.

## What agents should ask first

`homenv destroy`, anything that deletes data, changes through `homenv setup`, and pushing.

---

[← Your own templates](custom-templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Troubleshooting →](troubleshooting.md)
