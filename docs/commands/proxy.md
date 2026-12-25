---
title: homenv proxy
parent: Commands
nav_order: 7
---

# homenv proxy

Control the shared proxy that serves domain names.

## Synopsis

```text
homenv proxy up|down|status|logs
```

## Description

The proxy is one Traefik container shared by every project. It starts by itself when a
project that uses domain names comes up, so you rarely need this command.

Projects do not share a network with each other. The proxy joins each environment's own network
when that environment starts, and leaves it when the environment is stopped, removed or
destroyed. `homenv proxy up` joins the networks of every running routed environment again, which
is the fix when domain names answer `404` after the proxy was recreated.

## Arguments and options

| Name | Meaning |
|---|---|
| `up` | Start the proxy, or apply changed ports and HTTPS settings. Joins the network of every running routed environment again |
| `down` | Stop it. Domain names stop answering; localhost ports keep working |
| `status` | Say whether it is running and on which port. This is the default |
| `logs` | Show its last 100 log lines |

## Examples

Free the memory when nothing needs names:

```bash
homenv proxy down
```

Bring it back, and reconnect it to the running environments:

```bash
homenv proxy up
```

## How it works

The proxy is its own Compose project, `homenv-proxy`, defined in `proxy/compose.yaml` in the
homenv install. It has two containers:

| Service | Image | Role |
|---|---|---|
| `socket` | `tecnativa/docker-socket-proxy:v0.4.2` | The only container that mounts the Docker socket, read-only. It answers read-only questions about containers, networks, events, the version and ping, and refuses every request that changes something (`POST: 0`). 64 MB memory limit |
| `traefik` | `traefik:v3.8.3` | The proxy itself. It has no Docker socket. It asks `socket` at `tcp://socket:2375`. It listens on `127.0.0.1` only. 128 MB memory limit |

Both run with `no-new-privileges`. `traefik` has every Linux capability dropped except the one
that lets it bind ports 80 and 443 (`NET_BIND_SERVICE`). The two talk over `homenv-socket`, an
internal network that no project joins. Both images are pinned to an exact version and change
only with a homenv release.

So a fault in the proxy does not hand over the Docker socket, and with it the machine. What the
proxy can still read through the filter is the list of containers with their labels and
settings.

Routing needs no configuration file. [`homenv up`](up.md) gives each routed service
`traefik.*` labels that hold its host name, its container port and the name of its network,
`<project>-<env>_default`. Then it connects the proxy container to that network with
`docker network connect`. Traefik watches Docker through the filter, sees the labels, and sends
each request to the container whose host name matches.

The proxy is connected to one network per running routed environment. The environments are not
connected to each other, so a container of one project cannot reach a container of another
directly. [`homenv stop`](stop.md), [`homenv down`](down.md), [`homenv destroy`](destroy.md)
and [`homenv prune`](prune.md) disconnect the proxy from the networks of the environments they
stop or remove. A recreated proxy container starts with none of these connections, so
`homenv up` and `homenv proxy up` connect it to every running routed environment again.

With HTTPS on, `proxy/compose.https.yaml` is added. It opens the HTTPS port and mounts
`~/.config/homenv/certs` and `~/.config/homenv/dynamic`. Traefik watches the `dynamic` folder,
where `homenv up` writes one small file per environment that names its certificate.

| Subcommand | Runs |
|---|---|
| `up` | `docker compose up -d` on the proxy files, with the ports from `~/.config/homenv/config`, then `docker network connect <name>_default homenv-proxy-traefik-1` for every running container labelled `traefik.enable=true` |
| `down` | `docker compose down` |
| `status` | Checks for a running container named `homenv-proxy-traefik` |
| `logs` | `docker compose logs --tail 100` |

## See also

- [Routing](../guides/routing.md)
- [Security](../guides/security.md)

---

[← homenv prune](prune.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv update →](update.md)
