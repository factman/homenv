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
├── .dockerignore         keeps .homenv, .git and the .env files out of image builds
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
4. a generated override that adds ports, proxy labels, default memory limits, the
   `no-new-privileges` option and the `.env` variables (for every service not labelled
   `homenv.inject_env: "false"`)

## What must be a real folder

homenv creates and deletes folders under `.homenv`. So that this never lands somewhere else on
the machine, every project command stops when one of these is a symbolic link: `.homenv`,
`.homenv/data`, `.homenv/data/<env>`, `.homenv/build`, `.homenv/build/<env>`, `.homenv/run`,
`.homenv/package`, `.homenv/snapshots`, `.homenv/snapshots/<env>`, `.homenv/backups`.

```text
error: /path/to/myapp/.homenv/data is a symbolic link. homenv writes and deletes inside .homenv, so it refuses to follow a link there. Replace it with a real folder.
```

The project folder's own path must not contain a quote, a backtick, a dollar sign or a
backslash. homenv refuses to work in such a folder.

## What is kept outside the project

| Where | What |
|---|---|
| `~/.config/homenv/config` | The machine-wide settings |
| `~/.config/homenv/trust/` | Your approvals of projects' `seed:` and `check:` commands, one small file per project folder. See [`homenv trust`](../commands/trust.md) |
| `~/.config/homenv/certs/`, `dynamic/` | HTTPS certificates and the proxy's entries for them |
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
| `app.env` | The variables your app reads, as names without values. Passed into your own services |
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

---

[← Rules](rules.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Guides →](../guides/index.md)
