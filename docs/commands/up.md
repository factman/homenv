---
title: homenv up
parent: Commands
nav_order: 9
---

# homenv up

Build and start an environment.

## Synopsis

```text
homenv up [ENV] [--attach] [--all] [--working-tree | --from REF]
```

## Description

Checks the project against the [rules](../configuration/rules.md), assigns localhost ports,
creates the HTTPS certificate if needed, starts the proxy if domain names are in use, then
builds and starts every service. It prints the addresses when done.

`dev` runs the files in your working tree. `prod` (and any environment listed in
`snapshot_envs`) is built from the committed `prod_branch`, exported to `.homenv/build/`, so
you never have to switch branches.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--attach` | Stay attached and stream the logs; Ctrl-C stops the environment |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |
| `--working-tree` | Build a snapshot environment from the current files instead of the committed branch |
| `--from REF` | Build a snapshot environment from another branch, tag or commit |

## Examples

Start dev:

```bash
homenv up
```

Start prod from the main branch:

```bash
homenv up prod
```

Try prod with uncommitted changes:

```bash
homenv up prod --working-tree
```

Run prod from a release tag:

```bash
homenv up prod --from v1.2.0
```

Start every project in a monorepo:

```bash
homenv up dev --all
```

## Notes

Running `up` again is safe: it applies whatever changed.

## See also

- [Routing](../guides/routing.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv doctor](doctor.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv stop →](stop.md)
