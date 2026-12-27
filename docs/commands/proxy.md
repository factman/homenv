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
project that uses domain names comes up, and it stops and is removed by itself when the last
routed environment is stopped. So you rarely need this command.

The proxy has no access to Docker. It reads route files that homenv writes in its own folder,
one per running routed environment. It answers only requests that come in through your
machine's own `127.0.0.1` port. A request from inside a container gets `403 Forbidden`.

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
| `logs` | Show its last 100 log lines. The proxy logs errors only, so an empty log is normal |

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
homenv install. It has one container:

| Service | Image | Role |
|---|---|---|
| `traefik` | `traefik:v3.8.3` | The proxy. It listens on `127.0.0.1` only. 128 MB memory limit |

It runs with `no-new-privileges` and has every Linux capability dropped except the one that lets
it bind ports 80 and 443 (`NET_BIND_SERVICE`). The image is pinned to an exact version and
changes only with a homenv release.

Nothing mounts the Docker socket. The proxy does not ask Docker anything, and homenv puts no
`traefik.*` labels on containers. The proxy's only source of routes is the folder
`~/.config/homenv/dynamic`, mounted read-only and watched for changes:

| File | Written | Holds |
|---|---|---|
| `routes-<project>-<env>.yaml` | After [`homenv up`](up.md) and [`homenv restart`](restart.md), one per running routed environment | The host names of the environment, and for each routed service the IP address of its containers on the environment's own network, `<project>-<env>_default`, with the container port |
| `_local.yaml` | Each time the proxy is started | The rule `homenv-local`: an allow-list that holds the subnet of the `homenv-proxy` network |
| `<project>-<env>.yaml` | By `homenv up`, with HTTPS on | The certificate of the environment |

Because the routes come from homenv's own files, a label or a network alias that another project
puts on its containers cannot add an address or take one over.

The rule `homenv-local` is applied to every entry point. A request that comes in through the
`127.0.0.1` port arrives from the proxy's own network and is let through. A request from a
container arrives from a project's network and gets `403 Forbidden`. So a container cannot use
the proxy's address to reach another project. Containers of one project call each other by service name.

On Docker Desktop (macOS and Windows) one route remains: a container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it. See [Security](../guides/security.md).

The proxy is connected to one network per running routed environment
(`docker network connect <name>_default homenv-proxy-traefik-1`). The environments are not
connected to each other, so a container of one project cannot reach a container of another.
[`homenv stop`](stop.md), [`homenv down`](down.md), [`homenv destroy`](destroy.md),
[`homenv env remove`](env.md) and [`homenv prune`](prune.md) delete the route file of the
environment and disconnect the proxy from its network. When no route file is left, the proxy is
stopped and removed. The next `homenv up` starts it again. `homenv stop --global` and
`homenv down --global` remove it too.

A recreated proxy container starts with none of these connections, so `homenv up` and
`homenv proxy up` connect it to every environment that has a route file. A route file whose
network is gone or was replaced is deleted.

With HTTPS on, `proxy/compose.https.yaml` is added. It opens the HTTPS port and mounts
`~/.config/homenv/certs`.

| Subcommand | Runs |
|---|---|
| `up` | `docker compose up -d` on the proxy files, with the ports from `~/.config/homenv/config`. Then it writes `_local.yaml` and runs `docker network connect <name>_default homenv-proxy-traefik-1` for every environment that has a route file |
| `down` | `docker compose down` |
| `status` | Checks for a running container named `homenv-proxy-traefik` |
| `logs` | `docker compose logs --tail 100` |

## See also

- [Routing](../guides/routing.md)
- [Security](../guides/security.md)

---

[← homenv prune](prune.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv update →](update.md)
