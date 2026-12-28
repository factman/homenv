---
title: Routing
parent: Guides
nav_order: 1
---

# Routing

How a service becomes reachable from your browser.

## In short

- List a service under `routes` and it gets a localhost port, a domain name, or both.
- Services that are not listed stay private to the project.
- Dev and prod run side by side: each has its own port and its own name.
- [`homenv url`](../commands/url.md) prints the real addresses. Never write `ports:` in a
  compose file.

## Declare routes

```yaml
routes:
  - web:3000          # service : port the process listens on inside the container
  - api:4000:4100     # optional third part: the localhost port to ask for
main: web
```

The process must listen on `0.0.0.0`, not `127.0.0.1`.

## Pick a mode

| `routing` | Addresses | Uses the proxy |
|---|---|---|
| `ports` | `http://localhost:3000` | no |
| `domains` | `http://myapp-dev.localhost`, `http://myapp.localhost` | yes |
| `both` (default) | both | yes |

Set it for the machine with `homenv setup --routing`, or per project in `homenv.yaml`:

```yaml
routing: domains
```

A localhost port has a cost. Docker opens it on the service's container, and code in the
containers of your other projects can open it there too. With `domains` no port is opened,
and the proxy answers only your machine. Use `domains` for a project whose services should
not be open to your other projects, or when you run code you do not fully trust. See
[What is not protected](security.md#what-is-not-protected).

## How addresses are named

| Name | Reaches | Example |
|---|---|---|
| `<project>.<domain>` | The main service of `prod` | `myapp.localhost` |
| `<project>-<env>.<domain>` | The main service of any other environment | `myapp-dev.localhost` |
| `<service>.<project>-<env>.<domain>` | Any routed service | `api.myapp-dev.localhost` |
| `<project>-<env>.<group>.<domain>` | A project in a [group](groups-and-links.md) | `web-dev.shop.localhost` |
| `<project>-<env>-<worktree>.<domain>` | A git worktree, `prod` included | `myapp-dev-fix-login.localhost` |

Only the address drops the environment for prod. Containers and commands still say
`myapp-prod`. `*.localhost` resolves to your own machine with no setup.

## Which address to call

| Caller | Address to use |
|---|---|
| Your browser, or a tool on your machine | `HOMENV_URL_<SERVICE>` or the localhost port |
| Another service in the same project | `http://<service>:<port>`, for example `http://api:4000` |
| A container of another project | No path, unless both are in a group and linked. See [Groups and links](groups-and-links.md) |

## Good to know

- Ports listen on `127.0.0.1` only. Nothing is exposed to your network.
- A localhost port is chosen at the first `homenv up` and can shift when another program takes
  it. A domain name is known before the first start and never shifts. Store the domain name.
- A container cannot use the proxy to reach another project: it gets `403 Forbidden`.
- A name answers `404` when the environment is not running or the service is not under
  `routes`.
- Vite and Angular refuse unknown host names. Allow `.localhost` in the dev server config.

## More detail

- [How addresses are named](../reference/address-names.md): every form, renaming, overlaps.
- [Routing in detail](../reference/routing.md): ports, the proxy, networks, CORS.
- [HTTPS](https.md) and [Custom domains](custom-domains.md).

---

[← Guides](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [HTTPS →](https.md)
