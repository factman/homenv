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
             [--default-memory SIZE] [--project-memory SIZE]
             [--completion | --no-completion] [--agent-confirm on|off] [--yes]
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
| `--completion / --no-completion` | Add Tab completion to your shell profile, or take it out. Without either flag, setup offers it in a terminal when it is not set up yet; with `--yes` it leaves the profile alone |
| `--agent-confirm on\|off` | Whether commands that delete data, reach other projects, publish or change what an environment runs wait for [`homenv approve`](approve.md) when a script or an agent starts them. Default `on`. Only a person at a terminal can switch it off |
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

On a CI machine, or for your own scripts, let `--yes` be enough again. Run it in a terminal:

```bash
homenv setup --agent-confirm off
```

Without a terminal that is refused:

```text
error: only a person at a terminal can switch the confirmation step off
```

## How it works

1. It reads the current values from `~/.config/homenv/config`, or the built-in defaults when the
   file does not exist.
2. For each setting it takes the flag if given, else asks (on a terminal, without `--yes`), else
   keeps the current value. With routing set to `ports`, the domain, port and HTTPS questions
   are skipped.
3. It checks the values: the domain's characters, numeric ports, memory sizes such as `512m` or
   `2g`. It warns about a `.local` domain, and about `.dev` without HTTPS.
4. With HTTPS on and routing other than `ports`, it looks for `mkcert` on `PATH`, then in
   `~/.config/homenv/bin`. If neither exists, it downloads the pinned mkcert release from GitHub with `curl` and compares its
   SHA-256 checksum with the one built into homenv. A file that does not match is deleted.
5. If mkcert has no certificate authority yet, it offers to run `mkcert -install` when on a
   terminal, and otherwise prints the command for you to run. That is the step that changes
   your system trust settings.
6. It writes the file as plain `KEY=VALUE` lines: `ROUTING`, `DOMAIN`, `HTTP_PORT`, `HTTPS`,
   `HTTPS_PORT`, `DEFAULT_MEMORY`, `PROJECT_MEMORY` and `AGENT_CONFIRM`. Without
   `--agent-confirm` it keeps the current value of `AGENT_CONFIRM`.

It does not touch Docker. The proxy picks up a changed port or HTTPS setting on the next
`homenv up` or [`homenv proxy up`](proxy.md).

## Notes

Running environments pick up changed settings on their next `homenv up`.

## See also

- [Machine-wide settings](../configuration/machine-settings.md)
- [HTTPS](../guides/https.md)
- [Memory](../guides/memory.md)

---

[← Commands](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv new →](new.md)
