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
machine's own `127.0.0.1` port. A request from a container that reaches the proxy directly, over
a project network, gets `403 Forbidden`. A request for a name the proxy does not serve gets `404`.

Projects do not share a network with each other. The proxy joins each environment's own network
when that environment starts, and leaves it when the environment is stopped, removed or
destroyed. `homenv proxy up` joins the networks of every running routed environment again, which
is the fix when domain names answer `404` after the proxy was recreated.

### One proxy per machine

A machine has one proxy. The container carries the settings folder of the homenv that started
it. A second homenv on the same machine that keeps its settings in another folder (another user
folder, or a test copy with its own `HOMENV_CONFIG`) does not replace or stop it:

| There | What happens |
|---|---|
| [`homenv up`](up.md) with domain names, and `homenv proxy up` | Stop with `the shared proxy on this machine was started by another homenv, with its settings in <folder>`. Stop the environments of that homenv from that homenv (`homenv stop --global`), or use localhost ports: `homenv setup --routing ports` |
| `homenv proxy down` | Refused: `the proxy that is running was started by another homenv`. Stop it from that homenv |
| `homenv stop --global`, `homenv down --global`, and the automatic stop of an idle proxy | Leave the proxy alone |
| `homenv proxy status`, [`homenv doctor`](doctor.md) | Say that the proxy was started by another homenv, and where its settings are |

Two installs that share one settings folder, normally `~/.config/homenv`, are one homenv. They
are not affected.

## Arguments and options

| Name | Meaning |
|---|---|
| `up` | Start the proxy, or apply changed ports and HTTPS settings. Joins the network of every running routed environment again |
| `down` | Stop it. Domain names stop answering; localhost ports keep working. Refused when another homenv started the proxy |
| `status` | Say whether it is running and on which ports. The ports are the ones the container really publishes, not the ones in the settings. This is the default |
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

See what it listens on:

```bash
homenv proxy status
```

| Line | Meaning |
|---|---|
| `proxy: running on port 80` | Running. With HTTPS on: `running on port 80 and 443` |
| `proxy: running on port 80, but the settings say port 8080: 'homenv proxy up' applies them` | The settings changed after the proxy started. `homenv proxy up` applies them |
| `proxy: running on port 80, started by another homenv (settings in <folder>). It does not serve the addresses of this one` | Another homenv on this machine owns the proxy. See "One proxy per machine" |
| `proxy: stopped` | Not running |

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
| `_local.yaml` | Each time the proxy is started, and each time an environment is connected | The rule `homenv-local`: an allow-list that holds the subnet of the `homenv-proxy` network and the gateway address of every environment network the proxy is on |
| `<project>-<env>.yaml` | By `homenv up`, with HTTPS on | The certificate of the environment |

Because the routes come from homenv's own files, a label or a network alias that another project
puts on its containers cannot add an address or take one over.

The rule `homenv-local` is applied to every entry point. A request that comes in through the
`127.0.0.1` port arrives from the proxy's own network and is let through. A request from a
container that reaches the proxy directly arrives from a project's network and gets
`403 Forbidden`. So a container cannot use
the proxy's address to reach another project. Containers of one project call each other by service name.

On Docker Desktop (macOS and Windows) one route remains: a container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it. That includes the proxy's own port: a request sent there with another project's name is answered like one from your browser. A project with `egress: none` has no such route. See [Security](../guides/security.md).

The proxy is connected to one network per running routed environment
(`docker network connect <name>_default homenv-proxy-traefik-1`). The environments are not
connected to each other, so a container of one project has no network of its own to a
container of another. A routed service's localhost port is a separate matter: with routing
`ports` or `both` another project's container can open it. See
[the security model](../reference/security-model.md#limits).
[`homenv stop`](stop.md), [`homenv down`](down.md), [`homenv destroy`](destroy.md),
[`homenv env remove`](env.md) and [`homenv prune`](prune.md) delete the route file of the
environment and disconnect the proxy from its network. When no route file is left, the proxy is
stopped and removed. The next `homenv up` starts it again. `homenv stop --global` and
`homenv down --global` remove it too.

A recreated proxy container starts with none of these connections, so `homenv up` and
`homenv proxy up` connect it to every environment that has a route file. A route file whose
network is gone or was replaced is deleted.

The container has the label `homenv.state`, which holds the settings folder of the homenv that
started it. homenv compares it with its own settings folder before it starts, changes or stops
the proxy. A proxy with no such label, started by an older homenv, counts as its own.

With HTTPS on, `proxy/compose.https.yaml` is added. It opens the HTTPS port and mounts
`~/.config/homenv/certs`.

| Subcommand | Runs |
|---|---|
| `up` | Stops if the label `homenv.state` names another settings folder. Otherwise `docker compose up -d` on the proxy files, with the ports from `~/.config/homenv/config`. Then it writes `_local.yaml` and runs `docker network connect <name>_default homenv-proxy-traefik-1` for every environment that has a route file |
| `down` | `docker compose down`, unless the label names another settings folder |
| `status` | Checks for a running container named `homenv-proxy-traefik`, reads its published ports with `docker port` and its owner with `docker inspect` |
| `logs` | `docker compose logs --tail 100` |

## See also

- [Routing](../guides/routing.md)
- [Security](../guides/security.md)

---

[← homenv prune](prune.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv update →](update.md)
