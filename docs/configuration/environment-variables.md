---
title: Environment variables
parent: Configuration
nav_order: 2
---

# Environment variables

homenv loads your env files and passes them into the containers, so your app reads
`process.env`, `os.Getenv` or `std::env` directly. **You do not need a dotenv package** or any
loading code.

## The files

For an environment named `dev`, homenv looks for these, and later ones win:

| Order | File | Tracked in git | Use for |
|---|---|---|---|
| 1 | `.env` | your choice | Values shared by every environment |
| 2 | `env/dev.env` | yes | Settings of this environment that are safe to commit |
| 3 | `.env.dev` | your choice | Same purpose, dotenv-style naming |
| 4 | `.env.local` | no | Your private values for every environment |
| 5 | `.env.dev.local` | no | Private values for this environment, dotenv-style naming |
| 6 | `env/dev.local.env` | no | **Secrets** for this environment |

The templates use the `env/` pair: `env/<env>.env` for settings and `env/<env>.local.env` for
secrets. The dotenv-style names are supported so existing projects work unchanged.

[`homenv env`](../commands/env.md) shows which files were found and the variable names in each.

## What happens to them

1. **Every variable reaches every service's container** as a real environment variable.
2. **Every variable can be used as `${VAR}` in compose files**, for example
   `mem_limit: ${APP_MEM:-512m}`.

A value written under `environment:` in a compose file wins over the files.

For `prod`, the tracked `env/prod.env` is read from the committed branch, like the rest of the
source. The untracked files are read from your project folder.

## Variables homenv adds

Available in compose files as `${NAME}`:

| Variable | Example | Meaning |
|---|---|---|
| `HOMENV_ENV` | `dev` | Environment name |
| `HOMENV_PROJECT` | `myapp` | Project name |
| `HOMENV_NAME` | `myapp-dev` | Environment's full name (has a suffix in a git worktree) |
| `HOMENV_DATA` | `/path/myapp/.homenv/data/dev` | Root for bind-mounted data |
| `HOMENV_ROOT` | `/path/myapp` | Project folder |
| `HOMENV_DOMAIN` | `localhost` | Domain suffix |
| `HOMENV_HOST` | `myapp-dev.localhost` | Host name of the environment |
| `HOMENV_URL_<SERVICE>` | `http://api.myapp-dev.localhost` | Address of a routed service |
| `HOMENV_ORIGINS_<SERVICE>` | `http://myapp-dev.localhost,http://localhost:3000` | Every address it answers on, for CORS |
| `HOMENV_PORT_<SERVICE>` | `3000` | Its localhost port |
| `HOMENV_CAROOT` | mkcert's folder | Set when HTTPS is on |

`HOMENV_ENV`, `HOMENV_PROJECT` and every `HOMENV_URL_<SERVICE>` are also set inside each
container.

## Turning it off

```yaml
inject_env: false
```

The files are then used only for `${VAR}` substitution, and you list what each container gets
under `environment:` yourself. Use this when services must not see each other's variables.

## Things to know

- **Build-time variables.** Some front-end tools bake variables in while building (for example
  `VITE_*` and `NEXT_PUBLIC_*`). In dev they are read live. For a prod image, pass them as build
  arguments in the compose file.
- **Changes need `homenv up`.** Env files are read when containers are created.
- **`.env` is not ignored by default.** Add it to `.gitignore` if yours holds secrets.

---

[← homenv.yaml](homenv-yaml.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Machine-wide settings →](machine-settings.md)
