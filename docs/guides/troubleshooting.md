---
title: Troubleshooting
parent: Guides
nav_order: 13
---

# Troubleshooting

Start with:

```bash
homenv doctor
```

| Symptom | Cause and fix |
|---|---|
| `cannot reach the Docker daemon` | Docker Desktop is not running. Start it |
| `no homenv project here` | No `homenv.yaml` at or above this folder. `cd` into the project, or run `homenv new` / `homenv init` |
| `could not start the proxy` | Port 80 is taken. Run `homenv setup --http-port 8080`, or use ports only with `homenv setup --routing ports` |
| Browser shows `404 page not found` | The proxy has no route for that name. Check the service is under `routes` and running: `homenv status` |
| A domain name answers `404` after the proxy was restarted or recreated | The recreated proxy is not connected to the environment's network. Run `homenv up` again, or `homenv proxy up`, which joins the networks again |
| `'dev' was not seeded. Approve the commands, then run: homenv seed dev` | The project's `seed:` commands are not approved on this machine. Read them with [`homenv trust`](../commands/trust.md), approve, then run `homenv seed dev` |
| `the seed commands are not approved` / `the check commands are not approved` (also on `git push`, from the pre-push hook) | The `seed:` or `check:` lines are new or changed. Read them with `homenv trust`, then approve: `homenv trust --yes` |
| `... is a symbolic link` | `.homenv` or one of its folders is a link. homenv refuses to write or delete through it. Replace it with a real folder |
| `this build would copy your .env files, secrets included, into the image` | Add the lines `.env`, `.env.*` and `!.env.example` to `.dockerignore`, then run `homenv package` again |
| On a server: `set POSTGRES_PASSWORD in .env` (or another name) | The bundle has no default passwords. Set every name under `REQUIRED` in the bundle's `.env` |
| `'domain' in homenv.yaml must be a plain domain name` | `domain` holds something other than letters, digits, dots and dashes. Correct it |
| `the project folder's path holds a quote, backtick, dollar sign or backslash` | Rename or move the project folder |
| A program that uses `sudo` fails in a container | homenv starts services with `no-new-privileges`. If the image needs setuid programs, set `no_new_privileges: false` in `homenv.yaml` |
| Browser shows `Bad Gateway` | The container is up but the app is not listening yet, or it listens on `127.0.0.1` instead of `0.0.0.0` |
| The port is not the one expected | Another environment or program held it. Read `homenv url`; pin one with the third part of a route |
| Dev server says the host is not allowed | Allow `.localhost` in the dev server config. See [Routing](routing.md) |
| Service exits with code 137 | It hit its memory limit. Raise it under `config:` in `homenv.yaml` |
| `no answer yet from: app` after `homenv up` | The app is still starting (a first start installs dependencies) or it crashed. Read `homenv logs dev app`. Raise the wait with `--timeout 600` |
| A variable is missing in the container | Run [`homenv env`](../commands/env.md) to see which sources are read. Variables come from `.env` files; a `config:` setting is not passed into containers |
| `over the project budget` | Lower service limits or raise `memory` in `homenv.yaml` |
| `uses a named volume` | Bind-mount under `${HOMENV_DATA}`, or set `named_volumes: true` |
| `'prod' is built from 'main', which does not exist` | Commit and create the branch, or use `--working-tree` |
| A variable is missing in the app | Run [`homenv env`](../commands/env.md), then `homenv up` to recreate the container |
| Browser warns about the certificate | The authority is not trusted yet. Run `homenv setup --https` in a terminal and accept the trust step |
| First start is very slow | Dependencies are installing inside the container. Follow it with `homenv logs` |

---

[← Security](security.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Developing homenv →](developing.md)
