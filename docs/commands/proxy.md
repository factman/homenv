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

## Arguments and options

| Name | Meaning |
|---|---|
| `up` | Start the proxy, or apply changed ports and HTTPS settings |
| `down` | Stop it. Domain names stop answering; localhost ports keep working |
| `status` | Say whether it is running and on which port. This is the default |
| `logs` | Show its last 100 log lines |

## Examples

Free the memory when nothing needs names:

```bash
homenv proxy down
```

## How it works

The proxy is its own Compose project, `homenv-proxy`, defined in `proxy/compose.yaml` in the
homenv install. It is one `traefik:v3` container with a 128 MB memory limit. It listens on
`127.0.0.1` only and reads the Docker socket read-only.

Routing needs no configuration file. [`homenv up`](up.md) attaches each routed service to the
shared `homenv-proxy` network and gives it `traefik.*` labels that hold its host name and
container port. Traefik watches Docker, sees the labels, and sends each request to the
container whose host name matches.

With HTTPS on, `proxy/compose.https.yaml` is added. It opens the HTTPS port and mounts
`~/.config/homenv/certs` and `~/.config/homenv/dynamic`. Traefik watches the `dynamic` folder,
where `homenv up` writes one small file per environment that names its certificate.

| Subcommand | Runs |
|---|---|
| `up` | `docker compose up -d` on the proxy files, with the ports from `~/.config/homenv/config` |
| `down` | `docker compose down` |
| `status` | Checks for a running container named `homenv-proxy-traefik` |
| `logs` | `docker compose logs --tail 100` |

## See also

- [Routing](../guides/routing.md)

---

[← homenv prune](prune.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv update →](update.md)
