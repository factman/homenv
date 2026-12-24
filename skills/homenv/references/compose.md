# Editing compose files

homenv runs: `compose.yaml` + `compose.<env>.yaml` + `compose.db.yaml` (if present) + a generated
override that adds labels, default memory limits, published ports and proxy routing. Do not
write Traefik labels, `ports:` or proxy networks yourself.

## Variables homenv provides

| Variable | Example | Use |
|---|---|---|
| `HOMENV_DATA` | `/…/myapp/.homenv/data/dev` | Root for every bind-mounted data folder |
| `HOMENV_ENV` | `dev` | Environment name |
| `HOMENV_PROJECT` | `myapp` | Project name |
| `HOMENV_NAME` | `myapp-dev` | Compose project name (has a suffix in a git worktree) |
| `HOMENV_HOST` | `myapp-dev.localhost` | Host suffix |
| `HOMENV_DOMAIN` | `localhost` | Domain suffix |
| `HOMENV_URL_<SVC>` | `http://api.myapp-dev.localhost` | Address of each routed service (the localhost port in `ports` mode) |
| `HOMENV_ORIGINS_<SVC>` | `http://myapp-dev.localhost,http://localhost:3000` | Every address it answers on, for CORS |
| `HOMENV_PORT_<SVC>` | `3000` | Its localhost port |
| `HOMENV_CAROOT` | mkcert's folder, empty when HTTPS is off | Mount `rootCA.pem` from it if a container must trust homenv certificates |

Env files are loaded in this order, later ones winning: `.env`, `env/<env>.env`, `.env.<env>`,
`.env.local`, `.env.<env>.local`, `env/<env>.local.env`. Their variables are available for
`${VAR}` substitution in compose files **and are passed into every service's container**, along
with `HOMENV_ENV`, `HOMENV_PROJECT` and each `HOMENV_URL_<SVC>`. A value under `environment:`
wins. `inject_env: false` in `homenv.yaml` turns the passing off. Run `homenv env` to see what
loads. Variables that a front-end build bakes in (`VITE_*`, `NEXT_PUBLIC_*`) must be passed as
build arguments for prod images.

## Adding a service

```yaml
# compose.yaml
services:
  worker:
    build:
      context: ./apps/worker
    environment:
      REDIS_URL: redis://cache:6379
    depends_on: [cache]
    mem_limit: ${WORKER_MEM:-256m}
    cpus: 1
  cache:
    image: valkey/valkey:8-alpine
    volumes:
      - ${HOMENV_DATA}/cache:/data
    mem_limit: 128m
    cpus: 0.5
```

Then: add dev/prod differences to the override files, add `WORKER_MEM` to the env files if it
should be tunable, add a `routes` entry in `homenv.yaml` only if a browser must reach it, run `homenv validate`.

## Common local stand-ins for cloud services

| Need | Image | Data mount | Route |
|---|---|---|---|
| Postgres | `postgres:17-alpine` | `${HOMENV_DATA}/db:/var/lib/postgresql/data` | none |
| MySQL | `mysql:8.4` with `--lower-case-table-names=1` | `${HOMENV_DATA}/db:/var/lib/mysql` | none |
| Redis-compatible | `valkey/valkey:8-alpine` | `${HOMENV_DATA}/cache:/data` | none |
| Email catcher | `axllent/mailpit` | none needed | `mail:8025` |
| S3-compatible storage | `minio/minio` (`server /data`) | `${HOMENV_DATA}/storage:/data` | `storage:9000` |

Give databases a `healthcheck` and make dependants wait with
`depends_on: { db: { condition: service_healthy } }`.

## Dev versus prod

- `compose.dev.yaml`: `build.target: dev`, bind-mount the source (`./apps/web:/app`), watchers.
- `compose.prod.yaml`: `build.target: prod`, no source mounts, production env values.
- Language caches go under `${HOMENV_DATA}/cache:/cache` (Go, Rust and Deno templates do this).
- Dependencies in dev are installed inside the container into the bind-mounted folder. Do not run
  `npm install` on the host for the same folder: native modules differ between macOS and Linux.
  Use `homenv run web npm install <pkg>`.

## Sizing

The Docker VM is shared by everything. Typical caps: frontend dev server 1–1.5 GB, production
frontend 256–384 MB, API 256–384 MB, Postgres 384 MB, MySQL 640 MB. Check real use with
`homenv list`.

A service with no `mem_limit` gets `default_memory`. The limits of one environment must add up
to no more than the `memory` budget in `homenv.yaml` (machine default from `homenv setup`); if
`homenv validate` says the budget is exceeded, lower a limit or ask the user before raising it.
