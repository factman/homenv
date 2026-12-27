---
title: homenv open
parent: Commands
nav_order: 18
---

# homenv open

Open the app in your browser.

## Synopsis

```text
homenv open [ENV] [SERVICE] [--domain]
```

## Description

Opens the address of a routed service in your default browser. With no service named it opens the
`main` service, or the only routed one.

It opens the `localhost` port when ports are in use, and the domain name otherwise.
[`homenv up --open`](up.md) does the same right after starting, once the app answers.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE` | A service listed under `routes`. Defaults to the main service |
| `--domain` | Open the domain name (`myapp-dev.localhost`, or `myapp.localhost` for prod) instead of the localhost port |

## Examples

Open the dev app:

```bash
homenv open
```

Open the mail catcher of the dev environment:

```bash
homenv open dev mailpit
```

Open prod by its name:

```bash
homenv open prod --domain
```

## How it works

1. It reads `homenv.yaml` and picks the service: the one you named, else `main`, else the first
   entry under `routes`. The service must be listed under `routes`.
2. It works out the address without asking Docker. The localhost port comes from
   `.homenv/run/<name>.ports`, which [`homenv up`](up.md) writes; before the first `up` it is the
   port from the route. The domain name is `<project>.<domain>` for the main service of `prod`,
   `<project>-<env>.<domain>` for the main service of any other environment, and
   `<service>.` in front of that for the others. See
   [How addresses are named](../reference/address-names.md).
3. It hands the address to the system opener: `open` on macOS; elsewhere `wslview` when that
   exists, else `xdg-open`.

It does not check that the environment is running. If the opener fails, it prints the address
instead.

## Notes

On Linux this uses `xdg-open`. Set `HOMENV_OPENER` to another program to change what opens the address.

## See also

- [homenv url](url.md)
- [homenv up](up.md)

---

[← homenv url](url.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv publish →](publish.md)
