---
title: homenv new
parent: Commands
nav_order: 2
---

# homenv new

Create a new project from a template.

## Synopsis

```text
homenv new [NAME] [PATH] [--template TEMPLATE] [--with ADDON[,ADDON]] [--yes]
```

## Description

Copies a template into a new folder, writes the project name into its files, and sets up git
with a `main` branch (for prod), a `dev` branch (checked out) and a pre-push hook that runs
[`homenv check`](check.md). Inside an existing git repository it only creates the files and
commits nothing.

A project made from a template shipped with homenv itself has its `seed:` and `check:` commands
approved from the start, because they come from homenv. A project made from a template in your
own templates folder, `~/.config/homenv/templates/`, does not: `new` tells you to review its
commands with `homenv trust`. Either way the project counts as known to this machine, so
`homenv up` does not ask whether you want to work with it. If you change the commands later, homenv asks again. See
[`homenv trust`](trust.md).

On a terminal, anything you leave out is asked for, including a choice of database when you
gave no `--with`. Without a terminal, `NAME` is required and
the rest take their defaults.

## Arguments and options

| Name | Meaning |
|---|---|
| `NAME` | Project name: lowercase letters, digits and dashes, starting with a letter |
| `PATH` | Folder to create. Default `./NAME`. Must not exist or must be empty |
| `--template, -t TEMPLATE` | Template to use. Default `blank`. List them with [`homenv templates`](templates.md) |
| `--with ADDONS` | Add services from [`homenv add`](add.md), comma-separated: `--with postgres,redis,mailpit`. A database (`postgres`, `mysql`, `mariadb`, `mongo`) is added this way, like any other add-on. Only for templates with a server process |
| `--yes, -y` | Do not ask; use defaults for anything not given |

## Examples

Answer the questions interactively:

```bash
homenv new
```

A React app:

```bash
homenv new shop --template react
```

A Fastify API with Postgres, in a chosen folder:

```bash
homenv new api ~/code/api --template fastify --with postgres
```

The same with Redis and a mail catcher:

```bash
homenv new api ~/code/api --template fastify --with postgres,redis,mailpit
```

## How it works

1. It finds the template folder: `~/.config/homenv/templates/<template>` first, then
   `templates/<template>` in the homenv install. A template is a folder with a `template.conf`.
2. It creates the project folder and copies the template into it, without `template.conf`. Then
   it copies the shared files from `templates/_common` (such as `AGENTS.md` and `.gitignore`)
   where the template has no file of its own. The shared `.dockerignore` leaves `.env` files,
   `.claude` and common key files (`**/.npmrc`, `**/.netrc`, `**/*.pem`, `**/*.key`,
   `**/id_rsa*`, `**/id_ed25519*`) out of every image build. The shared `.gitignore` lists
   `.claude/settings.local.json`.
3. It replaces the placeholder `__PROJECT__` with the project name in every file.
4. For each `--with` name it does what [`homenv add`](add.md) does: it writes
   `compose.d/<addon>.yaml`, connected to the service that `template.conf` names in `DB_SERVICE`.
5. It copies the settings schema to `.homenv/homenv.schema.json`.
6. Outside a git repository it runs `git init -b main`, commits everything, runs
   `git checkout -b dev`, and writes `.git/hooks/pre-push`, which runs `homenv check`. If the
   commit fails (for example, git has no user name yet), it warns and carries on.
7. It notes in `~/.config/homenv/trust/` that the project was made on this machine. When the
   template is one shipped with homenv itself (in the folder homenv runs from), it also stores the approval for the project's `seed:`
   and `check:` lines in `~/.config/homenv/trust/`, as [`homenv trust`](trust.md) would. For a
   template from your own templates folder it stores nothing and prints
   `This project came from your own template (<folder>). Review its commands with: homenv trust`.

No Docker command runs. The first [`homenv up`](up.md) builds the images.

## See also

- [Templates](../guides/templates.md)
- [`homenv init`](init.md) for existing projects

---

[← homenv setup](setup.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv init →](init.md)
