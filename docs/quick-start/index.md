---
title: Quick starts
nav_order: 2.5
has_children: true
has_toc: false
---

# Quick starts

One short recipe per kind of project. Each fits on a screen or two and ends with a running
app. You need homenv installed first: see [Install](../getting-started/install.md).

## Pick the one that matches your project

| Your project | Recipe | What you get |
|---|---|---|
| A new app, one service | [One app](standalone.md) | `myapp-dev.localhost` and `myapp.localhost`, with a database |
| A repository that exists already | [A project you already have](existing-project.md) | homenv added next to your code, nothing overwritten |
| One repository, several services | [A monorepo](monorepo.md) | `shop.localhost` and `api.shop.localhost` from one `homenv.yaml` |
| Several repositories, one system | [Several repositories](polyrepo.md) | `web.shop.localhost` and `api.shop.localhost`, one project per repository |
| Services where some must stay private | [Microservices](microservices.md) | The same system as a monorepo and as separate repositories, side by side |
| You work with a coding agent | [With a coding agent](with-an-agent.md) | What the agent does alone and what waits for you |

## The address rule, once

| Environment | Address |
|---|---|
| `prod` | `<project>.localhost` |
| Any other, such as `dev` | `<project>-<env>.localhost` |
| With `group: shop` | `<project>.shop.localhost` and `<project>-dev.shop.localhost` |

[`homenv url`](../commands/url.md) prints the addresses of the project you are in.

---

[← Compare the workflows](../getting-started/comparison.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [One app →](standalone.md)
