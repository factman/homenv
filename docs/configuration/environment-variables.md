---
title: Settings and variables
parent: Configuration
nav_order: 2
---

# Settings and variables

homenv keeps two things apart:

| | Settings | Variables |
|---|---|---|
| What they are | How an environment is built and sized: memory, CPUs, the dev command | What your app reads at run time: API keys, feature switches, addresses |
| Where they live | The `config:` section of `homenv.yaml` | `.env` files at the project root |
| In git | Yes | No, they are git-ignored |
| Reach the containers | No. Compose files use them as `${NAME}` | Yes: every variable reaches each of your own services. Added services such as a database are left out |
| May hold secrets | No | Yes |

## Settings: `config:` in homenv.yaml

```yaml
# homenv.yaml
config:
  default:            # every environment
    APP_CPUS: 1
  dev:                # only dev
    APP_MEM: 768m
    APP_CPUS: 2
  prod:               # only prod
    APP_MEM: 256m
```

`default` applies to every environment and a section named after an environment wins over it.
The compose files pick the values up by name:

```yaml
# compose.yaml
services:
  app:
    mem_limit: ${APP_MEM:-512m}
    cpus: ${APP_CPUS:-1}
```

The names are yours to choose. The templates use `<SERVICE>_MEM` and `<SERVICE>_CPUS`.

Settings stay outside the containers. If your app should see one, hand it over in the compose
file:

```yaml
services:
  app:
    environment:
      LOG_LEVEL: ${LOG_LEVEL:-info}
```

A value in single quotes is taken literally; any other value may refer to another setting or to
a `HOMENV_*` value with `${...}`.

## Variables: `.env` files

Use ordinary dotenv files in the project folder. homenv reads them and passes every variable
into the containers of your services, so your app reads `process.env`, `os.Getenv` or `std::env` directly. You
need no dotenv package, no editor extension and no `env_file:` lines.

| File | Used by |
|---|---|
| `.env` | Every environment |
| `.env.dev`, `.env.prod`, `.env.<environment>` | That environment only |
| `.env.local` | Every environment; wins over the two above |
| `.env.dev.local`, `.env.prod.local` | That environment only; wins over everything |

Later rows win. A value set under `environment:` in a compose file wins over all of them.

```bash
# .env
STRIPE_PUBLIC_KEY=pk_test_...
FEATURE_SEARCH=true
```

```bash
# .env.prod
FEATURE_SEARCH=false
```

New projects git-ignore `.env` and `.env.*`, because these files tend to hold secrets. Commit a
`.env.example` that lists the names your app needs, without the values. If you would rather
commit a `.env` that holds nothing secret, remove its line from `.gitignore`;
[`homenv validate`](../commands/validate.md) then warns if something that looks like a secret
turns up in it.

The same variables also work as `${VAR}` in compose files.

Variables of your shell do not. homenv runs Compose with only `PATH`, `HOME`, a few terminal,
locale and Docker variables, and `HOMENV_*`, so a compose file cannot pick up a token that
happens to be exported in your terminal. To let one shell variable through, name it under
[`pass_env`](homenv-yaml.md#pass_env) in `homenv.yaml` and approve it with
[`homenv trust`](../commands/trust.md).

The `.env` files stay out of images too. The `.dockerignore` of a new project has the lines
`.env`, `.env.*`, `!.env.example`, `**/.env` and `**/.env.*`. homenv checks
every `.env` file in each build folder, sub-folders included, against the whole `.dockerignore`:
[`homenv validate`](../commands/validate.md) warns when one would be copied into an image, and
[`homenv package`](../commands/package.md) refuses to build.

A `.env*` file at the project root must be a real file. homenv stops when one is a symbolic
link.

## Which services receive the variables

Every service receives them, except a service that carries this label:

```yaml
services:
  db:
    labels:
      homenv.inject_env: "false"
```

Every service from [`homenv add`](../commands/add.md) carries it. A database, a cache or a mail
catcher has no use for your app's keys, and should not hold them. Put the same label on any
service of your own to opt it out.

The label only stops the passing into the container. `${NAME}` references in compose files
still see every variable, whatever the label says. That is how an added service is configured:

```bash
# .env.local
POSTGRES_PASSWORD=something-else
```

```yaml
# compose.d/postgres.yaml (written by homenv add)
environment:
  POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-localdev}
```

The database gets its password, and nothing else from your `.env` files.

## The secret check

`homenv validate` and `homenv up` look for secrets in the wrong place: an error for `config:` in
`homenv.yaml`, which is committed, and a warning for a `.env` or `.env.<env>` file that git
would commit.

| Looked at | Flagged when |
|---|---|
| The name | It contains `PASSWORD`, `PASSWD`, `SECRET`, `TOKEN`, `API_KEY`, `PRIVATE_KEY`, `ACCESS_KEY`, `CREDENTIAL` or `JWT`, or ends in `_PASS`, `_PWD` or `_SALT` |
| The value | It starts like a known key, whatever the name: `sk_live_`, `sk_test_`, `rk_live_`, `ghp_`, `gho_`, `ghs_`, `github_pat_`, `glpat-`, `xoxb-`, `xoxa-`, `xoxp-`, `xoxs-`, `AKIA...`, `AIza...`, `-----BEGIN `, or a JSON Web Token (`eyJ....eyJ`) |

An empty value or a plain `${NAME}` reference is not flagged. This is a heuristic that catches
common slips. It is not a secret scanner: a key in a format it does not know, under an innocent
name, passes.

For `prod`, the `.env` files are read from your project folder, not from the committed branch,
because they are not in git.

## Seeing what an environment gets

```bash
homenv env dev
```

prints the settings with their values, then each `.env` file with the variable names in it.
Variable values are never printed. See [`homenv env`](../commands/env.md).

## Service settings: user names and passwords

"What are my database user and password, and how do I change them?" The same command answers
that. After the variables it lists the settings of your services that are read from variables,
as the compose files write them:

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
```

| Question | Answer |
|---|---|
| Where is the default? | After `:-` in the compose file. It is public: the compose files are in git |
| How do I set my own? | Put `NAME=value` in `.env.local` (this machine only, never committed) or `.env.<env>`. Never in `homenv.yaml` |
| Is my own value shown? | No. Only the file it is set in |
| How does my app reach the service? | By the service name inside the project, such as `postgres:5432`. The connection variable, here `DATABASE_URL`, already holds it |
| I changed a database password and it does not work | Most databases fix the password when the data folder is first created. Change it with the database's own command, or start with fresh data |

The defaults are meant for this machine. Set every password yourself before anything is
reachable from outside. See [Adding services](../reference/add-ons.md#user-names-passwords-and-connection-settings)
and [Security](../reference/security-model.md#passwords-of-added-services).

## Values homenv provides

Inside the container of every service that receives the variables (see above):

| Variable | Example | Meaning |
|---|---|---|
| `HOMENV_ENV` | `dev` | The environment name |
| `HOMENV_PROJECT` | `myapp` | The project name |
| `HOMENV_URL_<SERVICE>` | `http://localhost:3000` | Address of each routed service |
| `HOMENV_GROUP` | `shop` | The project's group. Only when `group:` is set |
| `HOMENV_LINK_<PROJECT>_URL` | `http://api-dev.shop.localhost` | The public address of a project named under `links:`. See [Addresses of other projects](#addresses-of-other-projects) |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | `http://api.shop.internal:4000` | The address a container uses for that project. Only inside one group, and only when that project lets this one in |

In compose files and in `config:` values, also:

| Name | Meaning |
|---|---|
| `HOMENV_DATA` | The environment's data folder. Mount all data under it |
| `HOMENV_ORIGINS_<SERVICE>` | Every address a service answers on, comma-separated. Use it for CORS |
| `HOMENV_PORT_<SERVICE>` | The localhost port of a routed service |
| `HOMENV_HOST` | The environment's address without the scheme: `myapp-dev.localhost`, `myapp.localhost` for prod, `web-dev.shop.localhost` in a group |
| `HOMENV_NAME` | The Compose project name, `<project>-<env>`: `myapp-dev`, `myapp-prod` |
| `HOMENV_DOMAIN`, `HOMENV_ROOT` | Domain suffix, project folder |
| `HOMENV_CAROOT` | The folder of the local certificate authority, when HTTPS is on. See [HTTPS](../guides/https.md) |

## Addresses of other projects

A project that names other projects under [`links:`](homenv-yaml.md#links) gets their addresses
for the same environment. They reach the same services as `HOMENV_URL_<SERVICE>`, and work as
`${...}` in compose files.

| Variable | Example | Meaning | Set when |
|---|---|---|---|
| `HOMENV_LINK_<PROJECT>_URL` | `https://api-dev.shop.localhost` | The public address of the linked project's main service: what a browser uses | The other project is running, or was started on this machine before (then with the address of its last start). Never for a private main service |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | `http://api.shop.internal:4000` | The address a container of this project uses | Both projects are in the same [group](homenv-yaml.md#group), the other one lets this one in ([`allow:`](homenv-yaml.md#allow)), and it is running |
| `HOMENV_LINK_<PROJECT>_<SERVICE>_URL` | `https://admin.api-dev.shop.localhost` | The public address of one routed service of the linked project. Its own services only: an added service is not passed on | The same |
| `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL` | `http://admin.api.shop.internal:4001` | The container address of that service, routed or [private](homenv-yaml.md#private) | Same group, let in, and the other one is running |
| `HOMENV_GROUP` | `shop` | This project's group | `group:` is set |

| Rule | |
|---|---|
| Names | Upper case, a dash becomes an underscore: the project `my-api` gives `HOMENV_LINK_MY_API_URL` |
| Environment | Always the same one: `dev` gets the dev addresses, `prod` the prod addresses |
| Read at | `homenv up`. When the other project's port or services change, run `homenv up` here again |
| A private service | It has the `..._INTERNAL_URL` variables and no `..._URL`: it has no public address |
| The other project does not let this one in | Only the public addresses are set. `homenv up` warns: `'upload' does not let this project call it ...` |
| The other project is not running | The public addresses it had at its last start are set, and no `..._INTERNAL_URL`. When it has never been started on this machine, no variable is set: homenv does not guess an address. `homenv up` warns and tells you to start it |
| Start order | The network between two projects does not depend on it. The variables do: a container reads them when it starts. When the linked project was not running, start it, then run `homenv up` once more here |
| See the values | [`homenv env`](../commands/env.md) |

Use the public address in code that runs in a browser and for CORS. Use the internal address
for a call from one container to another:

```yaml
# compose.yaml
services:
  app:
    environment:
      CORS_ORIGIN: ${HOMENV_LINK_WEB_URL}
      UPLOAD_URL: ${HOMENV_LINK_UPLOAD_INTERNAL_URL}
```

See [Groups and links](../guides/groups-and-links.md).

## Variables needed at build time

Front-end variables such as `VITE_*` and `NEXT_PUBLIC_*` are fixed when the prod image is
built, so they must reach the build as arguments:

```yaml
# compose.prod.yaml
services:
  web:
    build:
      args:
        VITE_API_URL: ${HOMENV_URL_API}
```

with a matching `ARG VITE_API_URL` in the Dockerfile. In dev they work like any other variable.

## Switches

| In `homenv.yaml` | Effect |
|---|---|
| `inject_env: false` | The `.env` variables are no longer passed into containers. They still work as `${VAR}` in compose files, so you can hand them to each service yourself. Use this when one service must not see another's variables. To leave out single services only, use the `homenv.inject_env: "false"` label instead |
| `env_files: false` | The `.env` files are not read at all |

---

[← homenv.yaml](homenv-yaml.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Machine-wide settings →](machine-settings.md)
