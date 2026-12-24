---
title: homenv destroy
parent: Commands
nav_order: 22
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
`.homenv/build` and `.homenv/run` folders. Data is kept unless you add `--data`.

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

## Notes

After `destroy --data`, deleting the project folder leaves nothing behind on the machine.

---

[← homenv check](check.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv migrate →](migrate.md)
