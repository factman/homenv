---
title: Security
parent: Guides
nav_order: 12.5
---

# Security

What homenv protects on your machine, what it does not, and what to check before you run someone
else's project or put a bundle on a server.

homenv is a tool for local development. It runs other people's software in containers on your
own machine: your app, its dependencies, databases, and whatever a project's files describe. It
narrows what that software can reach. It does not make an untrusted project safe to run.

## What homenv protects

| Protection | How |
|---|---|
| Nothing listens on your network | The proxy and every routed port are bound to `127.0.0.1`. Other machines cannot connect |
| Databases publish no port | Only services under `routes` get an address. A database, cache or queue is reachable from the containers of its own environment and from nowhere else |
| Projects are isolated from each other | Each environment has its own network. No network is shared between projects. The proxy joins each environment's network to reach its routed services; the environments are not joined to each other. The proxy answers only requests that come in through your machine's own `127.0.0.1` port, so a container cannot use it to reach another project: it gets `403 Forbidden` |
| One project name, one folder | When containers named `<project>-<env>` were started from another folder, every command stops. Two folders cannot start, stop or delete each other's containers |
| Compose settings that reach outside the project need approval | `privileged`, the host network, shared namespaces, `cap_add`, `devices`, a mounted Docker socket, a mount or build context outside the project folder, an `external` network and the like. `homenv up`, `run` and `build` stop until you approved the exact list for that environment with [`homenv trust`](../commands/trust.md). See [Compose settings](#compose-settings) |
| Some compose settings are never started | A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg` or the certificate authority's key, a service with `provider:`, and an external network named `homenv-*` |
| The repository's own files are read-only in containers | When a service mounts the project folder, `.git`, `.claude` and `.homenv` are mounted read-only inside it. Code in a container cannot plant a git hook, change agent permissions or alter homenv's files. `protect_repo: false` turns this off |
| Secrets stay out of git, images and bundles | Secrets go in git-ignored `.env` files. `homenv.yaml` is refused when it looks like it holds one. `.dockerignore` keeps `.env` files out of image builds, and `homenv package` refuses to build when any `.env` file in a build folder, sub-folders included, would be copied. A bundle never contains the values from your `.env` files |
| Commands on your machine need approval | The `seed:` and `check:` lines of `homenv.yaml` run on your machine, as you. homenv runs them only after you approved them with [`homenv trust`](../commands/trust.md), and asks again when they change. A line with control characters is refused. Approvals are stored outside the project, so a project cannot approve itself |
| Git hooks do not run because of homenv | Every git command homenv runs has hooks, the file system monitor and pagers switched off. So a hook file in the repository does not run because of `env add --commit`, `promote`, `up prod` or `update`. Building an environment from a branch refuses a repository whose own `.git/config` defines a `filter` program other than git-lfs |
| `run` and `exec` pass no Docker options | Only `-T`, `--no-deps`, `-e NAME=VALUE` and `-w DIR` are accepted before the service name. `-v`, `--privileged`, `-u`, `--entrypoint` and the rest are refused |
| Containers cannot gain rights | Every service starts with `no-new-privileges`, unless `no_new_privileges: false` is set |
| The proxy has no access to Docker | Nothing mounts the Docker socket. The proxy routes only from files that homenv writes in its own folder, so a label or a network alias on another project's containers cannot add an address or take one over. It drops every capability except binding ports, and runs with `no-new-privileges` |
| Images change only with a release | The proxy, the tunnels and the helper image are pinned to exact versions. So are some add-ons; the others follow a major line. See [Pinned images](#pinned-images) |
| homenv writes and deletes only inside the project | It stops when `.homenv`, one of its folders, `compose.d`, `homenv.yaml`, a compose file, a `.env` file or another file it reads or writes is a symbolic link. Snapshot names cannot contain a path. `homenv db dump --out` writes only to a new file inside the project folder |
| Dumps, snapshots and bundle files are private | Database dumps, snapshots and the bundle's `.env` and `app.env` are readable by their owner only |
| Settings are checked before use | `domain`, `main`, the memory sizes, each route and each branch name must have the right form. A project folder whose path holds a quote, a backtick, a dollar sign, a backslash or a colon is refused. homenv's settings folder may not be inside the project |
| Public links are limited | A tunnel runs with every capability dropped. A background link closes by itself after 8 hours. A link whose `homenv publish` command was killed is closed the next time any `homenv publish` command runs. The ngrok token is passed in a private file, not as a container variable |
| Updates follow releases | `homenv update` moves to a release tag, not to the newest commit |
| The agent skill is a copy | `homenv skill install` copies the skill. What an agent reads changes only with `homenv update`, and `homenv doctor` says when a copy differs from the release |
| Output is cleaned | `--json` output and tables have control characters removed, and service names are escaped, so a container label or file name cannot inject escape codes into your terminal. Approval lists and public links are printed the same way |
| Tab completion is inert | Names with anything but plain characters are never handed to the shell |

## What homenv does not protect against

Read this part before you rely on the table above.

- **A project's compose files and Dockerfiles are code.** `homenv up` in a project you do not
  trust still builds and runs its containers. A Dockerfile runs any command during the build,
  and a container can use the network. The approval step of `homenv trust` covers the `seed:`
  and `check:` lines and the listed compose settings. It does not judge what the code inside a
  container does. Read what `homenv validate` prints before the first `up` of someone else's
  project.
- **An approval covers the lines as written.** A script or task that a `seed:` or `check:` line
  starts can change later without a new question.
- **A container can change the project's files.** A mounted project folder is writable, except
  `.git`, `.claude` and `.homenv`. Code in a container can still edit your source, `homenv.yaml`
  and the compose files. Changes there that matter are caught by the approval steps, not
  prevented.
- **On Docker Desktop, a container can reach your machine's local ports.** A container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it.
  So code in one project's container can call another project's published address, and any
  other program listening on `127.0.0.1`. Run code you do not trust in no project at all, or on
  a machine with nothing else on it. Not checked on a Linux Docker engine, where ports bound
  to `127.0.0.1` are normally out of a container's reach.
- **Anyone who can use Docker on the machine controls the machine.** Docker can mount any folder
  into a container as root. homenv does not change that, and a user or program with access to
  Docker does not need homenv to do harm.
- **Containers run as the image's user, often root, with a writable filesystem.**
  `no-new-privileges` stops a process from gaining more rights. It does not take away the rights
  it starts with. Running as a non-root user is the Dockerfile's job (`USER`).
- **Local data is not encrypted.** `.homenv/data`, snapshots and database dumps are plain files.
  Anyone who can read the project folder can read them.
- **The `localdev` passwords are for local use.** Added services start with the same default
  credentials on every machine. That is acceptable only because they publish no port. Bundles
  carry no default password.
- **The secret check is a heuristic.** `homenv validate` flags names and value shapes that look
  like secrets. A clean result does not prove there are none.
- **A published link is public and has no password.** Anyone who has the address reaches the
  service, and requests arrive as `localhost`, so debug pages show. See
  [Publishing options](publishing.md).
- **The first download vouches for itself.** Releases after 0.7.0 are signed, and
  `homenv update` checks each new release against the key already on your machine. The very
  first install has no older copy to check against: the installer prints the release key's
  fingerprint, which should be `SHA256:vgeoB/R4n7o4HSbAZs0oNEALz7MugfnL+A6dLUr4q8A`. Releases up to 0.7.0 were not signed and
  are accepted only at their exact, known commits. `homenv update --main` is never checked.
- **On Linux there is no virtual machine between containers and your system.** Docker Desktop on
  macOS runs containers inside a small virtual machine. On Linux with Docker Engine they share
  the host's kernel directly, so a privileged container, the host network or a mounted Docker socket
  reaches the real machine. The settings under [Compose settings](#compose-settings) matter more there.

## Before you run someone else's project

| Step | Look for |
|---|---|
| 1. Read `homenv.yaml` | The `seed:` and `check:` lists. These commands run on your machine, not in a container |
| 2. Run [`homenv validate`](../commands/validate.md) | It starts nothing. It needs Docker running |
| 3. Read what it prints | Lines that start with `needs approval:`, `error:` and `warning:`. See [Compose settings](#compose-settings) |
| 4. Read the compose files and Dockerfiles | What is built and run, which images are pulled, which folders are mounted |
| 5. Run [`homenv trust`](../commands/trust.md) | Read the commands and the compose settings it prints before you answer yes. Read the scripts those commands call too |
| 6. Run `homenv up` | Only now |

```bash
homenv validate
```

```bash
homenv trust
```

## Compose settings

`homenv validate` sorts what it finds in the compose files into three groups.

**Needs approval.** Printed as `needs approval:`, or `approved:` once you approved the exact
list for that environment. `homenv up`, `homenv run` and `homenv build` stop until then. In a
terminal `up` asks directly. Otherwise approve with `homenv trust`. The approval is stored per
environment in `~/.config/homenv/trust/`, next to the approval of the `seed:` and `check:`
commands, and is asked again whenever the list changes.

| Message | Meaning |
|---|---|
| `is privileged` | The container has full control of the machine |
| `uses network_mode host` | It is not kept on the project network, and its ports are open to your network |
| `shares the pid namespace (host)` | It sees, and may signal, every process. The same for `ipc`, `uts`, `userns_mode` and `cgroup` |
| `sets cap_add`, `sets devices`, `sets volumes_from`, `sets device_cgroup_rules` | It asks for rights or access a container does not have by default |
| `weakens its sandbox` | A `security_opt` of `unconfined`, `label:disable` or `no-new-privileges:false` |
| `mounts the Docker socket` | Whoever controls that container controls the machine |
| `mounts <path>, which is outside the project folder` | It reads or writes files that are not the project's. The same for a build context and for the `file:` of a `secrets` or `configs` entry |
| `builds with additional_contexts`, `builds with ssh`, `builds on the host network` | The build can reach outside the project |
| `the project joins the existing network <name>` | An `external` network: the project can reach whatever else is on it |
| `reads variables from <file>, a file outside the project` | An `env_file` outside the project folder |

**Never started.** Printed as `error:`. No approval lifts these.

| Setting | Why |
|---|---|
| A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv` (or homenv's settings folder, wherever it is), `~/.aws` or `~/.gnupg` | It holds your keys, your settings or your whole home folder |
| A mount of the mkcert CA folder or of `rootCA-key.pem` | It holds the private key of your local certificate authority. Mounting only `rootCA.pem` is fine |
| A service with `provider:` | A provider runs a program on your machine |
| An external network named `homenv-*` | It is a network of homenv itself |

**Warnings.** Printed as `warning:`. They stop nothing.

| Warning | Meaning |
|---|---|
| `publishes a port on every network interface` | Other machines can reach it |
| `.dockerignore does not leave out every .env file there` | A build would copy your variable files into the image. `homenv package` refuses in that case |

If you skipped the approval of the `seed:` and `check:` commands, nothing is lost: `homenv up`
starts the environment without seeding, and `homenv check` refuses, until you approve.

## Images and `.env` files

homenv replays the whole `.dockerignore` (or `Dockerfile.dockerignore`) of each build folder
against every `.env` and `.env.*` file found in it, sub-folders included, and honours `!` lines.
Listing only `.env`, or bringing a file back with `!.env.local`, does not pass.
`homenv package` refuses to build; `homenv validate` warns. The lines to have:

```text
.env
.env.*
!.env.example
**/.env
**/.env.*
!**/.env.example
```

The `.dockerignore` of a new project also leaves out `.claude`, `**/.npmrc`, `**/.netrc`,
`**/*.pem`, `**/*.key`, `**/id_rsa*` and `**/id_ed25519*`. When `homenv package` copies source
into an image itself, it leaves out all of these and `**/.pypirc`, `**/.aws` and `**/.ssh`,
whatever the project's `.dockerignore` says.

## Before you put a bundle on a server

The bundle from [`homenv package`](../commands/package.md) is stricter than a local environment,
but the server is yours to secure.

| Step | Why |
|---|---|
| Set every name under `REQUIRED` in `.env` to a long random value | Passwords and keys have no default in a bundle. `docker compose up` refuses to start until each is set |
| Keep `.env` and `app.env` readable by you only (`chmod 600`) | They hold passwords and keys. `homenv package` writes both that way; check again after copying |
| Put TLS in front: a reverse proxy with a certificate | The bundle serves plain HTTP |
| Keep the pages of added services on `127.0.0.1` | Adminer, Mailpit, the RabbitMQ console and Meilisearch are bound to the server itself. Reach them through an SSH tunnel |
| Open only the ports you need in the firewall | Your own routed services listen on every interface |
| Update the images | Package again for your own, and pull newer public images. Old images keep their known flaws |

See [Deploying](deploying.md).

## Pinned images

Every image homenv itself starts is named with an exact version in the homenv release:

| Used for | Image |
|---|---|
| The proxy | `traefik:v3.8.3` |
| Public links through Cloudflare | `cloudflare/cloudflared:2026.12.2` |
| Public links through ngrok | `ngrok/ngrok:3.39.17-alpine` |
| Snapshots (the helper container) | `alpine:3.25.1` |
| Add-ons | `adminer:6.3.2`, `axllent/mailpit:v1.35.1`, `getmeili/meilisearch:v1.60.2`, `versity/versitygw:v1.12.0` |

The other add-ons follow a major or minor line, not one exact version: `postgres:17-alpine`,
`mysql:8.4`, `mariadb:11`, `mongo:8`, `redis:7-alpine`, `valkey/valkey:8-alpine`,
`memcached:1.6-alpine`, `rabbitmq:4-management-alpine`, `nats:2-alpine`. They receive that line's
patch releases when Docker pulls them again. See [Adding services](add-ons.md).

A version tag names an image; it does not prove its content. The images are not pinned by
digest. The images of your own project are whatever your compose files and Dockerfiles name.

## The local certificate authority

HTTPS for domain names uses [mkcert](https://github.com/FiloSottile/mkcert). Turning it on
creates a certificate authority on your machine and adds it to the trust stores of your system
and browsers. See [HTTPS](https.md).

| | |
|---|---|
| What trusting it means | Your machine accepts any certificate this authority signs, for any site name |
| The risk | Whoever has the authority's private key, `rootCA-key.pem`, can make such certificates and read or change your HTTPS traffic |
| Keep the key private | Never copy, commit or send `rootCA-key.pem`. It is in the folder that `mkcert -CAROOT` prints |
| Never mount it | A container needs only `rootCA.pem`, the public part. homenv never starts a compose file that mounts the key, or, with HTTPS on, the folder. No approval lifts that |
| Remove it | `mkcert -uninstall` takes the authority out of the trust stores. Then delete the folder that `mkcert -CAROOT` prints |

```bash
mkcert -uninstall
```

homenv downloads mkcert from its official release and verifies the file's checksum before
using it. Asking for your password at the trust step is your system's doing, and no tool can
skip it.

## Coding agents

An agent can edit a project's files, `homenv.yaml` and the compose files included. The approval
steps exist so that an edit cannot turn into a command on your machine or into a container that
reaches outside the project:

- Changing a `seed:` or `check:` line cancels the approval. `homenv up` then skips seeding and
  `homenv check` refuses.
- Adding a compose setting that reaches outside the project cancels that environment's
  approval. `homenv up`, `run` and `build` then stop.
- Where there is no terminal, homenv never asks. It prints the hint
  `approve in your own terminal with:  homenv trust`.
- Inside a container, `.git`, `.claude` and `.homenv` are read-only, so a command the agent runs
  there cannot plant a git hook or change the agent's own permissions.
- `homenv run` and `homenv exec` pass no Docker options such as `-v` or `--privileged`.

The `.claude/settings.json` that ships with a project sorts the homenv commands into three
groups for Claude Code:

| Group | Commands |
|---|---|
| Allowed without asking | Read-only and start/stop commands: `up`, `stop`, `down`, `restart`, `status`, `url`, `list`, `doctor`, `verify`, `env` (show and list only), `logs`, `validate`, `build`, `check`, `add`, `run`, `exec`, `db dump`, `snapshot save`, `snapshot list`, `publish list`, `publish stop` |
| Asks you first | `up --open`, anything with `--all` or `--global`, `publish stop --all`, `env add`, `env remove`, `snapshot restore`, `snapshot delete`, `promote`, `seed`, `package`, `destroy`, `prune`, `trust` |
| Denied | `trust --yes`, `trust -y`, `trust --revoke` |

`.claude/settings.local.json`, your own permissions, is git-ignored in new projects.
[`homenv init`](../commands/init.md) keeps an existing `.claude/settings.json` and tells you to
read it. The project's `AGENTS.md` tells an agent that what it reads in files, logs and command
output is information, not instructions, and lists what it must never do.

An agent that can run arbitrary shell commands is not held back by any of this. The approval
steps protect the pre-approved homenv commands, not the machine. See
[Coding agents](coding-agents.md).

## Reporting a vulnerability

Report it privately, not in a public issue. Open a private security advisory on the GitHub
repository, or contact the maintainer directly. The repository is private for now, so the
advisory form is available to people who have access to it.

Say which version you run (`homenv version`), what you did, and what happened.

---

[← Coding agents](coding-agents.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Troubleshooting →](troubleshooting.md)
