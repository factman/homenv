---
title: homenv build
parent: Commands
nav_order: 19
---

# homenv build

Build an environment's images without starting it.

## Synopsis

```text
homenv build [ENV] [--working-tree | --from REF] [SERVICE...]
```

## Description

Builds the images only. With `--working-tree`, a snapshot environment is built from the
current files under a separate name (`<project>-check`), so it never disturbs a running prod.
That form is what the templates use in their `check` list.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--working-tree` | Build from the current files instead of the committed branch |
| `--from REF` | Build from another branch, tag or commit |
| `SERVICE...` | Only these services |

## Examples

Does prod still build with my changes?

```bash
homenv build prod --working-tree
```

---

[← homenv exec](exec.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv validate →](validate.md)
