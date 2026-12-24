# Changelog

All notable changes to homenv. Versions follow [semantic versioning](https://semver.org);
while homenv is below 1.0, a minor version may change behaviour.

## Unreleased

### Changed
- `homenv logs` prints and returns when its output is read by a program, and follows only on a
  terminal. New flags: `--tail N`, `--follow`, `--no-follow`.
- The agent skill covers every command, add-on and setting, so an agent needs no other source.
- The folder of starter files for `homenv init` is `addons/init`.
- Tables are formatted by homenv itself, so the `column` program is no longer needed (it is
  missing on minimal Linux systems).

### Removed
homenv has not been released yet, so nothing from earlier development versions is carried along.
- `homenv migrate` and the `.homenv/config` project layout. A project is a folder with a `homenv.yaml`.
- The `env/` folder: variables live in `.env` files at the project root.
- `compose.db.yaml`: add-on services live in `compose.d/`.
- `prod_branch` and `snapshot_envs`: use `branches:`.
- `homenv adopt` (use `homenv init`) and `homenv share` (use `homenv publish`).

## 0.6.0 - 2026-12-24

### Added
- **Settings in `homenv.yaml`.** A new `config:` section holds each environment's settings
  (`default`, `dev`, `prod`, ...): memory, CPUs, commands. Compose files use them as `${NAME}`;
  they are not passed into containers. The templates no longer ship an `env/` folder.
- **Variables in `.env` files.** `.env`, `.env.<env>`, `.env.local` and `.env.<env>.local` at the
  project root are passed into every container. New projects git-ignore them and ship a
  `.env.example`.
- **`homenv add` / `homenv remove`.** Ready-made services for an existing project: PostgreSQL, MySQL,
  MariaDB, MongoDB, Redis, Valkey, Memcached, S3-compatible storage, Mailpit, RabbitMQ, NATS,
  Meilisearch, Adminer and a web application firewall. `homenv new --with a,b` adds them at creation.
- **`homenv open`** and **`homenv up --open`** open the app in the browser.
- **`homenv up` waits until the app answers** (`--timeout SECONDS`, `--no-wait`), and says so if a
  service stops while starting.
- **`homenv publish`**: a temporary public link to a service, for demos and webhooks, through a
  Cloudflare quick tunnel or your ngrok account (`--via ngrok`, `--domain`).
- **`homenv deploy`**: build any environment into images that run on any Docker host. Push them
  (`--registry`, `--push`), save them to a file (`--save`), build for another processor
  (`--platform`). Writes a ready-to-run bundle to `.homenv/deploy/<env>/`.
- **`homenv env add | list | remove`**: extra environments such as `staging`, each with its own
  address, data and settings, and tied to a git branch through the new `branches:` section of
  `homenv.yaml`.
- **`homenv db dump | restore | copy`** for PostgreSQL, MySQL, MariaDB and MongoDB.
- **`homenv stop --global` / `homenv down --global`** act on every environment on the machine.
- **`homenv prune`** clears orphaned environments, stale certificates and leftover image layers.
- **`homenv completion bash|zsh`**: tab completion for commands, environments, services and add-ons.
- **`install.sh`** and **`homenv update [--check]`**.
- `homenv validate` now refuses secret-looking names in `homenv.yaml` and warns about them in a
  `.env` file that git would commit.
- A test suite (`test/run.sh`) and a CI workflow for Linux and macOS.
- `LICENSE` and this changelog.

### Changed
- The database add-on is a file in `compose.d/` and its service is named after the engine
  (`postgres`, not `db`). Its variables are `POSTGRES_*` / `MYSQL_*`, each with a working default.

## 0.5.0 - 2026-12-24
- Env files are passed into every container automatically (`inject_env`), and `homenv env` lists them.
- Documentation site in `docs/`, with a logo and icon.

## 0.4.0
- HTTPS no longer needs a separate install: `homenv setup --https` downloads a pinned,
  checksum-verified mkcert.

## 0.3.1
- A JSON schema for `homenv.yaml`, copied into each project so editors complete and check the file.

## 0.3.0
- Services are reachable on plain `localhost` ports as well as domain names (`routing`).
- The main service answers on the bare name `project-env.localhost`.
- `homenv.yaml` at the project root replaces `.homenv/config`; `homenv migrate` converts old projects.
- Memory limits: a default per service and a budget per project.
- Named volumes are refused unless `named_volumes: true`.
- New templates: blank (the default), vite, react, vue, svelte, angular, astro, nuxt, sveltekit,
  htmx, htmx-express.

## 0.2.0
- Templates for Node, Express, Fastify, Nest, Deno, Go and Rust.
- Questions on a terminal, flags for scripts.
- HTTPS with locally trusted certificates.

## 0.1.0
- First version: isolated dev and prod environments per project on Docker Compose, data inside the
  project folder, a shared proxy, a Claude Code skill.
