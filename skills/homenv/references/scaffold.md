# Scaffolding

## New project

```bash
homenv templates                                   # list what is available
homenv new myapp ~/code/myapp --template fastify --db postgres
cd ~/code/myapp
homenv up dev
```

Always pass the name, `--template` and (if wanted) `--db`. Without them `homenv new` asks
questions on a terminal; agents and scripts have no terminal, so missing values fall back to the
defaults (`next-node`, no database, `./NAME`). `--yes` forces the defaults.

`homenv new`:

1. Copies the chosen template, then the shared files every project gets (`AGENTS.md`,
   `CLAUDE.md`, `.claude/settings.json`, `.gitignore`, `.dockerignore`).
2. Writes the project name into `.homenv/config` and the source files.
3. For `--db postgres|mysql`, adds `compose.db.yaml`, wires `DATABASE_URL` into the template's
   main service, and appends the `DB_*` settings to the env files.
4. Runs `git init` with a first commit on `main`, switches to `dev`, and installs a pre-push
   hook that runs `homenv check`. Inside an existing git repo it creates files only.

Names: lowercase letters, digits and dashes, starting with a letter. The name becomes part of
container names and hostnames, so keep it short.

## Templates

| Template | Kind | What you get |
|---|---|---|
| `next-node` (default) | service | Next.js frontend + Node API, two services (`web`, `api`) |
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
├── .homenv/config      PROJECT=__PROJECT__  ROUTES="app:3000"
├── .homenv/check.sh
├── compose.yaml  compose.dev.yaml  compose.prod.yaml
├── env/dev.env  env/prod.env
└── Dockerfile and source
```

`__PROJECT__` anywhere in a text file is replaced by the project name. `DB_SERVICE` names the
service that receives `DATABASE_URL`; leave it empty if a database makes no sense. A personal
template with the same name as a built-in one wins. Built-in templates live in the homenv
install under `templates/`; the simplest way to make a new one is to copy the closest match.

## Existing project

```bash
cd ~/code/existing-app
homenv init --name existing-app        # 'adopt' is the same command
```

`init` never overwrites a file. It adds `.homenv/config`, `.homenv/check.sh`, starter compose
files (only if absent), env files, `AGENTS.md`, `CLAUDE.md`, and ignore entries. Afterwards:

1. Describe each service in `compose.yaml` (see `compose.md`).
2. Put dev-only settings in `compose.dev.yaml` (source bind mounts, `target: dev`) and prod-only
   settings in `compose.prod.yaml`.
3. Set `ROUTES` in `.homenv/config`.
4. `homenv validate`, then `homenv up dev`.
5. Commit to `main` before the first `homenv up prod`.

## Files in a project

```
myapp/
├── .homenv/
│   ├── config        tracked: PROJECT, ROUTES, PROD_BRANCH, optional DOMAIN
│   ├── check.sh      tracked: what `homenv check` runs
│   ├── data/<env>/   ignored: databases, uploads, language caches
│   ├── build/        ignored: source snapshot used for prod
│   └── run/          ignored: generated compose override
├── compose.yaml          services shared by all environments
├── compose.dev.yaml      dev overrides
├── compose.prod.yaml     prod overrides
├── compose.db.yaml       optional database service
└── env/dev.env, prod.env tracked settings; *.local.env is ignored and holds secrets
```

A new environment is just a new pair: `compose.staging.yaml` plus `env/staging.env`, then
`homenv up staging`.
