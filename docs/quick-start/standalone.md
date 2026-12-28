---
title: One app
parent: Quick starts
nav_order: 1
---

# One app

For a new project with one service: a front end, an API or a library.

| Environment | Runs | Address |
|---|---|---|
| `dev` | Your working tree, with live reload | `http://myapp-dev.localhost` |
| `prod` | The committed `main` branch | `http://myapp.localhost` |

## 1. Create it

```bash
homenv templates
```

```bash
homenv new myapp --template express
```

```text
Git: branches 'main' (prod) and 'dev' (current), pre-push hook installed.
Created myapp at /Users/you/myapp (template: express)
Next:  cd /Users/you/myapp && homenv up dev
```

`homenv templates` lists the templates. Plain `homenv new` asks for the name, the template, a
database when the template supports one, and the folder. Without `--template` you get `blank`, an open workspace.

## 2. Start dev

```bash
cd myapp
```

```bash
homenv up dev
```

```text
myapp-dev is up (memory limits: 512m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

Both addresses reach the same app. Edit a file under `src/` and the server restarts.

## 3. Add a database

```bash
homenv add postgres
```

```bash
homenv up dev
```

The `app` service now has `DATABASE_URL`. The database has no port and no address: only the
containers of this environment reach it, at `postgres:5432`.

## 4. Read the user and password

```bash
homenv env dev
```

```text
  postgres
      POSTGRES_USER = ${POSTGRES_USER:-app}
      POSTGRES_PASSWORD = ${POSTGRES_PASSWORD:-localdev}
      POSTGRES_DB = ${POSTGRES_DB:-app}
```

The value after `:-` is the default. The defaults are public placeholders for this machine. To
use your own, set the variable in `.env.local`, which is never committed:

```text
POSTGRES_PASSWORD=something-of-your-own
```

`homenv env` never prints a value you set. It only says which file sets it.

## 5. Start prod next to it

Prod is built from the last commit on `main`, so commit and merge first:

```bash
git add -A && git commit -m "First change" && git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

Prod answers at `http://myapp.localhost`, with its own port and its own data.

## 6. Stop

| Command | Effect |
|---|---|
| `homenv stop dev` | Stops the containers. Stopped environments use no memory |
| `homenv down dev` | Removes the containers |

Either way the data stays in `.homenv/data/` inside the project folder.

## Next

- [Adding services](../guides/add-ons.md): caches, queues, mail, storage.
- [Branches and environments](../guides/branching.md): staging, and moving work from dev to prod.
- [`homenv up`](../commands/up.md), [`homenv env`](../commands/env.md), [`homenv add`](../commands/add.md)
- [homenv.yaml](../configuration/homenv-yaml.md): the one settings file.

---

[← Quick starts](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [A project you already have →](existing-project.md)
