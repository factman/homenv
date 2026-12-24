---
title: Guides
nav_order: 5
has_children: true
has_toc: false
---

# Guides

How the parts work and how to use them for real projects.

| Page | |
|---|---|
| [Routing](routing.md) | How a service becomes reachable from your browser. |
| [HTTPS](https.md) | HTTPS is off by default and applies to domain names. Localhost ports stay plain `http`. |
| [Custom domains](custom-domains.md) | `localhost` needs no setup and is the right choice for most people. To use another suffix, its names must resolve to `127.0.0.1`. |
| [Memory](memory.md) |  |
| [Data and volumes](data-and-volumes.md) |  |
| [Branches and environments](branching.md) |  |
| [Project layouts](layouts.md) | A project is a folder with a `homenv.yaml`. That one rule covers every repository shape. |
| [Editing compose files](compose-files.md) | The compose files are ordinary Docker Compose. homenv adds ports, proxy labels, default memory limits and env files on top, so leave those out. |
| [Templates](templates.md) | A template is a small, runnable starting point with dev and prod Dockerfile targets. |
| [Your own templates](custom-templates.md) | Put a folder in `~/.config/homenv/templates/` and it appears in [`homenv templates`](../commands/templates.md) and in the `homenv new` menu. |
| [Coding agents](coding-agents.md) | homenv is built so a coding agent can run a project without guessing. |
| [Troubleshooting](troubleshooting.md) | Start with: |

---

[← Project layout](../configuration/project-layout.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Routing →](routing.md)
