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
| One project name, one folder | Two folders with the same `project:` name would start, stop and delete each other's containers. A Compose project of that name that homenv did not start is refused too | Change `project:` in one of them, or run `homenv destroy` in the other |
| The project is not named `homenv` | That name is homenv's own | Change `project:` |
| An environment's address does not equal, contain or lie inside the address of another running environment | One project could take over another one's name | Change `project:` or `domain:` |
| `egress` is `open` or `none`, and `none` goes with `routing: domains` or `both` | A closed network cannot publish localhost ports | Change `routing` or `egress` |
| `pass_env` holds variable names only, and not `PATH`, `HOME` or a `HOMENV_*` name | homenv sets those itself | Correct the list |

## Compose settings that are never started

`validate` prints these as `error:`. No approval lifts them.

| Setting | Why |
|---|---|
| A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv` (or the folder `HOMENV_CONFIG` points into), `~/.aws`, `~/.gnupg` or `~/.docker`, or of a folder that contains one of them, directly or through a symbolic link | It holds your keys, your settings or your whole home folder |
| A mount of the local certificate authority's folder (when HTTPS is on) or of `rootCA-key.pem` (always) | Whoever has that key can make certificates your machine trusts. Mounting only `rootCA.pem` is fine |
| A service with `provider:` | A provider runs a program on your machine, not in a container |
| A network named `homenv-*`, external or not | It is a network of homenv itself, such as the proxy's |

## Compose settings that need your approval

These let a container reach outside the project or lift its limits. `validate` prints each as
`needs approval:`, or as `approved:` once you approved the exact list for that environment.
[`homenv up`](../commands/up.md), [`homenv run`](../commands/run.md),
[`homenv build`](../commands/build.md) and [`homenv package`](../commands/package.md) stop
until then. The entries carry their values (which capability, which device, where a mount
lands and whether it is read-only), so changing a value asks again. In a terminal `up` asks directly;
otherwise approve with [`homenv trust`](../commands/trust.md). The approval is stored per
environment in `~/.config/homenv/trust/`, next to the approval of the `seed:` and `check:`
commands, and is asked again whenever the list changes.

| Setting | Meaning |
|---|---|
| `privileged: true` on a service, in a build or in a lifecycle hook | It has full control of the machine |
| `network_mode` other than `bridge` or `none` | It is not kept on the project network |
| `pid`, `ipc`, `uts`, `userns_mode` or `cgroup` shared with the host or with another container | It sees, and may act on, what is outside it |
| `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules`, `runtime`, `cgroup_parent` | It asks for rights or access a container does not have by default |
| A weakened `security_opt`: `unconfined`, `label:disable`, `no-new-privileges:false` | It switches off part of the container's sandbox |
| A mounted Docker socket | Whoever controls that container controls the machine |
| A mount, a build context, a Dockerfile, or a `secrets` or `configs` `file:` outside the project folder | It reads or writes files that are not the project's |
| A mount whose path is a symbolic link that leads outside the project | The same, hidden behind a path that looks local. Shown as `a link to ...` |
| Build `additional_contexts`, `ssh`, `entitlements` or `network: host` | The build can reach outside the project |
| A network with a `name` that is not the project's own, an `external` network, a network driver other than `bridge`, or network `driver_opts` | The project can reach whatever else is on it |
| A volume with a `name` that is not the project's own, an `external` volume, a volume driver other than `local`, or volume `driver_opts` such as a `device` path | Data that is not the project's, or a folder outside it dressed as a volume |
| An `env_file` outside the project | Variables come from a file that is not the project's |
| `protect_repo: false` in `homenv.yaml` | Containers can write to `.git`, `.claude` and the other files that run or steer tools on your machine |
| `no_new_privileges: false` in `homenv.yaml` | A process in a container can gain more rights than it started with |
| `named_volumes: true` in `homenv.yaml` | Data can live outside the project folder |
| Each name under `pass_env:` in `homenv.yaml` | Compose files can read that variable from your shell |
| `group:` in `homenv.yaml`, with its `allow:`, `links:` and `private:` lists | The line says who may call this project's services from their containers, which projects it calls, and which services it offers with no address for browsers. A change to any of them asks again. See [Groups and links](../guides/groups-and-links.md) |

## Warnings

These do not stop anything:

| Warning | Meaning |
|---|---|
| A service publishes a host port itself | Write it as a route instead, so homenv can avoid collisions |
| A port published on every interface (`0.0.0.0`) | Other machines on your network can reach it |
| `.dockerignore` does not leave out every `.env` file | A build would copy them, secrets included, into the image. `homenv package` refuses to build in that case. Add `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*`, `!**/.env.example` |
| A service with `restart: always` | It starts again with Docker even after `homenv stop`. Use `unless-stopped` |

What is checked is what starts: homenv renders one resolved config, checks it and starts the
containers from that same file. Editing a compose file in between changes nothing.

See [Security](../guides/security.md).

A service with no `mem_limit` is not an error: it gets `default_memory`.

---

[← Machine-wide settings](machine-settings.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layout →](project-layout.md)
