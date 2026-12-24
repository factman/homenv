---
title: homenv skill
parent: Commands
nav_order: 7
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

## See also

- [Coding agents](../guides/coding-agents.md)

---

[← homenv proxy](proxy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv doctor →](doctor.md)
