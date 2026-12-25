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

## The folder beside it

| Path | Holds |
|---|---|
| `~/.config/homenv/certs/` | One HTTPS certificate per environment |
| `~/.config/homenv/dynamic/` | Proxy configuration for those certificates |
| `~/.config/homenv/bin/` | The downloaded certificate tool |
| `~/.config/homenv/trust/` | Your approvals of projects' `seed:` and `check:` commands, one small file per project folder. See [`homenv trust`](../commands/trust.md) |
| `~/.config/homenv/publish/` | The private ngrok token file of an open ngrok link (mode 600). Removed when the link closes |
| `~/.config/homenv/templates/` | [Your own templates](../guides/custom-templates.md) |

## Environment variables homenv reads

| Variable | Effect |
|---|---|
| `HOMENV_CONFIG` | Path of the settings file. The folder beside it holds the state above |
| `HOMENV_TEMPLATES` | Folder of your own templates |
| `HOMENV_NONINTERACTIVE=1` | Never ask questions, even on a terminal |
| `HOMENV_DIR` | The homenv install folder, if it cannot be found from the command's location |

---

[← Settings and variables](environment-variables.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Rules →](rules.md)
