---
title: homenv check
parent: Commands
nav_order: 29
---

# homenv check

Run the project's checks: tests, lint, a production build. Keep a record of each run.

## Synopsis

```text
homenv check [--last]
```

## Description

Runs the commands listed under `check` in `homenv.yaml`, in order, from the project folder.
The first failure stops the run. The pre-push hook installed by `homenv new` runs this, so a
push is refused when the checks fail. It replaces the cloud pipeline as the answer to "is this
ready".

Every run is recorded: when it ran, whether it passed, and for which files.
[`homenv promote`](promote.md) reads that record, and promotes a branch only when its files
passed. `homenv check --last` shows the latest runs. See [The record](#the-record) below.

The commands run on your machine, as you. homenv runs them only after you approved them, and
asks again when the `check:` lines change. The `seed:` list is approved on its own, so a new
seed line does not stop the checks. Until then `homenv check` stops with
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

### The record

homenv keeps one record per project: per git repository, and per project folder when a
repository holds several. It lives outside the project, in homenv's own folder
(`~/.config/homenv/checks/`), and all git worktrees of the repository share it. The
newest 200 runs are kept.

| Recorded | Example |
|---|---|
| When | `2026-12-26 14:05` |
| Result | `pass` or `fail` |
| Commit and branch | `3f2a91c`, `feature/login` |
| Detail | `3 steps` for a pass, `failed at: <command>` for a failure |

A pass counts for the exact files that were checked: every tracked file and every new file
that git does not ignore, as they were when the run started. When no tracked file is modified,
the pass also counts for the commit that is checked out. So these all hold a pass:

- the same files, committed after the run;
- the same commit on another branch;
- a merge whose result has exactly the files that were checked.

Change one file and the pass no longer counts. Run `homenv check` again.

`homenv check --last` prints the last 10 runs, then says whether the files as they are now have
passed. It runs no check command and needs no approval. In a folder that is not in a git
repository there is no record, and `--last` says so.

## Arguments and options

| Name | Meaning |
|---|---|
| `--last` | Show the last 10 recorded runs and whether the files as they are now passed. Exit status 0 when they passed, 1 when they did not. Runs nothing |

## Examples

```bash
homenv check
```

See the latest runs:

```bash
homenv check --last
```

```text
WHEN              RESULT  COMMIT   BRANCH         DETAIL
2026-12-26 13:40  fail    3f2a91c  feature/login  failed at: homenv run app npm test
2026-12-26 14:05  pass    3f2a91c  feature/login  3 steps
The files as they are now passed 'homenv check' (2026-12-26 14:05).
```

When they have not passed, the last line is
`The files as they are now have not passed 'homenv check'.`

## How it works

1. It finds the project by looking for `homenv.yaml` in the current folder and above, and reads
   the `check` list from it.
2. It checks that the commands are approved: the hash of the project's `check:` lines, and of
   the files they name, must match the one stored in `~/.config/homenv/trust/`. If not, it prints the commands.
   On a terminal it asks, and a yes stores the approval. Otherwise it stops with
   `the check commands are not approved` and the hint
   `approve in your own terminal with:  homenv trust`.
3. Each item runs as its own `bash -euo pipefail -c '<item>'`, from the project folder, with no
   terminal input.
4. The homenv install's `bin` folder is put first on `PATH` for these commands, so a line such
   as `homenv run app npm test` calls the same homenv.
5. Each step is printed as `check N: <command>` before it runs. The first one that exits with an
   error stops the run with `check failed at: <command>`.
6. Before the first step it notes what the files are: the git tree of all tracked and new,
   not ignored files and, when no tracked file is modified, the tree of the checked-out commit.
   After the run it adds one line to the record with the result. A project that is not in a
   git repository is checked the same way, with no record.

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
- [`homenv trust`](trust.md), which approves each list
- [`homenv promote`](promote.md), which needs a pass
- [Branches and environments](../guides/branching.md)

---

[← homenv validate](validate.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv seed →](seed.md)
