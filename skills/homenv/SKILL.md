---
name: homenv
description: Create, run and modify local development environments with the homenv CLI (Docker Compose, per-project isolation, dev and prod side by side, hostnames like web.myapp-dev.localhost). Use when the user wants to scaffold a project, start or stop a local environment, add a service or database, edit compose files in a project that has a .homenv/ folder, set up a monorepo or multi-repo system locally, or debug a local environment.
---

# homenv

homenv gives every project its own isolated environment on the local machine. One global
command, `homenv`, wraps Docker Compose. A project is any folder containing `.homenv/config`.

Always drive environments through `homenv`. Do not call `docker compose` directly in a homenv
project: the command injects the project name, hostnames, data paths and proxy routing.

## First steps in any session

1. `homenv doctor` - confirms Docker is running and homenv is installed.
2. `homenv status --json` - inside a project, shows environments, service states and URLs.
3. If there is no `.homenv/config` above the current folder, the project is not set up yet:
   see `references/scaffold.md`.

## Command reference

| Goal | Command |
|---|---|
| New project from the template | `homenv new NAME [PATH] [--db sqlite\|postgres\|mysql]` |
| Add homenv to an existing project | `homenv adopt [PATH] [--name NAME]` |
| Start an environment | `homenv up [dev\|prod]` |
| Start every project below the current folder | `homenv up dev --all` |
| Stop (keep containers) / remove containers | `homenv stop [ENV]` / `homenv down [ENV]` |
| State and URLs | `homenv status [ENV] --json`, `homenv url [ENV]` |
| Logs | `homenv logs [ENV] [SERVICE]` (follows; interrupt to stop) |
| One-off command | `homenv run [--env ENV] SERVICE CMD...` |
| Command in a running container | `homenv exec [--env ENV] SERVICE CMD...` |
| Check compose files against the rules | `homenv validate [--all]` |
| Lint, tests, production build | `homenv check` |
| Everything running on the machine | `homenv list` |
| Shared proxy | `homenv proxy up\|down\|status\|logs` |

## The four rules for compose files

`homenv validate` enforces these. Run it after every edit to a compose file or `.homenv/config`.

1. **Every service has `mem_limit`** (add `cpus` too). This stops projects starving each other.
2. **No named volumes.** Persist with bind mounts under `${HOMENV_DATA}`, for example
   `${HOMENV_DATA}/db:/var/lib/postgresql/data`. Deleting the project folder must delete the data.
3. **No `ports:`.** To expose a service, add `service:port` to `ROUTES` in `.homenv/config`.
4. **Never hardcode URLs.** Use `HOMENV_URL_<SERVICE>` for browser-facing URLs and the service
   name (`http://api:4000`) for calls inside the project.

## Always ask the user before

- `homenv destroy` (removes containers and images; with `--data` it deletes databases).
- Deleting or rewriting anything in `.homenv/data/`, especially `prod`.
- Changing the machine-wide domain or port with `homenv setup`.
- Pushing to a git remote. homenv exists so that pushing is a choice, not a requirement.

## References

Read the one that matches the task:

- `references/scaffold.md` - creating a project, adopting an existing one, choosing a database.
- `references/layouts.md` - standalone repo, monorepo (one or many products), multi-repo systems.
- `references/compose.md` - adding and editing services, databases, storage, mail, env files.
- `references/routing.md` - hostnames, the proxy, custom domains, cross-project calls.
- `references/branching.md` - dev and main, how prod is built, worktrees, the check before push.
- `references/troubleshooting.md` - common failures and what to do.
