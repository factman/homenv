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

It warns about settings that give a container power over your machine, and about `.env` files
that a build would copy into an image. Read these warnings before the first `homenv up` of a
project you did not write:

| Setting in a compose file | Result | Message says |
|---|---|---|
| `privileged: true` | warning | The service has full control of this machine |
| `network_mode: host` | warning | It is not isolated and its ports are open to your network |
| `pid: host` | warning | It shares the host process list |
| `cap_add` | warning | It adds Linux capabilities: check that it needs them |
| A port a service publishes itself without `127.0.0.1:` in front (so on every interface) | warning | Other machines can reach it |
| A mounted Docker socket (`docker.sock`) | warning | Whoever controls that container controls this machine |
| A mounted folder outside the project | warning | The path |
| The local certificate authority's folder, or its `rootCA-key.pem`, mounted | **error** | It holds the private key of your local certificate authority. Mount only `rootCA.pem` |
| `.dockerignore` does not leave out the `.env` files, and a service is built | warning | Add the lines `.env`, `.env.*` and `!.env.example` |

A warning does not stop `homenv up`. An error does. A mount of a file named
`rootCA-key.pem` is always an error; a mount of the authority's whole folder is caught when HTTPS
is on, which is when homenv knows where that folder is.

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
2. Loading the project checks the settings themselves: `domain` must be a plain domain name,
   `main` a service name, and `memory` and `default_memory` sizes. A project folder whose path
   holds a quote, a backtick, a dollar sign or a backslash is refused, and so is a `.homenv`
   folder, or one of its subfolders, that is a symbolic link.
3. For each one it runs `docker compose config` on `compose.yaml`, `compose.<env>.yaml` and any
   `compose.d/*.yaml`, so it needs Docker running. It writes `.homenv/run/<name>.yaml` as `up`
   would, but assigns no ports and starts nothing.
4. It checks `homenv.yaml`: each route looks like `service:port` or `service:port:host-port` and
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
5. It checks the resolved services: a named volume is an error unless `named_volumes: true`. A
   service that publishes a host port itself, or mounts a folder outside the project, gets a
   warning. So does one with `privileged: true`, `network_mode: host`, `pid: host`, `cap_add`,
   a port on `0.0.0.0`, or a mount whose source ends in `docker.sock`. With HTTPS on, a mount of
   the mkcert folder itself, or of a file named `rootCA-key.pem`, is an error; a mount of
   `rootCA.pem` from that folder is allowed.
6. If any service is built from a Dockerfile, it looks for `.env` and `.env.*` files in the
   project folder. If there is one besides `.env.example` and `.dockerignore` has no line that
   excludes them, it warns. [`homenv package`](package.md) turns the same finding into an error.
7. Inside a git repository it checks `.env` and `.env.<env>` with the same name and value
   tests: a match in a file that is not git-ignored is a warning.
8. It adds up the memory limits, counting the default for each service that sets none, and
   compares the total with the memory budget: `BUDGET_MEMORY` in the environment's `config:`
   section if set, else `memory` in `homenv.yaml`, else the machine-wide project memory.
9. It adds up the `cpus` of the services and compares the total with the CPU budget:
   `BUDGET_CPUS` in the environment's `config:` section if set, else `cpus` in `homenv.yaml`.
   No CPU budget, or `0`, means no check. Services without `cpus` count as zero.

It prints `<env>: ok` or `<env>: failed` for each, and exits with an error if any failed.

## See also

- [Rules](../configuration/rules.md)
- [Security](../guides/security.md)
- [Memory and CPU](../guides/memory.md)

---

[← homenv package](package.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv check →](check.md)
