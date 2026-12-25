# Scaffolding

## New project

```bash
homenv templates                                   # list what is available
homenv new myapp ~/code/myapp --template fastify --with postgres,redis,mailpit
cd ~/code/myapp
homenv up dev
```

Always pass the name, `--template` and (if wanted) `--with`. A database is an add-on like any
other: `--with postgres` (or `mysql`, `mariadb`, `mongo`). There is no separate database flag. Without them `homenv new` asks
questions on a terminal; agents and scripts have no terminal, so missing values fall back to the
defaults (`blank`, no database, `./NAME`). `--yes` forces the defaults.

`homenv new`:

1. Copies the chosen template, then the shared files every project gets (`AGENTS.md`,
   `CLAUDE.md`, `.claude/settings.json`, `.gitignore`, `.dockerignore`).
2. Writes the project name into `homenv.yaml` and the source files.
3. For each name in `--with ADDON,...`, runs the equivalent of
   `homenv add`: a file in `compose.d/`, connected to the template's main service.
4. Runs `git init` with a first commit on `main`, switches to `dev`, and installs a pre-push
   hook that runs `homenv check`. Inside an existing git repo it creates files only.
5. Notes that the project was made on this machine, and stores the user's approval for the
   project's `seed:` and `check:` commands when the template is one shipped with homenv
   itself, because the commands then come from homenv. A project made from a
   template in the user's own templates folder does not start approved: `new` prints
   `Review its commands with: homenv trust`, and the user runs that. Editing those lines later
   cancels an approval (see `homenv trust` in `commands.md`).

`homenv init` approves its own starter `check:` line (`homenv build prod --working-tree`), as
`homenv new` does, and notes that the project was set up on this machine. It refuses to write
through a symbolic link (`... is a symbolic link. homenv does not write through links`).
`homenv new` and `homenv init` are on the ask-first list: run them when the user asked for
that project. Lines added or changed afterwards need the user's `homenv trust`.
`init` also adds `.homenv`, the `.env` lines (`.env`, `.env.*`, `!.env.example`, `**/.env`,
`**/.env.*`, `!**/.env.example`) and lines for key files to `.dockerignore`. When the folder
already has a `.claude/settings.json`, `init` keeps it and says so: tell the user to read it,
because it decides which commands an agent may run without asking.

Names: lowercase letters, digits and dashes, starting with a letter. The name becomes part of
container names and hostnames, so keep it short.

## Templates

| Template | Kind | What you get |
|---|---|---|
| `blank` (default) | service | Compose files and a general Node.js container, no imposed structure |
| `vite` | service | Vanilla JavaScript front end with Vite |
| `react`, `vue`, `svelte`, `angular` | service | Single-page app; `prod` serves the built files with nginx |
| `astro` | service | Astro content site, static build served with nginx |
| `nuxt`, `sveltekit`, `next` | service | Server-rendered full-stack app on Node (`next` is Next.js) |
| `htmx`, `htmx-express` | service | htmx pages from a plain Node.js or an Express server |
| `next-node` | service | Next.js frontend + Node API, two services (`web`, `api`) |
| `node` | service | Node.js HTTP server, vanilla JavaScript |
| `node-ts` | service | Node.js HTTP server, vanilla TypeScript run natively by Node |
| `express` | service | Express 5 API in TypeScript |
| `fastify` | service | Fastify 5 API in TypeScript |
| `nest` | service | NestJS 11 API |
| `deno` | service | Deno HTTP server, vanilla `Deno.serve` |
| `deno-hono` | service | Deno API with Hono |
| `go-web` | service | Go web server, standard library |
| `go-gin` | service | Go API with Gin |
| `rust-web` | service | Rust web server, standard library |
| `rust-axum` | service | Rust API with Axum |
| `go-cli`, `rust-cli` | cli | Command-line tool; `prod` is the release binary |
| `ts-lib`, `go-lib`, `rust-lib` | library | Library with tests; `dev` environment only |

Kinds behave differently:

- **service**: one routed service named `app` (except `next-node`). `homenv up dev` serves it.
- **blank**: the dev container idles until a `package.json` exists. Scaffold inside it with
  `homenv run app <command>` (for example `npm create vite@latest .`), then `homenv restart dev`.
  The dev server must listen on `0.0.0.0:3000`; `DEV_COMMAND` under `config: dev:` in `homenv.yaml` sets what runs.
  Use it whenever no template matches what the user wants.
- The database add-on is offered only where a server process exists (not for the static
  front ends).
- **cli**: nothing is routed. `homenv up dev` starts a toolchain container; work with
  `homenv exec app <tool> ...`. `homenv run --env prod app ARGS` runs the release binary.
- **library**: `dev` only, no `prod`, no database add-on. Use `homenv exec app ...` and
  `homenv check`.

Each template has a `README.md` with its own commands. Read it after scaffolding.

Language caches (Go modules, cargo registry and build output, Deno modules) are bind-mounted
under `.homenv/data/dev/cache`, so they survive restarts and vanish with the project folder.

## Your own templates

A template is a folder containing a `template.conf` plus the project files:

```
~/.config/homenv/templates/my-stack/
├── template.conf       DESCRIPTION="..."  KIND=service|cli|library  DB_SERVICE=app
├── homenv.yaml         project: __PROJECT__, routes, check commands
├── compose.yaml  compose.dev.yaml  compose.prod.yaml
└── Dockerfile and source
```

`__PROJECT__` anywhere in a text file is replaced by the project name. `DB_SERVICE` names the
service that receives `DATABASE_URL`; leave it empty if a database makes no sense. A personal
template with the same name as a built-in one wins. Built-in templates live in the homenv
install under `templates/`; the simplest way to make a new one is to copy the closest match.

## Existing project

```bash
cd ~/code/existing-app
homenv init --name existing-app
```

`init` never overwrites a file. It adds `homenv.yaml`, starter compose
files (only if absent), `.env.example`, `AGENTS.md`, `CLAUDE.md`, and ignore entries. Afterwards:

1. Describe each service in `compose.yaml` (see `compose.md`).
2. Put dev-only settings in `compose.dev.yaml` (source bind mounts, `target: dev`) and prod-only
   settings in `compose.prod.yaml`.
3. List the routed services under `routes` in `homenv.yaml`.
4. `homenv validate`, then `homenv up dev`.
5. If the project needs starting data (migrations, demo rows), add a `seed:` list to
   `homenv.yaml`, for example `- homenv exec app npm run db:migrate`. It runs once per
   environment on its first successful start, once the user approved it: adding or changing a
   `seed:` or `check:` line needs a new `homenv trust` from the user. Tell them.
6. Commit to `main` before the first `homenv up prod`.

## Files in a project

```
myapp/
├── homenv.yaml           tracked: project, routes, config settings, budgets, check and seed commands
├── .env, .env.<env>      ignored: variables for the app (.env.example is tracked)
├── .homenv/              ignored entirely, all generated
│   ├── data/<env>/       databases, uploads, language caches; .seeded marks that seed ran
│   ├── build/            source snapshot used for prod
│   ├── run/              generated compose override, remembered ports
│   ├── snapshots/<env>/  data snapshots from 'homenv snapshot save'
│   ├── backups/          database dumps from 'homenv db dump'
│   └── package/<env>/    bundle from 'homenv package'
├── compose.yaml          services shared by all environments
├── compose.dev.yaml      dev overrides
├── compose.prod.yaml     prod overrides
└── compose.d/            services added with 'homenv add', one file each
```

A new environment is a new file, `compose.staging.yaml` (plus a `staging:` section under `config:` in
`homenv.yaml` if it needs its own settings), then
`homenv up staging`.
