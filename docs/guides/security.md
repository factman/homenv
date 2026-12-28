---
title: Security
parent: Guides
nav_order: 12.5
---

# Security

What homenv protects on your machine, what it does not, and what to check.

homenv narrows what the software in your containers can reach. It does not make an untrusted
project safe to run.

## What is protected

| Protection | How |
|---|---|
| Nothing listens on your network | The proxy and every routed port are bound to `127.0.0.1` |
| Databases publish no port | Only services under `routes` get an address |
| Projects are isolated from each other | Each environment has its own network. A path between projects needs a [group and a link](groups-and-links.md) that you approve |
| A private service has no address | A service under `private:` is not in the proxy |
| Risky settings need your approval | `privileged`, a Docker socket mount, a mount outside the project, `seed:` and `check:` commands, agent files, groups. You approve with [`homenv trust`](../commands/trust.md) |
| Files that steer tools are read-only in containers | `.git`, `.claude`, `AGENTS.md`, `homenv.yaml`, the compose files and the like |
| Secrets stay out of git, images and bundles | They go in git-ignored `.env` files. A bundle never contains their values |
| Approval is a person's answer | `homenv trust` has no `--yes`. Risky commands from a script or an agent wait for [`homenv approve`](../commands/approve.md) |
| Every command is recorded | [`homenv audit`](../commands/audit.md) shows the record |

## What is not protected

- **Compose files and Dockerfiles are code.** `homenv up` builds and runs them. An approval
  does not judge what the code inside a container does.
- **A container holds the project's secrets** and can change your source. With open egress it
  can send data out. `egress: none` in `homenv.yaml` closes that path.
- **On Docker Desktop, a container can reach your machine's local ports** through
  `host.docker.internal`. `egress: none` closes it for a project.
- **A localhost port is open to your other projects' containers.** With `routing: both` (the
  default) or `ports`, each routed service has a port, and code in another project's
  container can open it by the container's address. That covers pages of added services too,
  such as a database browser or a queue console. Databases and private services have no port
  and stay closed. `routing: domains` in `homenv.yaml` publishes no port for that project, and
  `egress: none` stops a project from calling out this way.
- **A link is a network path, not a login.** Keep a check in the service.
- **Local data is not encrypted**, and the `localdev` passwords of added services are public
  placeholders for local use.
- **A published link is public and has no password.**

## Before you run someone else's project

| Step | Look for |
|---|---|
| 1. Read `homenv.yaml` | The `seed:` and `check:` lists. These commands run on your machine, not in a container |
| 2. Run [`homenv validate`](../commands/validate.md) | It starts nothing. Read the `needs approval:`, `error:` and `warning:` lines |
| 3. Read the compose files and Dockerfiles | What is built and run, which images are pulled, which folders are mounted |
| 4. Run [`homenv trust`](../commands/trust.md) | Read what it prints, and the scripts those commands call, before you answer yes |
| 5. Run `homenv up` | Only now |

## Before you put a bundle on a server

- Set every name under `REQUIRED` in `.env` to a long random value.
- `chmod 600 .env app.env`.
- Put TLS in front: a reverse proxy with a certificate.
- Keep the pages of added services on `127.0.0.1`, and open only the ports you need.
- Update the images.

## More detail

- [Security model](../reference/security-model.md): every protection, the limits, compose
  settings and their messages, pinned images, the certificate authority, reporting a
  vulnerability.
- [Groups and links](groups-and-links.md), [Coding agents](coding-agents.md),
  [Deploying](deploying.md), [Rules](../configuration/rules.md).

---

[← Coding agents](coding-agents.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Troubleshooting →](troubleshooting.md)
