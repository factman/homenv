---
title: homenv check
parent: Commands
nav_order: 21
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

## Notes

```yaml
check:
  - homenv run app npm test
  - homenv build prod --working-tree
```

## See also

- [homenv.yaml](../configuration/homenv-yaml.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv validate](validate.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv destroy →](destroy.md)
