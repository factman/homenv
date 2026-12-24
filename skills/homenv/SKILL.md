---
name: homenv
description: Create, run and modify local development environments with the homenv CLI (Docker Compose, per-project isolation, dev and prod side by side, reachable at localhost ports and at names like myapp-dev.localhost). Use when the user wants to scaffold a project, start or stop a local environment, add a service or database, add an environment such as staging, edit compose files in a project that has a homenv.yaml file, build Docker images of the project for a server, get a temporary public link for webhooks, back up a local database, set up a monorepo or multi-repo system locally, or debug a local environment.
---

# homenv

homenv gives every project its own isolated environment on the local machine. One global
command, `homenv`, wraps Docker Compose. A project is any folder containing `homenv.yaml`, the one settings file (tracked in git, never secrets).

Always drive environments through `homenv`. Do not call `docker compose` directly in a homenv
project: the command injects the project name, ports, hostnames, memory defaults, data paths and proxy routing.

Everything needed to use homenv is in this skill and its `references/` files. Do not search the
web for homenv usage; if something is not covered here, run `homenv help` or read the error
message, which says what to do next.

## First steps in any session

1. `homenv doctor` - confirms Docker is running and homenv is installed.
2. `homenv status --json` - inside a project, shows environments, service states and addresses.
3. If there is no `homenv.yaml` above the current folder, the project is not set up yet:
   see `references/scaffold.md`.
4. Read the project's `README.md`: each template documents its own commands.

## Command reference

The everyday commands. Every command with every flag is in `references/commands.md`.

| Goal | Command |
|---|---|
| List project templates | `homenv templates` |
| New project from a template | `homenv new NAME [PATH] --template T [--with ADDON,...] --yes` |
| Add homenv to an existing project | `homenv init [PATH] --name NAME --yes` |
| Start an environment (waits until the app answers) | `homenv up [ENV] [--timeout SECONDS]` |
| Start every project below the current folder | `homenv up dev --all` |
| Stop (keep containers) / remove containers | `homenv stop [ENV]` / `homenv down [ENV]` |
| Apply a change to compose files, `.env` files or `homenv.yaml` | `homenv up [ENV]` again (not `restart`) |
| State and addresses | `homenv status [ENV] --json`, `homenv url [ENV]` |
| Recent logs | `homenv logs [ENV] [SERVICE] --tail 200` (returns at once without a terminal; `--follow` keeps reading) |
| One-off command (install, test, migrate) | `homenv run [--env ENV] SERVICE CMD...` |
| Command in a running container | `homenv exec [--env ENV] SERVICE CMD...` |
| Add a ready-made service (database, cache, storage, mail, queue, search, firewall) | `homenv add` lists them; `homenv add NAME [--to SERVICE]` |
| Remove an added service | `homenv remove NAME` |
| Settings, and which `.env` files supply variables (names only) | `homenv env [ENV]` |
| Environments and their branches | `homenv env list` |
| Add an environment (staging, testing) | `homenv env add NAME [--like ENV] [--branch B \| --live]` |
| Back up / restore / copy a database | `homenv db dump [ENV]`, `homenv db restore [ENV] FILE --yes`, `homenv db copy FROM TO --yes` |
| Check compose files and `homenv.yaml` against the rules | `homenv validate [--all]` |
| Lint, tests, production build | `homenv check` |
| Build images for a server (no push) | `homenv deploy [ENV] [--tag T] [--platform linux/amd64] [--save]` |
| Everything running on the machine | `homenv list` |
| Shared proxy | `homenv proxy up\|down\|status\|logs` |

## A normal working loop

1. `homenv status --json` to see what exists and where it answers.
2. `homenv up` and wait for it to return. Exit code 0 means every routed service answered.
3. Edit code. Dev reloads by itself; no restart is needed for source changes.
4. Dependencies: `homenv run SERVICE npm install <pkg>` (or the language's equivalent), never on the host.
5. After editing a compose file or `homenv.yaml`: `homenv validate`, then `homenv up`.
6. If something fails: `homenv logs dev SERVICE --tail 200`, then `references/troubleshooting.md`.
7. Before calling work done: `homenv check`.

## Prompts

`setup`, `new`, `init`, `destroy`, `prune`, `env remove`, `db restore` and `db copy` ask questions
when a person runs them on a terminal. You have no terminal, so always pass the values as flags
(`--template`, `--with`, `--name`, `--yes`).
Do not run `homenv open` or `homenv up --open` (they open the user's browser) or `homenv publish`
(it puts the service on the internet) unless the user asks for exactly that. Never use
`homenv up --attach`: it does not return.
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
check:             # commands for `homenv check`
  - homenv run api node --test
```

It is a small YAML subset: top-level `key: value` pairs, simple lists, the `branches:` map (one
level) and the `config:` section (two levels: a section per environment, then `NAME: value`).
Nothing else may be nested. Only `project` is required.

| Key | Values | Default | Meaning |
|---|---|---|---|
| `version` | number | `1` | Format of the file |
| `project` | lowercase letters, digits, dashes | required | Name used in containers, host names, paths |
| `routes` | list of `service:port[:localhost-port]` | none | Services reachable from the machine. The port is the one inside the container |
| `main` | a routed service | the only route | Also answers on the bare name `myapp-dev.localhost` |
| `config` | sections `default`, `<env>` | none | Settings per environment for compose files |
| `branches` | `env: branch` | `prod: main` in new projects | The branch each environment is built from. Not listed means the working tree |
| `routing` | `ports`, `domains`, `both` | machine setting | How services are reached |
| `domain` | text | machine setting (`localhost`) | Host name suffix |
| `memory` | size, `0` for none | machine setting (`4g`) | Budget for the sum of one environment's limits |
| `default_memory` | size | machine setting (`1g`) | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes |
| `inject_env` | true/false | `true` | Pass the `.env` variables into every container |
| `env_files` | true/false | `true` | Read the `.env` files at all |
| `registry` | text | none | Where `homenv deploy --push` sends images |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | Tunnel used by `homenv publish` |
| `check` | list of commands | none | What `homenv check` runs |

Edit this file with normal text edits, but add environments with `homenv env add` and services
with `homenv add`, which keep it consistent.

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

- `references/commands.md` - every command and flag, the `status --json` shape, the files homenv writes.
- `references/scaffold.md` - templates (blank, web front ends, Node, TypeScript, Deno, Go, Rust), creating a
  project or adding homenv to one, writing your own template.
- `references/addons.md` - each add-on service: image, connection variables, credentials, settings, data folder.
- `references/compose.md` - editing services by hand, the `HOMENV_*` values, settings versus variables, sizing.
- `references/layouts.md` - standalone repo, monorepo (one or many products), multi-repo systems.
- `references/routing.md` - localhost ports, domain names, the root name, how the proxy routes, HTTPS.
- `references/branching.md` - environments and branches, adding environments, worktrees, the check before push.
- `references/deploy-publish.md` - building images for a server, registries, the bundle; public links and ngrok.
- `references/troubleshooting.md` - common failures and what to do.
