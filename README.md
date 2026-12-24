<p><img src="docs/assets/images/logo.svg" alt="homenv" height="56"></p>

# homenv

Self-contained local dev environments on Docker Compose. Build, test and run whole projects
(frontend, API, database, storage) on your own machine, and push to the cloud only when you
choose to.

- **One environment per project, per branch.** `dev` and a local `prod` run side by side, and `homenv env add staging` adds more.
- **Isolated.** Each project has its own containers, private network, addresses and memory caps.
- **Nothing hidden.** All data lives in the project's `.homenv/` folder. Delete the folder and it is gone.
- **Ports, names, or both.** `http://localhost:3000` as usual, and `http://myapp-dev.localhost` on top.
- **Settings and variables kept apart.** Memory and CPU limits per environment live in `homenv.yaml`. Your `.env` files reach the containers with no dotenv package.
- **Services on tap.** `homenv add postgres` (or redis, storage, mailpit, ...) adds a working service in one command.
- **Out when you want.** `homenv publish` gives a temporary public link; `homenv deploy` builds images that run on any Docker host.
- **One settings file.** `homenv.yaml` at the project root, safe to commit.
- **Agent-ready.** Ships a skill so coding agents can scaffold and operate environments.

Status: early, built for personal use.

**Documentation:** the [docs](docs/index.md) folder has a page for every command, the settings
files and the guides. It is also a ready GitHub Pages site (Settings → Pages → branch `main`,
folder `/docs`).

## Requirements

Docker with the Compose plugin (Docker Desktop on macOS), git, bash and curl. Nothing else to install: the certificate tool for HTTPS is fetched by homenv when you turn HTTPS on.

## Install

```bash
git clone https://github.com/factman/homenv ~/.homenv
```

```bash
~/.homenv/install.sh
```

The installer puts homenv on your PATH. Update later with `homenv update`, and turn on tab
completion with `eval "$(homenv completion zsh)"` in your shell profile.

Then:

```bash
homenv setup      # asks how apps are reached (ports, names or both), memory defaults, HTTPS
homenv doctor
```

Updating is `git -C ~/.homenv pull`. Every project picks up the new version at once.

## Quick start

```bash
homenv new                                      # asks for name, template, database, folder
homenv new myapp ~/code/myapp --template react  # ...or say it all at once
cd ~/code/myapp
homenv up dev          # http://localhost:3000  and  http://myapp-dev.localhost
git checkout main && git merge dev && git checkout dev
homenv up prod         # built from the main branch, on the next free port and myapp-prod.localhost
homenv list            # everything running, with memory use
homenv stop dev        # release the memory
```

Existing project: `homenv init` inside it, then describe your services in `compose.yaml`.

`setup`, `new`, `init` and `destroy` ask questions when run on a terminal. Every answer also has
a flag, and `--yes` accepts the defaults, so scripts and CI never get a prompt.

## Templates

`homenv templates` lists them. Each is a small, runnable starting point with dev and prod
Dockerfile targets.

| Stack | Vanilla | Frameworks | CLI | Library |
|---|---|---|---|---|
| Open workspace | `blank` (default) | | | |
| Web front end | `vite` | `react`, `vue`, `svelte`, `angular`, `astro` | | |
| Full-stack web | `htmx` | `htmx-express`, `nuxt`, `sveltekit`, `next-node` (Next.js + Node API) | | |
| Node.js / TypeScript | `node`, `node-ts` | `express`, `fastify`, `nest` | | `ts-lib` |
| Deno | `deno` | `deno-hono` | | |
| Go | `go-web` | `go-gin` | `go-cli` | `go-lib` |
| Rust | `rust-web` | `rust-axum` | `rust-cli` | `rust-lib` |

- **`blank`** is the compose files plus a general Node.js container and no imposed structure.
  It idles until a `package.json` exists, so you can scaffold anything inside it:
  `homenv run app npm create vite@latest .`, then `homenv restart dev`.
- **Service templates** accept `--db postgres|mysql|mariadb|mongo` and `--with redis,mailpit,...` where a server process exists.
- **CLI templates** give you a toolchain container in dev and the release binary in prod.
- **Library templates** have a dev environment only.

Your own templates go in `~/.config/homenv/templates/<name>/` and need a `template.conf`. See
[skills/homenv/references/scaffold.md](skills/homenv/references/scaffold.md).

## Settings: `homenv.yaml`

Everything you are likely to change sits in one file at the project root. It is tracked in git,
so it holds no secrets and no app variables: those go in `.env` files, which are git-ignored.
`homenv validate` refuses keys that look like secrets.

```yaml
version: 1
project: myapp

routes:                # service:port inside the container
  - web:3000
  - api:4000:4100      # optional third part: the localhost port to ask for
main: web              # also answers on the bare name myapp-dev.localhost

routing: both          # ports | domains | both
domain: localhost
memory: 4g             # budget for the sum of the service limits
default_memory: 1g     # limit for a service that sets no mem_limit
named_volumes: false

branches:              # which git branch each environment is built from
  prod: main           # (dev is not listed: it runs your working tree)

check:                 # what `homenv check` and the pre-push hook run
  - homenv run api node --test
  - homenv build prod --working-tree
```

**Editor help.** The first line of every `homenv.yaml` points at a schema, so editors complete
the keys, show their documentation and flag mistakes: VS Code with the Red Hat YAML extension,
and others that use `yaml-language-server`. homenv keeps the schema at
`.homenv/homenv.schema.json` inside the project and refreshes it on every command, so it works
offline and always matches the installed version. The source is
[schema/homenv.schema.json](schema/homenv.schema.json).

Only `project` is required. `routing`, `domain`, `memory` and `default_memory` fall back to the
machine-wide values from `homenv setup`. The file is a plain subset of YAML: top-level keys and
simple lists.

Projects created with an older homenv keep their settings in `.homenv/config`; run
`homenv migrate` in them once.

## Reaching your services

A service listed under `routes` is reachable in up to two ways. `routing` picks which.

| `routing` | Address | Needs the proxy |
|---|---|---|
| `ports` | `http://localhost:3000` | no |
| `domains` | `http://myapp-dev.localhost`, `http://api.myapp-dev.localhost` | yes |
| `both` (default) | both of the above | yes |

**Ports.** homenv publishes each routed service on `127.0.0.1`. It asks for the port you declared
and takes the next free one if another environment or program holds it, so `dev` and `prod` of
the same project never collide. The choice is remembered per environment, and `homenv up`,
`homenv url` and `homenv status` always show it. Do not write `ports:` in compose files.

**Domain names.** One small shared proxy (Traefik) forwards by hostname:

- `<service>.<project>-<env>.<domain>` for every routed service, and
- `<project>-<env>.<domain>` for the `main` service. A project with a single route needs no
  `main`: that service gets the bare name automatically.

`*.localhost` resolves to your own machine with no DNS setup.

Inside compose files, use `HOMENV_URL_<SERVICE>` for a service's address and
`HOMENV_ORIGINS_<SERVICE>` for every address it answers on (handy for CORS). Containers in the
same project reach each other by service name (`http://api:4000`).

### HTTPS

Off by default, and it applies to domain names only. `homenv setup --https` turns it on using
[mkcert](https://github.com/FiloSottile/mkcert):

1. Setup downloads a pinned mkcert release for your machine (macOS or Linux, Intel or ARM)
   into `~/.config/homenv/bin` and verifies its checksum; a mismatch is deleted, not used. A
   mkcert already on your PATH is used instead.
2. Setup offers to run `mkcert -install`, which creates a local certificate authority and
   trusts it on your machine. The system asks for your password, once. No tool can skip this.
3. From then on `homenv up` creates a certificate per environment automatically, serves every
   routed service on `https://`, and redirects `http://` to it.

Limits: only this machine trusts the certificates, and containers that call `https://` homenv
addresses need the authority passed in (`HOMENV_CAROOT`). `homenv setup --no-https` turns it off.

### Custom domains

`localhost` needs no setup. For anything else, names must resolve to `127.0.0.1`:

- **`test`** (recommended alternative): run a local DNS responder for `*.test`, for example
  dnsmasq with `address=/test/127.0.0.1`, and create `/etc/resolver/test` containing
  `nameserver 127.0.0.1`. This needs administrator rights once.
- **A domain you own**: add a wildcard DNS record such as `*.dev.example.com -> 127.0.0.1`,
  then `homenv setup --domain dev.example.com`. Lookups then need an internet connection.

Avoid `.local` (clashes with macOS network discovery). `.dev` works only with HTTPS on, because browsers force it.

## Settings and variables

**Settings** say how an environment is built and sized. They live in `homenv.yaml`, in a
`config:` section with one part per environment, and compose files use them as `${NAME}`. They
are not passed into the containers.

```yaml
config:
  default:            # every environment
    APP_CPUS: 1
  dev:
    APP_MEM: 768m
    APP_CPUS: 2
  prod:
    APP_MEM: 256m
```

**Variables** are what your app reads at run time. They live in ordinary dotenv files at the
project root, and homenv passes every one of them into every container, so apps need no dotenv
loader. Later files win:

`.env` → `.env.<env>` → `.env.local` → `.env.<env>.local`

New projects git-ignore these files and ship a `.env.example`. The variables also work as
`${VAR}` in compose files, and a value under `environment:` in a compose file wins.
`homenv env` shows the settings and which files supply variables. `inject_env: false` stops the
passing into containers, and `env_files: false` ignores the files.

## Adding services

```bash
homenv add postgres
```

writes `compose.d/postgres.yaml`, gives your app a `DATABASE_URL` and keeps the data in
`.homenv/data/<env>/postgres`. `homenv add` with no name lists what is on offer: PostgreSQL,
MySQL, MariaDB, MongoDB, Redis, Valkey, Memcached, S3-compatible storage, Mailpit, RabbitMQ,
NATS, Meilisearch, Adminer and a web application firewall. `homenv remove NAME` takes one out.

## Memory

- Give a service its own cap with `mem_limit` in the compose file (the templates read it from
  the `config:` section of `homenv.yaml`, so dev and prod can differ).
- A service without one gets `default_memory`.
- The limits of one environment must add up to no more than `memory`, the project budget.
  `homenv validate` and `homenv up` refuse to go over it. Set `memory: 0` for no budget.

Docker has no single cap for a whole Compose project, so the budget is a check on the sum of
the per-service caps, which are what Docker enforces.

Stopped environments use no memory. On macOS all containers share Docker's VM: give it 6–8 GB
on a 16 GB machine, and leave Docker Desktop's Resource Saver on so the VM sleeps when nothing
runs. Keep Docker Desktop's Kubernetes off; it uses memory permanently.

## Data and volumes

By default data is bind-mounted under `${HOMENV_DATA}` (`.homenv/data/<env>/`), so it is visible
in the project folder and deleting the folder removes it. Named volumes are refused.

Set `named_volumes: true` in `homenv.yaml` to allow them. They are faster on macOS for databases
and large dependency folders, but the data then lives inside Docker's VM: deleting the project
folder no longer removes it. Run `homenv destroy --data` first, which removes the volumes too.

## Commands

Run `homenv help` for the full list.

| Command | What it does |
|---|---|
| `homenv setup` | Routing mode, domain, proxy ports, HTTPS, memory defaults |
| `homenv templates` | List the project templates |
| `homenv new [NAME] [PATH] [--template T] [--db ...] [--with ...]` | Create a project from a template |
| `homenv init [PATH]` | Add homenv to an existing project without overwriting anything |
| `homenv up [ENV] [--open]` | Build, start and wait until the app answers (`dev` by default). `--all` starts every project below the current folder |
| `homenv stop` / `down [ENV]` | Stop, or stop and remove containers. Data is kept. `--global` acts on every environment on the machine |
| `homenv status [--json]` / `url` / `open` | State and addresses; open the app in the browser |
| `homenv publish [ENV] [SERVICE] [--via ngrok]` | A temporary public link, for demos and webhooks |
| `homenv env [ENV]` | The settings, and which `.env` files supply variables |
| `homenv env add NAME` / `list` / `remove NAME` | Add an environment such as `staging`, tied to a branch; list or remove them |
| `homenv logs`, `run`, `exec`, `build` | Day-to-day work inside the environment |
| `homenv add [NAME]` / `remove NAME` | Add or remove a ready-made service |
| `homenv db dump` / `restore` / `copy` | Back up, restore or copy an environment's database |
| `homenv deploy [ENV] [--registry R --push] [--save]` | Build an environment into images that run on any Docker host |
| `homenv validate` | Check the compose files and `homenv.yaml` against the rules |
| `homenv check` | Run the `check` commands from `homenv.yaml` |
| `homenv destroy [--data]` | Remove a project's containers, images and build files |
| `homenv list` | Every environment on the machine, with memory use against its limit |
| `homenv prune [--cache]` | Clear orphaned environments and leftover image layers |
| `homenv proxy up\|down\|status` | The shared proxy (domain names only) |
| `homenv update` / `completion` | Update homenv; print the tab-completion script |
| `homenv migrate` | Convert an old `.homenv/config` project to `homenv.yaml` |
| `homenv skill install` | Link the agent skill into `~/.claude/skills` |

## How a project is laid out

```
myapp/
├── homenv.yaml           tracked: name, routes, config, memory, checks
├── compose.yaml          services shared by all environments
├── compose.dev.yaml      dev: source bind-mounted, live reload
├── compose.prod.yaml     prod: self-contained images
├── compose.d/            services added with 'homenv add'
├── .env, .env.dev, ...   git-ignored: variables for your app
├── .homenv/              git-ignored, all generated: data/ build/ run/
└── src/, apps/, ...      yours
```

Rules, enforced by `homenv validate`:

1. Service memory limits fit the project budget.
2. No named volumes unless `named_volumes: true`.
3. No `ports:` in compose files: routed services are listed under `routes`.
4. No secrets in `homenv.yaml`.

A project is any folder with a `homenv.yaml`, so standalone repos, monorepos with one product,
monorepos with several products (one file each) and multi-repo systems all work. See
[skills/homenv/references/layouts.md](skills/homenv/references/layouts.md).

## Branches

Each environment is tied to a git branch, or to your working tree:

| Environment | Runs |
|---|---|
| `dev` | your working tree, live, whatever branch is checked out |
| `prod` | the last commit on `main`, exported to `.homenv/build/prod/src` and built there |
| one you add | the last commit on its own branch |

So you never switch branches to run prod, and uncommitted work cannot leak into it. The mapping
is the `branches:` section of `homenv.yaml`. `homenv up prod --working-tree` builds from current
files, and `--from REF` from another ref.

```bash
homenv env add staging     # compose.staging.yaml, settings, the staging branch, myapp-staging.localhost
homenv env list
```

## Publishing and deploying

```bash
homenv publish                      # temporary public link through a Cloudflare quick tunnel
homenv publish dev api --via ngrok  # or through your ngrok account (fixed address with --domain)
```

```bash
homenv deploy                                                  # build prod into an image
homenv deploy prod --registry docker.io/yourname --tag 1.0 --push
homenv deploy prod --save                                      # images in a file, no registry
```

`homenv deploy` also writes `.homenv/deploy/<env>/`: a plain `compose.yaml` and `.env` that run
the images on any Docker host. Values from your `.env` files are never copied into it.

## Using it with coding agents

homenv is built so an agent can run a project without guessing. Three pieces make that work:

**1. Files every project gets.** `homenv new` and `homenv init` add them:

| File | Purpose |
|---|---|
| `AGENTS.md` | The project's commands, facts and rules. Read by most coding agents (Codex, Cursor, Copilot and others) |
| `CLAUDE.md` | One line that imports `AGENTS.md`, for Claude Code |
| `.claude/settings.json` | Pre-approves the non-destructive `homenv` commands in Claude Code, so it can start, inspect and test without asking each time. `destroy` is left out on purpose |

**2. The skill.** [skills/homenv](skills/homenv) is a portable Agent Skill: a `SKILL.md` plus
reference files on scaffolding, layouts, compose editing, routing, branching and
troubleshooting. An agent loads it when you ask for something like "set up a local environment
for this repo" or "add Postgres to this project".

```bash
homenv skill install                          # Claude Code: links into ~/.claude/skills
homenv skill install --target ~/.codex/skills # any other agent's skills folder
```

It is a link, not a copy, so the skill updates whenever homenv does. This repository is also
laid out as a Claude Code plugin (`.claude-plugin/plugin.json`).

**3. Machine-readable output.** `homenv status --json` gives the state and addresses of every
service, `homenv validate` reports rule breaks with the fix, and `homenv check` is the single
"is this ready" command. Agents should read addresses from `homenv url` or
`homenv status --json` rather than assume a port, because ports can shift.

A typical exchange: you ask the agent to add a Redis cache. It runs `homenv add redis`, then
`homenv validate`, runs `homenv up dev`, and reads `homenv status --json` to confirm the
service is running. It asks you before `homenv destroy` or anything that deletes data.

## Without homenv

A project still runs with plain Compose if homenv is unavailable:

```bash
HOMENV_DATA="$PWD/.homenv/data/dev" HOMENV_ENV=dev HOMENV_DOMAIN=localhost HOMENV_URL_API= \
  docker compose -p myapp-dev -f compose.yaml -f compose.dev.yaml up
```

The settings from `homenv.yaml` are not applied this way: export the ones you need first, and
pass your `.env` file with `--env-file .env`. Files
in `compose.d/` need their own `-f` each.

You lose the published ports and hostnames (add `ports:` yourself) but nothing else.

## Removing a project

```bash
homenv destroy        # containers, images, build files; add --data to delete databases too
rm -rf ~/code/myapp
```

## Development

`test/run.sh` runs the fast tests; `test/run.sh --docker` also builds and runs a real project.
Changes are listed in [CHANGELOG.md](CHANGELOG.md). homenv is not open source at this time:
see [LICENSE](LICENSE).
