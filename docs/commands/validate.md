---
title: homenv validate
parent: Commands
nav_order: 28
---

# homenv validate

Check the compose files and homenv.yaml against the rules.

## Synopsis

```text
homenv validate [ENV] [--all]
```

## Description

Resolves the compose files exactly as `homenv up` would and reports every broken rule with
its fix. It checks the files on disk, for every environment unless you name one. `homenv up`
runs the same checks before starting anything.

It also checks for secrets in the wrong place: a setting in `homenv.yaml` whose name looks like a
secret is an error, and one in a `.env` file that git would commit is a warning.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Check only this environment. Default: all of them |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |

## Examples



```bash
homenv validate
```

A whole monorepo:

```bash
homenv validate --all
```

## How it works

1. It takes one environment per `compose.<env>.yaml` file, or the one you named. It always uses
   the files in the project folder, also for an environment that is normally built from a branch.
2. For each one it runs `docker compose config` on `compose.yaml`, `compose.<env>.yaml` and any
   `compose.d/*.yaml`, so it needs Docker running. It writes `.homenv/run/<name>.yaml` as `up`
   would, but assigns no ports and starts nothing.
3. It checks `homenv.yaml`: each route looks like `service:port` or `service:port:host-port` and
   names a real service, `main` is one of the routes, and there is no `env:` section. Under
   `config:`, a name such as `*PASSWORD*`, `*SECRET*`, `*TOKEN*` or `*API_KEY*` with a real value
   is an error.
4. It checks the resolved services: a named volume is an error unless `named_volumes: true`. A
   service that publishes a host port itself, or mounts a folder outside the project, gets a
   warning.
5. Inside a git repository it checks `.env` and `.env.<env>`: a secret-looking name in a file that
   is not git-ignored is a warning.
6. It adds up the memory limits, counting the default for each service that sets none, and
   compares the total with the `memory` budget.

It prints `<env>: ok` or `<env>: failed` for each, and exits with an error if any failed.

## See also

- [Rules](../configuration/rules.md)

---

[← homenv deploy](deploy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv check →](check.md)
