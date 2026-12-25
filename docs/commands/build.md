---
title: homenv build
parent: Commands
nav_order: 24
---

# homenv build

Build an environment's images without starting it.

## Synopsis

```text
homenv build [ENV] [--working-tree | --from REF] [SERVICE...] [-- SERVICE...]
```

## Description

Builds the images only. With `--working-tree`, a snapshot environment is built from the
current files under a separate name (`<project>-check`), so it never disturbs a running prod.
That form is what the templates use in their `check` list.

`build` stops when the compose files have errors, or hold settings that need your approval and
do not have it: a build `context` outside the project folder, `additional_contexts`, `ssh`,
build `network: host`, and the others listed under [`homenv validate`](validate.md). Approve
them with [`homenv trust`](trust.md). On a terminal `build` asks instead.

In a project that has not been used on this machine before, such as a fresh clone, `homenv build`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

After `--`, `build` takes service names only. An option there is refused, so it cannot be used
to push images or to pass build flags that `homenv validate` does not see:

```text
error: '--push' is not passed on to Docker. After -- homenv takes service names only.
```

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--working-tree` | Build from the current files instead of the committed branch |
| `--from REF` | Build from another branch, tag or commit |
| `SERVICE...` | Only these services. After `--`, service names only: an option there is not passed on to Docker |

## Examples

Does prod still build with my changes?

```bash
homenv build prod --working-tree
```

## How it works

1. It reads `homenv.yaml`. For an environment that has a branch under `branches`, it exports
   that branch (or the `--from` ref) with `git archive` into `.homenv/build/<env>/src` and
   builds from there. The export is refused when the repository's own settings, or a file they
   include, name a program: a filter, a merge or diff driver, an ssh command, a credential
   helper and the like. git-lfs is allowed.
2. With `--working-tree` it builds from the project folder instead, and changes the Compose
   project name from `<project>-<env>` to `<project>-check`. That keeps the images of a check
   build apart from the images of the real environment.
3. It resolves the compose files the same way [`homenv up`](up.md) does: `compose.yaml`,
   `compose.<env>.yaml`, any `compose.d/*.yaml`, and the generated `.homenv/run/<name>.yaml`.
4. It runs the rule checks without printing them and stops on an error
   (`the compose files have errors: run 'homenv validate prod'`). Then it stops if a compose
   setting is never allowed, or needs approval and is not approved for this environment.
5. It runs `docker compose -p <name> build`, followed by any service names you gave.

It does not assign ports, start the proxy or start any container.

---

[← homenv exec](exec.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv add →](add.md)
