---
title: Editing compose files
parent: Guides
nav_order: 8
---

# Editing compose files

The compose files are ordinary Docker Compose. homenv adds ports, proxy labels, default memory
limits and env files on top, so leave those out.

## Adding a service

```yaml
# compose.yaml
services:
  worker:
    build:
      context: ./apps/worker
    depends_on: [cache]
    mem_limit: ${WORKER_MEM:-256m}
  cache:
    image: valkey/valkey:8-alpine
    volumes:
      - ${HOMENV_DATA}/cache:/data
    mem_limit: 128m
```

Then add a route in `homenv.yaml` only if a browser must reach it, and run:

```bash
homenv validate
```

## Local stand-ins for cloud services

| Need | Image | Data mount | Route |
|---|---|---|---|
| Postgres | `postgres:17-alpine` | `${HOMENV_DATA}/postgres:/var/lib/postgresql/data` | none |
| MySQL | `mysql:8.4` | `${HOMENV_DATA}/mysql:/var/lib/mysql` | none |
| Redis-compatible cache | `valkey/valkey:8-alpine` | `${HOMENV_DATA}/cache:/data` | none |
| Email catcher | `axllent/mailpit` | none | `mail:8025` |
| S3-compatible storage | `minio/minio` | `${HOMENV_DATA}/storage:/data` | `storage:9000` |

## Dev and prod differences

- `compose.dev.yaml`: `build.target: dev`, the source bind-mounted, watchers.
- `compose.prod.yaml`: `build.target: prod`, no source mounts.

## Do not

- write `ports:` (use `routes`),
- write Traefik labels or attach the proxy network,
- hardcode addresses (use `HOMENV_URL_<SERVICE>`).

See [Rules](../configuration/rules.md) and
[Settings and variables](../configuration/environment-variables.md).

---

[← Project layouts](layouts.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Adding services →](add-ons.md)
