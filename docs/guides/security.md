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
| Projects are isolated from each other | Each environment has its own network. No network is shared between projects. The proxy joins each environment's network to reach its routed services; the environments are not joined to each other |
| Secrets stay out of git, images and bundles | Secrets go in git-ignored `.env` files. `homenv.yaml` is refused when it looks like it holds one. `.dockerignore` keeps `.env` files out of image builds, and `homenv package` refuses to build without that. A bundle never contains the values from your `.env` files |
| Commands on your machine need approval | The `seed:` and `check:` lines of `homenv.yaml` run on your machine, as you. homenv runs them only after you approved them with [`homenv trust`](../commands/trust.md), and asks again when they change. Approvals are stored outside the project, so a project cannot approve itself |
| Containers cannot gain rights | Every service starts with `no-new-privileges`, unless `no_new_privileges: false` is set |
| The proxy cannot control Docker | Only a small filter container mounts the Docker socket, read-only, and it answers read-only questions on a network no project joins. The proxy itself has no socket, drops every capability except binding ports, and runs with `no-new-privileges` |
| Images change only with a release | The proxy, the socket filter, the tunnels and the helper image are pinned to exact versions. So are some add-ons; the others follow a major line. See [Pinned images](#pinned-images) |
| homenv deletes only inside the project | It stops when `.homenv` or one of its folders is a symbolic link. Snapshot names cannot contain a path |
| Settings are checked before use | `domain`, `main` and the memory sizes must have the right form. A project folder whose path holds a quote, a backtick, a dollar sign or a backslash is refused |
| Public links are limited | A tunnel runs with every capability dropped. A background link closes by itself after 8 hours. The ngrok token is passed in a private file, not as a container variable |
| Updates follow releases | `homenv update` moves to a release tag, not to the newest commit |
| Output is cleaned | `--json` output and tables have control characters removed, so a container label or file name cannot inject escape codes into your terminal |
| Tab completion is inert | Names with anything but plain characters are never handed to the shell |

## What homenv does not protect against

Read this part before you rely on the table above.

- **A project's compose files and Dockerfiles are code.** `homenv up` in a project you do not
  trust still builds and runs its containers. A Dockerfile runs any command during the build. A
  compose file can mount folders of your machine into a container, or ask for privileges. The
  approval step of `homenv trust` covers the `seed:` and `check:` lines only. Read
  `homenv validate`'s warnings before the first `up` of someone else's project.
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
- **A container can reach the proxy.** On its own network a container can call the proxy, and
  through it any routed service of any project by name, exactly as a browser on your machine
  can. Isolation between projects covers what is not routed.
- **The proxy can read container details.** Through the socket filter it sees the list of
  containers with their labels and settings, which can include variables. It cannot start, stop
  or change anything.
- **On Linux there is no virtual machine between containers and your system.** Docker Desktop on
  macOS runs containers inside a small virtual machine. On Linux with Docker Engine they share
  the host's kernel directly, so a privileged container, the host network or a mounted Docker socket
  reaches the real machine. The privilege warnings below matter more there.

## Before you run someone else's project

| Step | Look for |
|---|---|
| 1. Read `homenv.yaml` | The `seed:` and `check:` lists. These commands run on your machine, not in a container |
| 2. Run [`homenv validate`](../commands/validate.md) | It starts nothing. It needs Docker running |
| 3. Read its warnings | `privileged`, host network, `pid: host`, `cap_add`, a port on `0.0.0.0`, a mounted Docker socket, a mount outside the project folder |
| 4. Read the compose files and Dockerfiles | What is built and run, which images are pulled, which folders are mounted |
| 5. Run [`homenv trust`](../commands/trust.md) | Read the commands it prints before you answer yes |
| 6. Run `homenv up` | Only now |

```bash
homenv validate
```

```bash
homenv trust
```

What the warnings mean:

| Warning | Meaning |
|---|---|
| `is privileged` | The container has full control of the machine |
| `uses the host network` | It is not isolated, and its ports are open to your network |
| `shares the host process list` | It sees, and may signal, every process |
| `adds Linux capabilities (cap_add)` | It asks for rights a container does not have by default |
| `publishes a port on every network interface` | Other machines can reach it |
| `mounts the Docker socket` | Whoever controls that container controls the machine |
| `mounts <path>, which is outside the project folder` | It reads or writes files that are not the project's |
| `.dockerignore does not leave out the .env files` | A build would copy your variable files into the image |

A warning does not stop `homenv up`. It is there for you to read. If you skipped the approval,
nothing is lost: `homenv up` starts the environment without seeding, and `homenv check` refuses,
until you approve.

## Before you put a bundle on a server

The bundle from [`homenv package`](../commands/package.md) is stricter than a local environment,
but the server is yours to secure.

| Step | Why |
|---|---|
| Set every name under `REQUIRED` in `.env` to a long random value | Passwords and keys have no default in a bundle. `docker compose up` refuses to start until each is set |
| `chmod 600 .env app.env` | They hold passwords and keys |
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
| The Docker socket filter | `tecnativa/docker-socket-proxy:v0.4.2` |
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
| Never mount it | A container needs only `rootCA.pem`, the public part. With HTTPS on, homenv refuses a compose file that mounts the folder or the key |
| Remove it | `mkcert -uninstall` takes the authority out of the trust stores. Then delete the folder that `mkcert -CAROOT` prints |

```bash
mkcert -uninstall
```

homenv downloads mkcert from its official release and verifies the file's checksum before
using it. Asking for your password at the trust step is your system's doing, and no tool can
skip it.

## Coding agents

An agent can edit a project's files, `homenv.yaml` included. The approval step exists so that
an edit cannot turn into a command on your machine:

- Changing a `seed:` or `check:` line cancels the approval. `homenv up` then skips seeding and
  `homenv check` refuses.
- Projects' `.claude/settings.json` does not pre-approve `homenv seed`, and puts
  `homenv trust` on the list of commands Claude Code asks you about.
- The rule in `AGENTS.md` and in the skill: an agent never runs `homenv trust --yes` on its own.

An agent that can run arbitrary shell commands is not held back by any of this. The approval
step protects the pre-approved homenv commands, not the machine. See
[Coding agents](coding-agents.md).

## Reporting a vulnerability

Report it privately, not in a public issue. Open a private security advisory on the GitHub
repository, or contact the maintainer directly. The repository is private for now, so the
advisory form is available to people who have access to it.

Say which version you run (`homenv version`), what you did, and what happened.

---

[← Coding agents](coding-agents.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Troubleshooting →](troubleshooting.md)
