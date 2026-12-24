---
title: homenv skill
parent: Commands
nav_order: 10
---

# homenv skill

Install the homenv agent skill for coding agents.

## Synopsis

```text
homenv skill install [--target DIR]
```

## Description

Links the skill folder from the homenv install into an agent's skills folder. It is a link,
not a copy, so the skill updates whenever homenv does.

## Arguments and options

| Name | Meaning |
|---|---|
| `--target DIR` | Skills folder to link into. Default `~/.claude/skills` (Claude Code) |

## Examples

For Claude Code:

```bash
homenv skill install
```

For another agent:

```bash
homenv skill install --target ~/.codex/skills
```

## How it works

It creates the target folder if needed, then runs the equivalent of
`ln -sfn <install>/skills/homenv <target>/homenv`. An existing link of that name is replaced.

The skill itself is the folder `skills/homenv` in the homenv install: a `SKILL.md` file and a
`references` folder. Because the agent reads it through the link,
[`homenv update`](update.md) updates the skill as well.

## See also

- [Coding agents](../guides/coding-agents.md)

---

[← homenv completion](completion.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv doctor →](doctor.md)
