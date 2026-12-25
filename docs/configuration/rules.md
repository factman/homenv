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
| The local certificate authority's folder and its `rootCA-key.pem` are never mounted (the key file always; the folder when HTTPS is on) | Whoever has that key can make certificates your machine trusts | Mount only `rootCA.pem` |
| `.homenv` and its folders are real folders, not symbolic links | homenv deletes inside them, and must not delete elsewhere | Replace the link with a real folder |
| `domain`, `main`, `memory` and `default_memory` have the right form | They end up in routing rules and container settings | Correct the value in `homenv.yaml` |
| No `env:` section in `homenv.yaml` | Settings go under `config:`; variables for the app go in `.env` files | Rename the section, or move the variables |

Warnings, which do not stop anything:

| Warning | Meaning |
|---|---|
| A service publishes a host port itself | Write it as a route instead, so homenv can avoid collisions |
| A service mounts a path outside the project folder | The project is no longer self-contained |
| `privileged: true`, `network_mode: host`, `pid: host`, `cap_add` | The container has power over the machine, or is not isolated from it |
| A port published on every interface (`0.0.0.0`) | Other machines on your network can reach it |
| A mounted Docker socket | Whoever controls that container controls the machine |
| `.dockerignore` does not leave out the `.env` files | A build would copy them, secrets included, into the image. `homenv package` refuses to build in that case |

See [Security](../guides/security.md).

A service with no `mem_limit` is not an error: it gets `default_memory`.

---

[← Machine-wide settings](machine-settings.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layout →](project-layout.md)
