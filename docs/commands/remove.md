---
title: homenv remove
parent: Commands
nav_order: 26
---

# homenv remove

Take out a service that was added with `homenv add`.

## Synopsis

```text
homenv remove NAME
```

`homenv rm NAME` is short for `homenv remove NAME`.

## Description

Deletes `compose.d/<name>.yaml` and the service's line under `routes`. The container goes away on
the next [`homenv up`](up.md).

The service's data is kept in `.homenv/data/<env>/<name>/`. Delete that folder yourself when you
no longer want it.

## Arguments and options

| Name | Meaning |
|---|---|
| `NAME` | The service name, as shown by the files in `compose.d/` |

## Examples

Remove the mail catcher:

```bash
homenv remove mailpit
```

## How it works

1. It checks that `compose.d/<name>.yaml` exists. That file is the only record that a service
   was added, so a service without one is refused.
2. It deletes the file, and the `compose.d` folder too when it is now empty.
3. It deletes the `- <name>:<port>` item from the `routes` list in `homenv.yaml`. A `routes`
   value written on one line is not edited.

No Docker command runs. The container goes away on the next `homenv up` because `up` passes
`--remove-orphans` to Compose, which removes containers of services that are no longer defined.

## Notes

Only services added with `homenv add` can be removed this way. Services you wrote in `compose.yaml` are edited there.

## See also

- [homenv add](add.md)

---

[← homenv add](add.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv db →](db.md)
