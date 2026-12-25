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

## Examples



```bash
homenv check
```

## How it works

1. It finds the project by looking for `homenv.yaml` in the current folder and above, and reads
   the `check` list from it.
2. Each item runs as its own `bash -euo pipefail -c '<item>'`, from the project folder, with no
   terminal input.
3. The homenv install's `bin` folder is put first on `PATH` for these commands, so a line such
   as `homenv run app npm test` calls the same homenv.
4. Each step is printed as `check N: <command>` before it runs. The first one that exits with an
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
- [Branches and environments](../guides/branching.md)

---

[← homenv validate](validate.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv seed →](seed.md)
