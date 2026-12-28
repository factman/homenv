# Editing compose files

homenv runs: `compose.yaml` + `compose.<env>.yaml` + every file in `compose.d/` + a generated
override that adds homenv's own labels, default memory limits and published ports. Routing comes
only from `routes:` in `homenv.yaml`: homenv writes the proxy's route files itself, and the
proxy reads no container labels. Do not write Traefik labels, `ports:` or proxy networks
yourself.

## Variables homenv provides

| Variable | Example | Use |
|---|---|---|
| `HOMENV_DATA` | `/…/myapp/.homenv/data/dev` | Root for every bind-mounted data folder. Its `cache` folder is for build caches only: snapshots leave it out |
| `HOMENV_ENV` | `dev` | Environment name |
| `HOMENV_PROJECT` | `myapp` | Project name |
| `HOMENV_NAME` | `myapp-dev`, `myapp-prod` | Compose project name (has a suffix in a git worktree) |
| `HOMENV_HOST` | `myapp-dev.localhost`, `myapp.localhost` for prod, `web-dev.shop.localhost` in a group | The environment's address without the scheme (`routing.md`, "Address names") |
| `HOMENV_DOMAIN` | `localhost` | Domain suffix |
| `HOMENV_URL_<SVC>` | `http://api.myapp-dev.localhost` | Address of each routed service (the localhost port in `ports` mode) |
| `HOMENV_ORIGINS_<SVC>` | `http://myapp-dev.localhost,http://localhost:3000` | Every address it answers on, for CORS |
| `HOMENV_PORT_<SVC>` | `3000` | Its localhost port |
| `HOMENV_GROUP` | `shop` | The project's group. Only with `group:` in `homenv.yaml` |
| `HOMENV_LINK_<PROJECT>_URL` | `https://api-dev.shop.localhost` | Public address of the main service of a project under `links:`: what a browser uses |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | `http://api.shop.internal:4000` | The address a container uses for that project. Only inside one group, when that project lets this one in (`allow:`) |
| `HOMENV_LINK_<PROJECT>_<SVC>_URL`, `..._<SVC>_INTERNAL_URL` | `http://admin.api.shop.internal:4001` | The same two for each service the linked project offers. A `private:` service has the internal one only. When and how they are filled: `layouts.md`, "Links" |
| `HOMENV_CAROOT` | mkcert's folder, empty when HTTPS is off | Mount `rootCA.pem` from it if a container must trust homenv certificates |

Settings and variables are separate:

- **Settings** are `config.default` then `config.<env>` in `homenv.yaml`: memory, CPUs, commands.
  Use them in compose files as `${APP_MEM}`. They are not passed into containers; to give one to
  the app, map it under `environment:`.
- **Variables** come from dotenv files in the project folder, later ones winning: `.env`,
  `.env.<env>`, `.env.local`, `.env.<env>.local`. They are available for `${VAR}` substitution in
  compose files **and are passed into the container of every service that has not opted out**,
  along with `HOMENV_ENV`, `HOMENV_PROJECT`, each `HOMENV_URL_<SVC>`, and `HOMENV_GROUP` and the
  `HOMENV_LINK_*` addresses when the project has a group or links. They are git-ignored and
  may hold secrets.

### Which services receive the variables

Every service does, except one that carries this label:

```yaml
services:
  postgres:
    labels:
      homenv.inject_env: "false"
```

| Fact | Detail |
|---|---|
| Add-ons | Every service from `homenv add` carries the label, so databases, caches and the like do not receive the app's `.env` variables |
| Your own services | Receive them. Put the label on one to opt it out, for example a third-party image that must not see the app's keys |
| An opted-out service | Gets no `env_file` and none of `HOMENV_ENV`, `HOMENV_PROJECT`, `HOMENV_URL_<SVC>`, `HOMENV_GROUP`, `HOMENV_LINK_*`. Give it what it needs under `environment:` |
| `${NAME}` in compose files | Still sees every variable, label or not. `POSTGRES_PASSWORD` in `.env.local` still configures the database, because `compose.d/postgres.yaml` reads `${POSTGRES_PASSWORD:-localdev}` |
| `inject_env: false` in `homenv.yaml` | Turns the passing off for every service at once |

So if an add-on service needs one of the app's variables, map it explicitly:
`environment: { MY_VAR: ${MY_VAR} }` in its `compose.d/` file. Do not remove the label.

A value under `environment:` wins.
Run `homenv env` to see both. Variables that a front-end build bakes in (`VITE_*`,
`NEXT_PUBLIC_*`) must be passed as build arguments for prod images.

## Adding a ready-made service

Prefer `homenv add` over writing a common service by hand:

```bash
homenv add                      # list (13): postgres mysql mariadb mongo redis valkey memcached storage
                                #            mailpit rabbitmq nats meilisearch adminer
homenv add postgres --to api    # writes compose.d/postgres.yaml, gives 'api' DATABASE_URL
homenv add mailpit              # also adds its web page to routes
homenv remove mailpit
```

`--to` names the service(s) that receive the connection variable and wait for the new service;
without it the main service is used. Each add-on works with built-in local credentials
(`app` / `localdev`, for local use only; a packaged bundle has no default passwords); override them in `.env.local` (for example `POSTGRES_PASSWORD=...`), and sizes such as
`POSTGRES_MEM` under `config:` in `homenv.yaml`. Data is in `.homenv/data/<env>/<name>/`. After adding, run
`homenv validate`, then `homenv up dev`. Every add-on's variables, credentials and settings are in `addons.md`. `homenv env ENV` shows them for this project under `Service settings`: the defaults, and where a set value lives, never the value.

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
      - ${HOMENV_DATA}/valkey:/data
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

## What homenv adds to every service, and what never to add

The generated override gives every service `security_opt: no-new-privileges:true`, so a process
in the container cannot gain more rights than it started with (setuid programs such as `sudo`
and `su` do not work). `no_new_privileges: false` in `homenv.yaml` turns it off for the whole
project, for an image that needs setuid programs. That weakens a safeguard and needs the user's
approval (`homenv trust`): never set it yourself, and prefer a fix that needs no `sudo`. Containers still run as the image's user
(often root) with a writable filesystem; a non-root user is set in the Dockerfile (`USER`).

The override also makes the files that run or steer tools on the machine read-only inside
every container that has them mounted (`protect_repo`, `true` by default):

| Read-only in a container | |
|---|---|
| Git and agents | `.git`, `.claude`, `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.mcp.json`, `.cursor` |
| Editors and hooks | `.vscode`, `.idea`, `.devcontainer`, `.github`, `.husky`, `.envrc`, `.pre-commit-config.yaml`, `lefthook.yml` |
| homenv and Compose | `.homenv`, `homenv.yaml`, `compose.yaml`, every `compose.<env>.yaml`, `compose.d`, `.dockerignore` |

It holds under any mount that contains one of them, and for a direct mount of one
(`./.git:/g` is read-only too). `.homenv/data` and `.homenv/build` stay writable. A missing
`.claude`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` is masked, so a container
cannot create it. An empty `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` that appears in the project
folder while an environment runs is that mask: Docker leaves it when a service mounts the whole
project folder. homenv lists it in `.git/info/exclude` (between `# homenv: begin` and
`# homenv: end`; that file is never committed), so `git status` stays clean and `git add -A`
does not pick it up, and removes the file and the block once nothing of the project runs. Leave
it alone: do not delete, fill or commit it. A real file of that name is the user's to add: they
create it while the environment is stopped, or create it and run `homenv up` again.

Code in a container cannot plant git hooks, change agent permissions or
change what homenv starts; a write there fails with `Read-only file system`. So run git on the
host, and also any tool that rewrites those files, such as a formatter that touches `.github/`
or `.vscode/`. `protect_repo: false` needs the user's approval: never set it yourself. If a
tool in the container must write there, tell the user.

Compose runs with a scrubbed environment: `PATH`, `HOME`, a few terminal, locale and Docker
variables, and `HOMENV_*`. A compose file does not see the user's other shell variables, so
`${GITHUB_TOKEN}` from the shell is empty. To let one through, its name goes under `pass_env:`
in `homenv.yaml`, and the user approves each name:

```yaml
pass_env:
  - NPM_TOKEN
```

Never add a name there yourself. Values the app needs belong in `.env` files.

`egress: none` in `homenv.yaml` makes the project network internal: containers cannot reach
the internet or the host. Apps are then reached by domain name through the proxy only
(`routing: domains` or `both`; localhost ports are not published). Images are still pulled and
built. Do not change `egress`. A `restart: always` on a service gets a warning from `validate`:
it would start again with Docker after `homenv stop`; write `unless-stopped`.

Do not write any of these in a compose file unless the user asked for exactly that. Each one
needs the user's approval: `homenv validate` prints it as `needs approval:`, and `homenv up`,
`run`, `build` and `package` stop until the user approved the exact list for that environment by running
`homenv trust` in their own terminal. On a project someone else wrote, tell the user when you
see one:

| Setting | Why not |
|---|---|
| `privileged: true` | Full control of the machine |
| `network_mode` other than `bridge` or `none` | Not kept on the project network; with `host`, ports open to the network |
| `pid`, `ipc`, `uts`, `userns_mode`, `cgroup` shared with the host or another container | Sees, and may act on, what is outside the container |
| `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules` | Extra rights or access a container does not need by default |
| `security_opt` with `unconfined`, `label:disable` or `no-new-privileges:false` | Weakens the container's sandbox |
| A mount of `/var/run/docker.sock` | Whoever controls that container controls the machine |
| A mount, a build `context` or a `secrets`/`configs` `file:` outside the project folder | The project is no longer self-contained |
| Build `additional_contexts`, `ssh`, `network: host` | The build can reach outside the project |
| An `external` network | The project can reach whatever else is on it |
| An `env_file` outside the project | Variables come from a file that is not the project's |

These are never started, whatever the user approves. `homenv validate` prints `error:`. Do not
write them, and remove them when asked to make a project start:

| Setting | Why |
|---|---|
| A mount of `/`, the home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg` | Keys, settings, or the whole home folder |
| A mount of the mkcert folder or `rootCA-key.pem` | The certificate authority's private key. Mount only `rootCA.pem` |
| A service with `provider:` | It runs a program on the host |
| An `external` network named `homenv-*` | A network of homenv itself |

A port bound to `0.0.0.0` is a warning: other machines can reach it. Use `routes`.

Keep these lines in `.dockerignore`. They keep the variable files, secrets included, out of
every image. homenv replays the whole `.dockerignore` against every `.env` file in each build
folder, sub-folders included, and honours `!` lines, so listing only `.env`, or bringing a file
back with `!.env.local`, does not pass. `homenv package` refuses to build; `homenv validate`
warns.

```text
.env
.env.*
!.env.example
**/.env
**/.env.*
```

The template `.dockerignore` also leaves out `.claude`, `**/.npmrc`, `**/.netrc`, `**/*.pem`,
`**/*.key`, `**/id_rsa*` and `**/id_ed25519*`. Keep those lines too.

## Dev versus prod

- `compose.dev.yaml`: `build.target: dev`, bind-mount the source (`./apps/web:/app`), watchers.
- `compose.prod.yaml`: `build.target: prod`, no source mounts, production env values.
- Language caches go under `${HOMENV_DATA}/cache:/cache` (Go, Rust and Deno templates do this).
  `homenv snapshot` leaves the folder `cache` directly under `${HOMENV_DATA}` out, so put only
  things that can be rebuilt there. Anything else under `${HOMENV_DATA}` is saved.
- Dependencies in dev are installed inside the container into the bind-mounted folder. Do not run
  `npm install` on the host for the same folder: native modules differ between macOS and Linux.
  Use `homenv run web npm install <pkg>`.

## Sizing

The Docker VM is shared by everything. Typical caps: frontend dev server 1–1.5 GB, production
frontend 256–384 MB, API 256–384 MB, Postgres 384 MB, MySQL 640 MB. Check real use with
`homenv list`.

A service with no `mem_limit` gets `default_memory`. The limits of one environment must add up
to no more than the memory budget; if `homenv validate` says the budget is exceeded, lower a
limit or ask the user before raising it.

### Budgets

| Budget | Project-wide key in `homenv.yaml` | Per environment, inside `config:` | What is added up |
|---|---|---|---|
| Memory | `memory` (machine default `4g`; `0` for none) | `BUDGET_MEMORY` | Each service's `mem_limit`; a service without one counts as `default_memory` |
| CPU | `cpus` (a number; `0` or absent for none) | `BUDGET_CPUS` | Each service's `cpus`; a service without one counts as zero |

```yaml
memory: 4g
cpus: 4
config:
  default:
    APP_CPUS: 1
  prod:
    BUDGET_MEMORY: 2g     # wins over 'memory' for prod only
    BUDGET_CPUS: 2        # wins over 'cpus' for prod only
```

`BUDGET_*` under `config: default:` applies to every environment that does not set its own.
`homenv validate` and `homenv up` fail with `service memory limits add up to X, over the budget
of Y for 'ENV'` or `service CPU limits add up to X, over the budget of Y for 'ENV'`.

## Seed commands

`seed:` in `homenv.yaml` lists shell commands that give a new environment its starting data.
Same form as `check:`.

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

| Fact | Detail |
|---|---|
| When | Once per environment, automatically, after its first successful `homenv up`. Again with `homenv seed [ENV]` (the environment must be running) |
| Every environment | `prod` is seeded too. A seed script that adds demo data must test `HOMENV_ENV` and skip `prod`. See the example below |
| List added later | An environment that first started when the project had no `seed:` list is not seeded on its next start. `homenv up` prints once: `'dev' first started before this project had a seed list, so it was not seeded. To seed it now, run: homenv seed dev`. After the user approved the list, run `homenv seed dev` for each environment that exists and should get the data. Environments created later are seeded on their first start |
| Where | From the project root, on the host, each line as its own `bash -euo pipefail -c`, with no terminal input |
| Which environment | Inside a seed command, `homenv exec` and `homenv run` address the environment being seeded. Do not put an environment in the command. `HOMENV_ENV` holds its name for commands that want it |
| Marker | `.homenv/data/<env>/.seeded`. It holds `none` when the first start had no seed list, and `skipped` once `homenv up` has said so. Deleting the data (or `destroy --data`) makes the next start seed again |
| Failure | Stops at the failing line with `seeding failed at: ...`; no marker is written, so the next `up` retries |
| Approval | Seed commands run on the user's machine, as the user, so homenv runs them only after the user approved them (`homenv trust`). A change to a `seed:` line cancels the approval of the seed list only; `check:` is approved on its own. The approval covers the lines and each project file they name (shown as `file:  path hash`), not what those start further down. Unapproved: `homenv up` starts the environment, skips seeding and warns; `homenv seed` refuses. You never approve: the user runs `homenv trust` in their own terminal |
| Good content | Schema migrations, demo users, sample products, a search index, a storage bucket. Anything a command can fill: SQL databases, MongoDB, Redis, Meilisearch, object storage |
| Never | Secrets (the file is committed), or real customer data |

Never put an environment name as the first word after `exec` or `run`: they take the
environment only as `--env ENV`, and the first word is read as the service. Write commands that
are safe to run twice.

Keep demo data out of `prod`. In a shell script named by a seed line:

```bash
homenv exec app npm run db:migrate
if [ "$HOMENV_ENV" != "prod" ]; then
  homenv exec app npm run db:demo-data
fi
```

Or in the app's own seed script, which sees `HOMENV_ENV` inside the container:

```js
if (process.env.HOMENV_ENV === 'prod') process.exit(0);
```
