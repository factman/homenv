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

Copies the skill folder from the homenv install into an agent's skills folder. It is a copy,
not a link, so what an agent reads does not change behind your back.
[`homenv update`](update.md) refreshes the installed copies, and
[`homenv doctor`](doctor.md) says whether a copy matches the release.

## Arguments and options

| Name | Meaning |
|---|---|
| `--target DIR` | Skills folder to copy into. Default `~/.claude/skills` (Claude Code) |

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

1. It creates the target folder if needed.
2. It removes `<target>/homenv`, whether that is a link from an older install or an earlier
   copy, and copies `<install>/skills/homenv` there with `cp -R`.
3. It adds the target folder to the list `~/.config/homenv/skill-targets`, one folder per line.
4. It prints `Copied the homenv skill into <target>/homenv.`

The skill itself is the folder `skills/homenv` in the homenv install: a `SKILL.md` file and a
`references` folder.

After an update, [`homenv update`](update.md) copies the skill again into every folder on that
list that still holds a copy. It leaves a folder alone when the copy was deleted or is a link.
[`homenv doctor`](doctor.md) compares each copy with the install and prints one of:

```text
agent skill: matches this release (/home/you/.claude/skills/homenv)
```

```text
agent skill: /home/you/.claude/skills/homenv differs from this release - read what changed, or run 'homenv skill install' to replace it
```

```text
agent skill: /home/you/.claude/skills/homenv is a link, so it changes whenever its target does - run 'homenv skill install' to make it a copy
```

## See also

- [Coding agents](../guides/coding-agents.md)

---

[← homenv completion](completion.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv doctor →](doctor.md)
