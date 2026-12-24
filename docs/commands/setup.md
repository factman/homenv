---
title: homenv setup
parent: Commands
nav_order: 1
---

# homenv setup

Set the machine-wide defaults: how apps are reached, the domain, HTTPS and memory.

## Synopsis

```text
homenv setup [--routing ports|domains|both] [--domain NAME] [--http-port N]
             [--https | --no-https] [--https-port N]
             [--default-memory SIZE] [--project-memory SIZE] [--yes]
```

## Description

On a terminal, `setup` asks each question and shows the current value in brackets; press Enter
to keep it. Any value given as a flag is not asked. The answers are saved in
`~/.config/homenv/config` and apply to every project that does not override them in its own
`homenv.yaml`.

Turning HTTPS on downloads the certificate tool (mkcert) if it is missing and offers to create
and trust a local certificate authority. That last step asks for your system password once.

## Arguments and options

| Name | Meaning |
|---|---|
| `--routing MODE` | `both` (default), `ports` or `domains`. See [Routing](../guides/routing.md) |
| `--domain NAME` | Domain suffix for hostnames. Default `localhost` |
| `--http-port N` | Port the shared proxy listens on for HTTP. Default `80` |
| `--https / --no-https` | Turn HTTPS for domain names on or off |
| `--https-port N` | Port the proxy listens on for HTTPS. Default `443` |
| `--default-memory SIZE` | Limit for a service that sets no `mem_limit`. Default `1g` |
| `--project-memory SIZE` | Budget for the service limits of one environment. Default `4g`; `0` for none |
| `--yes, -y` | Do not ask; keep current values for anything not given as a flag |

## Examples

Answer the questions interactively:

```bash
homenv setup
```

Use ports only, never the proxy:

```bash
homenv setup --routing ports --yes
```

Turn HTTPS on:

```bash
homenv setup --https
```

Move the proxy off port 80:

```bash
homenv setup --http-port 8080 --yes
```

## Notes

Running environments pick up changed settings on their next `homenv up`.

## See also

- [Machine-wide settings](../configuration/machine-settings.md)
- [HTTPS](../guides/https.md)
- [Memory](../guides/memory.md)

---

[← Commands](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv new →](new.md)
