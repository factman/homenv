<p><img src="docs/assets/images/logo.svg" alt="homenv" height="56"></p>

# homenv

Self-contained local dev environments on Docker Compose. Build, test and run whole projects
(frontend, API, database, storage) on your own machine, and push to the cloud only when you
choose to.

- **One environment per project, per branch.** `dev` and a local `prod` run side by side, `homenv env add staging` adds more, and `homenv promote dev staging` moves code from one to the next.
- **Isolated.** Each project has its own containers, private network, addresses and memory caps.
- **Several repositories, one system.** `group: shop` in each project gives `web.shop.localhost` and `api.shop.localhost`. `links:` and `allow:` decide which project's containers may call which, and `private:` keeps a service off the browser. Databases stay private.
- **Careful by default.** Nothing listens on your network, projects share no network unless one links to the other inside a group you approved, and commands a project wants to run on your machine wait for your approval. See [Security](#security).
- **Nothing hidden.** All data lives in the project's `.homenv/` folder. Delete the folder and it is gone.
- **Ports, names, or both.** `http://localhost:3000` as usual, and `http://myapp-dev.localhost` on top. Prod answers at the plain name, `http://myapp.localhost`.
- **Settings and variables kept apart.** Memory and CPU limits per environment live in `homenv.yaml`. Your `.env` files reach the containers with no dotenv package.
- **Services on tap.** `homenv add postgres` (or redis, storage, mailpit, ...) adds a working service in one command.
- **Starting data and undo points.** `seed:` commands fill a new environment on its first start. `homenv snapshot` saves all its data and restores it.
- **Out when you want.** `homenv publish` gives a temporary public link you can list and close; `homenv package` builds images and a bundle that run on any Docker host.
- **One settings file.** `homenv.yaml` at the project root, safe to commit.
- **Agent-ready.** Ships a skill so coding agents can scaffold and operate environments.

Status: beta. Open source under the [Apache License 2.0](LICENSE).

**Documentation:** [homenv.vercel.app](https://homenv.vercel.app) | [docs folder](docs/index.md).
Both have a page for every command, the settings files and the guides.

## Requirements

Docker with the Compose plugin (Docker Desktop on macOS), git, bash and curl. Nothing else to install: the certificate tool for HTTPS is fetched by homenv when you turn HTTPS on.

## Install

homenv is in beta. With npm (Node.js from nvm, Homebrew or an installer all work):

```bash
npm install -g @arcstack/homenv@beta
```

Or run it once without installing: `npx @arcstack/homenv@beta doctor`. With Deno:
`deno run -A jsr:@arcstack/homenv@VERSION doctor`. Then `homenv verify` checks the copy against
the release's signed checksum list. The [install page](docs/getting-started/install.md) has
every route.

From a git checkout:

```bash
git clone https://github.com/factman/homenv ~/.homenv
```

```bash
~/.homenv/install.sh
```

The installer puts homenv on your PATH and turns on Tab completion in the same shell profile.
Update later with `homenv update`, which moves to the latest release.

`henv` is the short name for the same command: `henv up` is `homenv up`. The docs, and any AI
agent, use the full name.

Then:

```bash
homenv setup      # asks how apps are reached (ports, names or both), memory defaults, HTTPS
homenv doctor
```

`homenv update` moves homenv to the newest release, `homenv update --to v0.6.0` to a chosen one,
and `homenv update --main` to the development line. Every project picks up the new version at
once.

## Quick start

```bash
homenv new                                      # asks for name, template, database, folder
homenv new myapp ~/code/myapp --template react  # ...or say it all at once
cd ~/code/myapp
homenv up dev          # http://localhost:3000  and  http://myapp-dev.localhost
git checkout main && git merge dev && git checkout dev
homenv up prod         # built from the main branch, on the next free port and myapp.localhost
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
| Full-stack web | `htmx` | `htmx-express`, `nuxt`, `sveltekit`, `next` (Next.js), `next-node` (Next.js + Node API) | | |
| Node.js / TypeScript | `node`, `node-ts` | `express`, `fastify`, `nest` | | `ts-lib` |
| Deno | `deno` | `deno-hono` | | |
| Go | `go-web` | `go-gin` | `go-cli` | `go-lib` |
| Rust | `rust-web` | `rust-axum` | `rust-cli` | `rust-lib` |

- **`blank`** is the compose files plus a general Node.js container and no imposed structure.
  It idles until a `package.json` exists, so you can scaffold anything inside it:
  `homenv run app npm create vite@latest .`, then `homenv restart dev`.
- **Service templates** accept `--with postgres,redis,mailpit,...` where a server process exists. A database (`postgres`, `mysql`, `mariadb`, `mongo`) is added like any other add-on.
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
main: web              # also answers on the bare name: myapp.localhost (prod), myapp-dev.localhost (dev)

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

## Reaching your services

A service listed under `routes` is reachable in up to two ways. `routing` picks which.

| `routing` | Address | Needs the proxy |
|---|---|---|
| `ports` | `http://localhost:3000` | no |
| `domains` | `http://myapp-dev.localhost`, `http://api.myapp-dev.localhost` (dev), `http://myapp.localhost` (prod) | yes |
| `both` (default) | both of the above | yes |

**Ports.** homenv publishes each routed service on `127.0.0.1`. It asks for the port you declared
and takes the next free one if another environment or program holds it, so `dev` and `prod` of
the same project never collide. The choice is remembered per environment, and `homenv up`,
`homenv url` and `homenv status` always show it. Do not write `ports:` in compose files.

**Domain names.** One small shared proxy (Traefik) forwards by hostname. Projects do not share a
network: the proxy joins each environment's own network while that environment runs. It has no
access to Docker: it routes from files that homenv writes in its own folder, and it answers only
requests that come in through your machine's own `127.0.0.1` port. A request from a container
that reaches the proxy directly gets `403 Forbidden`. It stops by itself when the last routed environment is stopped.

Prod answers at the project's plain name. Every other environment carries its name:

| | `prod` | `dev` | `staging` |
|---|---|---|---|
| The `main` service | `myapp.localhost` | `myapp-dev.localhost` | `myapp-staging.localhost` |
| Another routed service | `api.myapp.localhost` | `api.myapp-dev.localhost` | `api.myapp-staging.localhost` |
| A project in the group `shop` | `web.shop.localhost` | `web-dev.shop.localhost` | `web-staging.shop.localhost` |

A project with a single route needs no `main`: that service gets the bare name automatically.
A git worktree keeps the environment in its name, prod included
(`myapp-prod-fix-login.localhost`). Only the address drops the environment for prod: the
Compose project and the containers are still `myapp-prod`. See
[How addresses are named](docs/reference/address-names.md).

`*.localhost` resolves to your own machine with no DNS setup.

Inside compose files, use `HOMENV_URL_<SERVICE>` for a service's address and
`HOMENV_ORIGINS_<SERVICE>` for every address it answers on (handy for CORS). Containers in the
same project reach each other by service name (`http://api:4000`).

### Several repositories

A system spread over several repositories is several projects. Four settings in `homenv.yaml`
connect them, wherever the folders are on your machine:

```yaml
# api/homenv.yaml
project: api
group: shop            # the same word in every project of the system
links:                 # projects this one calls, or whose addresses it needs
  - upload
```

```yaml
# upload/homenv.yaml
project: upload
group: shop
private:               # offered to the group only: no address for browsers
  - app:3000
allow:                 # the only projects that may call this one
  - api
```

| Setting | Gives |
|---|---|
| `group:` | One base name: `web.shop.localhost`, `api.shop.localhost` (prod), `web-dev.shop.localhost` (dev). By itself it opens no network path |
| `links:` | The other projects' addresses as variables: `HOMENV_LINK_API_URL` for a browser. Inside one group, when the other project lets this one in, also a network path between the two and `HOMENV_LINK_API_INTERNAL_URL` for a container, such as `http://api.shop.internal:4000` |
| `allow:` | The projects of the group that may call this one. Without it, every project of the group that links to this one may |
| `private:` | Services (`service:port`) that the projects let in reach at `http://<service>.<project>.<group>.internal:<port>`, and that have no address for browsers |

Here the browser reaches `web` and `api`. The containers of `api` reach
`http://upload.shop.internal:3000`. `web` cannot reach `upload` at all: it has no public address, and the
two share no network, even if `web` adds `links: - upload`.

Each pair of projects, one of which calls the other, has its own closed network per
environment. Two projects that call the same third one do not meet. A service from
`homenv add`, such as a database, is never on such a network. In a group, `group`, `allow`,
`links` and `private` need your approval with `homenv trust`. Without a group, `links:` needs
none and opens no path. A link is a network path, not a login: see
[Security](docs/guides/security.md).

A group is for separate repositories what a monorepo is for one. A monorepo with one product
is one project with several services, and needs none of these settings. See
[Several repositories, one system](docs/reference/polyrepo.md), [A monorepo](docs/reference/monorepo.md)
and [Groups and links](docs/guides/groups-and-links.md).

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
project root, and homenv passes every one of them into the containers of your services, so apps
need no dotenv loader. Services from `homenv add` (databases and the like) do not receive them:
they carry the label `homenv.inject_env: "false"`, which you can put on any service of your own. Later files win:

`.env` → `.env.<env>` → `.env.local` → `.env.<env>.local`

New projects git-ignore these files and ship a `.env.example`. The variables also work as
`${VAR}` in compose files, and a value under `environment:` in a compose file wins.
`homenv env` shows the settings and which files supply variables. `inject_env: false` stops the
passing into containers, and `env_files: false` ignores the files.

`homenv validate` flags what looks like a secret in `homenv.yaml` (an error) or in a `.env` file
that git would commit (a warning): by name, such as `PASSWORD` or `TOKEN`, and by value, such as
one starting `sk_live_` or `ghp_`. It is a heuristic, not a secret scanner.

## Adding services

```bash
homenv add postgres
```

writes `compose.d/postgres.yaml`, gives your app a `DATABASE_URL` and keeps the data in
`.homenv/data/<env>/postgres`. `homenv add` with no name lists what is on offer: PostgreSQL,
MySQL, MariaDB, MongoDB, Redis, Valkey, Memcached, S3-compatible storage, Mailpit, RabbitMQ,
NATS, Meilisearch and Adminer. `homenv remove NAME` takes one out. The default credentials
(`app` / `localdev`) are for local use only; a packaged bundle has no default passwords.

## Memory and CPU

- Give a service its own cap with `mem_limit` in the compose file (the templates read it from
  the `config:` section of `homenv.yaml`, so dev and prod can differ).
- A service without one gets `default_memory`.
- The limits of one environment must add up to no more than `memory`, the project budget.
  `homenv validate` and `homenv up` refuse to go over it. Set `memory: 0` for no budget.
- `cpus` in `homenv.yaml` is the same kind of budget for the services' `cpus`. Absent or `0`
  means none.
- `BUDGET_MEMORY` and `BUDGET_CPUS` in an environment's `config:` section give that environment
  its own budget.

Docker has no single cap for a whole Compose project, so the budget is a check on the sum of
the per-service caps, which are what Docker enforces.

Stopped environments use no memory. On macOS all containers share Docker's VM: give it 6–8 GB
on a 16 GB machine, and leave Docker Desktop's Resource Saver on so the VM sleeps when nothing
runs. Keep Docker Desktop's Kubernetes off; it uses memory permanently.

## Data and volumes

By default data is bind-mounted under `${HOMENV_DATA}` (`.homenv/data/<env>/`), so it is visible
in the project folder and deleting the folder removes it. Named volumes are refused.

Set `named_volumes: true` in `homenv.yaml` to allow them; `homenv trust` asks you to approve that setting. They are faster on macOS for databases
and large dependency folders, but the data then lives inside Docker's VM: deleting the project
folder no longer removes it. Run `homenv destroy --data` first, which removes the volumes too.

**Starting data.** List commands under `seed:` in `homenv.yaml`, and homenv runs them once per
environment, after its first successful start, `prod` included: a seed script that adds demo
data tests `$HOMENV_ENV` and skips `prod`. An environment that first started before the list
existed is not seeded by itself. `homenv seed [ENV]` runs them on demand. They run on
your machine, so homenv runs them only after you approved them with `homenv trust`.

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

**Snapshots.** `homenv snapshot save [ENV] [NAME]` stores a compressed copy of the environment's
whole data folder in `.homenv/snapshots/` (the build cache in its `cache` folder is left out), and `homenv snapshot restore ENV NAME` puts it back,
replacing the current data. `homenv db dump` is one database as portable SQL; a snapshot is
everything, fast, for the same service versions. Snapshots do not cover named volumes.

## Commands

Run `homenv help` for the full list.

| Command | What it does |
|---|---|
| `homenv setup` | Routing mode, domain, proxy ports, HTTPS, memory defaults |
| `homenv templates` | List the project templates |
| `homenv new [NAME] [PATH] [--template T] [--with ADDON,...]` | Create a project from a template, with a database or other services if wanted |
| `homenv init [PATH]` | Add homenv to an existing project without overwriting anything |
| `homenv up [ENV] [--open]` | Build, start, wait until the app answers and check that every service runs (`dev` by default). Seeds an environment on its first start. `--all` starts every project below the current folder |
| `homenv stop` / `down [ENV]` | Stop, or stop and remove containers. Data is kept. `--global` acts on every environment on the machine |
| `homenv status [--json]` / `url [--json]` / `open` | State and addresses; open the app in the browser |
| `homenv publish [ENV] [SERVICE] [--detach] [--via ngrok]` | A temporary public link, for demos and webhooks. `--detach` keeps it open in the background. It closes by itself after 8 hours, or after `--expire TIME` |
| `homenv publish list` / `publish stop [ENV] [SERVICE] [--all]` | See what is published on this machine; close links |
| `homenv env [ENV]` | The settings, and which `.env` files supply variables |
| `homenv env add NAME [--commit]` / `list [--json]` / `remove NAME` | Add an environment such as `staging`, tied to a branch; list or remove them |
| `homenv promote FROM_ENV TO_ENV [TO_ENV ...] [--no-up] [--unchecked]` | Bring one environment's code into the next one's branch and rebuild it: `homenv promote dev staging`. More names continue the chain: `homenv promote dev staging prod`. In a project with a `check` list, the files must have passed `homenv check` |
| `homenv logs`, `run`, `exec`, `build` | Day-to-day work inside the environment. `run` and `exec` take only `-T`, `--no-deps` (run), `-e NAME=VALUE` and `-w DIR` before the service name |
| `homenv add [NAME]` / `remove NAME` | Add or remove a ready-made service |
| `homenv db dump` / `restore` / `copy` | Back up, restore or copy an environment's database |
| `homenv snapshot save` / `restore` / `list` / `delete` | Save all data of an environment, and go back to it |
| `homenv package [ENV] [--registry R --push] [--save]` | Build an environment into images and a bundle that run on any Docker host |
| `homenv validate` | Check the compose files and `homenv.yaml` against the rules |
| `homenv check [--last]` | Run the `check` commands from `homenv.yaml` and record the result. `--last` shows the latest runs and whether the files as they are now passed |
| `homenv seed [ENV]` | Run the `seed` commands from `homenv.yaml` again |
| `homenv trust` / `trust --revoke` | Show and approve what a project asks for: whether to work with it on this machine, the `seed` and `check` commands, which run on your machine, the compose settings that reach outside the project, and changes to agent settings. Answered at your terminal only; asked again whenever they change |
| `homenv approve [--clear]` | Let a command run that a script or a coding agent asked for: one that deletes data, reaches other projects, publishes or changes what an environment runs |
| `homenv audit [--agents] [--tail N]` | What was run with homenv, where, and whether a person was at a terminal |
| `homenv destroy [--data]` | Remove a project's containers, images and build files |
| `homenv list [--json]` | Every environment on the machine, with memory use against its limit |
| `homenv prune [--cache]` | Clear homenv's own leftovers: orphaned environments, their certificates, old image layers of homenv projects |
| `homenv proxy up\|down\|status` | The shared proxy (domain names only) |
| `homenv update [--check] [--beta] [--global \| --local] [--to VERSION \| --main]` | Move homenv to the latest release, a chosen version, or the development line. A version from before signing (up to v0.7.0) needs `--allow-unsigned` |
| `homenv completion install` | Turn Tab completion on in your shell profile |
| `henv ...` | Short name for `homenv`: same commands and arguments |
| `homenv skill install` | Copy the agent skill into `~/.claude/skills` |

## How a project is laid out

```
myapp/
├── homenv.yaml           tracked: name, routes, config, budgets, checks, seed
├── compose.yaml          services shared by all environments
├── compose.dev.yaml      dev: source bind-mounted, live reload
├── compose.prod.yaml     prod: self-contained images
├── compose.d/            services added with 'homenv add'
├── .env, .env.dev, ...   git-ignored: variables for your app
├── .homenv/              git-ignored, all generated: data/ build/ run/ snapshots/ package/
└── src/, apps/, ...      yours
```

Rules, enforced by `homenv validate`:

1. Service memory and CPU limits fit the environment's budget.
2. No named volumes unless `named_volumes: true`.
3. No `ports:` in compose files: routed services are listed under `routes`.
4. No secrets in `homenv.yaml`.

A project is any folder with a `homenv.yaml`, so standalone repos, monorepos with one product,
monorepos with several products (one file each) and multi-repo systems all work. Projects in
separate repositories that form one system name a common `group:` and link to the ones they call. See
[Project layouts](docs/guides/layouts.md).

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
homenv env add staging --commit   # compose.staging.yaml, settings, the staging branch, committed
homenv env list
homenv env remove staging         # takes it out again; data and the branch are kept
```

A branch environment is built from committed files. `--commit` commits the new compose file and
the `homenv.yaml` change and puts them on the environment's branch, so `homenv up staging` works
at once.

To promote is to move code one step closer to real use:

```bash
homenv promote dev staging    # bring your committed dev work into the staging branch, rebuild staging
homenv promote staging prod   # release what staging runs
homenv promote dev staging prod   # both steps in one command; stops at the first that fails
```

`homenv promote` never switches your checkout and never pushes. On a conflict it changes nothing
and tells you to merge by hand. It moves code; `homenv db copy` moves data. In a project with a
`check:` list it promotes only files that passed `homenv check`: run the checks, commit, then
promote. `--unchecked` skips that gate.

## Publishing and packaging

```bash
homenv publish                      # temporary public link through a Cloudflare quick tunnel
homenv publish dev api --via ngrok  # or through your ngrok account (fixed address with --domain)
homenv publish dev api --detach     # print the link and keep it open in the background (closes after 8 hours)
homenv publish dev api --detach --expire 30m   # or after a time you choose
homenv publish list                 # everything published on this machine, with the links
homenv publish stop                 # close this project's links (--all: every link on the machine)
```

Stopping or removing an environment closes its links too. A link has no password: anyone who has
it reaches the service, and sees what a browser on your machine sees.

```bash
homenv package                                                  # build prod into an image
homenv package prod --registry docker.io/yourname --tag 1.0 --push
homenv package prod --save                                      # every image in a file, no registry
```

`homenv package` builds images and writes a bundle. It does not deploy anything. The bundle,
`.homenv/package/<env>/`, runs the images on any Docker host with `docker compose up -d`:

| File | Role |
|---|---|
| `compose.yaml` | The services, with images instead of builds |
| `.env` | Read by Docker Compose to fill `${NAME}` in `compose.yaml`: settings, ports, addresses, and a `REQUIRED` list of passwords and keys that start empty. Not passed into containers |
| `app.env` | The variables your app reads, as names without values. Passed into your own services only |
| `images.tar.gz` | With `--save`: every image the bundle needs, built and pulled |

Values from your `.env` files are never copied into it, and `homenv package` refuses to build
while a `.dockerignore` lets any `.env` file into an image. Passwords have no default in a bundle:
`docker compose up` refuses to start until each required one is set. The pages of added services,
such as Adminer, listen on `127.0.0.1` of the server only.

## Security

homenv narrows what a project can reach on your machine:

| | |
|---|---|
| Network | Everything listens on `127.0.0.1` only. Databases publish no port. Projects share no network, except two projects of one group of which one links to the other and the other lets it in, after your approval. Databases never join |
| Secrets | They live in git-ignored `.env` files, never in `homenv.yaml`, images or bundles |
| Secrets in your shell | Compose runs without your shell's variables, so a compose file cannot copy `GITHUB_TOKEN` into a container. `pass_env:` in `homenv.yaml` lets named ones through, after your approval |
| Host commands | `seed:` and `check:` run on your machine only after you approved them with `homenv trust`, together with the project files they name. Git commands that homenv runs have hooks switched off, and homenv does not run git in a repository whose own settings name a program |
| New projects | A project that was cloned, not made here, asks once at a terminal before it is started. For a script or an agent it is refused until you ran `homenv trust` |
| Containers | Every service runs with `no-new-privileges`. Inside a container, the files that run or steer tools on your machine are read-only: `.git`, `.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, editor and hook settings, `homenv.yaml` and the compose files. Compose settings that reach outside the project (`privileged`, the Docker socket, a mount outside the folder, ...) need your approval with `homenv trust`. `egress: none` in `homenv.yaml` closes the project's network, so its containers cannot reach the internet |
| Agents and scripts | `homenv trust` is answered by a person. With no terminal, `--yes` is not consent for commands that delete data, reach other projects, publish or change what an environment runs (`destroy`, `prune`, `promote`, `update`, `publish`, `db restore`, `snapshot restore`, ...): they wait until you ran `homenv approve`. `homenv setup --agent-confirm off` switches that off for CI. Every command is recorded; `homenv audit` shows the record |
| Proxy | It has no access to Docker, routes only from homenv's own files, and answers only your machine, not containers |
| Images | The images homenv itself starts are pinned to exact versions |
| Updates | `homenv update` follows releases |

It does not make an untrusted project safe. Compose files and Dockerfiles are code, and
`homenv up` builds and runs them. The steps for agents are a speed bump and a record, not a
sandbox: an agent that runs as you with unrestricted shell access could edit homenv's own
settings folder. Before the first `up` of someone else's project, read its
`homenv.yaml`, run `homenv validate` and read what it lists as `warning:` and `needs approval:`. The
[Security guide](docs/guides/security.md) lists what is protected, what is not, the checks to
make before running a project or putting a bundle on a server, and how to report a vulnerability.

## Using it with coding agents

homenv is built so an agent can run a project without guessing. Three pieces make that work:

**1. Files every project gets.** `homenv new` and `homenv init` add them:

| File | Purpose |
|---|---|
| `AGENTS.md` | The project's commands, facts and rules. Read by most coding agents (Codex, Cursor, Copilot and others) |
| `CLAUDE.md` | One line that imports `AGENTS.md`, for Claude Code |
| `.claude/settings.json` | Pre-approves the read-only and start/stop `homenv` commands in Claude Code, so it can start, inspect and test without asking each time. Commands that delete, replace data, reach other projects or run commands on your machine (`destroy`, `prune`, `seed`, `promote`, `env add`, `snapshot restore`, `package`, `--global`, ...) ask first, and so do `publish`, `open`, `run --env` and `exec --env`. Plain `trust` always asks. Denied: `trust` with any option, `approve`, `setup --agent-confirm`, `publish --expire 0`, `update --allow-unsigned`, reading `.env` files and homenv's settings folder, and edits to `.claude/settings.json`, `.claude/hooks`, `.mcp.json` and `.git` |

**2. The skill.** [skills/homenv](skills/homenv) is a portable Agent Skill: a `SKILL.md` plus
reference files on scaffolding, layouts, compose editing, add-ons, routing, branching,
packaging and publishing, and troubleshooting. An agent loads it when you ask for something like "set up a local environment
for this repo" or "add Postgres to this project".

```bash
homenv skill install                          # Claude Code: copies into ~/.claude/skills
homenv skill install --target ~/.codex/skills # any other agent's skills folder
```

It is a copy, not a link, so what an agent reads changes only when you update. `homenv update`
refreshes the installed copies, and `homenv doctor` says whether a copy matches the release.
This repository is also laid out as a Claude Code plugin (`.claude-plugin/plugin.json`).

**3. Machine-readable output.** `homenv status --json` gives the state and addresses of every
service; `homenv list --json`, `homenv env list --json` and `homenv url --json` do the same for
the machine, the project's environments and the addresses; `homenv validate` reports rule breaks with the fix, and `homenv check` is the single
"is this ready" command. Agents should read addresses from `homenv url` or
`homenv status --json` rather than assume a port, because ports can shift.

A typical exchange: you ask the agent to add a Redis cache. It runs `homenv add redis`, then
`homenv validate`, runs `homenv up dev`, and reads `homenv status --json` to confirm the
service is running. It asks you before `homenv destroy`, `homenv snapshot restore`, opening a public link, or
anything else that deletes data or reaches outside your machine. Those commands also stop with
`This command waits for a person` until you ran `homenv approve` in your own terminal. The agent
never approves `seed:` or `check:` commands, compose settings that reach outside the project, or
changes to its own settings: `homenv trust` is yours to run, in your own terminal.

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
Changes are listed in [CHANGELOG.md](CHANGELOG.md). To take part, read
[CONTRIBUTING.md](CONTRIBUTING.md). To report a security problem, read [SECURITY.md](SECURITY.md).

## Licence

homenv is open source under the [Apache License 2.0](LICENSE). Copyright 2026 Odunayo Mohammed
(see [NOTICE](NOTICE)).
