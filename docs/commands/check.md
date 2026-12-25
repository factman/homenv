---
title: homenv check
parent: Commands
nav_order: 29
---

# homenv check

Run the project's checks: tests, lint, a production build.

## Synopsis

```text
homenv check
```

## Description

Runs the commands listed under `check` in `homenv.yaml`, in order, from the project folder.
The first failure stops the run. The pre-push hook installed by `homenv new` runs this, so a
push is refused when the checks fail. It replaces the cloud pipeline as the answer to "is this
ready".

The commands run on your machine, as you. homenv runs them only after you approved them, and
asks again when the `seed:` or `check:` lines change. Until then `homenv check` stops with
`the check commands are not approved`, and so does a push, because the hook runs this command.
On a terminal it shows the commands and asks instead. Approve them with
[`homenv trust`](trust.md). A project made with `homenv new` from one of homenv's own
templates starts approved. The approval covers the lines and each project file they name, as
they are now. It does not cover what those start further down, such as a package script.

In a project that has not been used on this machine before, such as a fresh clone, `homenv check`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

## Arguments and options

None.

## Examples



```bash
homenv check
```

## How it works

1. It finds the project by looking for `homenv.yaml` in the current folder and above, and reads
   the `check` list from it.
2. It checks that the commands are approved: the hash of the project's `seed:` and `check:`
   lines must match the one stored in `~/.config/homenv/trust/`. If not, it prints the commands.
   On a terminal it asks, and a yes stores the approval. Otherwise it stops with
   `the check commands are not approved` and the hint
   `approve in your own terminal with:  homenv trust`.
3. Each item runs as its own `bash -euo pipefail -c '<item>'`, from the project folder, with no
   terminal input.
4. The homenv install's `bin` folder is put first on `PATH` for these commands, so a line such
   as `homenv run app npm test` calls the same homenv.
5. Each step is printed as `check N: <command>` before it runs. The first one that exits with an
   error stops the run with `check failed at: <command>`.

An empty or missing `check` list is an error. The pre-push hook is the file
`.git/hooks/pre-push`, which contains `exec homenv check`.

## Notes

```yaml
check:
  - homenv run app npm test
  - homenv build prod --working-tree
```

## See also

- [homenv.yaml](../configuration/homenv-yaml.md)
- [`homenv seed`](seed.md), the same kind of list for starting data
- [`homenv trust`](trust.md), which approves both lists
- [Branches and environments](../guides/branching.md)

---

[← homenv validate](validate.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv seed →](seed.md)
