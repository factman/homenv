---
title: homenv build
parent: Commands
nav_order: 24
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

## How it works

1. It reads `homenv.yaml`. For an environment that has a branch under `branches`, it exports
   that branch (or the `--from` ref) with `git archive` into `.homenv/build/<env>/src` and
   builds from there.
2. With `--working-tree` it builds from the project folder instead, and changes the Compose
   project name from `<project>-<env>` to `<project>-check`. That keeps the images of a check
   build apart from the images of the real environment.
3. It resolves the compose files the same way [`homenv up`](up.md) does: `compose.yaml`,
   `compose.<env>.yaml`, any `compose.d/*.yaml`, and the generated `.homenv/run/<name>.yaml`.
4. It runs `docker compose -p <name> build`, followed by any service names you gave.

It does not run the rule checks, assign ports, start the proxy or start any container.

---

[← homenv exec](exec.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv add →](add.md)
