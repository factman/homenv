# Add-on services

`homenv add NAME` writes `compose.d/NAME.yaml`, a normal compose file you may edit afterwards.
It is loaded for every environment, after `compose.yaml` and `compose.<env>.yaml`. Each
environment gets its own copy of the service and its own data folder.

```bash
homenv add                       # list them
homenv add postgres --to api     # 'api' receives DATABASE_URL and waits for postgres to be healthy
homenv add redis --to api,worker
homenv add postgres --as analytics --to api   # a second instance under another name
homenv remove mailpit            # data folder is kept
```

Without `--to`, the main service receives the connection variables. After adding: `homenv
validate`, then `homenv up`.

## What each one gives

"Receives" is what `--to` services get in their environment. "Settings" are optional names: put
sizes (`*_MEM`) under `config:` in `homenv.yaml`, and credentials in `.env.local`. Every add-on
works with its defaults and no settings.

| Add-on | Image | Receives | Default credentials | Settings | Data in `.homenv/data/<env>/` |
|---|---|---|---|---|---|
| `postgres` | `postgres:17-alpine` | `DATABASE_URL=postgres://app:localdev@postgres:5432/app` | user `app`, password `localdev`, database `app` | `POSTGRES_USER` `POSTGRES_PASSWORD` `POSTGRES_DB` `POSTGRES_MEM` (384m) | `postgres/` |
| `mysql` | `mysql:8.4` | `DATABASE_URL=mysql://app:localdev@mysql:3306/app` | same | `MYSQL_USER` `MYSQL_PASSWORD` `MYSQL_DATABASE` `MYSQL_MEM` (640m) | `mysql/` |
| `mariadb` | `mariadb:11` | `DATABASE_URL=mysql://app:localdev@mariadb:3306/app` | same | `MARIADB_USER` `MARIADB_PASSWORD` `MARIADB_DATABASE` `MARIADB_MEM` (512m) | `mariadb/` |
| `mongo` | `mongo:8` | `MONGODB_URL=mongodb://app:localdev@mongo:27017/app?authSource=admin` | same | `MONGO_USER` `MONGO_PASSWORD` `MONGO_DATABASE` `MONGO_MEM` (768m) | `mongo/` |
| `redis` | `redis:7-alpine` | `REDIS_URL=redis://redis:6379` | none | `REDIS_MEM` (128m) | `redis/` |
| `valkey` | `valkey/valkey:8-alpine` | `REDIS_URL=redis://valkey:6379` | none | `VALKEY_MEM` (128m) | `valkey/` |
| `memcached` | `memcached:1.6-alpine` | `MEMCACHED_URL=memcached:11211` | none | `MEMCACHED_MEM` (96m) | none (memory only) |
| `storage` | `versity/versitygw` | `S3_ENDPOINT=http://storage:7070` `S3_ACCESS_KEY` `S3_SECRET_KEY` `S3_REGION=us-east-1` | key `localdev`, secret `localdev-secret` | `S3_ACCESS_KEY` `S3_SECRET_KEY` `STORAGE_MEM` (128m) | `storage/buckets/<bucket>/` holds the files as plain files |
| `mailpit` | `axllent/mailpit` | `SMTP_HOST=mailpit` `SMTP_PORT=1025` `SMTP_URL=smtp://mailpit:1025` | none | `MAILPIT_MEM` (96m) | `mailpit/` |
| `rabbitmq` | `rabbitmq:4-management-alpine` | `AMQP_URL=amqp://app:localdev@rabbitmq:5672` | user `app`, password `localdev` | `RABBITMQ_USER` `RABBITMQ_PASSWORD` `RABBITMQ_MEM` (512m) | `rabbitmq/` |
| `nats` | `nats:2-alpine` | `NATS_URL=nats://nats:4222` | none | `NATS_MEM` (128m) | `nats/` |
| `meilisearch` | `getmeili/meilisearch` | `MEILI_URL=http://meilisearch:7700` `MEILI_MASTER_KEY` | a local master key | `MEILI_MASTER_KEY` `MEILI_MEM` (512m) | `meilisearch/` |
| `adminer` | `adminer` | nothing | log in with the database's credentials | `ADMINER_SERVER` `ADMINER_MEM` (96m) | none |
| `waf` | `owasp/modsecurity-crs:nginx-alpine` | nothing | none | `WAF_PARANOIA` `WAF_MEM` (256m) | none |

With `--as NAME`, the host in each address and the data folder use that name.

## Add-ons with a web page

These add a route to `homenv.yaml`, so they get an address like any routed service
(`homenv url` shows it). `--no-route` skips that.

| Add-on | Port | Page |
|---|---|---|
| `mailpit` | 8025 | Inbox of every email the app sent |
| `rabbitmq` | 15672 | Management console |
| `meilisearch` | 7700 | Search preview and the HTTP API |
| `adminer` | 8080 | Database browser. Server name is the database's service name, for example `postgres` |
| `waf` | 8080 | Your app, through the firewall |

When a project had a single route and an add-on adds a second, homenv writes `main:` for the
original service so the app keeps the bare name `myapp-dev.localhost`.

## The firewall

`homenv add waf --to web` puts ModSecurity with the OWASP Core Rule Set in front of `web`.
Requests to the `waf` address are filtered and passed on; `web` stays reachable directly as
well. An attack-like request gets `403`. `WAF_PARANOIA` (1 to 4, default 1) sets strictness. It
needs `--to`.

## Storage buckets

The `storage` add-on speaks the S3 API. In app code, set the S3 client's endpoint to
`S3_ENDPOINT`, its credentials to `S3_ACCESS_KEY` and `S3_SECRET_KEY`, its region to `S3_REGION`,
and turn on path-style addressing. Create buckets through the client (`CreateBucket`) at start-up
or in a setup script run with `homenv run`. Files land in
`.homenv/data/<env>/storage/buckets/<bucket>/` as ordinary files.

## Changing a setting

```yaml
# homenv.yaml
config:
  dev:
    POSTGRES_MEM: 512m
```

```bash
# .env.local
POSTGRES_PASSWORD=something-else
```

A database keeps the user and password it was first started with. Changing `POSTGRES_PASSWORD`
later does not change the stored one: either change it inside the database, or delete
`.homenv/data/<env>/postgres` (ask the user: this deletes the data) and start again.

## Not in the list

Write the service by hand in `compose.yaml`, following the rules in `compose.md`: a `mem_limit`,
data under `${HOMENV_DATA}/<name>`, no `ports:`, a `healthcheck` for anything others wait on.
