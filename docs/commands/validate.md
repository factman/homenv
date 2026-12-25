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

It lists the compose settings that let a container reach outside the project, and warns about
`.env` files that a build would copy into an image. Read this part before the first `homenv up`
of a project you did not write.

Settings that need your approval are printed as `needs approval:`, or as `approved:` once you
have approved the exact list for that environment with [`homenv trust`](trust.md):

| Setting in a compose file | Message says |
|---|---|
| `privileged: true` | `is privileged: it has full control of this machine` |
| `network_mode` other than `bridge` or `none` | `uses network_mode host: it is not kept on the project network` |
| `pid`, `ipc`, `uts`, `userns_mode` or `cgroup` set to `host`, or shared with another container or service | `shares the pid namespace (host)` |
| `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules` | `sets cap_add` |
| A `security_opt` that weakens the sandbox: `unconfined`, `label:disable`, `no-new-privileges:false` | `weakens its sandbox` |
| A mounted Docker socket (`docker.sock`, `/var/run` or `/run`) | `mounts the Docker socket: whoever controls that container controls this machine` |
| A mount, a build `context`, or a `file:` of a `secrets` or `configs` entry outside the project folder | `mounts <path>, which is outside the project folder` |
| Build `additional_contexts` or `ssh` | `builds with ssh (the build can reach outside the project)` |
| Build `network: host` | `builds on the host network` |
| An `external` network | `the project joins the existing network <name>, so it can reach whatever else is on it` |
| An `env_file` outside the project (an absolute path, `~`, `../` or a `$` variable) | `reads variables from <file>, a file outside the project` |

`validate` itself does not fail on these. [`homenv up`](up.md), [`homenv run`](run.md) and
[`homenv build`](build.md) stop until the list is approved.

Settings that are never started, approved or not, are printed as `error:`:

| Setting in a compose file | Message says |
|---|---|
| A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv` (or the folder `HOMENV_CONFIG` points into), `~/.aws` or `~/.gnupg`, or of a folder that contains one of them | `which holds your keys, your settings or your whole home folder` |
| The local certificate authority's folder, or its `rootCA-key.pem`, mounted | `which holds the private key of your local certificate authority (mount only rootCA.pem)` |
| A service with `provider:` | `uses a provider, which runs a program on this machine` |
| An `external` network named `homenv-*` | `the project joins homenv-proxy, a network of homenv itself` |

The remaining findings are warnings, which stop nothing:

| Finding | Message says |
|---|---|
| A port a service publishes itself without `127.0.0.1:` in front (so on every interface) | Other machines can reach it |
| A port a service publishes itself | List it under `routes` so homenv can avoid collisions |
| A `.dockerignore` that lets a `.env` file into the build of a service | Add the lines `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*` |

A mount of a file named `rootCA-key.pem` is always an error; a mount of the authority's whole
folder is caught when HTTPS is on, which is when homenv knows where that folder is. Mounting
only `rootCA.pem` is fine.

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
   `main` a service name, `memory` and `default_memory` sizes, each route `service:port` or
   `service:port:hostport` in digits, and each `branches` value a plain branch name. A project
   folder whose path holds a quote, a backtick, a dollar sign, a backslash or a colon is
   refused, and so is a symbolic link among `.homenv`, its folders, `compose.d`, `homenv.yaml`,
   the compose files and the `.env` files.
3. For each one it runs `docker compose config` on `compose.yaml`, `compose.<env>.yaml` and any
   `compose.d/*.yaml`, so it needs Docker running. It writes `.homenv/run/<name>.yaml` as `up`
   would, but assigns no ports and starts nothing.
4. It checks `homenv.yaml`: each route looks like `service:port` or `service:port:host-port` and
   names a real service, and `main` is one of the routes. Under `config:`, an entry with a real
   value is an error when its name contains `PASSWORD`, `PASSWD`, `SECRET`, `TOKEN`, `API_KEY`,
   `PRIVATE_KEY`, `ACCESS_KEY`, `CREDENTIAL` or `JWT`, or ends in `_PASS`, `_PWD` or `_SALT`,
   or when its value starts like a known key:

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
   service that publishes a host port itself gets a warning, and a second one when the port is
   on `0.0.0.0`. Then it scans the resolved services, networks, secrets and configs, and the
   `env_file` lines of the compose files as written, for the settings in the tables above. It
   prints each one that is never allowed as `error:`. It prints the others as `approved:` when
   their list, sorted, matches the one stored for this environment by
   [`homenv trust`](trust.md), and as `needs approval:` otherwise.
6. For each folder a service is built from, it finds every `.env` and `.env.*` file in it,
   sub-folders included (`node_modules`, `.git` and `.homenv` are skipped, and so is
   `.env.example`). It replays the whole `.dockerignore` of that folder, or
   `Dockerfile.dockerignore` when there is one, against each file, in order, `!` lines
   included. If a file would still be copied, it warns. So listing only `.env`, or bringing a
   file back with `!.env.local`, does not pass. [`homenv package`](package.md) turns the same
   finding into an error.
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
