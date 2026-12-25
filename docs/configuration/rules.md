---
title: Rules
parent: Configuration
nav_order: 4
---

# Rules

homenv keeps projects isolated and tidy by enforcing a few rules.
[`homenv validate`](../commands/validate.md) reports them, and
[`homenv up`](../commands/up.md) refuses to start an environment that breaks one.

| Rule | Why | Fix |
|---|---|---|
| Service memory limits fit the project budget | One project must not starve the others | Lower `mem_limit` values or raise `memory` |
| No named volumes, unless `named_volumes: true` | Deleting the project folder should delete its data | Bind-mount under `${HOMENV_DATA}` |
| Routes name real services, as `service:port` or `service:port:hostport`, with ports in digits only | A typo would silently route nothing, and the value ends up in routing files | Correct `routes` in `homenv.yaml` |
| `main` is one of the routes | The bare name must point somewhere | Correct `main` |
| No secrets in `homenv.yaml` | The file is tracked in git and holds settings only | Move them to `.env.local` |
| `domain`, `main`, `memory` and `default_memory` have the right form | They end up in routing rules and container settings | Correct the value in `homenv.yaml` |
| `branches` values are plain branch names: letters, digits, dots, dashes, underscores and slashes, not starting with `-` | The name is handed to git | Correct the value in `homenv.yaml` |
| No value that is checked as a name holds a line break | A second line could smuggle in something else | Put the value on one line |
| No `env:` section in `homenv.yaml` | Settings go under `config:`; variables for the app go in `.env` files | Rename the section, or move the variables |
| `.homenv` and its folders, `compose.d`, `homenv.yaml`, `.gitignore`, `.dockerignore`, the compose files, the `.env*` files and the files under `.homenv` and `compose.d` are real files and folders, not symbolic links | homenv reads, writes and deletes there, and must not do so elsewhere. `.claude` and `AGENTS.md` may be links | Replace the link with a real file or folder. See [Project layout](project-layout.md) |
| The project folder's path holds no quote, backtick, dollar sign, backslash or colon | The path is written into compose files and mounts | Move or rename the folder |
| homenv's settings folder is not inside the project | A project could approve itself | Unset `HOMENV_CONFIG` |
| One project name, one folder | Two folders with the same `project:` name would start, stop and delete each other's containers | Change `project:` in one of them, or run `homenv destroy` in the other |

## Compose settings that are never started

`validate` prints these as `error:`. No approval lifts them.

| Setting | Why |
|---|---|
| A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv` (or the folder `HOMENV_CONFIG` points into), `~/.aws` or `~/.gnupg`, or of a folder that contains one of them | It holds your keys, your settings or your whole home folder |
| A mount of the local certificate authority's folder (when HTTPS is on) or of `rootCA-key.pem` (always) | Whoever has that key can make certificates your machine trusts. Mounting only `rootCA.pem` is fine |
| A service with `provider:` | A provider runs a program on your machine, not in a container |
| An `external` network named `homenv-*` | It is a network of homenv itself, such as the proxy's |

## Compose settings that need your approval

These let a container reach outside the project. `validate` prints each as `needs approval:`,
or as `approved:` once you approved the exact list for that environment.
[`homenv up`](../commands/up.md), [`homenv run`](../commands/run.md) and
[`homenv build`](../commands/build.md) stop until then. In a terminal `up` asks directly;
otherwise approve with [`homenv trust`](../commands/trust.md). The approval is stored per
environment in `~/.config/homenv/trust/`, next to the approval of the `seed:` and `check:`
commands, and is asked again whenever the list changes.

| Setting | Meaning |
|---|---|
| `privileged: true` | The container has full control of the machine |
| `network_mode` other than `bridge` or `none` | It is not kept on the project network |
| `pid`, `ipc`, `uts`, `userns_mode` or `cgroup` shared with the host or with another container | It sees, and may act on, what is outside it |
| `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules` | It asks for rights or access a container does not have by default |
| A weakened `security_opt`: `unconfined`, `label:disable`, `no-new-privileges:false` | It switches off part of the container's sandbox |
| A mounted Docker socket | Whoever controls that container controls the machine |
| A mount, a build context, or a `secrets` or `configs` `file:` outside the project folder | It reads or writes files that are not the project's |
| Build `additional_contexts`, `ssh` or `network: host` | The build can reach outside the project |
| An `external` network | The project can reach whatever else is on it |
| An `env_file` outside the project | Variables come from a file that is not the project's |

## Warnings

These do not stop anything:

| Warning | Meaning |
|---|---|
| A service publishes a host port itself | Write it as a route instead, so homenv can avoid collisions |
| A port published on every interface (`0.0.0.0`) | Other machines on your network can reach it |
| `.dockerignore` does not leave out every `.env` file | A build would copy them, secrets included, into the image. `homenv package` refuses to build in that case. Add `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*`, `!**/.env.example` |

See [Security](../guides/security.md).

A service with no `mem_limit` is not an error: it gets `default_memory`.

---

[← Machine-wide settings](machine-settings.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layout →](project-layout.md)
