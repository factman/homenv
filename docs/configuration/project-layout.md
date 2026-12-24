---
title: Project layout
parent: Configuration
nav_order: 5
---

# Project layout

```text
myapp/
├── homenv.yaml           settings: name, routes, routing, memory, checks
├── compose.yaml          services shared by every environment
├── compose.dev.yaml      what differs in dev: source mounted, live reload
├── compose.prod.yaml     what differs in prod: self-contained images
├── compose.db.yaml       optional database service (from --db)
├── env/
│   ├── dev.env           tracked settings for dev
│   ├── prod.env          tracked settings for prod
│   └── *.local.env       git-ignored: secrets
├── AGENTS.md, CLAUDE.md  instructions for coding agents
├── .claude/settings.json pre-approved homenv commands for Claude Code
├── .homenv/              git-ignored, everything generated
│   ├── data/<env>/       databases, uploads, language caches
│   ├── build/            source snapshot used to build prod
│   ├── run/              generated compose override, remembered ports
│   └── homenv.schema.json  editor schema for homenv.yaml
└── your source
```

## How the compose files combine

For environment `dev`, homenv runs Docker Compose with, in order:

1. `compose.yaml`
2. `compose.dev.yaml`
3. `compose.db.yaml`, if present
4. a generated override that adds ports, proxy labels, default memory limits and env files

## Adding an environment

Create `compose.staging.yaml` and `env/staging.env`, then run `homenv up staging`. Add
`staging` to `snapshot_envs` in `homenv.yaml` if it should be built from the committed branch.

---

[← Rules](rules.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Guides →](../guides/index.md)
