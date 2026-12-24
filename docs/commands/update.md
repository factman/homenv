---
title: homenv update
parent: Commands
nav_order: 8
---

# homenv update

Update homenv itself.

## Synopsis

```text
homenv update [--check]
```

## Description

Fetches the latest version into the folder homenv was installed in and switches to it. Every
project uses the new version at once, because the command is global.

It refuses to update a copy that has local changes.

## Arguments and options

| Name | Meaning |
|---|---|
| `--check` | Only say whether an update is available |

## Examples

See if there is a new version:

```bash
homenv update --check
```

Update:

```bash
homenv update
```

## How it works

homenv is installed as a git checkout, and `update` is a fast-forward of that checkout.

1. It checks that the install folder is a git repository. If not, it stops and tells you to
   reinstall with `install.sh`.
2. It runs `git fetch --tags origin`.
3. It counts the commits the upstream branch has that your copy does not. Zero means up to date.
4. With `--check` it reports that number and stops.
5. It stops if `git status` shows any local change in the install folder.
6. It runs `git merge --ff-only` to the upstream branch. It never creates a merge commit; if a
   fast-forward is not possible, it stops and leaves the folder as it was.

Nothing in Docker changes, and running environments are not touched.

## Notes

What changed in each version is listed in `CHANGELOG.md` at the top of the repository.

## See also

- [Install](../getting-started/install.md)

---

[← homenv proxy](proxy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv completion →](completion.md)
