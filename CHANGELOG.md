# Changelog

All notable changes to homenv. Versions follow [semantic versioning](https://semver.org);
while homenv is below 1.0, a minor version may change behaviour.

## Unreleased

### Added
- Signed releases. `scripts/release.sh VERSION` cuts a release whose tag is signed with an SSH
  key listed in `release/allowed_signers`, and writes `release/SHA256SUMS`.
- `homenv verify` checks that the installed copy is a genuine release with no changed files.

### Changed
- `homenv update` and `install.sh` accept only signed releases named `vX.Y.Z`. Releases up to
  0.7.0, made before signing, are accepted only at their exact commits.
- `install.sh` runs only after it has been read in full.

## 0.7.0 - 2026-12-25

### Security
A security audit of homenv led to these fixes.
- **Tab completion** no longer hands odd names to the shell. A file such as `compose.$(cmd).yaml`
  in a folder ran `cmd` when you pressed Tab. Names that are not plain are now dropped.
- **Host commands need approval.** The `seed:` and `check:` lines of `homenv.yaml` run on your
  machine. homenv now runs them only after you approved them with `homenv trust`, and asks again
  whenever they change. Approvals are stored outside the project.
- **`.env` files never go into an image.** The templates' `.dockerignore` leaves them out,
  `homenv init` adds the lines, `homenv package` refuses to build without them, and
  `homenv validate` warns. The copy step for mounted-source environments always leaves out
  `.env*`, `.homenv` and `.git`.
- **Nothing outside the project is deleted.** homenv stops when `.homenv` or one of its folders is
  a symbolic link. Snapshot names are checked on `restore` and `delete` too. A project path that
  holds a quote, a backtick, a dollar sign or a backslash is refused.
- **Settings are validated before use.** `domain` must be a plain domain name, `main` a service
  name, and `memory` and `default_memory` sizes. A crafted `domain` could rewrite the proxy's
  routing rule.
- **Projects are isolated from each other on the proxy.** Routed services no longer join a shared
  network. The proxy joins each environment's own network instead.
- **The bundle from `homenv package` is safe by default.** Passwords and keys have no default
  and must be set, pages of added services are bound to `127.0.0.1`, every service has
  `no-new-privileges`, and `.env` is written with mode 600.
- **Agents cannot get edited commands run.** The project's `.claude/settings.json` no longer
  pre-approves `homenv seed`, and asks before `homenv trust`.
- **`homenv publish`** says plainly that a link has no password and that requests arrive as
  `localhost`. Background links expire. The ngrok token is passed in a private file, not as a
  container variable. Tunnel containers drop all capabilities. `--domain` is validated.
- **The proxy no longer holds the Docker socket.** A separate filter container
  (`tecnativa/docker-socket-proxy`) holds it and answers read-only questions on a network no
  project joins. Traefik runs with `no-new-privileges` and only the capability to bind ports.
- **Images are pinned to exact versions**: traefik v3.8.3, docker-socket-proxy v0.4.2,
  cloudflared 2026.12.2, ngrok 3.39.17-alpine, the helper alpine 3.25.1, and the add-ons adminer
  6.3.2, mailpit v1.35.1, meilisearch v1.60.2 and versitygw v1.12.0. The other add-ons follow a
  major line, such as `postgres:17-alpine`.
- **`homenv validate` warns about settings that give a container power over the machine**:
  `privileged`, host network, `pid: host`, `cap_add`, a port on `0.0.0.0`, a mounted Docker
  socket. Mounting the local certificate authority's folder or its key is an error.
- **`no-new-privileges` on every service** by default.
- **Updates follow releases**, not the tip of `main`. A signed release tag is verified when
  present. Releases are not signed yet.
- **Output is sanitised.** `--json` strings and tables have control characters removed.
  `homenv prune` treats an environment as orphaned only when its recorded folder is an absolute
  path that no longer holds a `homenv.yaml`.

See the new Security guide, `docs/guides/security.md`, for what homenv protects and what it does
not.

### Added
- **`homenv trust [--yes] | --revoke`** shows, approves and withdraws approval of a project's
  `seed:` and `check:` commands.
- **`homenv publish --expire TIME`** (`30m`, `8h`, `2d`, seconds, `0` for never). A link opened
  with `--detach` closes after 8 hours by default. `homenv publish list` has a `CLOSES IN`
  column.
- **`homenv update --main`** follows the development line.
- **`no_new_privileges`** in `homenv.yaml` (default `true`). Set `false` only for an image that
  needs setuid programs such as `sudo`.
- **`henv`**, a short name for `homenv`, is installed next to it: same commands, same arguments,
  same Tab completion. Documentation and AI agents keep using the full name.
- **Tab completion is set up for you.** The installer adds it to the shell profile next to the
  PATH line (`HOMENV_NO_COMPLETION=1` skips it), `homenv setup` offers it when it is missing
  (`--completion` / `--no-completion`), and `homenv completion install | uninstall` does it by
  hand.
- **`homenv publish --detach`** (`-d`) starts the tunnel, prints the link and returns; the link
  stays open in the background. **`homenv publish list`** shows everything published on this
  machine with its link. **`homenv publish stop [ENV] [SERVICE] [--all]`** closes the links of
  the current project, of one environment or service, or every link on the machine.
- **`seed:` in `homenv.yaml` and `homenv seed [ENV]`.** A list of commands that fill a new
  environment with starting data (migrations, demo users, a search index, a bucket). They run
  once per environment, after its first successful `homenv up`; `homenv seed` runs them again.
  Inside them, `homenv exec` and `homenv run` address the environment being seeded.
- **`homenv snapshot save | restore | list | delete`.** A snapshot is a compressed copy of an
  environment's whole data folder, kept in `.homenv/snapshots/<env>/`. `restore` replaces the
  environment's data with it. Snapshots do not cover named volumes.
- **`homenv promote FROM_ENV TO_ENV [--no-up]`** brings one environment's branch into the next
  one's branch and rebuilds the target, for example `homenv promote dev staging`. It never
  switches your checkout and never pushes; on a conflict it changes nothing.
- **`homenv env add --commit` / `--no-commit`.** `--commit` commits the new compose file and the
  `homenv.yaml` change and puts them on the environment's branch, so `homenv up NAME` works at
  once. On a terminal without either flag, homenv asks.
- **`homenv update --to VERSION`** pins homenv to a release tag. `homenv update --check` says
  when it is pinned, and a plain `homenv update` returns to the latest. Covered by tests, as is
  installing a chosen version with `HOMENV_REF`.
- **`--json`** on `homenv list`, `homenv env list` and `homenv url`.
- **A CPU budget, and budgets per environment.** `cpus` in `homenv.yaml` limits the sum of the
  services' `cpus`. `BUDGET_MEMORY` and `BUDGET_CPUS` in an environment's `config:` section
  override `memory` and `cpus` for that environment.
- **The secret check looks at values too.** A value shaped like a known key (`sk_live_`, `ghp_`,
  `AKIA...`, a private key, a JWT and others) is flagged whatever its name. It remains a
  heuristic, not a scanner.
- The bundle from `homenv package` has an `app.env` for the variables your app reads, apart from
  the `.env` that Docker Compose reads.

### Changed
- **`homenv update` moves to the newest release tag.** It used to follow the tip of `main`; use
  `homenv update --main` for that. `--check` reports `Release vX is available`. A copy that is
  ahead of the latest release is left alone. `install.sh` installs the latest release when it
  does the download; `HOMENV_REF` picks a branch or tag.
- **`homenv up` skips seeding when the seed commands are not approved.** The environment still
  starts, with a warning. On a terminal it asks. `homenv seed` and `homenv check`, and so the
  pre-push hook, refuse until `homenv trust`. A project made with `homenv new` starts approved.
- **A bundle requires its passwords.** Every `${NAME:-default}` whose name looks like a secret
  becomes `${NAME:?set NAME in .env}`. `.env` lists them under `REQUIRED` with empty values, and
  `docker compose up` refuses to start until each is set. Locally the `localdev` defaults remain.
- **Projects no longer share the proxy network.** The proxy joins each environment's network when
  it starts and leaves it when it is stopped, removed or destroyed. After the proxy is recreated,
  `homenv up` or `homenv proxy up` joins the networks again.
- **`homenv deploy` is now `homenv package`.** It builds images and a bundle and never deployed
  anything. The flags are the same. The bundle moved from `.homenv/deploy/<env>/` to
  `.homenv/package/<env>/`, and the build-time Compose project is `<project>-package-<env>`.
- `homenv package --save` writes every image the bundle needs to `images.tar.gz`, pulled ones
  such as the database included, so a server without registry access can run it. With
  `--platform`, if Docker cannot save the pulled images for that platform, only the built images
  are saved and a warning says so.
- **Added services no longer receive your app's `.env` variables.** homenv passes them into every
  service except those labelled `homenv.inject_env: "false"`, and every shipped add-on carries
  that label. `${NAME}` in compose files still sees every variable, so `POSTGRES_PASSWORD` in
  `.env.local` still configures the database.
- **`homenv up` checks every service** once the routed ones answer. A service that exited with an
  error or is `unhealthy` is named, and the start counts as not ready. Projects without routes
  get the check too.
- **`homenv prune` only removes homenv's own leftovers.** Dangling images must carry the
  `homenv.project` label, which homenv now puts on every image it builds; images built before
  this change are not removed. Certificates are removed only for environments whose project
  folder no longer exists, no longer for ones that are merely stopped. `--cache` still clears
  Docker's whole build cache, and says so.
- `homenv stop`, `homenv down`, `homenv env remove`, `homenv destroy` and `homenv prune` close
  the public links of the environments they stop or remove.
- `homenv destroy` removes `.homenv/package` and the images `homenv package` made. It keeps
  `.homenv/snapshots`, with or without `--data`, and says so.
- `homenv logs` prints and returns when its output is read by a program, and follows only on a
  terminal. New flags: `--tail N`, `--follow`, `--no-follow`.
- The agent skill covers every command, add-on and setting, so an agent needs no other source.
- The folder of starter files for `homenv init` is `addons/init`.
- Tables are formatted by homenv itself, so the `column` program is no longer needed (it is
  missing on minimal Linux systems).

### Removed
No compatibility code is kept for earlier development versions.
- The `waf` add-on. 13 add-ons remain.
- `homenv new --db`. Add a database with `--with postgres` (or `mysql`, `mariadb`, `mongo`), like
  any other add-on. The interactive prompt still offers a database choice.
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
