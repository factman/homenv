---
name: homenv
description: Create, run and modify local development environments with the homenv CLI (Docker Compose, per-project isolation, dev and prod side by side, reachable at localhost ports and at names like myapp-dev.localhost). Use when the user wants to scaffold a project, start or stop a local environment, add a service or database, edit compose files in a project that has a homenv.yaml file, set up a monorepo or multi-repo system locally, or debug a local environment.
---

# homenv

homenv gives every project its own isolated environment on the local machine. One global
command, `homenv`, wraps Docker Compose. A project is any folder containing `homenv.yaml`, the one settings file (tracked in git, never secrets).

Always drive environments through `homenv`. Do not call `docker compose` directly in a homenv
project: the command injects the project name, ports, hostnames, memory defaults, data paths and proxy routing.

## First steps in any session

1. `homenv doctor` - confirms Docker is running and homenv is installed.
2. `homenv status --json` - inside a project, shows environments, service states and addresses.
3. If there is no `homenv.yaml` above the current folder, the project is not set up yet:
   see `references/scaffold.md`. A folder with only `.homenv/config` is an old layout: run `homenv migrate`.
4. Read the project's `README.md`: each template documents its own commands.

## Command reference

| Goal | Command |
|---|---|
| List project templates | `homenv templates` |
| New project from a template | `homenv new NAME [PATH] --template T [--db postgres\|mysql\|mariadb\|mongo] [--with ADDON,...]` |
| Add homenv to an existing project | `homenv init [PATH] --name NAME` |
| Start an environment (waits until the app answers) | `homenv up [dev\|prod] [--timeout SECONDS]` |
| Add a ready-made service (database, cache, storage, mail, queue, search, firewall) | `homenv add` lists them; `homenv add NAME [--to SERVICE]` |
| Remove an added service | `homenv remove NAME` |
| Start every project below the current folder | `homenv up dev --all` |
| Stop (keep containers) / remove containers | `homenv stop [ENV]` / `homenv down [ENV]` |
| State and addresses | `homenv status [ENV] --json`, `homenv url [ENV]` |
| Settings, and which `.env` files supply variables (names only) | `homenv env [ENV]` |
| Back up / restore / copy a database | `homenv db dump [ENV]`, `homenv db restore [ENV] FILE --yes`, `homenv db copy FROM TO --yes` |
| Logs | `homenv logs [ENV] [SERVICE]` (follows; interrupt to stop) |
| One-off command | `homenv run [--env ENV] SERVICE CMD...` |
| Command in a running container | `homenv exec [--env ENV] SERVICE CMD...` |
| Check compose files and `homenv.yaml` against the rules | `homenv validate [--all]` |
| Lint, tests, production build | `homenv check` |
| Everything running on the machine | `homenv list` |
| Environments and their branches | `homenv env list` |
| Add an environment (staging, testing) | `homenv env add NAME [--like ENV] [--branch B \| --live]` |
| Build images for a server (no push) | `homenv deploy [ENV] [--tag T] [--platform linux/amd64] [--save]` |
| Shared proxy | `homenv proxy up\|down\|status\|logs` |

## Prompts

`setup`, `new`, `init` and `destroy` ask questions when a person runs them on a terminal. You
have no terminal, so always pass the values as flags (`--template`, `--db`, `--name`, `--yes`).
Do not run `homenv open` or `homenv up --open` (they open the user's browser) or `homenv publish`
(it puts the service on the internet) unless the user asks for exactly that.
A command that would have to guess stops with a usage message instead.

## `homenv.yaml`

```yaml
version: 1
project: myapp
routes:            # service:container-port[:preferred-localhost-port]
  - web:3000
  - api:4000
main: web          # also answers on myapp-dev.localhost
config:            # settings per environment, used in compose files as ${APP_MEM}; never secrets
  default:
    APP_CPUS: 1
  dev:
    APP_MEM: 768m
  prod:
    APP_MEM: 256m
branches:          # which git branch each environment is built from; one not listed (dev) runs the working tree
  prod: main
# optional: routing (ports|domains|both), domain, memory, default_memory, named_volumes, registry, publish_via
check:             # commands for `homenv check`
  - homenv run api node --test
```

It is a small YAML subset: top-level `key: value` pairs, simple lists, and the `config:` section
(two levels: a section per environment, then `NAME: value`). Nothing else may be nested.

`config:` holds settings for the environment (memory, CPUs, commands). They are for compose files
and are not passed into containers. Variables the app reads, and every secret, go in dotenv files
at the project root: `.env`, `.env.<env>`, `.env.local`, `.env.<env>.local` (later ones win). They
are git-ignored; never commit them and never print their values. Keep `.env.example` up to date
with the names the app needs.

## The rules

`homenv validate` enforces these. Run it after every edit to a compose file or `homenv.yaml`.

1. **Memory.** Give each service `mem_limit` (add `cpus` too); one without it gets
   `default_memory`. The limits of an environment must fit the `memory` budget.
2. **No named volumes** unless `homenv.yaml` sets `named_volumes: true` (the user's call: data
   then lives outside the project folder). Persist with bind mounts under `${HOMENV_DATA}`,
   for example `${HOMENV_DATA}/postgres:/var/lib/postgresql/data`.
3. **No `ports:`.** To expose a service, add `service:port` under `routes`; homenv publishes it.
4. **No secrets and no app variables in `homenv.yaml`.** Settings go under its `config:` section.
   Variables for the app go in `.env` files, secrets in `.env.local`. homenv passes the `.env`
   variables into every container, so do not add a dotenv package or loading code, and do not
   copy them into `environment:` unless a service needs a different value.
5. **Never hardcode addresses or ports.** Ports shift when taken. Use `HOMENV_URL_<SERVICE>`,
   `homenv url`, and the service name (`http://api:4000`) for calls inside the project.

## Always ask the user before

- `homenv destroy` (removes containers and images; with `--data` it deletes databases).
- Deleting or rewriting anything in `.homenv/data/`, especially `prod`. That includes
  `homenv db restore` and `homenv db copy`, which overwrite a database.
- `homenv publish` (public link), `homenv deploy --push` (uploads images to a registry), `homenv env remove`, `homenv stop --global` / `down --global` (other projects) and `homenv prune`.
- Anything through `homenv setup`: routing mode, domain, ports, memory defaults, HTTPS. Never run `mkcert -install` yourself;
  it changes the system trust store and is the user's step.
- Pushing to a git remote. homenv exists so that pushing is a choice, not a requirement.

## References

Read the one that matches the task:

- `references/scaffold.md` - templates (blank, web front ends, Node, TypeScript, Deno, Go, Rust), creating or adopting a
  project, databases, writing your own template.
- `references/layouts.md` - standalone repo, monorepo (one or many products), multi-repo systems.
- `references/compose.md` - `homenv add`, editing services by hand, variables.
- `references/routing.md` - localhost ports, domain names, the root name, how the proxy routes, HTTPS.
- `references/branching.md` - dev and main, how prod is built, worktrees, the check before push.
- `references/troubleshooting.md` - common failures and what to do.
