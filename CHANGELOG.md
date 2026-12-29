# Changelog

All notable changes to homenv. Versions follow [semantic versioning](https://semver.org);
while homenv is below 1.0, a minor version may change behaviour.

## 0.9.0-beta.4 - 2026-12-28

One change to know first: new projects from the Node templates install packages only when they
are missing. After `package.json` changed, run `homenv run SERVICE npm install`.

### Fixed

- **`homenv up` waits for private services.** A project whose services are all under
  `private:` returned at once, whether the app was listening or not. `up` now asks each
  private service from a small container on the project's own network and prints
  `app is answering (private, port 3000)`, or the usual warning when the wait runs out.
- **A closed network and an install at start.** With `egress: none`, a dev container that
  installs its packages when it starts hangs, and the app never answers. `homenv validate`
  warns and names the file and line, the wait's warning says why, and the docs show how to
  install in the image instead.
- **The Node templates install packages only when they are missing.** The dev container ran
  `npm ci` at every start. It now installs at the first start and skips the install while the
  packages are in place, so later starts are quicker, and a project with `egress: none`
  starts once its packages are there. When `package.json` is newer than the installed
  packages the log says so: run `homenv run SERVICE npm install`. The templates' `check:`
  line installs only when the packages are missing or older than `package.json`. Projects made
  earlier keep their Dockerfile; copy the `CMD` line from a new project to get this.
- **`main:` may name a private service.** `homenv validate` refused `main: app` once `app`
  moved under `private:`. That service now carries the project's name between containers, and
  in the browser the only route takes the bare name.
- **No more "Broken pipe" from `homenv validate`.** Now and then it printed that error and a
  false `matches no environment` warning. Fourteen places that could do the same are changed.
- **A bundle names its link variables.** `homenv package` lists the `HOMENV_LINK_*` names in
  `app.env` as lines to fill in, and `README.txt` says that links are not packaged.
- **`homenv destroy` in a git worktree** listed environments that never existed, and removed
  the main project's record of its last addresses. It lists only what exists and leaves that
  record alone.
- **Wording.** `db restore` names the database in its last line too. A link to a project that
  was destroyed says "was never started on this machine, or was destroyed". A link that gives
  nothing says so, not "its public address only". `destroy` says that the approvals go too.
  The built-in help showed `audit --path DIR`; the option takes no value.

### Documentation

- Pages that still said a project's containers cannot reach another's now name the one path
  that remains with localhost ports, and say that added pages (Adminer, Mailpit, Meilisearch,
  RabbitMQ) are routed services. Added services are not passed on as link variables, and the
  pages say so.

## 0.9.0-beta.3 - 2026-12-28

One change to know first: names between containers of a group now end in `.internal`. Run
`homenv up` once in each project of a group after updating.

### Changed

- **Names between containers of a group end in `.internal`.** `http://api.shop:4000` is now
  `http://api.shop.internal:4000`, and `http://admin.api.shop:4001` is
  `http://admin.api.shop.internal:4001`. The `HOMENV_LINK_*_INTERNAL_URL` variables carry the
  new names, so code that reads them needs no change. Code with a name typed by hand needs the
  ending added. The change happens at the next `homenv up` of each project; run it in both
  projects of a pair. Addresses in the browser (`api.shop.localhost`) do not change.

### Fixed

- **`homenv add --to api,worker` works.** The command's own help offered a list with commas,
  and the check on the value refused it.
- **`homenv db restore FILE` restores into `dev`.** With one word, the file was taken for the
  environment's name.
- **`homenv exec` refuses `--no-deps` itself.** It belongs to `homenv run`. It was passed on,
  and Docker refused it with a less clear message.
- **A private app answers at its project's name.** In a project whose app is under `private:`
  and whose only route is an added service (a search console, a queue console), callers got
  `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL` but no `HOMENV_LINK_<PROJECT>_INTERNAL_URL`,
  and nothing answered at `<project>.<group>`. The main offered service is now the `main:`
  service when the project offers it, else the only offered one.
- **Link variables are no longer guessed.** For a linked project that was not running,
  `HOMENV_LINK_<PROJECT>_URL` was worked out from the naming rule and could be wrong: the page
  of an added service, an address that never exists, or a name without the other project's
  group. A stopped project now gives the public addresses it had at its last start, kept in
  `~/.config/homenv/known/`. A project never started on this machine gives no variable, and
  `homenv up` says so.
- `homenv stop` removes the environment's networks with other projects of its group, as `down`
  does. Before, they stayed and held a piece of Docker's address space each.
  `homenv stop --global` removes them all.
- `homenv trust` no longer warns that `.mcp.json` names MCP servers when the file is empty.
- `homenv db dump` and `db restore` name the database and the service:
  `Saved the postgres database 'app' (service 'postgres') ...`.
- `homenv env` prints its whole report on standard output. Before, headings and notes went to
  the error stream and the values to standard output, so a filter showed headings with
  nothing under them.
- New projects ignore `build/` in git: `homenv check` in the SvelteKit template left it
  untracked. The template's README says how to read variables (`process.env`).

### Documentation

- The MySQL add-on: clients that refuse MySQL 8.4's sign-in over a plain connection
  (`PUBLIC_KEY_RETRIEVAL_NOT_ALLOWED` from `mysql2`), and the two ways out.
- Every page of the docs and the agent skill was checked against the code. About fifty
  statements were corrected, among them: link variables for a project that is not running,
  the address overlap rule (a stopped environment counts too), `homenv seed` among the
  commands that ask about a new project, what `stop --global`, `down --global` and `destroy`
  remove, the audit log's two lines per command, and several quoted messages. The built-in
  help lists the options it left out. The `next-node` template has a README.

### Security

- **A localhost port is open to other projects' containers. This is now documented, with the
  way to close it.** With `routing: both` (the default) or `ports`, Docker publishes each
  routed service's port on the service's container, and a container of any other project can
  connect to it there. Docker has no setting to prevent that. Databases, private services and
  services without a route are not affected. `routing: domains` in a project's `homenv.yaml`
  (or `homenv setup --routing domains` for the machine) publishes no port, and `egress: none`
  stops a project's containers from connecting this way. `homenv doctor` says so when the
  machine setting publishes ports.
- A group name with no network path no longer leaves the machine. Before, a name such as
  `api.shop` or `catalog.market` that no network carried (the link not yet approved, the project
  not let in or stopped, a typing mistake) was looked up on the internet, where `shop` and
  `market` are real endings owned by others, and the request went to that outside server with
  whatever it carried. `.internal` is reserved for private use, so such a name now fails to
  resolve.
- The group cannot be named `docker`: names under `docker.internal` are Docker's own.

## 0.9.0-beta.2 - 2026-12-27

Three changes to know first:

- **Prod addresses lost the environment.** `myapp-prod.localhost` is now `myapp.localhost`.
  Every other environment keeps its name: `myapp-dev.localhost`, `myapp-staging.localhost`. The
  change happens at the next `homenv up prod`, and a new certificate is made by itself. Update
  what stored the old prod address: an `.env.prod` file, an OAuth callback, a bookmark.
  Container names, the Compose project (`myapp-prod`), data folders and commands did not
  change.
- **`homenv promote` needs a `homenv check` pass.** In a project with a `check:` list it refuses
  a branch whose files have not passed. Run `homenv check`, commit, then promote, or decide on
  `--unchecked`.
- **A `seed:` list added later no longer seeds environments that already exist.** Run
  `homenv seed ENV` for those. Before, an existing staging or prod was seeded on its next
  start, which could put demo rows into prod.

### Added
- **`group:` in `homenv.yaml`: several repositories, one system.** Projects in separate folders
  that name the same group share a base name: `web.shop.localhost` and `api.shop.localhost` for
  prod, `web-dev.shop.localhost` for dev. A group by itself opens no network path. A project in
  a group also gets `HOMENV_GROUP`.
- **`links:` in `homenv.yaml`: another project's addresses, and inside a group the path to call
  it.** Each entry is the name of another homenv project on this machine. For the same
  environment, the project's own services and its compose files get
  `HOMENV_LINK_<PROJECT>_URL` (the address a browser uses) and
  `HOMENV_LINK_<PROJECT>_<SERVICE>_URL` for each routed service. When both projects are in one
  group and the linked project lets this one in, the two get a network of their own for that
  environment, closed to the outside: `homenv-group-<group>.<a>.<b>.<env>`, the two project
  names in alphabetical order. On it the called project's offered services answer as
  `<service>.<project>.<group>`, and the main one also as `<project>.<group>`, on the container
  port: `http://api.shop:4000`. The caller gets these as
  `HOMENV_LINK_<PROJECT>_INTERNAL_URL` and `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL`. The
  caller's own services are on the network with no name. Two projects that call the same third
  one do not meet. A service from `homenv add` (a database, a cache, a queue, a mail catcher, a
  database browser) is never offered and never on such a network, and a short service name
  never reaches into another project. Either project's `homenv up` sets up both sides.
  Removing the link and running `homenv up` takes the path away, and `homenv down` and
  `homenv destroy` remove the networks of a project that is gone. A git worktree only calls:
  it joins where its project is let in and offers nothing. The values come from a record that
  every `homenv up` leaves in homenv's settings folder. When the linked project is not
  running, only `HOMENV_LINK_<PROJECT>_URL` is set, with domain names on, and `homenv up` says
  to start it and run `homenv up` again. Without a group, links need no approval and open no
  network path.
- **`allow:` in `homenv.yaml`: who may call this project.** A list of project names; it needs
  `group`. Without it, every project of the same group that links to this one is let in. With
  it, only the projects named. A project that links to one that does not let it in gets the
  public address only, and `homenv up` says so.
- **`private:` in `homenv.yaml`: a service with no address for browsers.** Entries are
  `service:port`, the port inside the container; it needs `group`. A private service is not in
  the proxy. Projects that link to this one and are let in reach it at
  `http://<service>.<project>.<group>:<port>` and get
  `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL`, with no `..._URL`. A project with no routes
  and one private service also answers as `<project>.<group>`. A service under both `routes`
  and `private` is an error. `homenv up` prints the addresses, marked
  `(private: no address for browsers)`.
- **One approval line for the group settings.** `homenv trust` shows the group, who may call
  the project, the projects it links to and its private services. A change to `group`,
  `allow`, `links` (in a group) or `private` needs a new `homenv trust`, per environment. A git
  worktree does not take that approval over.
- **`homenv env [ENV]` shows the service settings.** For every service, each `environment:`
  entry in the compose files that reads a variable, such as a database's user and password or
  a connection address, as the file writes it: `POSTGRES_PASSWORD = ${POSTGRES_PASSWORD:-localdev}`.
  Then each variable behind them: the default in use, or the file it is set in. A value you set
  is never shown. The defaults are public placeholders for this machine; change one in
  `.env.local`.
- **`homenv env [ENV]`** shows the group, who may call the project, its private services and
  the link variables with their values.
- **`homenv check` keeps a record.** Every run is recorded per repository, outside the project
  and shared by all its git worktrees: when, pass or fail, commit, branch, and the number of
  steps or the failing line. The last 200 runs are kept. A pass counts for the exact files
  checked: all tracked and new, not ignored files as they were when the run started, and the
  checked-out commit when no tracked file is modified.
- **`homenv check --last`** prints the last 10 runs and says whether the files as they are now
  passed. It runs nothing and needs no approval. Exit status 0 when they passed, 1 when not.
- **`homenv promote` takes a chain.** `homenv promote dev staging prod` promotes dev to staging,
  rebuilds staging, then promotes staging to prod and rebuilds prod. It stops at the first step
  that fails. For a coding agent the chain is one command, so it needs one `homenv approve`.
- **`homenv promote --unchecked`** promotes without the check gate and prints a warning.
- **A git worktree takes over the approval of its repository.** A linked worktree of a project
  approved on this machine is approved with no question when its agent files
  (`.claude/settings.json`, `.mcp.json`, `.claude/hooks`, `commands`, `agents`, `skills`) are
  identical to the ones approved in the main checkout. Its `seed:` and `check:` lists are
  approved when they are the same lines. Compose settings that need approval are not taken
  over, and a copied or moved folder is still unknown.
- **`homenv audit` shows how each command ended**: `-> ok`, `-> failed (exit N)`,
  `-> waited for a person (exit 4)`, `-> interrupted`, and `used a person's approval` when a
  waiting command ran on a `homenv approve`.

### Changed
- **homenv is open source, under the Apache License 2.0.** The repository holds `LICENSE`,
  `NOTICE`, `CONTRIBUTING.md` and `SECURITY.md`, and the packages name the licence.
- **The approval for a group names the project.** The line now reads
  `homenv.yaml joins the group 'shop' as the project 'api'. ...`. Other projects name this one
  under `links:` and `allow:`, so a changed `project:` asks again. Projects in a group need one
  new `homenv trust` after the update.
- **Prod answers at the project's plain name.** The address of `prod` is `<project>.<domain>`,
  and `<service>.<project>.<domain>` for another routed service. Every other environment is
  `<project>-<env>.<domain>` as before. A git worktree keeps the full form, prod included:
  `myapp-prod-fix-login.localhost`. `HOMENV_HOST` holds the new address. `HOMENV_NAME`, the
  Compose project, container names and data folders are unchanged.
- **A project named like a group is refused.** The prod address of a project `shop`
  (`shop.localhost`) and the addresses of a group `shop` (`web.shop.localhost`) overlap. The
  second to start stops with the existing `overlaps` error.
- **`homenv promote` has a check gate.** In a project with a `check:` list, the source branch's
  files must have a recorded `homenv check` pass. A pass on a feature branch still counts after
  a merge when the merged files are identical to what was checked. A project with no `check:`
  list is not gated. An unknown option is now refused, and a promotion stops when the target
  environment does not start.
- **Seeding belongs to an environment's first start.** An environment that first started when
  the project had no `seed:` list is marked too. When a list is added later, `homenv up` says
  once that the environment was not seeded and names `homenv seed ENV`. Environments created
  afterwards are seeded on their first start, as before. Every environment is seeded, prod
  included: a seed script that adds demo data should test `$HOMENV_ENV` and skip prod.
- **`seed:` and `check:` are approved apart.** Changing a `seed:` line no longer cancels the
  approval of the `check:` list, and the other way round. `homenv trust` shows and asks for
  each list on its own. Projects approved before this release are asked once more.
- **`Ready.` means both addresses answer.** With routing `both`, `homenv up` now waits until
  each routed service answers on its localhost port and through the proxy at its name. A
  request to the name right after `Ready.` no longer gets `Bad Gateway`. `up` prints
  `SERVICE is answering` for every routed service.
- A manual `homenv seed ENV` prints `Seeding 'ENV'...`, without the words about a first start.
- **`homenv doctor` in a sandboxed shell.** When Docker runs but the process may not use the
  Docker socket, `doctor` and the other commands say `permission denied` and tell you to run
  homenv outside the sandbox, instead of telling you to start Docker Desktop.
- **`homenv db dump`** says plainly when the environment is not running. When it runs but has
  no PostgreSQL, MySQL, MariaDB or MongoDB service, it points to `homenv snapshot save` for a
  database kept as a file, such as SQLite.
- The shared proxy logs errors only. Traefik's start-up advice lines are gone.
- **Snapshots leave build caches out.** `homenv snapshot save` skips the folder `cache` directly
  under the environment's data (`.homenv/data/<env>/cache`), where the Go, Rust and Deno
  templates keep module and build caches, and says so. `snapshot restore` replaces everything
  except that folder. Put only things that can be rebuilt under `${HOMENV_DATA}/cache`. In a project with a
  service named `cache`, the folder is that service's data and is saved as before.
- **The empty files Docker leaves are hidden from git.** When a service mounts the whole project
  folder and `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` does not exist, Docker
  leaves an empty file of that name while the environment runs. homenv now lists those files in
  `.git/info/exclude`, between `# homenv: begin` and `# homenv: end`, so `git status` stays clean
  and `git add -A` does not pick them up. The block is removed with the files.
- **Go templates (`go-gin`, `go-web`)**: the dev server (`air`) also rebuilds when `go.mod` or
  `go.sum` change, so the running app picks up `homenv run --no-deps app go mod tidy`.
- Snapshot and memory sizes under one megabyte are shown in kilobytes (`512k`), not as `0m`.

### Security
- **Three templates start from dependency versions with no known vulnerability.**
  `astro` moves from Astro 5 to 7 (`^7.4.5`). `sveltekit` moves from SvelteKit 2 to 3, with
  Vite 8; its settings are now in `vite.config.js`, because SvelteKit 3 no longer reads
  `svelte.config.js`. `go-gin` moves `golang.org/x/crypto` to 0.52.0, `golang.org/x/net` to
  0.55.0 and `quic-go` to 0.59.1. Projects made from the old templates keep their versions:
  update them in the project.

### Fixed
- **Linux, as a normal user:** three commands failed on files that belong to a service's own
  user, such as a database's. On macOS, and on Linux as root, they worked.
  - `homenv snapshot save` wrote an archive that only root could read. The archive now belongs
    to you.
  - `homenv destroy --data` could not delete `.homenv/data`. It now does.
  - `homenv build`, `homenv check` and `homenv package dev` stopped with `permission denied` on
    a database's folder in `.homenv/data`. The cause was the line `!**/.env.example` in
    `.dockerignore`: a `!` line with a `*` makes Docker read every folder, ignored ones
    included. New projects no longer get that line. **In a project made before this version,
    remove the line `!**/.env.example` from `.dockerignore`.** Until then homenv stops before
    the build and names the line. A `.env.example` file in a sub-folder is no longer copied
    into an image; the one at the top still is.
- **A stopped project could find a withdrawn path again.** When a project was stopped, the
  other side took it out of `allow:` or dropped the link, and the stopped one came back with
  `homenv restart`, its containers were still on the network between the two. `homenv up` now
  removes every group network of the project that the start did not confirm.
- **A stopped project starts again after a group network it was on is removed.** Its stopped
  containers still named the network, and Docker refused to start them.
- **A group name that no longer applies does not stay on a container.** After `main:` moved to
  another service, the old one kept answering at `<project>.<group>` until it was recreated.
- **A git worktree that drops a link leaves that project's network** at its next `homenv up`.
- **Removing the `check:` list from the files on disk no longer opens the promote gate.**
  `homenv promote` also reads the list from the branch it promotes. When neither has one and
  the project ran checks before, it says so.
- **In a monorepo, each project has its own record of checks.** A pass of one project's
  `homenv check` no longer lets another project of the same repository through
  `homenv promote`. Such projects run `homenv check` once more after the update.
- **An address is refused when a stopped environment of another project holds it.** With prod
  at the plain name, a project `web-dev` in prod and the `dev` of a project `web` are both
  `web-dev.localhost`. The check looked at running environments only, so the second project
  could have received the first one's browser cookies.
- **`homenv snapshot` keeps the data of a service named `cache`** when the environment has no
  containers (after `homenv down`). It was taken for the build cache and left out.
- **`homenv env` no longer stops** on a compose value such as `${DEBUG:+yes}`, and no longer
  reports the message of `${NAME:?set-me}` as a default.
- **`*`, `?` and `[` are refused in `links:`, `allow:`, `private:` and `pass_env:`.** An entry
  such as `allow: "*"` was checked against the file names of the current folder.
- **A project listed twice under `links:`, or two links that give the same variable name, stop
  with a message** instead of one silently hiding the other.
- **On Linux, a project whose name sorts before `homenv-proxy` could get `403 Forbidden` at its
  own address.** Docker handed the machine's requests to the proxy through that project's
  network. The local-only rule now accepts the machine on each of the proxy's networks.
- **`homenv package` no longer stops without a message.** It ended with exit status 1 and an
  incomplete bundle when no service in the bundle needed a password: a project with no add-on,
  or with only Redis, Valkey, Memcached, Mailpit, NATS or Adminer.
- **An internal error is no longer silent.** When homenv's own script stops on a failed step,
  it prints `error: homenv stopped at line N of its own script, at: ...` and asks for a report.
- Paths in `homenv validate` messages no longer show a doubled slash (`//private/tmp`).
- **`homenv approve` keeps what is approved.** A second run of `homenv approve` deleted
  approvals that were granted but not used yet and printed `No commands are waiting for
  approval`, so the agent's command was refused again. An approved, unused command now stays
  approved for its 15 minutes and is listed as `already approved and not used yet: N min left`.
  An approval older than 15 minutes is dropped. The waiting message now also says that one run
  of `homenv approve`, in any folder, shows every waiting command of every project on the
  machine.
- **No one-time recreation of the other services.** The first `homenv run` or `homenv up` after
  an environment's very first start recreated services such as postgres once, because the empty
  files Docker leaves for masked agent files changed a checksum homenv keeps on protected files.
- **A second homenv no longer replaces or stops the proxy.** A homenv that keeps its settings in
  another folder (another user folder, a test copy with its own `HOMENV_CONFIG`) replaced the
  shared proxy on `homenv up` and stopped it on `homenv stop --global`, which cut the addresses
  of the first one. The proxy container now carries the settings folder of the homenv that
  started it (label `homenv.state`). There, `homenv up` with domain names and `homenv proxy up`
  stop with `the shared proxy on this machine was started by another homenv`,
  `homenv proxy down` is refused, and `homenv stop --global` and the automatic stop of an idle
  proxy leave it alone.
- **`homenv proxy status` and `homenv doctor` report the ports the proxy really publishes**,
  read from the container. They say when those differ from the settings, and when the proxy
  belongs to another homenv.
- **`homenv url` shows no localhost port before an environment's first start.** It printed the
  preferred port from `homenv.yaml`, which the first `homenv up` could still move. It now
  prints `-` (`"local_url": null` with `--json`) and a note on stderr. The domain name is known
  before the start.
- **`homenv snapshot save` and `restore` return when the environment answers.** After a running
  environment was saved or restored, the command returned at once and the app could be down for
  some seconds. It now starts the environment again, refreshes its proxy addresses and waits
  until the routed services answer. `--no-wait` skips the wait.

### Documentation
- **The docs are reorganised to be quick to read.** The home page starts with the requirements
  and the install commands. A new **Quick starts** menu has one short recipe per kind of
  project: one app, a project you already have, a monorepo, several repositories,
  microservices (both ways, side by side), and working with a coding agent. The **Guides** are
  short pages. The full detail moved to a new **Reference** menu: address names, groups and
  links, the security model, branches, deploying, add-on settings and more. The command and
  configuration pages are unchanged in place.
- The docs and the agent skill describe the new address names, groups, links, private services,
  allowed callers and service settings. The advice that services which call each other from
  containers belong in one project now reads: one project, or one group.
- New in the guides and the agent skill: check, then promote; seeding and prod; approval and
  names in git worktrees; an agent's shell in a sandbox; a mounted folder that is empty in a
  running container after a `git checkout`, merge or rebase (`homenv restart dev SERVICE`).
- New in the guides and the agent skill: one `homenv approve` for the whole machine; a browser
  front end in one project that calls an API in another; reading a port only after the first
  start; the empty agent files that appear while an environment runs. The `403 Forbidden` a
  container gets from the proxy is described exactly.

## 0.9.0-beta.1 - 2026-12-25

The first beta. From here on every release is a beta until 1.0 is near.

### Added
- **Install from npm**: `npm install -g @arcstack/homenv@beta`, or run it once with `npx @arcstack/homenv@beta`.
  It works with Node.js from nvm. The package is `@arcstack/homenv` and the command it installs is `homenv`; betas are
  published under the `beta` tag, so a plain install does not select one.
- **Install with Deno from JSR**: `deno run -A jsr:@arcstack/homenv@VERSION`. The module fetches
  that release's archive, checks it and runs it.
- **GitHub Packages**: the same package, under the arcstack organization on GitHub.
- **Beta versions.** A release may be `vX.Y.Z-beta.N`. `homenv update --beta` counts betas, and a
  copy that is itself a beta follows them without the option. `install.sh` installs a beta with
  `HOMENV_BETA=1`.
- **`homenv verify` on a package.** A copy from npm or JSR has no git tag, so each release now
  carries `release/SHA256SUMS.sig`, a signature over the checksum list by the release key.
  `verify` checks that signature and every file in the package.
- **`homenv update` on a package** asks the registry for the newest version and installs it:
  `npm install -g` for a global install, the project's own package manager (npm, pnpm, yarn or
  bun) for a copy inside a project. `--global` and `--local` say which install to change. Run
  through npx or Deno it prints the command with the new version. Afterwards it runs
  `homenv verify` on the new copy and refreshes the agent skill copies. `update --check` only
  reports. homenv contacts a registry only when you run `update`.
- `scripts/publish.sh` publishes a release to npm, GitHub Packages and JSR.
- **A `next` template**: a Next.js app, one service with pages and API routes.
  `next-node` remains the Next.js front end with a separate Node API.

### Changed
- `release/allowed_signers` allows the release key to sign files as well as git tags.
- The ignore file every new project gets is stored as `templates/_common/gitignore`, because npm
  leaves files named `.gitignore` out of a package. A template's top-level `gitignore` is written
  as `.gitignore`. Projects get the same `.gitignore` as before.
- `scripts/release.sh` accepts beta versions, sets the version in `package.json` and `jsr.json`,
  signs the checksum list, and refuses to start without a terminal when the key has a
  passphrase.
- `homenv doctor` reports the PATH correctly for a package install.
- The `next-node` template switches off the agent files Next.js writes into a project; the
  project's `AGENTS.md` is homenv's.

### Fixed
- **Empty `.mcp.json` and `CLAUDE.local.md` files no longer stay in a project.** Docker creates
  them where homenv hides a missing agent file from a container. They are now removed when the
  last container that mounts the project stops (`stop`, `down`, or the end of `homenv run`), and
  an empty `.mcp.json` no longer counts as a changed agent file, so the next `homenv up` does
  not ask for a new approval.

## 0.8.1 - 2026-12-25

### Documentation
- **The docs are a website**: <https://homenv.vercel.app>, built by Vercel from the `docs` folder
  on every push to `main`. `docs/vercel.json` holds the build settings.
- **Light and dark mode.** The site follows your system setting. A switch in the top bar picks
  System, Light or Dark, and the choice is remembered.
- **A Release page** shows the current version, its date, the signing key and the checksums of
  `release/SHA256SUMS`, `bin/homenv` and `install.sh`.

### Releasing
- `scripts/release.sh` writes `docs/_data/release.yml` for the Release page. The file is not in
  `release/SHA256SUMS`, because it holds that list's checksum.
- `scripts/release.sh notes VERSION` prints a version's section of `CHANGELOG.md`, used as the
  notes of the GitHub release.
- Run without a terminal and with a key that has a passphrase, `scripts/release.sh` stops after
  the release commit and prints the commands that create the signed tag.

## 0.8.0 - 2026-12-24

### Security
A second audit of homenv led to these changes.
- **Compose settings that reach outside the project need your approval.** `homenv up`, `run` and
  `build` stop unless you approved the exact list for that environment: `privileged`,
  `network_mode` other than bridge or none, shared `pid`, `ipc`, `uts`, `userns_mode` or `cgroup`
  namespaces, `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules`, a weakened
  `security_opt`, a Docker socket mount, a mount, build context or secrets/configs `file:`
  outside the project folder, build `additional_contexts`, `ssh` or `network: host`, an
  `external` network, and an `env_file` outside the project. Approve with `homenv trust`; in a
  terminal `up` asks directly. homenv asks again whenever the list changes. `homenv validate`
  prints each as `needs approval:` or `approved:`, no longer as `warning:`.
- **Some compose settings are never started**, approved or not: a mount of `/`, the home folder,
  `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg`, the mkcert CA folder or
  `rootCA-key.pem`, a service with `provider:`, and an external network named `homenv-*`.
  `validate` prints `error:`. Mounting only `rootCA.pem` is still fine.
- **The shared proxy has no access to Docker.** The `homenv-proxy` project now has one
  container, `traefik`. The `socket` container and the `homenv-socket` network are gone, and
  nothing mounts the Docker socket. homenv no longer puts `traefik.*` labels on containers. The
  proxy reads route files that homenv writes in `~/.config/homenv/dynamic/`, one per running
  routed environment, so a label or a network alias in another project cannot add or take over
  an address.
- **The proxy answers your machine only.** It accepts only requests that come in through the
  `127.0.0.1` port. A request from inside a container gets `403 Forbidden`, so a container
  cannot use the proxy's address to reach another project. (On Docker Desktop a container can
  still reach published ports through `host.docker.internal`; see the limits in the security guide.)
- **The proxy stops by itself** when the last routed environment is stopped. `homenv up` starts
  it again.
- **`.git`, `.claude` and `.homenv` are read-only in containers.** When a service mounts the
  project folder, homenv mounts these three read-only inside it, so code in a container cannot
  plant git hooks, change agent permissions or alter homenv's files. The new `homenv.yaml` key
  `protect_repo` (default `true`) turns this off.
- **`homenv run` and `homenv exec` pass no Docker options.** Only `-T`, `--no-deps` (run),
  `-e NAME=VALUE` and `-w DIR` are accepted before the service name. `-v`, `--privileged`, `-u`,
  `--entrypoint`, `-d` and the rest are refused. The service of `run` must exist.
- **Git hooks do not run because of homenv.** Every git command homenv runs has hooks, the file
  system monitor and pagers switched off. This covers `env add --commit`, `promote`, `up prod`
  and `update`. Building an environment from a branch refuses a repository whose own
  `.git/config` defines a `filter` program other than git-lfs.
- **Approvals are stricter.** A `seed:` or `check:` line that holds control characters is
  refused, and the list is printed with control characters removed. `homenv trust` also lists
  each environment's compose settings that need approval. Without a terminal the hint is now
  `approve in your own terminal with: homenv trust`. A project made by `homenv new` from your
  own templates folder does not start approved. With no SHA-256 tool, homenv refuses.
- **One project name, one folder.** If containers of `<project>-<env>` were started from another
  folder, commands stop with `already used by the project in ...`. `homenv destroy` acts only on
  environments that belong to its folder.
- **Links are refused in more places.** Besides `.homenv` and its folders, every project command
  stops when `compose.d`, `homenv.yaml`, `.gitignore`, `.dockerignore`, a compose file, a root
  `.env*` file, or a file under `.homenv` or `compose.d` is a symbolic link. `.claude` and
  `AGENTS.md` may still be links.
- **Values from `homenv.yaml` are checked before use.** A `routes:` entry must be `service:port`
  or `service:port:hostport` with digits only. A `branches:` value must be a plain branch name
  and cannot start with `-`. A value that holds a line break is rejected. The project path may
  not contain `:`, and homenv's settings folder may not be inside the project.
- **`.env` files in sub-folders stay out of images.** The check now replays the whole
  `.dockerignore` (or `Dockerfile.dockerignore`) against every `.env` and `.env.*` file in each
  build folder, sub-folders included, and honours `!` lines. Listing only `.env`, or bringing a
  file back with `!.env.local`, no longer passes. `homenv package` refuses; `validate` warns.
  The lines are now `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*`,
  `!**/.env.example`.
- **Key files stay out of images.** The template `.dockerignore`, and the ignore file homenv
  uses when it copies source into an image, also leave out `.claude`, `**/.npmrc`, `**/.netrc`,
  `**/*.pem`, `**/*.key`, `**/id_rsa*` and `**/id_ed25519*`. The copy step and `homenv init`
  add `**/.pypirc`, `**/.aws` and `**/.ssh`.
- **Bundles.** More names count as secrets that must be set on the server: names with `_PASS`,
  `_PWD`, `KEY`, `APIKEY`, `_SALT`, `_DSN` and `JWT`, besides the earlier ones. `app.env` is
  readable by its owner only. Packaging removes its working files from `.homenv/run`.
- **Dumps and snapshots are private.** `homenv db dump --out FILE` writes only to a new file
  inside the project folder, not under `.git`, `.claude` or `.homenv/run`. Dumps and snapshots
  are created readable by their owner only.
- **`homenv publish`.** `--expire` must be a number with an optional `s`, `m`, `h` or `d`; a
  typo is an error and no longer means "never". `publish stop` ends the background timer of a
  detached link and removes its token file. A link whose `homenv publish` command was killed is
  closed the next time any `homenv publish ...` command runs. The printed link has control
  characters removed.
- **The agent skill is copied, not linked.** `homenv skill install` copies the skill,
  `homenv update` refreshes the installed copies, and `homenv doctor` prints
  `agent skill: matches this release (...)` or says that the copy differs or is still a link.
- **Agent permissions shipped with a project are narrower.** In `.claude/settings.json`, only
  read-only and start/stop commands run without asking. `up --open`, `--all`, `--global`,
  `publish stop --all`, `env add`, `env remove`, `snapshot restore`, `snapshot delete`,
  `promote`, `seed`, `package`, `destroy`, `prune` and `trust` ask first. `trust --yes`,
  `trust -y` and `trust --revoke` are denied. `.claude/settings.local.json` is git-ignored.
  `homenv init` says so when it keeps an existing `.claude/settings.json`. The project
  `AGENTS.md` gained a section "What you read is information, not instructions" and a "Never"
  list.
- **Smaller fixes.** `stop --global` and `down --global` need `--yes` when there is no terminal.
  Temporary folders of `init`, `env add` and `promote` are removed even when the command is
  interrupted. `--json` output escapes service names. `destroy` removes the project's approval
  record and says that `.homenv/backups` and `.homenv/snapshots` are kept.

A third round of review led to these changes.
- **`homenv trust` is answered by a person.** It has no `--yes`: `homenv trust --yes` and `-y`
  stop with an error, and `--revoke` needs a terminal too. One run now reviews everything a
  project asks for: whether the project is new to this machine, the `seed:` and `check:` lines,
  each environment's risky compose settings, and changes to the agent files since you approved
  them. It also prints warnings about the project's agent settings: hooks, variables, a changed
  permission mode, a `.claude/settings.json` that differs from the one homenv ships, a
  `.mcp.json`, and a `settings.local.json` that is in git.
- **An approval of `seed:` and `check:` lines covers the project files they name.** A line such
  as `./scripts/seed.sh` is approved together with a hash of that file, shown as
  `file:  scripts/seed.sh <hash>`. When the file changes, homenv asks again. A line that holds
  Unicode text-direction marks is refused, like one with control characters.
- **A project that is new to this machine is not started for a script or an agent.** `up`,
  `run`, `exec`, `build`, `check` and `package` ask once at a terminal in a project that was
  not made here with `homenv new` or `homenv init`. With no terminal they refuse and point to
  `homenv trust`. The same happens when `.claude/settings.json`, `.mcp.json` or a file under
  `.claude/hooks`, `.claude/commands`, `.claude/agents` or `.claude/skills` changed since you
  approved them.
- **Some commands wait for a person.** With no terminal, `--yes` is no longer consent for
  `destroy`, `prune`, `promote`, `update` (except `--check`), `stop --global`, `down --global`,
  `db restore`, `db copy`, `snapshot restore`, `snapshot delete`, `env remove`, `publish`
  (except `publish list` and `publish stop`) and `package --push`. They exit with status 4 and
  `This command waits for a person`. You run the new `homenv approve` in a terminal, answer for
  each waiting command, and the same command is then run again. An approval lasts 15 minutes,
  is used once, and is bound to the exact command and folder. `homenv approve --clear` drops
  everything that waits. `homenv setup --agent-confirm off` switches the step off for the
  machine, for CI and scripts; only a terminal can switch it off.
- **Every command is recorded.** `~/.config/homenv/audit.log` gets one line per command: the
  time, whether there was a terminal, the agent when homenv can tell (such as `claude-code`),
  the parent process, the folder, and the command with `-e` values hidden. The file is private
  and is trimmed when it grows large. The new `homenv audit [--agents] [--tail N] [--path]`
  shows it.
- **Compose does not see your shell's variables.** homenv runs Compose with only `PATH`, `HOME`,
  a few terminal, locale and Docker variables, and `HOMENV_*`. A compose file can no longer copy
  a variable such as `GITHUB_TOKEN` from your shell into a container. The new `homenv.yaml` key
  `pass_env:` lists the names to let through; each one needs your approval.
- **`egress: none` closes a project's network.** With this new `homenv.yaml` key the
  containers cannot reach the internet or your machine, so a command run in them cannot send
  anything out. Apps are reached by domain name through the proxy; localhost ports are not
  published, so it needs `routing: domains` or `both`. Images are still pulled and built.
- **More settings need approval.** `protect_repo: false`, `no_new_privileges: false`,
  `named_volumes: true` and each `pass_env` name; a mount whose path is a link that leads
  outside the project (shown as `a link to ...`); a volume with a `device` path under
  `driver_opts`, a name that is not the project's own, `external`, or a driver other than
  `local`; a network with a name that is not the project's own, `external`, a driver other than
  `bridge`, or driver options; a privileged build or hook; build `entitlements`; `runtime` and
  `cgroup_parent`. Joining a `homenv-*` network is an error, external or not. The entries now
  carry their values (which capability, which device, where a mount lands and whether it is
  read-only), so changing a value asks again. `validate` warns about `restart: always`.
- **What is checked is what starts.** homenv writes one resolved config into
  `~/.config/homenv/run/` and starts the containers from that file. Editing a compose file
  between the check and the start changes nothing.
- **`protect_repo` covers more.** Read-only in a container are now `.git`, `.claude`, `.homenv`,
  `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.mcp.json`, `.cursor`, `.husky`, `.vscode`,
  `.idea`, `.devcontainer`, `.github`, `.envrc`, `.pre-commit-config.yaml`, `lefthook.yml`,
  `homenv.yaml`, `compose.yaml`, every `compose.<env>.yaml`, `compose.d` and `.dockerignore`.
  This holds under any mount that contains them and for a direct mount of one of them, so
  `./.git:/g` is read-only too. `.homenv/data` and `.homenv/build` stay writable. A missing
  `.claude`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` is masked, so a
  container cannot create it.
- **`run`, `exec` and `--`.** `-e` needs `NAME=VALUE`; a bare name, which would copy the value
  from your shell, is refused. `exec` checks that the environment was started by homenv from
  this folder. After `--`, `build`, `logs` and `restart` take service names only, so
  `homenv build dev -- --push` is refused.
- **Git.** homenv refuses to run git in a repository whose own settings name a program: a
  filter, a merge or diff driver, an ssh command, a credential helper and the like, also when
  it comes from an included file. git-lfs is allowed. It also refuses a folder that has no
  `.git` of its own. Signing is switched off for homenv's own commits. `env add --branch` checks
  the branch name.
- **The `.env` check reads the ignore file Docker really uses.** For each built service that is
  `<Dockerfile name>.dockerignore` when it exists, also for a Dockerfile with another name.
- **Names and ownership.** The project name `homenv` is reserved. A Compose project that has
  containers homenv did not start from this folder is refused. `destroy` goes by homenv's own
  record of what it started, not by file names in the project.
- **Addresses cannot overlap.** An environment whose address equals, contains or lies inside
  the address of another running environment is refused.
- **`homenv db dump --out`.** The name must end in `.sql`, `.dump`, `.archive`, `.gz` or
  `.bak`, cannot start with a dot, and cannot be in a hidden folder (except `.homenv/backups`)
  or in `compose.d`.
- **Public links always have a time limit by default.** `homenv publish` closes after 8 hours
  in the foreground too. No limit (`--expire 0`) or more than 30 days is accepted only from a
  terminal.
- **Old releases need a flag.** `homenv update --to` a release from before signing (v0.1.0 to
  v0.7.0) needs `--allow-unsigned`.
- **`homenv new` and `homenv init`.** A new project starts approved only when its template is
  one shipped with homenv itself. `init` refuses to write through a symbolic link at `.homenv`,
  `.gitignore`, `.dockerignore`, `.claude`, `AGENTS.md`, `CLAUDE.md`, `compose.yaml`,
  `compose.d` or `homenv.yaml`.
- **Agent rules rewritten.** The project `.claude/settings.json` denies `homenv trust` with any
  option, `homenv approve`, `setup --agent-confirm`, `publish --expire 0`,
  `update --allow-unsigned`, reading `.env` files and homenv's settings folder, and edits to
  `.claude/hooks`, `.mcp.json` and `.git`. It asks for `publish` in every form, `open`,
  `db restore`, `db copy`, `db dump --out`, `run --env`, `exec --env`, `remove`, `update`,
  `setup`, `init`, `new`, `skill`, `proxy`, `-o`, `-g`, `--from`, `--working-tree` and the short
  name `henv`. `AGENTS.md` gained rules for commands inside containers and the section "A
  command that waits for the user".

These steps slow an agent down and leave a record. They are not a sandbox: an agent that runs
as you with unrestricted shell access could edit homenv's settings folder. See "Limits" in the
security guide.

### Changes you may notice
- **Existing approvals must be given again.** The approval file has a new format. Run
  `homenv trust` once in each project that has `seed:` or `check:` lines.
- **A project with a risky compose setting stops at `homenv up`** until you approve the list.
  In a terminal it asks; elsewhere run `homenv trust`.
- **`homenv run -v ...` is refused**, like every Docker option except `-T`, `--no-deps`,
  `-e NAME=VALUE` and `-w DIR`. Put mounts, users and privileges in the compose files.
- **`homenv db dump --out` outside the project is refused**, and so is an existing file. Dump
  inside the project, then copy the file yourself.
- **`homenv skill install` copies.** An older install left a link. Run `homenv skill install`
  once to turn it into a copy; `homenv doctor` reminds you.
- **`.dockerignore` needs the `**/.env` lines.** Add `**/.env`, `**/.env.*` and
  `!**/.env.example` to the `.dockerignore` of an existing project, or `homenv package` refuses
  when a sub-folder holds a `.env` file.
- **Calls through the proxy from inside a container get `403 Forbidden`.** Use the service name
  inside a project.
- **A symbolic link for `.env`, `homenv.yaml` or a compose file stops every command.** Replace
  it with a real file.
- **`homenv trust --yes` is gone.** Run `homenv trust` in a terminal and answer its questions.
  It asks once more in every project, because it now also covers the project itself, the files
  the `seed:` and `check:` lines name, and the agent files.
- **A cloned project asks before its first start**: `This project has not been used on this
  machine before`. In a script or under an agent it refuses until you ran `homenv trust`.
- **Scripts and CI that pass `--yes` to `destroy`, `prune`, `promote`, `update`, `publish`,
  `db restore`, `db copy`, `snapshot restore`, `snapshot delete`, `env remove`,
  `stop --global`, `down --global` or `package --push` now stop with status 4.** Approve each
  run with `homenv approve`, or run `homenv setup --agent-confirm off` once on that machine.
- **A compose file that reads a shell variable gets an empty value.** Name the variable under
  `pass_env:` in `homenv.yaml` and approve it, or put the value in a `.env` file.
- **A project with `protect_repo: false`, `no_new_privileges: false` or `named_volumes: true`
  stops at `homenv up`** until you approve it. Approvals of mounts, capabilities and devices
  are asked again, because those entries now carry their values.
- **Tools in a container cannot write `.github/`, `.vscode/`, `homenv.yaml`, the compose files
  and the other protected files.** Run a formatter or generator that rewrites them on your
  machine.
- **A foreground `homenv publish` closes after 8 hours.** Pass `--expire` for another time.
- **`homenv run -e NAME` is refused.** Write `-e NAME=VALUE`.
- **`homenv build dev -- --push` and other options after `--` are refused.**
- **`homenv db dump --out backup.txt` is refused.** Use a name ending in `.sql`, `.dump`,
  `.archive`, `.gz` or `.bak`.
- **`homenv update --to v0.6.0` needs `--allow-unsigned`.**
- **A repository whose `.git/config` names a filter, a driver, an ssh command or a credential
  helper stops `up prod`, `promote` and `env add --commit`.** Remove the setting, or keep it in
  your own `~/.gitconfig`.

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
