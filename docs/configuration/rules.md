---
title: Rules
parent: Configuration
nav_order: 4
---

# Rules

homenv keeps projects isolated and tidy by enforcing a few rules.
[`homenv validate`](../commands/validate.md) reports them, and
[`homenv up`](../commands/up.md) refuses to start an environment that breaks one.

| Rule | Why | Fix |
|---|---|---|
| Service memory limits fit the project budget | One project must not starve the others | Lower `mem_limit` values or raise `memory` |
| No named volumes, unless `named_volumes: true` | Deleting the project folder should delete its data | Bind-mount under `${HOMENV_DATA}` |
| Routes name real services, as `service:port` | A typo would silently route nothing | Correct `routes` in `homenv.yaml` |
| `main` is one of the routes | The bare name must point somewhere | Correct `main` |
| No secrets in `homenv.yaml` | The file is tracked in git and holds settings only | Move them to `.env.local` |
| No `env:` section in `homenv.yaml` | Settings go under `config:`; variables for the app go in `.env` files | Rename the section, or move the variables |

Warnings, which do not stop anything:

| Warning | Meaning |
|---|---|
| A service publishes a host port itself | Write it as a route instead, so homenv can avoid collisions |
| A service mounts a path outside the project folder | The project is no longer self-contained |

A service with no `mem_limit` is not an error: it gets `default_memory`.

---

[← Machine-wide settings](machine-settings.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layout →](project-layout.md)
