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
| `proxy: stopped` in `homenv doctor` although nothing is wrong | The proxy stops by itself when the last routed environment is stopped. `homenv up` starts it again |
| `'dev' was not seeded. Approve the commands, then run: homenv seed dev` | The project's `seed:` commands are not approved on this machine. Read them with [`homenv trust`](../commands/trust.md), approve, then run `homenv seed dev` |
| `the seed commands are not approved` / `the check commands are not approved` (also on `git push`, from the pre-push hook) | The `seed:` or `check:` lines are new or changed, or you updated from homenv 0.7.0 or older, where approvals were stored in another format. Read them with `homenv trust` in your own terminal, and answer yes |
| `these settings are not approved` from `up`, `run` or `build`, or `needs approval:` in `validate` | A compose file has a setting that reaches outside the project: a mount outside the folder, `privileged`, the Docker socket and the like. Read the list, then approve it with [`homenv trust`](../commands/trust.md), or remove the setting. The question comes back whenever the list changes |
| `These compose settings are never started by homenv` | A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg` or the certificate authority's key, a service with `provider:`, or an external network named `homenv-*`. There is no approval for these. Remove the setting |
| `a seed or check line ... holds control characters` | A `seed:` or `check:` line holds an invisible character, which can hide what it does. Retype the line |
| `no SHA-256 tool (shasum or sha256sum) was found` | homenv cannot check approvals without one, so it refuses. Install `shasum` or `sha256sum` |
| `... is a symbolic link` | `.homenv`, one of its folders, `compose.d`, `homenv.yaml`, `.gitignore`, `.dockerignore`, a compose file, a `.env*` file, or a file under `.homenv` or `compose.d` is a link. homenv refuses to read, write or delete through it. Replace it with a real file or folder. `.claude` and `AGENTS.md` may be links |
| `'myapp-dev' is already used by the project in /other/folder` | Two folders have the same `project:` name, and the other one has containers. Change `project:` in one of them, or run `homenv destroy` in the other folder first |
| `homenv run does not pass '-v' on to Docker` (or `homenv exec`, or another option) | Only `-T`, `--no-deps`, `-e NAME=VALUE` and `-w DIR` may come before the service name. Put mounts, users and privileges in the compose files, where `homenv validate` sees them |
| `'x' is not a service of this project` from `homenv run` | The name is not a service in the compose files. The message lists the services |
| `--out must be a file inside the project folder` / `already exists` from `homenv db dump` | A dump is written only to a new file inside the project. Pick another name, or leave `--out` out to write to `.homenv/backups/`. Copy the dump elsewhere yourself |
| `Read-only file system` when a container writes to `.git`, `.claude` or `.homenv` | Intended: code in a container cannot plant git hooks or change agent permissions. Run git on your machine. If a tool in the container must write to `.git`, set `protect_repo: false` in `homenv.yaml` |
| `403 Forbidden` from the proxy inside a container | The proxy answers only your machine's own `127.0.0.1` port. From a container, call a service of the same project by its service name (`http://api:4000`). Projects share no network |
| `this repository's own git settings (.git/config) define a filter program` | Building from a branch would run that program on your machine. Remove the `filter` section from `.git/config`, or build with `--working-tree`. git-lfs is allowed |
| `a route in homenv.yaml must look like service:port or service:port:host-port` | A `routes:` entry has something other than a service name and digits. Correct it |
| `a branch name in 'branches' of homenv.yaml is not usable` | A `branches:` value is not a plain branch name, for example it starts with `-`. Correct it |
| `homenv's settings folder (...) is inside this project` | `HOMENV_CONFIG` points into the project folder. Unset it |
| `--global acts on every project on this machine: add --yes to confirm` | `stop --global` and `down --global` need `--yes` when there is no terminal |
| `--expire takes a time such as 30m, 8h or 2d (0 = never)` | `--expire` of `homenv publish` must be a number with an optional `s`, `m`, `h` or `d` |
| `this build would copy .env files from <folder>, secrets included, into the image` | A `.dockerignore` lets a `.env` file through, in the folder or a sub-folder. Add the lines `.env`, `.env.*`, `!.env.example`, `**/.env`, `**/.env.*` and `!**/.env.example`, remove any line that brings one back (such as `!.env.local`), then run `homenv package` again |
| `agent skill: ... differs from this release` or `is a link` in `homenv doctor` | The installed skill is not the one this release ships. Run `homenv skill install` to replace it with a copy |
| On a server: `set POSTGRES_PASSWORD in .env` (or another name) | The bundle has no default passwords. Set every name under `REQUIRED` in the bundle's `.env` |
| `'domain' in homenv.yaml must be a plain domain name` | `domain` holds something other than letters, digits, dots and dashes. Correct it |
| `the project folder's path holds a quote, backtick, dollar sign, backslash or colon` | Rename or move the project folder |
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
