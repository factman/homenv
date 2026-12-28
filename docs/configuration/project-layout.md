---
title: Project layout
parent: Configuration
nav_order: 5
---

# Project layout

```text
myapp/
├── homenv.yaml           settings: name, routes, config, budgets, checks, seed
├── compose.yaml          services shared by every environment
├── compose.dev.yaml      what differs in dev: source mounted, live reload
├── compose.prod.yaml     what differs in prod: self-contained images
├── compose.d/            services from 'homenv add', one file each
├── .env, .env.dev, ...   git-ignored: variables for your app
├── .env.example          tracked: the names your app needs
├── AGENTS.md, CLAUDE.md  instructions for coding agents
├── .claude/settings.json pre-approved homenv commands for Claude Code
├── .dockerignore         keeps .homenv, .git, the .env files and key files out of image builds
├── .homenv/              git-ignored, everything generated
│   ├── data/<env>/       databases, uploads, language caches
│   │   └── .seeded       marker: the seed commands ran for this environment
│   ├── build/            source snapshot used to build prod
│   ├── run/              generated compose override, remembered ports
│   ├── backups/          database dumps from 'homenv db dump'
│   ├── snapshots/<env>/  <name>.tar.gz files from 'homenv snapshot save'
│   ├── package/<env>/    bundle from 'homenv package'
│   └── homenv.schema.json  editor schema for homenv.yaml
└── your source
```

## How the compose files combine

For environment `dev`, homenv runs Docker Compose with, in order:

1. `compose.yaml`
2. `compose.dev.yaml`
3. every file in `compose.d/`
4. a generated override that adds ports, default memory limits, the `no-new-privileges`
   option, read-only mounts over the files of a mounted project folder that run or steer tools
   on your machine (`.git`, `.claude`, `.homenv`, `AGENTS.md`, `homenv.yaml`, the compose files
   and more: see [`protect_repo`](homenv-yaml.md#protect_repo)),
   and the `.env` variables (for every service not labelled `homenv.inject_env: "false"`)

## What must be a real folder

homenv creates and deletes folders under `.homenv`, and it reads and writes files at the
project root. So that this never lands somewhere else on the machine, every project command
stops when one of these is a symbolic link:

| What | Which |
|---|---|
| Folders | `.homenv`, `.homenv/data`, `.homenv/data/<env>`, `.homenv/build`, `.homenv/build/<env>`, `.homenv/run`, `.homenv/package`, `.homenv/snapshots`, `.homenv/snapshots/<env>`, `.homenv/backups`, `compose.d` |
| Files at the project root | `homenv.yaml`, `homenv.yaml.homenv-tmp`, `.gitignore`, `.dockerignore`, `compose.yaml`, and every `.env*`, `compose*.yaml` and `*.homenv-tmp` |
| Files inside | Anything under `.homenv`, two levels deep, and anything in `compose.d` |

```text
error: /path/to/myapp/.homenv/data is a symbolic link. homenv writes and deletes there, so it refuses to follow a link. Replace it with a real file or folder.
```

```text
error: /path/to/myapp/.env.local is a symbolic link. homenv does not follow links among its own files, the compose files or the .env files. Replace it with a real file.
```

`.claude` and `AGENTS.md` may be links, except for `homenv init`, which refuses to write through them.

The project folder's own path must not contain a quote, a backtick, a dollar sign, a backslash
or a colon. homenv refuses to work in such a folder. homenv's own settings folder
(`~/.config/homenv`) must not be inside the project, because a project could then approve
itself.

One project name belongs to one folder. If containers named `<project>-<env>` were started from
another folder, every project command stops:

```text
error: 'myapp-dev' is already used by the project in /path/to/other. Two folders cannot share a project name: change 'project:' in /path/to/myapp/homenv.yaml, or run 'homenv destroy' there first.
```

## What is kept outside the project

| Where | What |
|---|---|
| `~/.config/homenv/config` | The machine-wide settings |
| `~/.config/homenv/trust/` | Your approvals, one small file per project folder: the `seed:` and `check:` commands, and for each environment the compose settings that reach outside the project. See [`homenv trust`](../commands/trust.md) |
| `~/.config/homenv/certs/` | HTTPS certificates |
| `~/.config/homenv/dynamic/` | What the proxy reads: `routes-<project>-<env>.yaml` for each running routed environment, `_local.yaml` (the rule that lets only your machine in) and, with HTTPS on, `<project>-<env>.yaml` naming the certificate |
| `~/.config/homenv/links/` | One small file per running environment, `<project>-<env>`: its group, who may call it (`allow`), whom it calls (`links`), the names of its own services, and each service it offers with its container port and address. No secret. Written by `homenv up`, removed by `stop`, `down` and `destroy`. Other projects' [`links:`](homenv-yaml.md#links) read it, and it decides which projects share a network |
| `~/.config/homenv/known/` | One small file per environment that was started, `<project>/<env>`: the public addresses its services had at the last start. No secret. It stays when the environment stops, so a project that links to it still gets real addresses, and `destroy` removes it. It decides nothing about networks |
| `~/.config/homenv/skill-targets` | The folders `homenv skill install` copied the agent skill into, so `homenv update` can refresh them |
| `~/.config/homenv/publish/` | The private ngrok token file of an open ngrok link. Removed when the link closes |

## Adding an environment

```bash
homenv env add staging
```

writes `compose.staging.yaml`, a `staging:` section under `config:` and a line under `branches:`
in `homenv.yaml`. See [`homenv env`](../commands/env.md).

## What `homenv package` writes

`.homenv/package/<env>/` holds what runs the built images on any Docker host:

| File | Role |
|---|---|
| `compose.yaml` | The services, with images instead of builds |
| `.env` | Read by Docker Compose to fill `${NAME}` in `compose.yaml`: settings, ports, addresses, and the required passwords and keys, which start empty. Not passed into containers. Mode 600 |
| `app.env` | The variables your app reads, as names without values. Passed into your own services. Mode 600 |
| `README.txt` | The steps to run it |
| `images.tar.gz` | With `--save`: every image the bundle needs |

See [`homenv package`](../commands/package.md).

## What stays after `homenv destroy`

| Folder | Removed by `destroy` | Removed by `destroy --data` |
|---|---|---|
| `.homenv/build`, `.homenv/run`, `.homenv/package` | Yes | Yes |
| `.homenv/data` (with the `.seeded` markers) | No | Yes |
| `.homenv/backups` | No | No |
| `.homenv/snapshots` | No | No |

`destroy` also removes the project's approval record in `~/.config/homenv/trust/`.

---

[← Rules](rules.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Guides →](../guides/index.md)
