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
4. Read the project's `README.md`: each template documents its own commands.

## Command reference

| Goal | Command |
|---|---|
| List project templates | `homenv templates` |
| New project from a template | `homenv new NAME [PATH] --template T [--db none\|postgres\|mysql]` |
| Add homenv to an existing project | `homenv init [PATH] --name NAME` |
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

## Prompts

`setup`, `new`, `init` and `destroy` ask questions when a person runs them on a terminal. You
have no terminal, so always pass the values as flags (`--template`, `--db`, `--name`, `--yes`).
A command that would have to guess stops with a usage message instead.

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
- Anything through `homenv setup`: domain, ports, HTTPS. Never run `mkcert -install` yourself;
  it changes the system trust store and is the user's step.
- Pushing to a git remote. homenv exists so that pushing is a choice, not a requirement.

## References

Read the one that matches the task:

- `references/scaffold.md` - templates (Node, TypeScript, Deno, Go, Rust), creating or adopting a
  project, databases, writing your own template.
- `references/layouts.md` - standalone repo, monorepo (one or many products), multi-repo systems.
- `references/compose.md` - adding and editing services, databases, storage, mail, env files.
- `references/routing.md` - hostnames, how the proxy routes, HTTPS, custom domains.
- `references/branching.md` - dev and main, how prod is built, worktrees, the check before push.
- `references/troubleshooting.md` - common failures and what to do.
