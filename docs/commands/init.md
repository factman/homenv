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
```

## Description

Adds `homenv.yaml`, starter compose files, `.env.example`, `AGENTS.md`, `CLAUDE.md` and
`.claude/settings.json` to a folder. A file that already exists is kept as it is. It also adds
the homenv lines to `.gitignore` and `.dockerignore`, and installs the pre-push hook when the
folder is the root of a git repository.

The starter `homenv.yaml` it writes has one `check:` line, `homenv build prod --working-tree`.
That line is homenv's own, so `init` approves it for you, as `homenv new` does. Any `seed:` or
`check:` line you add later needs your approval: see [`homenv trust`](trust.md).

`init` also notes that the project was set up on this machine, so `homenv up` does not ask
whether you want to work with it.

`init` does not write through symbolic links. If `.homenv`, `.gitignore`, `.dockerignore`,
`.claude`, `AGENTS.md`, `CLAUDE.md`, `compose.yaml`, `compose.d` or `homenv.yaml` in the folder
is a link, it stops:

```text
error: /home/you/code/myapp/.claude is a symbolic link. homenv does not write through links: replace it with a real file or folder first.
```

Run [`homenv trust`](trust.md) after you edit the `seed:` or `check:` lines. Until then
`homenv check` and the pre-push hook refuse to run them.

When the folder already has a `.claude/settings.json`, `init` keeps it and says so:

```text
  note: the existing .claude/settings.json decides which commands an agent may run without asking. Read it before you let an agent work here.
```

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
   files from `addons/init` in the homenv install, and the shared files from
   `templates/_common`. There it replaces the placeholder `__PROJECT__` with the name.
3. It copies from the temporary folder into your project only the files that do not exist yet.
   The temporary folder is removed even when the command is interrupted.
4. It appends `.homenv/`, `.env`, `.env.*` and `!.env.example` to `.gitignore`. To
   `.dockerignore` it appends `.homenv`, and, when `**/.env.*` is not listed there yet, the
   lines `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*` and `!**/.env.example`, so
   a build never copies your variable files into an image. With them come lines for files that
   hold credentials: `.claude`, `**/.npmrc`, `**/.netrc`, `**/.pypirc`, `**/*.pem`, `**/*.key`,
   `**/id_rsa*`, `**/id_ed25519*`, `**/.aws` and `**/.ssh`.
5. It copies the settings schema to `.homenv/homenv.schema.json`. The first line of
   `homenv.yaml` points editors at it.
6. It writes `.git/hooks/pre-push`, which runs `homenv check`. An existing hook is kept.
7. It records its starter `check:` line as approved (see [`homenv trust`](trust.md)).

It runs no Docker command and commits nothing.

## See also

- [Editing compose files](../guides/compose-files.md)
- [Project layouts](../guides/layouts.md)

---

[← homenv new](new.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv templates →](templates.md)
