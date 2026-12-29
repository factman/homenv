---
title: homenv env
parent: Commands
nav_order: 20
---

# homenv env

Show an environment's settings, and add, list or remove environments.

## Synopsis

```text
homenv env [ENV]
homenv env list [--json]
homenv env add NAME [--like ENV] [--branch BRANCH | --live] [--commit | --no-commit]
homenv env remove NAME [--yes]
```

`env ls` and `env rm` are short for `env list` and `env remove`.

## Description

Every project starts with two environments, `dev` and `prod`. `homenv env` shows what one of
them is made of, and its subcommands manage further ones such as `staging`, `testing` or `qa`.

| Form | What it does |
|---|---|
| `homenv env [ENV]` | Prints the environment's settings and where its variables come from |
| `homenv env list` | Lists the project's environments, what each runs, its name and its state |
| `homenv env add NAME` | Creates a new environment |
| `homenv env remove NAME` | Takes one out again: its compose file, its settings and its containers |

Anything `env add` creates, `env remove` takes away. Data and the git branch are kept, so a
removal can be reversed.

## homenv env [ENV]

Prints, for one environment:

- what it **runs**: a committed branch, or your working tree
- its **settings**: the `config:` values from `homenv.yaml` that apply to it, with their values
- its **variables**: each `.env` file that is read, in order (later ones win), and the variable
  names in it

- its **service settings**: the settings of your services that are read from variables, such
  as a database's user and password, with their defaults. See
  [Service settings](#service-settings)

A value you set yourself is never printed, so the output is safe to paste. `ENV` defaults to
`dev`.

In a project that sets `group:` or `links:` in `homenv.yaml`, two more parts follow: the group
with the environment's address, who may call the project and its private services, and the
link variables with their values. Those values are addresses of other projects, not secrets.
See [The group and the links](#the-group-and-the-links).

```bash
homenv env
```

```text
myapp-dev  runs your working tree (live)
Settings (config in homenv.yaml; for compose files as ${NAME}, not passed into containers):
  APP_MEM = 768m
  APP_CPUS = 2
Variables (dotenv files, later ones winning; names only):
  .env
      STRIPE_PUBLIC_KEY FEATURE_SEARCH
  .env.local
      STRIPE_SECRET_KEY
The variables are passed into the containers of your own services (not the added ones, such as a database), and also work as ${VAR} in compose files.
A value set under 'environment:' in a compose file wins.
```

### Service settings

This part answers "what are my database user and password, and how do I change them".

```text
Service settings (from the compose files). In ${NAME:-value}, 'value' is the default, used until you set NAME:
  postgres
      POSTGRES_USER = ${POSTGRES_USER:-app}
      POSTGRES_PASSWORD = ${POSTGRES_PASSWORD:-localdev}
      POSTGRES_DB = ${POSTGRES_DB:-app}
  app
      DATABASE_URL = postgres://${POSTGRES_USER:-app}:${POSTGRES_PASSWORD:-localdev}@postgres:5432/${POSTGRES_DB:-app}
The variables behind them:
      POSTGRES_USER            not set: the default 'app' is used
      POSTGRES_PASSWORD        set in .env.local (the value is not shown)
      POSTGRES_DB              not set: the default 'app' is used
To change one, set it in .env.local (this machine only, never committed) or .env.dev. Inside the project a service is reached by its name, such as postgres:5432.
The defaults are public and meant for this machine. Set every password yourself before anything is reachable from outside.
```

| | |
|---|---|
| Read from | `compose.yaml`, every file in `compose.d/`, and `compose.<env>.yaml` |
| Listed | Every entry under a service's `environment:` that reads a variable other than a `HOMENV_*` one |
| Shown as | The text of the compose file. In `${NAME:-value}`, `value` is the default |
| A default | Shown. It is public: it sits in the compose file, in git |
| A value you set | Never shown. Only the file it is set in: `set in .env.local (the value is not shown)` |
| A variable with no default that is not set | `not set, and it has no default` |
| No such entry in the project | The part is left out |

| To | Do |
|---|---|
| Use the database from your app | Read the connection variable, here `DATABASE_URL`. Inside the project the service is reached by its name, such as `postgres:5432` |
| Change the user, password or database name | Set the variable in `.env.local` (this machine only, never committed) or `.env.<env>`. Not in `homenv.yaml`, which is in git |
| Change the password of a database that already has data | Most databases fix the password when the data folder is first created. Use the database's own command, or delete that service's folder in `.homenv/data/<env>/` and start again |

The defaults are placeholders for this machine. See
[Adding services](../reference/add-ons.md#user-names-passwords-and-connection-settings) and
[Security](../reference/security-model.md#passwords-of-added-services).

### The group and the links

```bash
homenv env dev
```

In `api`, which links to `upload`:

```text
Group: shop  (address api-dev.shop.localhost)
  May call this project from their containers: every project of the group that links to it
Links (addresses of other projects, passed in like the variables above):
  HOMENV_LINK_UPLOAD_APP_INTERNAL_URL = http://app.upload.shop.internal:3000
  HOMENV_LINK_UPLOAD_INTERNAL_URL = http://upload.shop.internal:3000
```

In `upload`:

```text
Group: shop
  May call this project from their containers: only api
  Private services (no address for browsers): app:3000
```

In `web`, which links to `api`, while `api` is stopped. It was started on this machine before:

```text
Group: shop  (address web-dev.shop.localhost)
  May call this project from their containers: every project of the group that links to it
Links (addresses of other projects, passed in like the variables above):
  HOMENV_LINK_API_APP_URL = http://api-dev.shop.localhost
  HOMENV_LINK_API_URL = http://api-dev.shop.localhost
  note: 'api' has no 'dev' environment running on this machine, so its services and ports are not known. Start it ('homenv up dev' in that project), then run 'homenv up dev' here again. Until then this project gets the public addresses 'api' had at its last start, and no address for calls between containers.
```

| Line | Meaning |
|---|---|
| `Group:` | The group this project is in, and the address the naming rule gives this environment |
| `May call this project from their containers:` | `only ...` with the names under `allow:`, or `every project of the group that links to it` |
| `Private services (no address for browsers):` | The entries under `private:`. Left out when there are none |
| `HOMENV_LINK_<PROJECT>_URL` | The public address of the linked project's main service. Not set for a private service |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | The address a container uses. Only when both projects are in the same group and the linked one lets this one in |
| `HOMENV_LINK_<PROJECT>_<SERVICE>_URL`, `..._INTERNAL_URL` | The same two, for each service the linked project offers |
| `(none known yet)` | No linked project is running, and none was started on this machine before. The note then ends with `Until then no HOMENV_LINK_API_* variable is set: 'api' was never started on this machine, or was destroyed, so its addresses are not known.` |
| `note:` | What could not be filled in, and what to do. Printed on standard output with the rest of the report |

The values are the ones the next `homenv up` passes in. See
[Groups and links](../guides/groups-and-links.md).

## homenv env list

```bash
homenv env list
```

```text
ENVIRONMENT  RUNS                            NAME                     STATE
dev          your working tree (live)        myapp-dev.localhost      running
prod         the committed 'main' branch     myapp.localhost          not created
staging      the committed 'staging' branch  myapp-staging.localhost  running
```

`NAME` is the environment's address. Prod has the project's plain name, and every other
environment carries its own. In a group the group's name follows, for example
`web-dev.shop.localhost`. See [How addresses are named](../reference/address-names.md).

`--json` prints the same as a JSON array, for scripts and coding agents:

```bash
homenv env list --json
```

```json
[{"env":"dev","name":"myapp-dev","host":"myapp-dev.localhost","branch":null,"live":true,"state":"running"},
 {"env":"prod","name":"myapp-prod","host":"myapp.localhost","branch":"main","live":false,"state":"not created"}]
```

| Field | Meaning |
|---|---|
| `env` | The environment's name |
| `name` | Its Compose project name, `<project>-<env>` for every environment |
| `host` | Its domain name. For `prod` it has no environment in it |
| `branch` | The branch it is built from, or `null` for a live environment |
| `live` | `true` when it runs your working tree |
| `state` | The states of its containers, `not created`, or `null` when Docker is not running |

## homenv env add

```text
homenv env add NAME [--like ENV] [--branch BRANCH | --live] [--commit | --no-commit]
```

| Name | Meaning |
|---|---|
| `NAME` | The new environment's name: lowercase letters and digits, starting with a letter |
| `--like ENV` | The environment to copy the compose file and settings from. Defaults to `prod`, or to `dev` with `--live` |
| `--branch BRANCH` | The git branch the environment is built from. Defaults to a branch named after the environment |
| `--live` | Run your working tree with live reload, like `dev`, instead of a branch |
| `--commit` | Commit the new `compose.<name>.yaml` and the `homenv.yaml` change, and put them on the environment's branch, so it can start at once |
| `--no-commit` | Do not commit, and do not ask |

Add a staging environment, built from a `staging` branch:

```bash
homenv env add staging
```

Add a second live environment for experiments, with its own database:

```bash
homenv env add scratch --live
```

Add a demo environment that follows `main` but has its own data:

```bash
homenv env add demo --branch main
```

What you get, with nothing else to configure:

| | For an environment named `staging` |
|---|---|
| Addresses | `http://myapp-staging.localhost`, and its own localhost ports |
| HTTPS | A certificate for the name on first start, if HTTPS is on |
| Data | `.homenv/data/staging/`, separate from every other environment |
| Settings | A `staging:` section under `config:` in `homenv.yaml` |
| Variables | `.env.staging` and `.env.staging.local`, on top of `.env` |
| Branch | `staging`, created from your current commit if it did not exist |

Then use it like any other environment:

```bash
homenv up staging
```

### Committing the new files

An environment tied to a branch is built from that branch's **committed** files. So its new
`compose.staging.yaml` and the `homenv.yaml` change must be on its branch before it can start.
`--commit` does that for you:

```bash
homenv env add staging --commit
```

```bash
homenv up staging
```

homenv commits those two files, and nothing else, with the message "Add the staging
environment". Then it moves the environment's branch to that commit, when the branch was just
created or has no commits of its own.

If the branch already has its own commits, homenv does not move it. It says so, and you bring
the change over with [`homenv promote dev staging`](promote.md) or a merge by hand.

| How you run it | What happens |
|---|---|
| With `--commit` | Commits and updates the branch |
| With `--no-commit` | Commits nothing and prints the steps to do by hand |
| With neither, on a terminal | Asks |
| With neither, without a terminal | Commits nothing and prints the steps |

By hand, the steps are:

```bash
git add compose.staging.yaml homenv.yaml && git commit -m "Add the staging environment"
```

```bash
homenv promote dev staging
```

To try it at once from your current files, use `homenv up staging --working-tree`. A `--live`
environment needs no commit.

## homenv env remove

```bash
homenv env remove staging
```

Removes the environment's containers, its `compose.staging.yaml`, and its entries under
`config:` and `branches:` in `homenv.yaml`. It also closes any public link of the environment
and deletes its HTTPS certificate. It asks first; `--yes` skips the question, and is required
when there is no terminal.

When a script or a coding agent starts `homenv env remove` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

`env add --branch` takes a plain branch name: letters, digits, dots, dashes, underscores and
slashes. `env add --commit` does not run git in a repository whose own settings name a program
such as a filter, a driver, an ssh command or a credential helper; it stops with
`this repository's own git settings name a program that would run on your machine`.

Kept on purpose: the data in `.homenv/data/staging/`, the `.env.staging` files and the git
branch. Delete those yourself if you no longer want them. `dev` cannot be removed.

## How it works

An environment is not a separate object that homenv stores somewhere. It is three things in the
project folder:

| Part | Where | Role |
|---|---|---|
| A compose file | `compose.<env>.yaml` | Its existence is what makes the environment exist. It is layered on `compose.yaml` |
| Settings | `config: <env>:` in `homenv.yaml` | Sizes and commands for it, on top of `config: default:` |
| A branch | `branches: <env>: <branch>` in `homenv.yaml` | What it is built from. No entry means the working tree |

`homenv env add` writes exactly these: it copies the compose file of the `--like` environment,
copies that environment's `config:` section under the new name, adds the line under
`branches:`, and creates the git branch if it is missing. The rest of `homenv.yaml` is left as
it is, comments included. With `--commit` it then runs `git add` and `git commit` on those two
files only, and `git branch -f <branch> HEAD` when the branch is new or is an ancestor of your
current commit. Your checkout is not switched. Like every git command homenv runs, the commit
has hooks, the file system monitor and pagers switched off, so a hook file in the repository
does not run because of it. The temporary file it uses is removed even when the command is
interrupted.

`homenv env remove` deletes the environment's route file, so the proxy drops its addresses,
runs `docker compose -p <project>-<env> down --remove-orphans`, deletes
`compose.<env>.yaml`, and drops the environment's block under `config:` and its line under
`branches:`.

Everything else follows from the name. The Compose project is `<project>-<env>`, so the
containers, network, ports and data folder are separate from other environments. The address
`<project>-<env>.<domain>` is written to the proxy's route file the same way as for `dev`,
which is why no domain needs configuring. Only `prod` has an address without its name:
`<project>.<domain>`.

For an environment with a branch, [`homenv up`](up.md) exports the branch's committed files to
`.homenv/build/<env>/src` with `git archive` and builds from there. You never switch branches to
run it, several environments can run at once from different branches, and uncommitted work
cannot leak in.

`homenv env [ENV]` builds the same file lists that `homenv up` passes to Compose, and prints
them instead of using them.

## See also

- [Branches and environments](../guides/branching.md)
- [How addresses are named](../reference/address-names.md)
- [Groups and links](../guides/groups-and-links.md)
- [homenv promote](promote.md)
- [Settings and variables](../configuration/environment-variables.md)
- [homenv.yaml](../configuration/homenv-yaml.md)

---

[← homenv publish](publish.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv promote →](promote.md)
