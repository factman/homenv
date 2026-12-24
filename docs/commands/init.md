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

Adds `homenv.yaml`, starter compose files, `.env.example`, `AGENTS.md`, `CLAUDE.md` and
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

## How it works

1. It stops if the folder already has a `homenv.yaml`. Without `--name`, the suggested name is
   the folder name in lowercase, with spaces and underscores turned into dashes and other
   characters dropped.
2. It copies the starter files into a temporary folder: `homenv.yaml` and the three compose
   files from `addons/adopt` in the homenv install, and the shared files from
   `templates/_common`. There it replaces the placeholder `__PROJECT__` with the name.
3. It copies from the temporary folder into your project only the files that do not exist yet.
4. It appends `.homenv/`, `.env`, `.env.*` and `!.env.example` to `.gitignore`, and `.homenv` to
   `.dockerignore`. A line that is already there is not added twice.
5. It copies the settings schema to `.homenv/homenv.schema.json`. The first line of
   `homenv.yaml` points editors at it.
6. It writes `.git/hooks/pre-push`, which runs `homenv check`. An existing hook is kept.

It runs no Docker command and commits nothing.

## See also

- [Editing compose files](../guides/compose-files.md)
- [Project layouts](../guides/layouts.md)

---

[← homenv new](new.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv templates →](templates.md)
