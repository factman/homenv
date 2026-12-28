---
title: homenv doctor
parent: Commands
nav_order: 11
---

# homenv doctor

Check that homenv and its requirements are working.

## Synopsis

```text
homenv doctor
```

## Description

Reports the homenv version and install folder, Docker, Compose, whether the Docker daemon is
reachable, git, the proxy, the installed agent skill, HTTPS and the certificate authority, the
machine-wide settings, whether this copy is a signed release, and whether homenv is on your PATH. It exits with an error if something required is missing.

## Examples



```bash
homenv doctor
```

## How it works

It runs each check in turn and prints one line per result. It needs no project, so it works from
any folder.

| Check | How |
|---|---|
| Docker | `docker --version` |
| Compose | `docker compose version` |
| Daemon | `docker info`, which also gives the CPU count and memory |
| Proxy | Is a container named `homenv-proxy-traefik` running? If so, it prints the ports the container really publishes, such as `proxy: running on port 80`. It adds `but the settings say port X: 'homenv proxy up' applies them` when they differ from the settings, and `started by another homenv (settings in ...). It does not serve the addresses of this one` when another homenv on the machine owns the proxy. See [`homenv proxy`](proxy.md) |
| git | `git --version` |
| Agent skill | For each folder that [`homenv skill install`](skill.md) copied into: `diff -rq` between the install's `skills/homenv` and the copy. Prints `agent skill: matches this release (...)`, or says that the copy differs, or that it is still a link |
| HTTPS | When on: is `mkcert` on `PATH` or in `~/.config/homenv/bin`, and does its authority folder hold `rootCA.pem`? |
| Settings | Read from `~/.config/homenv/config`, or the defaults when the file does not exist yet |
| Routing note | When the machine's routing is `ports` or `both`: a note that every routed service has a localhost port which code in another project's container can open too, and that `homenv setup --routing domains`, or `routing: domains` in a project's `homenv.yaml`, publishes no port |
| Release | Whether this copy is a signed release, a package with a signed checksum list, or a development copy. Not an error either way. See [`homenv verify`](verify.md) |
| PATH | Does `PATH` contain the install's `bin` folder? |

The exit status is 1 when Docker, Compose, the daemon or git is missing, or when HTTPS is on but
mkcert or its certificate authority is missing. A stopped proxy, HTTPS being off, a skill copy
that differs and a missing PATH entry are reported but are not errors. A stopped proxy is normal
when no routed environment is running: it stops by itself.

The daemon line tells two cases apart:

| Line | Meaning |
|---|---|
| `daemon: NOT reachable - start Docker Desktop` | Docker is not running |
| `daemon: NOT reachable - this process may not use the Docker socket (permission denied). Docker may be running: a sandboxed shell, such as an agent's, blocks it. Run homenv outside the sandbox.` | Docker may well be running, but this process is not allowed to reach it. Starting Docker does not help |

The second case is typical of a coding agent whose shell runs in a sandbox. Other commands then
stop with a matching message. See [Coding agents](../guides/coding-agents.md).

## See also

- [Troubleshooting](../guides/troubleshooting.md)
- [Coding agents](../guides/coding-agents.md)

---

[← homenv skill](skill.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv verify →](verify.md)
