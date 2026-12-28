---
title: Machine-wide settings
parent: Configuration
nav_order: 3
---

# Machine-wide settings

Defaults for every project on this machine. [`homenv setup`](../commands/setup.md) writes them;
you rarely edit the file by hand.

## Location

`~/.config/homenv/config`. Set the `HOMENV_CONFIG` environment variable to use another file.

```text
ROUTING=both
DOMAIN=localhost
HTTP_PORT=80
HTTPS=off
HTTPS_PORT=443
DEFAULT_MEMORY=1g
PROJECT_MEMORY=4g
AGENT_CONFIRM=on
```

| Key | Default | Overridden per project by |
|---|---|---|
| `ROUTING` | `both` | `routing` |
| `DOMAIN` | `localhost` | `domain` |
| `HTTP_PORT` | `80` | not overridable (the proxy is shared) |
| `HTTPS` | `off` | not overridable |
| `HTTPS_PORT` | `443` | not overridable |
| `DEFAULT_MEMORY` | `1g` | `default_memory` |
| `PROJECT_MEMORY` | `4g` | `memory` |
| `AGENT_CONFIRM` | `on` | not overridable. With `on`, some commands wait for [`homenv approve`](../commands/approve.md) when a script or an agent starts them. Set with `homenv setup --agent-confirm on\|off`; only a person at a terminal can switch it off |

## The folder beside it

| Path | Holds |
|---|---|
| `~/.config/homenv/certs/` | One HTTPS certificate per environment |
| `~/.config/homenv/dynamic/` | What the proxy reads: one `routes-<project>-<env>.yaml` per running routed environment, `_local.yaml` (the rule that lets only your machine in), and the entries for the certificates |
| `~/.config/homenv/links/` | One small file per running environment, `<project>-<env>`: its group, who may call it (`allow`), whom it calls (`links`), the names of its own services, and each service it offers with its container port and address. No secret. Written by `homenv up`, removed by `stop`, `down` and `destroy`. Other projects' [`links:`](homenv-yaml.md#links) read it, and it decides which projects share a network |
| `~/.config/homenv/known/` | One small file per environment that was started, `<project>/<env>`: the public addresses its services had at the last start. No secret. It stays when the environment stops, so a project that links to it still gets real addresses, and `destroy` removes it. It decides nothing about networks |
| `~/.config/homenv/bin/` | The downloaded certificate tool |
| `~/.config/homenv/trust/` | Your approvals, one small file per project folder: the project itself, the `seed:` and `check:` commands, and each environment's compose settings that reach outside the project. See [`homenv trust`](../commands/trust.md) |
| `~/.config/homenv/agentfiles/` | For each project folder, the approved state of its agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills), as hashes |
| `~/.config/homenv/owned/` | For each project folder, the environments homenv started from it. [`homenv destroy`](../commands/destroy.md) goes by this list |
| `~/.config/homenv/pending/` | Commands that wait for [`homenv approve`](../commands/approve.md), and approvals not used yet |
| `~/.config/homenv/checks/` | The record of [`homenv check`](../commands/check.md) runs, per project folder |
| `~/.config/homenv/run/` | The resolved config each environment was last checked and started from |
| `~/.config/homenv/audit.log` | A line when a homenv command starts and a line when it ends: time, terminal or not, agent or parent process, folder, command. Readable by you only. See [`homenv audit`](../commands/audit.md) |
| `~/.config/homenv/skill-targets` | The folders [`homenv skill install`](../commands/skill.md) copied the agent skill into |
| `~/.config/homenv/publish/` | The private ngrok token file of an open ngrok link (mode 600) and the timer of a link with a time limit. Removed when the link closes |
| `~/.config/homenv/templates/` | [Your own templates](../guides/custom-templates.md) |

## Environment variables homenv reads

| Variable | Effect |
|---|---|
| `HOMENV_CONFIG` | Path of the settings file. The folder beside it holds the state above |
| `HOMENV_TEMPLATES` | Folder of your own templates |
| `HOMENV_NONINTERACTIVE=1` | Never ask questions, even on a terminal |
| `HOMENV_DIR` | The homenv install folder, if it cannot be found from the command's location |
| `HOMENV_PUBLISH_VIA` | The tunnel provider for [`homenv publish`](../commands/publish.md), `cloudflare` or `ngrok`. Wins over `publish_via` in `homenv.yaml` |
| `HOMENV_OPENER` | The program [`homenv open`](../commands/open.md) starts in place of the system's own |
| `HOMENV_PUBLISH_IMAGE`, `HOMENV_HELPER_IMAGE` | Another image for the tunnel, or for the small helper container that snapshots use |

homenv passes only a few variables on to Docker Compose: `PATH`, `HOME`, some terminal, locale
and Docker variables, and `HOMENV_*`. Your other shell variables are not visible to compose
files unless the project names them under [`pass_env`](homenv-yaml.md#pass_env).

---

[← Settings and variables](environment-variables.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Rules →](rules.md)
