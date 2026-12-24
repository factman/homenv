# Every homenv command

Complete reference. `ENV` defaults to `dev` unless stated. Commands print results on stdout and
messages on stderr; a failure prints `error: ...` and exits non-zero. Nothing here needs a
terminal if you pass the flags shown under "Without a terminal".

## Contents

- [Machine-wide](#machine-wide): setup, new, init, templates, list, prune, proxy, update, completion, skill, doctor
- [Running an environment](#running-an-environment): up, stop, down, restart, status, url, open, logs
- [Working inside it](#working-inside-it): run, exec, build, validate, check
- [Settings and environments](#settings-and-environments): env, env list, env add, env remove
- [Services and data](#services-and-data): add, remove, db
- [Getting out](#getting-out): publish, deploy, destroy
- [Flags shared by many commands](#flags-shared-by-many-commands)
- [Variables that change homenv itself](#variables-that-change-homenv-itself)

## Machine-wide

| Command | What it does |
|---|---|
| `homenv setup [--routing ports\|domains\|both] [--domain D] [--http-port N] [--https\|--no-https] [--https-port N] [--default-memory 1g] [--project-memory 4g] [--yes]` | Writes the machine-wide defaults to `~/.config/homenv/config`. The user's decision: ask before running it |
| `homenv new NAME [PATH] --template T [--with ADDON,...] [--db postgres\|mysql\|mariadb\|mongo] --yes` | Creates a project folder from a template, a git repository with `main` and `dev` branches, and leaves you on `dev`. `PATH` defaults to `./NAME`. `--db X` is the same as `--with X` |
| `homenv init [PATH] --name NAME --yes` | Adds homenv to an existing folder. Never overwrites a file |
| `homenv templates` | Lists templates: name, kind (service, cli, library), whether a database add-on fits |
| `homenv list` | Every homenv environment on the machine with state and memory use against its limit |
| `homenv stop --global` / `homenv down --global` | Stops or removes every environment on the machine, the proxy and any running publish. Other projects are affected: ask first |
| `homenv prune [--cache] --yes` | Removes environments whose project folder is gone, unused certificates and dangling image layers. `--cache` also clears Docker's build cache. Ask first |
| `homenv proxy up\|down\|status\|logs` | The shared Traefik proxy that serves domain names. `up` starts it by itself when needed |
| `homenv update [--check]` | Updates homenv with `git pull` in its install folder. `--check` only reports |
| `homenv completion bash\|zsh` | Prints the shell completion script |
| `homenv skill install [--target DIR]` | Links this skill into `~/.claude/skills` (or `DIR`) |
| `homenv doctor` | Checks Docker, Compose, git, the settings and the proxy. Run it first when anything is odd |
| `homenv version`, `homenv help` | Version; the command list |

## Running an environment

| Command | What it does |
|---|---|
| `homenv up [ENV] [--timeout SECONDS] [--no-wait] [--attach] [--open] [--working-tree \| --from REF] [--all]` | Validates, builds, starts, then waits until every routed service answers HTTP (default 120 s). Exits non-zero if a service stops or the wait runs out. `--attach` stays in the foreground with logs (do not use it: it never returns). `--all` runs in every project below the current folder |
| `homenv stop [ENV] [--all]` | Stops the containers and keeps them |
| `homenv down [ENV] [--all]` | Stops and removes the containers. Data in `.homenv/data/` is kept |
| `homenv restart [ENV] [SERVICE]` | Restarts running services. It does not apply changes to compose files, `.env` files or `homenv.yaml`: run `homenv up` again for those |
| `homenv status [ENV] [--json] [--all]` | State and addresses of the project's environments |
| `homenv url [ENV]` | Only the addresses of the routed services, one per line |
| `homenv open [ENV] [SERVICE] [--domain]` | Opens the app in the user's browser. Only when asked |
| `homenv logs [ENV] [SERVICE] [--tail N] [--follow \| --no-follow]` | Prints the last lines (100 by default). On a terminal it keeps following; without one (an agent) it prints and returns. `--follow` and `--no-follow` force either |

`homenv status --json` prints one object:

```json
{"project":"myapp","root":"/path/myapp","routing":"both","domain":"localhost","https":false,
 "environments":[{"env":"dev","name":"myapp-dev","services":[
   {"service":"web","state":"running","url":"http://myapp-dev.localhost","local_url":"http://localhost:3000"},
   {"service":"postgres","state":"running","url":null,"local_url":null}]}]}
```

`state` is Docker's: `running`, `exited`, `created`, `restarting`, or `not created`. Take
addresses from here or from `homenv url`; never assume a port, since a taken port is replaced by
the next free one.

## Working inside it

| Command | What it does |
|---|---|
| `homenv run [--env ENV] SERVICE CMD...` | Runs a command in a new, throwaway container of the service, with the same mounts and variables. Works when the environment is stopped. Use it for installs, tests, migrations, generators |
| `homenv exec [--env ENV] SERVICE CMD...` | Runs a command in the running container of the service |
| `homenv build [ENV] [--working-tree \| --from REF]` | Builds the images without starting anything |
| `homenv validate [ENV] [--all]` | Checks compose files and `homenv.yaml` against the rules. Errors exit non-zero; warnings do not. Run it after every edit |
| `homenv check` | Runs the `check:` commands from `homenv.yaml` in order and stops at the first failure. The pre-push hook runs the same |

Examples:

```bash
homenv run web npm install zod          # add a dependency (inside the container, never on the host)
homenv run api npm test
homenv exec postgres psql -U app -d app -c 'select 1'
homenv exec --env prod app env | grep HOMENV_
```

## Settings and environments

| Command | What it does |
|---|---|
| `homenv env [ENV]` | What the environment runs (a branch or the working tree), its `config:` settings with values, and each `.env` file with variable names only. Safe to show |
| `homenv env list` | Every environment: what it runs, its host name, its state |
| `homenv env add NAME [--like ENV] [--branch BRANCH \| --live]` | Adds an environment. Writes `compose.NAME.yaml` (copied from `--like`, default `prod`, or `dev` with `--live`), a `NAME:` section under `config:`, a line under `branches:` and the git branch if missing. `NAME` is lowercase letters and digits |
| `homenv env remove NAME --yes` | Removes its containers, compose file and `homenv.yaml` entries. Keeps its data, `.env.NAME` files and git branch. `dev` cannot be removed. Ask first |

An environment tied to a branch is built from that branch's committed files, so after
`homenv env add staging`: commit, merge into `staging`, then `homenv up staging`. Or
`homenv up staging --working-tree` to use current files.

## Services and data

| Command | What it does |
|---|---|
| `homenv add` | Lists the add-ons |
| `homenv add NAME [--to SERVICE[,SERVICE]] [--as NAME] [--no-route]` | Writes `compose.d/NAME.yaml`. `--to` names the services that get the connection variables and wait for it (default: the main service). `--as` gives it another service name, for a second instance. `--no-route` skips adding its web page to `routes`. Details per add-on: `addons.md` |
| `homenv remove NAME` | Deletes `compose.d/NAME.yaml` and its route. Its data folder is kept |
| `homenv db dump [ENV] [--service NAME] [--out FILE]` | Dumps the environment's database to `.homenv/backups/<env>-<service>-<time>.<ext>` or `FILE`. The environment must be running |
| `homenv db restore [ENV] FILE [--service NAME] --yes` | Loads a dump, replacing the database's contents. Ask first |
| `homenv db copy FROM_ENV TO_ENV [--service NAME] --yes` | Dumps one environment's database and restores it into another. Both must be running. Ask first |

`db` finds the database by its image (PostgreSQL, MySQL, MariaDB, MongoDB). With more than one
database service, pass `--service`.

## Getting out

| Command | What it does |
|---|---|
| `homenv publish [ENV] [SERVICE] [--via cloudflare\|ngrok] [--domain NAME] [--keep-host]` | Public link to a running service until interrupted. Runs in the foreground and never returns by itself. Only when the user asks. See `deploy-publish.md` |
| `homenv deploy [ENV] [--tag T] [--registry R] [--push] [--platform P] [--save] [--working-tree \| --from REF]` | Builds the environment (default `prod`) into images and writes a bundle to `.homenv/deploy/<env>/`. `--push` uploads: ask first. See `deploy-publish.md` |
| `homenv destroy --yes [--data]` | Removes the project's containers, networks, built images, `.homenv/build`, `.homenv/run`, `.homenv/deploy`. `--data` also deletes `.homenv/data` (databases, uploads). Always ask first |

## Flags shared by many commands

| Flag | Meaning |
|---|---|
| `--working-tree` | For an environment tied to a branch: use the files on disk instead of the branch |
| `--from REF` | Use another branch, tag or commit instead of the environment's branch |
| `--all` | Act on every homenv project below the current folder (monorepos, multi-repo folders) |
| `--yes`, `-y` | Answer yes and accept defaults. Required without a terminal for anything that asks |
| `--json` | Machine-readable output (`status`) |
| `--env ENV` | The environment, for `run` and `exec`, where the first word is the service |

## Without a terminal

`setup`, `new`, `init`, `destroy`, `prune`, `env remove`, `db restore` and `db copy` ask
questions on a terminal. An agent has none, so the command refuses unless the answer is in the
flags: pass `--yes` plus the values (`--template`, `--name`, `--with`). `HOMENV_NONINTERACTIVE=1`
forces this behaviour.

## Variables that change homenv itself

| Variable | Effect |
|---|---|
| `HOMENV_NONINTERACTIVE=1` | Never ask; refuse instead |
| `HOMENV_CONFIG` | Path of the machine-wide settings file (default `~/.config/homenv/config`) |
| `HOMENV_TEMPLATES` | Folder of the user's own templates (default `~/.config/homenv/templates`) |
| `HOMENV_OPENER` | Program used by `homenv open` |
| `HOMENV_PUBLISH_VIA` | Default provider for `homenv publish` |
| `NGROK_AUTHTOKEN` | The user's ngrok token for `homenv publish --via ngrok` |

## Files homenv writes in a project

| Path | Content | In git |
|---|---|---|
| `homenv.yaml` | Settings | yes |
| `compose.yaml`, `compose.<env>.yaml`, `compose.d/*.yaml` | Services | yes |
| `.env`, `.env.<env>`, `.env.local`, `.env.<env>.local` | App variables and secrets | no |
| `.env.example` | Variable names, no values | yes |
| `.homenv/data/<env>/` | Databases and other persistent data | no |
| `.homenv/backups/` | Database dumps | no |
| `.homenv/build/<env>/src` | Exported branch that a branch environment builds from | no |
| `.homenv/run/` | Generated compose override, ports and settings per environment. Never edit | no |
| `.homenv/deploy/<env>/` | Bundle from `homenv deploy` | no |
| `.homenv/homenv.schema.json` | Editor schema for `homenv.yaml` | no |

The whole `.homenv/` folder is git-ignored.
