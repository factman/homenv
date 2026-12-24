---
title: homenv init
parent: Commands
nav_order: 3
---

# homenv init

Add homenv to an existing project without overwriting anything.

## Synopsis

```text
homenv init [PATH] [--name NAME] [--yes]
homenv adopt ...        (same command)
```

## Description

Adds `homenv.yaml`, starter compose files, env files, `AGENTS.md`, `CLAUDE.md` and
`.claude/settings.json` to a folder. A file that already exists is kept as it is. It also adds
the homenv lines to `.gitignore` and `.dockerignore`, and installs the pre-push hook when the
folder is the root of a git repository.

The starter compose files define no services. Describe yours, list the routed ones in
`homenv.yaml`, then run [`homenv validate`](validate.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `PATH` | Folder to set up. Default: the current folder |
| `--name NAME` | Project name. Default: derived from the folder name |
| `--yes, -y` | Do not ask for confirmation |

## Examples

In the current folder:

```bash
homenv init
```

Elsewhere, with a chosen name:

```bash
homenv init ~/code/legacy-app --name legacy
```

## See also

- [Editing compose files](../guides/compose-files.md)
- [Project layouts](../guides/layouts.md)

---

[← homenv new](new.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv templates →](templates.md)
