---
title: A project you already have
parent: Quick starts
nav_order: 2
---

# A project you already have

For a repository that exists and has no `homenv.yaml` yet.

## 1. Add homenv

```bash
cd ~/code/myapp
```

```bash
homenv init
```

It asks for a project name and proposes the folder's name. It never overwrites a file.

| Created, when missing | Purpose |
|---|---|
| `homenv.yaml` | The settings: project name, routes, branches |
| `compose.yaml` | Your services, shared by every environment |
| `compose.dev.yaml`, `compose.prod.yaml` | What differs in dev and in prod |
| `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json` | Rules and permissions for coding agents |
| `.env.example` | A place to list the variables your app needs |
| Lines in `.gitignore` and `.dockerignore` | Keep `.homenv/` and `.env` files out of git and out of images |
| A git `pre-push` hook | Runs `homenv check` before a push |

## 2. Describe your services

The starter `compose.yaml` holds `services: {}`. Replace it with your services, in ordinary
Compose:

```yaml
# compose.yaml
services:
  web:
    build:
      context: .
    environment:
      PORT: "3000"
    mem_limit: ${WEB_MEM:-512m}
```

```yaml
# compose.dev.yaml
services:
  web:
    build:
      target: dev
    volumes:
      - .:/app
```

```yaml
# compose.prod.yaml
services:
  web:
    build:
      target: prod
```

This assumes a Dockerfile with a `dev` and a `prod` stage. Two rules: write no `ports:`, and
bind-mount data under `${HOMENV_DATA}` in place of named volumes.

## 3. List the routes

A service gets an address only when it is listed under `routes`, as `service:port`:

```yaml
# homenv.yaml
routes:
  - web:3000
```

## 4. Check, then start

```bash
homenv validate
```

```text
dev: ok (memory limits: 1.0g of 4.0g)
```

`homenv validate` names each rule break with its fix. When it passes:

```bash
homenv up dev
```

```text
myapp-dev is up (memory limits: 1.0g of 4.0g).
  web  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

## 5. Prod

`branches: prod: main` in `homenv.yaml` names the branch prod is built from. Change it if your
main branch has another name. Commit the new files to that branch, then:

```bash
homenv up prod
```

## Next

- [Adding services](../guides/add-ons.md): `homenv add postgres` adds a database to the project.
- [Routing](../guides/routing.md): ports, names or both.
- [`homenv init`](../commands/init.md), [`homenv validate`](../commands/validate.md)
- [homenv.yaml](../configuration/homenv-yaml.md): every setting.
- [Troubleshooting](../guides/troubleshooting.md): common messages.

---

[← One app](standalone.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [A monorepo →](monorepo.md)
