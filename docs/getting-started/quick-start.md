---
title: Quick start
parent: Getting started
nav_order: 2
---

# Quick start

Five minutes from nothing to a running project with a dev and a prod environment.

## 1. Create a project

```bash
homenv new
```

It asks for a name, a template, a database and a folder. To skip the questions:

```bash
homenv new myapp --template react
```

See [Templates](../guides/templates.md) for the full list. `blank` is the default: an open
workspace you structure yourself.

## 2. Start the dev environment

```bash
cd myapp
```

```bash
homenv up dev
```

```text
myapp-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

Both addresses reach the same app. Edit a file and the dev server reloads.

## 3. Run the local prod environment

`prod` is built from the last commit on the `main` branch, so merge first:

```bash
git add -A && git commit -m "First change" && git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

Dev and prod now run side by side, each with its own port, name and data.

## 4. Look around

```bash
homenv status
```

```bash
homenv list
```

```bash
homenv logs dev
```

## 5. Stop

```bash
homenv stop dev
```

Stopped environments use no memory. Your data stays in `.homenv/data/`.

## Next

- [Concepts](concepts.md): the ideas behind what you just did.
- [homenv.yaml](../configuration/homenv-yaml.md): the one settings file.
- [Commands](../commands/index.md): every command and flag.

## Handy next steps

| To | Run |
|---|---|
| Start and open the browser in one go | `homenv up --open` |
| Add a database, cache or mail catcher | [`homenv add`](../commands/add.md) |
| Show your work to someone, or receive webhooks | [`homenv publish`](../commands/publish.md) |
| See or close public links | `homenv publish list`, `homenv publish stop` |
| Add a staging environment | [`homenv env add staging --commit`](../commands/env.md) |
| Move your work from dev to staging | [`homenv promote dev staging`](../commands/promote.md) |
| Fill a new environment with starting data | [`seed:` in `homenv.yaml`](../commands/seed.md) |
| Save all data before a risky change | [`homenv snapshot save`](../commands/snapshot.md) |
| Build images and a bundle to run on a server | [`homenv package`](../commands/package.md) |
| Stop everything on the machine | `homenv stop --global` |

---

[← Install](install.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Concepts →](concepts.md)
