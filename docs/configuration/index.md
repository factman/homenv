---
title: Configuration
nav_order: 4
has_children: true
has_toc: false
---

# Configuration

The files that control homenv: the project's `homenv.yaml`, its `.env` files, and the machine-wide settings.

| Page | |
|---|---|
| [homenv.yaml](homenv-yaml.md) | The project's settings file. It sits at the project root and is tracked in git, so **it holds no secrets**: those go in `.env` files. [`homenv validate`](../commands/validate.md) refuses keys that look like secrets. |
| [Settings and variables](environment-variables.md) | Settings for an environment live under `config:` in `homenv.yaml`. Variables for your app live in `.env` files and are passed into the containers. |
| [Machine-wide settings](machine-settings.md) | Defaults for every project on this machine. [`homenv setup`](../commands/setup.md) writes them; you rarely edit the file by hand. |
| [Rules](rules.md) | homenv keeps projects isolated and tidy by enforcing a few rules. [`homenv validate`](../commands/validate.md) reports them, and [`homenv up`](../commands/up.md) refuses to start an environment that breaks one. |
| [Project layout](project-layout.md) |  |

---

[← homenv help](../commands/help.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv.yaml →](homenv-yaml.md)
