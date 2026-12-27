---
title: Editing compose files
parent: Guides
nav_order: 8
---

# Editing compose files

The compose files are ordinary Docker Compose. homenv adds ports, default memory limits and env
files on top, so leave those out. Routing comes only from `routes` in `homenv.yaml`.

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
      - ${HOMENV_DATA}/valkey:/data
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
| Redis-compatible cache | `valkey/valkey:8-alpine` | `${HOMENV_DATA}/valkey:/data` | none |
| Email catcher | `axllent/mailpit` | none | `mail:8025` |
| S3-compatible storage | `minio/minio` | `${HOMENV_DATA}/storage:/data` | `storage:9000` |

## Dev and prod differences

- `compose.dev.yaml`: `build.target: dev`, the source bind-mounted, watchers.
- `compose.prod.yaml`: `build.target: prod`, no source mounts.

## Do not

- write `ports:` (use `routes`),
- write Traefik labels or attach the proxy network: the proxy reads no labels, and an external
  network named `homenv-*` is refused,
- hardcode addresses (use `HOMENV_URL_<SERVICE>`).

## Settings that need your approval

Some settings let a container reach outside the project: `privileged`, `network_mode: host`,
`cap_add`, `devices`, a mounted Docker socket, a mount or build context outside the project
folder, an `external` network. [`homenv validate`](../commands/validate.md) lists each as
`needs approval:`, and `homenv up`, `run` and `build` stop until you approve the list with
[`homenv trust`](../commands/trust.md). A few are never started: a mount of your home folder or
of `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws` or `~/.gnupg`, and a service with
`provider:`. See [Rules](../configuration/rules.md).

See [Rules](../configuration/rules.md) and
[Settings and variables](../configuration/environment-variables.md).

---

[← Groups and links](groups-and-links.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Adding services →](add-ons.md)
