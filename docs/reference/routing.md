---
title: Routing in detail
parent: Reference
nav_order: 2
---

# Routing in detail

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
| `domains` | `http://myapp-dev.localhost`, `http://api.myapp-dev.localhost` (dev), `http://myapp.localhost` (prod) | yes |
| `both` (default) | both | yes |

Set it for the machine with `homenv setup --routing`, or per project in `homenv.yaml`.

## Ports

homenv publishes each routed service on `127.0.0.1`, so nothing is exposed to your network.

- It asks for the port you declared: the third part of the route, else the container port.
- If another environment holds that port, even a stopped one, or another program is listening,
  it takes the next free port and tells you.
- The choice is remembered, so an environment keeps its port across restarts.
- The port is chosen at the environment's first `homenv up`. Before that,
  [`homenv url`](../commands/url.md) shows `-` in place of a localhost address. The domain name
  is known before the first start and never shifts.

This is why dev and prod of the same project run side by side: dev gets 3000, prod gets 3001.
By name they are `myapp-dev.localhost` and `myapp.localhost`.
Never write `ports:` in a compose file; read the address from [`homenv url`](../commands/url.md).

## Domain names

Prod answers at the project's plain name. Every other environment carries its own name.

| Name | Reaches | Example |
|---|---|---|
| `<project>.<domain>` | The `main` service, or the only routed one, of `prod` | `myapp.localhost` |
| `<project>-<env>.<domain>` | The same, of any other environment | `myapp-dev.localhost`, `myapp-staging.localhost` |
| `<service>.<project>.<domain>`, `<service>.<project>-<env>.<domain>` | Any routed service | `api.myapp.localhost`, `api.myapp-dev.localhost` |
| `<project>.<group>.<domain>`, `<project>-<env>.<group>.<domain>` | A project in a [group](groups-and-links.md) | `web.shop.localhost`, `web-dev.shop.localhost` |
| `<project>-<env>-<worktree>.<domain>` | A git worktree, `prod` included | `myapp-dev-fix-login.localhost` |

Only the address drops the environment for prod. The Compose project, the containers and the
network are still named `<project>-<env>`, for example `myapp-prod`. See
[How addresses are named](address-names.md) for every form.

`*.localhost` resolves to your own machine with no setup. A request reaches the shared proxy on
port 80 (or 443) and is forwarded to the right container by its hostname.

The proxy knows the names from files that homenv writes in its own folder:
`~/.config/homenv/dynamic/routes-<project>-<env>.yaml`, one per running routed environment.
[`homenv up`](../commands/up.md) and [`homenv restart`](../commands/restart.md) write the file.
It points at each routed container by its IP address on the environment's own network.
Stopping, removing or destroying the environment deletes it. homenv puts no proxy labels on
containers, and the proxy does not read any, so a label or a network alias in another project
cannot add an address or take one over.

## Networks

Every environment has its own network, `<project>-<env>_default`. Projects do not share one,
except two projects of a group of which one calls the other (below).

| Who | Is on |
|---|---|
| The services of `myapp-dev` | `myapp-dev_default` only |
| The services of `shop-dev` | `shop-dev_default` only |
| The proxy | Its own network, plus the network of every running environment that has routes and uses domain names |

The proxy joins an environment's network when that environment starts
(`docker network connect`), and leaves it when the environment is stopped, removed or
destroyed. So the proxy reaches every routed service, and the networks of two projects are not
connected. One path remains while localhost ports are published (routing `ports` or `both`):
code in another project's container can open a routed service's port. `routing: domains`
publishes no port. See [Limits](security-model.md#limits).

### The networks of a group

A `group:` in `homenv.yaml` gives no network by itself. Two projects of one group get a
network when one names the other under `links:` and the other lets it in (it has no `allow:`
list, or the list names the caller). Each such pair has one network per environment,
`homenv-group-<group>.<a>.<b>.<env>`, with the two project names in alphabetical order. homenv
creates it closed to the outside, at `homenv up` of either project.

Say `web` links to `api`:

| Who | Is on `homenv-group-shop.api.web.dev` |
|---|---|
| The services `api-dev` offers: its own routed services, and those under `private:` | Yes, with a name |
| The own services of `web-dev`, those it builds or offers | Yes, with no name |
| Databases, caches and every other service added with `homenv add`, routed or not | No |
| The proxy | No |
| A third project, in the group or not | No. Two projects that call the same third one do not meet |

On it an offered service answers as `<service>.<project>.<group>.internal`, and the main service also as
`<project>.<group>.internal`, on its container port over plain HTTP: `http://api.shop.internal:4000`. A service
under `private:` answers there and nowhere else: it is not in the proxy and has no address for
browsers. The group line needs your approval with [`homenv trust`](../commands/trust.md).
Removing the link or the `allow` entry and running `homenv up` takes the network away. See
[Groups and links](groups-and-links.md).

Four things to know:

- The proxy answers only requests that come in through your machine's own `127.0.0.1` port. A
  request from a container that reaches the proxy directly, over a project network, gets
  `403 Forbidden`. A request for a name the proxy does not serve gets `404`. So a container
  cannot use the proxy to reach another project, or its own project's domain names. Inside a
  project, call a service by its service name.
- The proxy stops and is removed by itself when the last routed environment is stopped.
  `homenv up` starts it again.
- A recreated proxy container starts with no connections. `homenv up` and `homenv proxy up`
  connect it to every running routed environment again. If a name answers `404` after the
  proxy was restarted by hand, run one of the two.
- A machine has one proxy, and it belongs to the homenv that started it. A second homenv that
  keeps its settings in another folder (another user folder, or a test copy with its own
  `HOMENV_CONFIG`) does not replace or stop it. There, `homenv up` with domain names stops with
  `the shared proxy on this machine was started by another homenv`. Stop the environments of
  that homenv from that homenv (`homenv stop --global`), or use localhost ports here:
  `homenv setup --routing ports`. Two installs that share `~/.config/homenv` are one homenv.

The proxy has no access to Docker. Nothing mounts the Docker socket. See
[`homenv proxy`](../commands/proxy.md) and [Security](security-model.md).

## Calls between services

| Caller | Address to use |
|---|---|
| Your browser, or a tool on your machine | `HOMENV_URL_<SERVICE>` or the localhost port |
| Another service in the same project | `http://<service>:<port>`, for example `http://api:4000` |
| A routed or private service of another project in the same group, which this project links to and which lets it in | `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, for example `http://api.shop.internal:4000`: the name `<project>.<group>.internal` and the container port |
| A project of the same group without a link, or one that does not let this project in | No shared network |
| A service in another project, with no shared group | No shared network, and the proxy answers `403 Forbidden` to a container that reaches it directly. Only your browser and tools on your machine reach that project's addresses, at `HOMENV_LINK_<PROJECT>_URL`. On Docker Desktop `host.docker.internal` still reaches published ports as a side effect: do not build on it. See [Groups and links](groups-and-links.md) |

For CORS, allow every address a front end answers on with `HOMENV_ORIGINS_<SERVICE>`. For a
front end in another project, allow `HOMENV_LINK_<PROJECT>_URL`.

## Dev servers that check the host

Vite and Angular refuse requests for unknown host names. The templates already allow the
project's names; in your own setup allow `.localhost` (or your domain) in the dev server config.

See also [How addresses are named](address-names.md), [HTTPS](../guides/https.md) and
[Custom domains](../guides/custom-domains.md).

---

[← How addresses are named](address-names.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layouts in detail →](layouts.md)
