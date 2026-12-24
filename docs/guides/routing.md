---
title: Routing
parent: Guides
nav_order: 1
---

# Routing

How a service becomes reachable from your browser.

## Declare routes

```yaml
routes:
  - web:3000          # service : port the process listens on inside the container
  - api:4000:4100     # optional third part: the localhost port to ask for
main: web
```

The process must listen on `0.0.0.0`, not `127.0.0.1`. Services not listed stay private.

## Pick a mode

| `routing` | Addresses | Uses the proxy |
|---|---|---|
| `ports` | `http://localhost:3000` | no |
| `domains` | `http://myapp-dev.localhost`, `http://api.myapp-dev.localhost` | yes |
| `both` (default) | both | yes |

Set it for the machine with `homenv setup --routing`, or per project in `homenv.yaml`.

## Ports

homenv publishes each routed service on `127.0.0.1`, so nothing is exposed to your network.

- It asks for the port you declared: the third part of the route, else the container port.
- If another environment holds that port, even a stopped one, or another program is listening,
  it takes the next free port and tells you.
- The choice is remembered, so an environment keeps its port across restarts.

This is why dev and prod of the same project run side by side: dev gets 3000, prod gets 3001.
Never write `ports:` in a compose file; read the address from [`homenv url`](../commands/url.md).

## Domain names

| Name | Reaches |
|---|---|
| `<service>.<project>-<env>.<domain>` | Any routed service |
| `<project>-<env>.<domain>` | The `main` service, or the only routed one |
| `<project>-<env>-<worktree>.<domain>` | The same, in a git worktree |

`*.localhost` resolves to your own machine with no setup. A request reaches the shared proxy on
port 80 (or 443) and is forwarded to the right container by its hostname.

## Calls between services

| Caller | Address to use |
|---|---|
| Your browser, or a tool on your machine | `HOMENV_URL_<SERVICE>` or the localhost port |
| Another service in the same project | `http://<service>:<port>`, for example `http://api:4000` |
| A service in another project | That project's domain name. See [Project layouts](layouts.md) |

For CORS, allow every address a front end answers on with `HOMENV_ORIGINS_<SERVICE>`.

## Dev servers that check the host

Vite and Angular refuse requests for unknown host names. The templates already allow the
project's names; in your own setup allow `.localhost` (or your domain) in the dev server config.

See also [HTTPS](https.md) and [Custom domains](custom-domains.md).

---

[← Guides](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [HTTPS →](https.md)
