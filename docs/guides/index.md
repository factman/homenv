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
| [Memory](memory.md) | A limit per service, and a memory and CPU budget per environment. |
| [Data and volumes](data-and-volumes.md) | Where data lives, named volumes, starting data, snapshots and database backups. |
| [Branches and environments](branching.md) | Each environment is tied to a branch or to your working tree. How to add more, such as staging, and promote code from one to the next. |
| [Project layouts](layouts.md) | A project is a folder with a `homenv.yaml`. That one rule covers every repository shape. |
| [Editing compose files](compose-files.md) | The compose files are ordinary Docker Compose. homenv adds ports, proxy labels, default memory limits and env files on top, so leave those out. |
| [Adding services](add-ons.md) | Databases, caches, storage buckets, a mail catcher, queues and search, one command each. |
| [Deploying](deploying.md) | Package an environment into images and a bundle that run on any Docker host, and get them there. |
| [Publishing options](publishing.md) | Temporary public links: what is built in, ngrok, background links, and other methods. |
| [Templates](templates.md) | A template is a small, runnable starting point with dev and prod Dockerfile targets. |
| [Your own templates](custom-templates.md) | Put a folder in `~/.config/homenv/templates/` and it appears in [`homenv templates`](../commands/templates.md) and in the `homenv new` menu. |
| [Coding agents](coding-agents.md) | homenv is built so a coding agent can run a project without guessing. |
| [Security](security.md) | What homenv protects, what it does not, and what to check before running someone else's project or putting a bundle on a server. |
| [Troubleshooting](troubleshooting.md) | Common messages and what to do about them. |
| [Developing homenv](developing.md) | The repository layout, the tests, and how to add an add-on or cut a release. |

---

[← Project layout](../configuration/project-layout.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Routing →](routing.md)
