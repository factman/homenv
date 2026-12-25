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

It also checks for secrets in the wrong place. A setting in `homenv.yaml` that looks like a
secret is an error, and one in a `.env` file that git would commit is a warning. A setting looks
like a secret when its name says so (`PASSWORD`, `SECRET`, `TOKEN`, `API_KEY` and similar), or
when its value is shaped like a known key, whatever the name. This is a heuristic that catches
common mistakes. It is not a secret scanner, and a clean result does not prove there is none.

It also adds up the services' memory and CPU limits and compares them with the environment's
budget.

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
   names a real service, and `main` is one of the routes. Under `config:`, an entry with a real
   value is an error when its name contains `PASSWORD`, `PASSWD`, `SECRET`, `TOKEN`, `API_KEY`,
   `PRIVATE_KEY`, `ACCESS_KEY` or `CREDENTIAL`, or when its value starts like a known key:

   | Value starts with | Usually is |
   |---|---|
   | `sk_live_`, `sk_test_`, `rk_live_` | A Stripe key |
   | `ghp_`, `gho_`, `ghs_`, `github_pat_` | A GitHub token |
   | `glpat-` | A GitLab token |
   | `xoxb-`, `xoxa-`, `xoxp-`, `xoxs-` | A Slack token |
   | `AKIA...` | An AWS access key |
   | `AIza...` | A Google API key |
   | `-----BEGIN ` | A private key or certificate |
   | `eyJ....eyJ` | A JSON Web Token |

   An empty value, or one that is only a `${NAME}` reference, is not flagged.
4. It checks the resolved services: a named volume is an error unless `named_volumes: true`. A
   service that publishes a host port itself, or mounts a folder outside the project, gets a
   warning.
5. Inside a git repository it checks `.env` and `.env.<env>` with the same name and value
   tests: a match in a file that is not git-ignored is a warning.
6. It adds up the memory limits, counting the default for each service that sets none, and
   compares the total with the memory budget: `BUDGET_MEMORY` in the environment's `config:`
   section if set, else `memory` in `homenv.yaml`, else the machine-wide project memory.
7. It adds up the `cpus` of the services and compares the total with the CPU budget:
   `BUDGET_CPUS` in the environment's `config:` section if set, else `cpus` in `homenv.yaml`.
   No CPU budget, or `0`, means no check. Services without `cpus` count as zero.

It prints `<env>: ok` or `<env>: failed` for each, and exits with an error if any failed.

## See also

- [Rules](../configuration/rules.md)
- [Memory and CPU](../guides/memory.md)

---

[← homenv package](package.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv check →](check.md)
