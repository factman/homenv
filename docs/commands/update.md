---
title: homenv update
parent: Commands
nav_order: 8
---

# homenv update

Update homenv itself, or pin it to a version.

## Synopsis

```text
homenv update [--check] [--to VERSION]
```

## Description

Fetches the latest version into the folder homenv was installed in and switches to it. Every
project uses the new version at once, because the command is global.

`--to VERSION` switches to one release instead and stays there, for a team that wants everyone
on the same version, or to go back after a bad update. A plain `homenv update` returns to the
main line and the latest version.

It refuses to change a copy that has local changes.

## Arguments and options

| Name | Meaning |
|---|---|
| `--check` | Only say whether an update is available. On a pinned copy it says which version it is pinned to |
| `--to VERSION` | Pin homenv to a release tag, such as `v0.6.0` |

## Examples

See if there is a new version:

```bash
homenv update --check
```

Update:

```bash
homenv update
```

Pin to a version:

```bash
homenv update --to v0.6.0
```

Return to the latest:

```bash
homenv update
```

## How it works

homenv is installed as a git checkout, and `update` is a fast-forward of that checkout.

1. It checks that the install folder is a git repository. If not, it stops and tells you to
   reinstall with `install.sh`.
2. It runs `git fetch --tags origin`.
3. With `--to VERSION` it checks that the tag exists (if not, it lists the versions that do),
   stops if `git status` shows a local change, and runs `git checkout` on the tag. The install
   folder is then on no branch, which is how homenv knows it is pinned. It stops here.
4. On a pinned copy, `--check` says so and stops. A plain `update` runs `git checkout` on the
   main branch first.
5. It counts the commits the upstream branch has that your copy does not. Zero means up to date.
6. With `--check` it reports that number and stops.
7. It stops if `git status` shows any local change in the install folder.
8. It runs `git merge --ff-only` to the upstream branch. It never creates a merge commit; if a
   fast-forward is not possible, it stops and leaves the folder as it was.

Nothing in Docker changes, and running environments are not touched.

## Notes

What changed in each version is listed in `CHANGELOG.md` at the top of the repository.

To install a chosen version from the start, set `HOMENV_REF` for the installer, for example
`HOMENV_REF=v0.6.0`. See [Install](../getting-started/install.md).

## See also

- [Install](../getting-started/install.md)

---

[← homenv proxy](proxy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv completion →](completion.md)
