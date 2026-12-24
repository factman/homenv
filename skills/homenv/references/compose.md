# Editing compose files

homenv runs: `compose.yaml` + `compose.<env>.yaml` + every file in `compose.d/` + a generated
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

Settings and variables are separate:

- **Settings** are `config.default` then `config.<env>` in `homenv.yaml`: memory, CPUs, commands.
  Use them in compose files as `${APP_MEM}`. They are not passed into containers; to give one to
  the app, map it under `environment:`.
- **Variables** come from dotenv files in the project folder, later ones winning: `.env`,
  `.env.<env>`, `.env.local`, `.env.<env>.local`. They are available for `${VAR}` substitution in
  compose files **and are passed into every service's container**, along with `HOMENV_ENV`,
  `HOMENV_PROJECT` and each `HOMENV_URL_<SVC>`. They are git-ignored and may hold secrets.

A value under `environment:` wins. `inject_env: false` in `homenv.yaml` turns the passing off.
Run `homenv env` to see both. Variables that a front-end build bakes in (`VITE_*`,
`NEXT_PUBLIC_*`) must be passed as build arguments for prod images.

## Adding a ready-made service

Prefer `homenv add` over writing a common service by hand:

```bash
homenv add                      # list: postgres mysql mariadb mongo redis valkey memcached storage
                                #       mailpit rabbitmq nats meilisearch adminer waf
homenv add postgres --to api    # writes compose.d/postgres.yaml, gives 'api' DATABASE_URL
homenv add mailpit              # also adds its web page to routes
homenv add waf --to web         # firewall in front of 'web'
homenv remove mailpit
```

`--to` names the service(s) that receive the connection variable and wait for the new service;
without it the main service is used. Each add-on works with built-in local credentials
(`app` / `localdev`); override them in `.env.local` (for example `POSTGRES_PASSWORD=...`), and sizes such as
`POSTGRES_MEM` under `config:` in `homenv.yaml`. Data is in `.homenv/data/<env>/<name>/`. After adding, run
`homenv validate`, then `homenv up dev`. Every add-on's variables, credentials and settings are in `addons.md`.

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

Then: add dev/prod differences to the override files, add `WORKER_MEM` under `config:` in `homenv.yaml` if it
should be tunable, add a `routes` entry in `homenv.yaml` only if a browser must reach it, run `homenv validate`.

## Common local stand-ins for cloud services

| Need | Image | Data mount | Route |
|---|---|---|---|
| Postgres | `postgres:17-alpine` | `${HOMENV_DATA}/postgres:/var/lib/postgresql/data` | none |
| MySQL | `mysql:8.4` with `--lower-case-table-names=1` | `${HOMENV_DATA}/mysql:/var/lib/mysql` | none |
| Redis-compatible | `valkey/valkey:8-alpine` | `${HOMENV_DATA}/valkey:/data` | none |
| Email catcher | `axllent/mailpit` | `${HOMENV_DATA}/mailpit:/data` | `mailpit:8025` |
| S3-compatible storage | `versity/versitygw` | `${HOMENV_DATA}/storage:/data` | none |

All of these exist as add-ons (`homenv add NAME`); the table is for writing a variant by hand.

Give databases a `healthcheck` and make dependants wait with
`depends_on: { postgres: { condition: service_healthy } }`.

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
