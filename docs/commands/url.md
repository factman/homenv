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

`url` is the domain name and `local_url` the localhost address. Each is `null` when that
routing mode is off.

Open the dev app in a browser (macOS):

```bash
open "$(homenv url dev | head -1 | cut -f2)"
```

## How it works

It reads `homenv.yaml` and the machine-wide settings, and never asks Docker.

- The domain name is `<project>-<env>.<domain>` for the main service and
  `<service>.<project>-<env>.<domain>` for the others. The scheme is `https` when HTTPS is on. A
  port is added when the proxy is not on the standard one.
- The localhost port is read from `.homenv/run/<name>.ports`, the file
  [`homenv up`](up.md) writes when it assigns ports. If the service is not in that file yet, the
  port from the route is shown.

So before the first `up` the localhost address is the preferred one, and `up` may still move it.

## Notes

Ports can shift when another environment holds them, so read addresses from here rather than assuming them.

---

[← homenv status](status.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv open →](open.md)
