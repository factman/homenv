# Scaffolding

## New project

```bash
homenv new myapp ~/code/myapp --db postgres
cd ~/code/myapp
homenv up dev
```

`homenv new`:

1. Copies the template (Next.js `apps/web`, Node `apps/api`, compose files, env files, agent files).
2. Writes the project name into `.homenv/config` and the placeholder apps.
3. For `--db postgres|mysql`, adds `compose.db.yaml` and the `DB_*` variables to both env files.
   The default `sqlite` needs no database service: the file lives under `${HOMENV_DATA}`.
4. Runs `git init` with a first commit on `main`, switches to `dev`, and installs a pre-push
   hook that runs `homenv check`. Inside an existing git repo it creates files only.

Names: lowercase letters, digits and dashes, starting with a letter. The name becomes part of
container names and hostnames, so keep it short.

The template apps are placeholders. Replace `apps/web` and `apps/api` with the real stack, keep
the Dockerfile targets `dev` and `prod`, then run `homenv validate`.

## Existing project

```bash
cd ~/code/existing-app
homenv adopt --name existing-app
```

`adopt` never overwrites a file. It adds `.homenv/config`, `.homenv/check.sh`, starter compose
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
│   ├── data/<env>/   ignored: databases, uploads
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
