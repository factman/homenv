---
title: homenv url
parent: Commands
nav_order: 17
---

# homenv url

Print the addresses of the routed services.

## Synopsis

```text
homenv url [ENV] [--json]
```

## Description

One line per routed service, tab-separated: the service, then its domain name and its
localhost address (one column only when a single routing mode is in use). It works whether or
not the environment is running.

The domain name of `prod` is the project's plain name, `myapp.localhost`. Every other
environment carries its name: `myapp-dev.localhost`. In a group the group's name follows:
`web.shop.localhost`, `web-dev.shop.localhost`. See
[How addresses are named](../reference/address-names.md).

The domain name is known before the first start and never shifts. The localhost port is chosen
at the environment's first [`homenv up`](up.md): the preferred port from `homenv.yaml`, or the
next free one. Before that first start there is no port to show. The localhost column holds `-`,
and a note goes to standard error:

```text
'myapp-dev' has not been started yet, so it has no localhost port: one is chosen at its first start, and it is not always the one in homenv.yaml. 'homenv up dev' prints it.
```

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--json` | Print a JSON array instead of the tab-separated lines |

## Examples

```bash
homenv url
```

For a script or a coding agent:

```bash
homenv url dev --json
```

```json
[{"service":"app","url":"http://myapp-dev.localhost","local_url":"http://localhost:3000"}]
```

```bash
homenv url prod --json
```

```json
[{"service":"app","url":"http://myapp.localhost","local_url":"http://localhost:3001"}]
```

`url` is the domain name and `local_url` the localhost address. Each is `null` when that
routing mode is off. `local_url` is also `null` before the environment's first start.

Open the dev app in a browser (macOS):

```bash
open "$(homenv url dev | head -1 | cut -f2)"
```

## How it works

It works out the addresses from `homenv.yaml` and the machine-wide settings, so Docker does
not need to be running.

- The domain name is `<project>.<domain>` for the main service of `prod` and
  `<project>-<env>.<domain>` for the main service of any other environment. Another routed
  service is a subdomain of that name: `<service>.<project>.<domain>` or
  `<service>.<project>-<env>.<domain>`. With `group:` set, the group's name sits before the
  domain: `<project>.<group>.<domain>`. A git worktree keeps `<project>-<env>-<worktree>` in
  every environment. The scheme is `https` when HTTPS is on. A
  port is added when the proxy is not on the standard one.
- The localhost port is read from `.homenv/run/<name>.ports`, the file
  [`homenv up`](up.md) writes when it assigns ports. If the service is not in that file yet, no
  port is shown.

## Notes

- Ports can shift when another environment holds them, so read addresses from here rather than
  assuming them.
- To give one project the address of another, name it under `links:` in `homenv.yaml`. homenv
  then passes the address in as `HOMENV_LINK_<PROJECT>_URL`, so nothing is copied by hand. See
  [Groups and links](../guides/groups-and-links.md).
- `homenv url` prints public addresses only. A service under `private:` has none. The address
  that a container of a linking project uses, such as `http://api.shop.internal:4000`, is printed by
  `homenv up` of the called project and shown by `homenv env` in the project that links to it.

---

[← homenv status](status.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv open →](open.md)
