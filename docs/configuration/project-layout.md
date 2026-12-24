---
title: Project layout
parent: Configuration
nav_order: 5
---

# Project layout

```text
myapp/
├── homenv.yaml           settings: name, routes, config, memory, checks
├── compose.yaml          services shared by every environment
├── compose.dev.yaml      what differs in dev: source mounted, live reload
├── compose.prod.yaml     what differs in prod: self-contained images
├── compose.d/            services from 'homenv add', one file each
├── .env, .env.dev, ...   git-ignored: variables for your app
├── .env.example          tracked: the names your app needs
├── AGENTS.md, CLAUDE.md  instructions for coding agents
├── .claude/settings.json pre-approved homenv commands for Claude Code
├── .homenv/              git-ignored, everything generated
│   ├── data/<env>/       databases, uploads, language caches
│   ├── build/            source snapshot used to build prod
│   ├── run/              generated compose override, remembered ports
│   ├── backups/          database dumps from 'homenv db dump'
│   └── homenv.schema.json  editor schema for homenv.yaml
└── your source
```

## How the compose files combine

For environment `dev`, homenv runs Docker Compose with, in order:

1. `compose.yaml`
2. `compose.dev.yaml`
3. every file in `compose.d/`
4. a generated override that adds ports, proxy labels, default memory limits and the `.env` variables

## Adding an environment

```bash
homenv env add staging
```

writes `compose.staging.yaml`, a `staging:` section under `config:` and a line under `branches:`
in `homenv.yaml`. See [`homenv env`](../commands/env.md).

## What `homenv deploy` writes

`.homenv/deploy/<env>/` holds a `compose.yaml`, a `.env` and a `README.txt` that run the built
images on any Docker host. See [`homenv deploy`](../commands/deploy.md).

---

[← Rules](rules.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Guides →](../guides/index.md)
