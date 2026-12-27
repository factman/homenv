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

`url` is the domain name and `local_url` the localhost address. Each is `null` when that
routing mode is off. `local_url` is also `null` before the environment's first start.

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
  [`homenv up`](up.md) writes when it assigns ports. If the service is not in that file yet, no
  port is shown.

## Notes

- Ports can shift when another environment holds them, so read addresses from here rather than
  assuming them.
- To link two projects, prefer the domain name. If you need the port of another project, read
  it after that project's environment has started once, never before.

---

[← homenv status](status.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv open →](open.md)
