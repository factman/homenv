---
title: homenv.yaml
parent: Configuration
nav_order: 1
---

# homenv.yaml

The project's settings file. It sits at the project root and is tracked in git, so **it holds
no secrets** and no variables for your app: those go in `.env` files. [`homenv validate`](../commands/validate.md)
refuses keys and values that look like secrets. That check is a heuristic, not a scanner.

## Example

```yaml
# yaml-language-server: $schema=.homenv/homenv.schema.json
version: 1
project: myapp

routes:
  - web:3000
  - api:4000:4100
main: web

routing: both
domain: localhost
memory: 4g
cpus: 4
default_memory: 1g
named_volumes: false
config:
  default:
    APP_CPUS: 1
  dev:
    APP_MEM: 768m
    APP_CPUS: 2
  prod:
    APP_MEM: 256m
    BUDGET_MEMORY: 2g
    BUDGET_CPUS: 2

branches:
  prod: main
  staging: staging

registry: docker.io/yourname

check:
  - homenv run api npm test
  - homenv build prod --working-tree

seed:
  - homenv exec api npm run db:migrate
  - homenv exec api npm run db:seed
```

Only `project` is required.

## Keys

| Key | Type | Default | Meaning |
|---|---|---|---|
| `version` | number | `1` | Format version of the file |
| `project` | text | required | Project name: lowercase letters, digits, dashes. Part of container names, hostnames and paths. The name `homenv` is reserved |
| `routes` | list | none | Services reachable from your machine, as `service:port`. The port is what the process listens on inside its container. A third part asks for a specific localhost port: `web:3000:8000`. Ports are digits only; anything else is refused |
| `main` | text | the only route | The routed service that also answers on the bare name `myapp-dev.localhost`. Must be a service name |
| `routing` | `ports`, `domains`, `both` | machine setting | How routed services are reached. See [Routing](../guides/routing.md) |
| `domain` | text | machine setting | Domain suffix for hostnames. A plain domain name: lowercase letters, digits, dots and dashes, such as `localhost` or `test`. Anything else is refused |
| `memory` | size | machine setting | Memory budget: the `mem_limit`s of one environment's services must add up to no more than this. `0` for none. `BUDGET_MEMORY` in an environment's `config:` section overrides it for that environment |
| `cpus` | number | none | CPU budget: the `cpus` of one environment's services must add up to no more than this. `0` or absent for none. `BUDGET_CPUS` in an environment's `config:` section overrides it for that environment |
| `default_memory` | size | machine setting | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes. `true` needs your approval ([`homenv trust`](../commands/trust.md)). See [Data and volumes](../guides/data-and-volumes.md) |
| `no_new_privileges` | true/false | `true` | Start every service with Docker's `no-new-privileges` option, so a process in a container cannot gain more rights than it started with. Set `false` only for an image that needs setuid programs such as `sudo`. `false` needs your approval |
| `protect_repo` | true/false | `true` | Inside containers, make the files that run or steer tools on your machine read-only: `.git`, `.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, editor and hook settings, `homenv.yaml` and the compose files. `false` needs your approval. See the [`protect_repo`](#protect_repo) section below |
| `pass_env` | list | none | Names of variables from your shell that compose files may read. Each name needs your approval. See [`pass_env`](#pass_env) below |
| `egress` | `open`, `none` | `open` | `none` closes the project's network: its containers cannot reach the internet or your machine. See [`egress`](#egress) below |
| `config` | sections | none | Settings for the environments (memory, CPUs, commands), in a `default` section and one per environment. Compose files use them as `${NAME}`; they are not passed into containers. See [Settings and variables](environment-variables.md) |
| `inject_env` | true/false | `true` | Pass the variables from the `.env` files into the containers of your services. A service labelled `homenv.inject_env: "false"` in a compose file is always left out; every service from `homenv add` carries that label |
| `env_files` | true/false | `true` | Read the project's `.env` files |
| `branches` | map | `prod: main` | Which git branch each environment is built from, as `environment: branch`. A plain branch name: letters, digits, dots, dashes, underscores and slashes, and it cannot start with `-`. An environment not listed runs the working tree. See [Branches and environments](../guides/branching.md) |
| `registry` | text | none | Where [`homenv package --push`](../commands/package.md) sends images, such as `docker.io/yourname` |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | The tunnel [`homenv publish`](../commands/publish.md) uses |
| `check` | list | none | Commands for [`homenv check`](../commands/check.md), run in order. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |
| `seed` | list | none | Commands that fill a new environment with starting data. Run in order, once per environment, after its first successful `homenv up`, in every environment, `prod` included: a script that adds demo data tests `HOMENV_ENV` and skips `prod`. An environment that first started before the list existed is not seeded by itself. [`homenv seed`](../commands/seed.md) runs them on demand. No secrets in them. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |

Sizes are written like `512m` or `2g`. homenv checks `project`, `routes`, `branches`, `domain`,
`main`, `memory` and `default_memory` before it uses them, and stops with an error on a value of
the wrong form. A value that holds a line break never passes.

```text
error: a route in /path/to/myapp/homenv.yaml must look like service:port or service:port:host-port (got 'web:30a0')
```

```text
error: a branch name in 'branches' of /path/to/myapp/homenv.yaml is not usable (got '--upload-pack=x')
```

Two checks concern the folder, not the file. The project folder's path may not contain a quote,
a backtick, a dollar sign, a backslash or a colon. And homenv's own settings folder may not be
inside the project. See [Project layout](project-layout.md).

## Budgets per environment

`memory` and `cpus` apply to every environment. Two reserved names inside `config:` set a budget
for one environment, and win over the project-wide keys:

| Name in `config:` | Overrides | Example |
|---|---|---|
| `BUDGET_MEMORY` | `memory` | `BUDGET_MEMORY: 2g` |
| `BUDGET_CPUS` | `cpus` | `BUDGET_CPUS: 2` |

Under `config: default:` they apply to every environment that does not set its own.
`homenv validate` and `homenv up` fail when the services' limits add up to more than the budget.
A service without `mem_limit` counts as `default_memory`. See [Memory](../guides/memory.md).

## Seed commands

`seed` has the same form as `check`: a list of shell commands, each run from the project root.
Inside them, `homenv exec` and `homenv run` address the environment being seeded, and
`HOMENV_ENV` holds its name. Use them for schema migrations, demo users, sample content, a
search index or a storage bucket. See [`homenv seed`](../commands/seed.md).

They run in every environment, `prod` included. Guard demo data yourself:

```bash
[ "$HOMENV_ENV" = "prod" ] || homenv exec api npm run db:demo-data
```

## Commands that need approval

`seed` and `check` are the two keys whose values run as shell commands on your machine, as you.
homenv runs them only after you approved them, and asks again whenever those lines change.
Each list is approved on its own: a changed `seed` line does not cancel the approval of `check`,
and the other way round.

| | |
|---|---|
| Approve | [`homenv trust`](../commands/trust.md) shows the lines and asks, in your own terminal |
| Stored | Outside the project, in `~/.config/homenv/trust/`, as one hash of the exact lines for each list. A project cannot approve itself |
| Covers | The lines, and the project files they name, as they are now. Not what those start further down |
| New project | One made with `homenv new` from one of homenv's own templates starts approved. One made from your own templates folder does not |
| Not approved | `homenv up` starts the environment and skips seeding with a warning. `homenv seed` and `homenv check` refuse |
| Refused | A line that holds control characters or Unicode text-direction marks |

The approval of a line includes each project file the line names, such as `./scripts/seed.sh`:
when that file changes, homenv asks again. It does not include what runs further down, such as
a package script or a Makefile target.

Compose settings that reach outside the project need the same kind of approval, per
environment. So do four settings of this file: `protect_repo: false`,
`no_new_privileges: false`, `named_volumes: true` and each name under `pass_env:`. See
[Rules](rules.md).

## no_new_privileges

By default homenv adds this to every service of every environment:

```yaml
security_opt:
  - no-new-privileges:true
```

A process in the container then cannot gain more rights than it started with: setuid programs
such as `sudo` and `su` stop working. Most images never need them. For one that does:

```yaml
no_new_privileges: false
```

The key applies to the whole project. It does not change who the container runs as. A
container still runs as the user its image names, which is often root, and its filesystem is
writable. Running as another user is the Dockerfile's job (`USER`). Setting the key to `false`
needs your approval with [`homenv trust`](../commands/trust.md), like a risky compose setting. The bundle from
[`homenv package`](../commands/package.md) sets the option on every service whatever this key
says.

## protect_repo

A container that has the project mounted can write to it. Some files in a project are run by
tools on your machine, or steer them. By default homenv mounts those read-only inside every
container:

| Read-only in a container | Why |
|---|---|
| `.git` | Git runs hook files from it on your machine, and its config can name programs |
| `.claude`, `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.mcp.json`, `.cursor` | They hold the permissions and instructions of coding agents, and the programs an agent may start |
| `.vscode`, `.idea`, `.devcontainer` | Editors run tasks and extensions from them |
| `.husky`, `.pre-commit-config.yaml`, `lefthook.yml`, `.envrc`, `.github` | Hooks, shell setup and workflows that run later, on your machine or elsewhere |
| `.homenv`, `homenv.yaml`, `compose.yaml`, every `compose.<env>.yaml`, `compose.d`, `.dockerignore` | They decide what homenv starts and builds next |

| Detail | |
|---|---|
| Where it applies | Under any mount that contains one of these, and for a direct mount of one of them. `./.git:/g` is read-only too |
| What stays writable | `.homenv/data` and `.homenv/build`: an environment's own data and source copy |
| Files that do not exist yet | A missing `.claude`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` is masked, so a container cannot create it |
| The empty files this leaves | When a service mounts the whole project folder, Docker leaves an empty `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` in the project folder for each one that was missing, while the environment runs. homenv removes them once nothing of the project runs |
| Git | While those empty files exist, homenv lists them in `.git/info/exclude`, between `# homenv: begin` and `# homenv: end`. That file is never committed. So `git status` stays clean and `git add -A` does not pick them up. The block goes with the files |
| Adding a real one | Leave the empty file alone while the environment runs. Create the real file while the environment is stopped, or create it and run `homenv up` again |

Reading still works, so tools that only look at the repository are not affected. A write fails
with `Read-only file system`.

The consequence: a tool inside a container cannot write those files. A formatter that rewrites
`.github/` or `.vscode/`, a generator that updates `compose.yaml`, or a git command does not
work there. Run those on your machine.

To turn the protection off for the whole project:

```yaml
protect_repo: false
```

That needs your approval with [`homenv trust`](../commands/trust.md): `homenv validate` prints
`needs approval: homenv.yaml sets protect_repo: false`, and `homenv up` stops until you
approved. An environment built from a branch mounts an exported copy of the committed files,
not your repository, so there is nothing of yours to protect in it.

## pass_env

homenv runs Docker Compose with a small, known set of variables: `PATH`, `HOME`, a few terminal
and locale variables (`TERM`, `LANG`, `LC_ALL`, `USER`, `LOGNAME`, `TMPDIR`), Docker's own
(`DOCKER_HOST`, `DOCKER_CONTEXT`, `DOCKER_CONFIG` and the like) and homenv's `HOMENV_*`. The
other variables of your shell, such as `GITHUB_TOKEN` or `AWS_SECRET_ACCESS_KEY`, are not
visible to compose files. So a compose file cannot copy one into a container with
`environment: [GITHUB_TOKEN]`.

To let a variable through, name it:

```yaml
pass_env:
  - NPM_TOKEN
```

| | |
|---|---|
| Form | A list of variable names: letters, digits and underscores |
| Not allowed | `PATH`, `HOME` and any `HOMENV_*` name |
| Approval | Each name is listed by [`homenv trust`](../commands/trust.md) as `homenv.yaml passes your shell's variable NPM_TOKEN into this project (pass_env)`. `homenv up` stops until you approved |
| Without it | `${NPM_TOKEN}` in a compose file is empty, unless a `.env` file or the `config:` section sets it |

Variables for your app belong in `.env` files. See
[Settings and variables](environment-variables.md).

## egress

```yaml
egress: none
```

| Value | Meaning |
|---|---|
| `open` (default) | Containers can reach the internet |
| `none` | The project's network is internal. Containers cannot reach the internet or your machine, so a command run in them cannot send anything out |

With `egress: none`:

| | |
|---|---|
| How you reach the apps | By domain name through the proxy only. `routing` must be `domains` or `both`; with `ports` homenv stops with `'egress: none' needs 'routing: domains' or 'both'` |
| Localhost ports | Not published. Docker cannot publish ports on a closed network |
| Images | Still pulled and built as usual. Pulls and builds do not run on the project's network |
| Inside containers | Services reach each other by service name as before. An install that downloads at run time, such as `homenv run app npm install`, fails |

Use it for a project whose code you do not fully trust, or when a coding agent runs commands in
containers that hold secrets. See [Security](../guides/security.md).

## Format

The file is a small subset of YAML: top-level `key: value` pairs, simple lists (`routes`,
`check`, `seed`, `pass_env`), the `branches:`
map (one level) and the `config:` section (two levels). Nothing else is nested. Quote a list item that contains a colon followed by a space.

## Editor help

The first line points at a schema, so editors complete the keys, show this documentation on
hover and flag mistakes. In VS Code, install the Red Hat YAML extension. homenv keeps the schema
at `.homenv/homenv.schema.json` and refreshes it on every command, so it works offline and
always matches the installed version.

## Where defaults come from

A key left out of `homenv.yaml` takes the machine-wide value from
[`homenv setup`](../commands/setup.md), and failing that the built-in default.

---

[← Configuration](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Settings and variables →](environment-variables.md)
