---
title: homenv destroy
parent: Commands
nav_order: 30
---

# homenv destroy

Remove everything homenv created for a project.

## Synopsis

```text
homenv destroy [--yes] [--data]
```

## Description

Removes the containers, networks and locally built images of every environment of the
project (worktree environments and check builds included), its HTTPS certificates, and the
`.homenv/build`, `.homenv/run` and `.homenv/deploy` folders. Data is kept unless you add `--data`. Database backups in
`.homenv/backups/` are always kept.

It lists what will be removed and asks you to type the project name.

## Arguments and options

| Name | Meaning |
|---|---|
| `--data` | Also delete `.homenv/data` and any named volumes: databases and uploads. This cannot be undone |
| `--yes, -y` | Do not ask for confirmation. Required when there is no terminal |

## Examples

Keep the data:

```bash
homenv destroy
```

Remove everything, then delete the folder:

```bash
homenv destroy --data
```

## How it works

1. It collects the Compose project names that belong to this folder: every container labelled
   `homenv.root=<project folder>`, plus every `.homenv/run/<name>.yaml` file. That is how
   stopped environments, worktree environments and check builds are found.
2. It prints the list and asks for the project name, unless `--yes` is given.
3. For each name it runs `docker compose -p <name> down --remove-orphans --rmi local`, then
   removes any image still labelled with that Compose project. With `--data` it adds
   `--volumes` and removes the named volumes labelled with the project.
4. For each name it deletes the certificate, its key and the proxy's
   `dynamic/<name>.yaml` entry from `~/.config/homenv/`.
5. It deletes `.homenv/build`, `.homenv/run` and `.homenv/deploy`. With `--data` it also
   deletes `.homenv/data`.

Your source files, `homenv.yaml`, the compose files and the `.env` files are not touched.

## Notes

After `destroy --data`, deleting the project folder leaves nothing behind on the machine.

---

[← homenv check](check.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv migrate →](migrate.md)
