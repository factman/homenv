# Working in this project

This project runs entirely on the local machine through **homenv** (Docker Compose under the hood).
Do not start services with bare `docker`, `npm run dev` on the host, or ad-hoc ports: use the commands below.

## Commands

| Task | Command |
|---|---|
| Start the dev environment | `homenv up dev` |
| Start the local prod environment (built from the `main` branch) | `homenv up prod` |
| See state and URLs (machine-readable) | `homenv status --json` |
| Read logs | `homenv logs dev [service]` |
| Run a one-off command in a service | `homenv run SERVICE CMD...` |
| Check the compose files after editing them | `homenv validate` |
| Run lint, tests and a production build | `homenv check` |
| Stop and release memory | `homenv stop dev` |

## Facts

- Project name: `__PROJECT__`. Settings live in `.homenv/config`. Environments are the `compose.<env>.yaml` files present (libraries have `dev` only).
- URLs follow `http://<service>.__PROJECT__-<env>.<domain>` (domain is `localhost` unless changed).
  Never hardcode them; read `HOMENV_URL_<SERVICE>` or run `homenv url`.
- Inside the project network, services reach each other by service name (`http://api:4000`).
- All runtime data (databases, uploads) is in `.homenv/data/<env>/` and is not in git.
- `dev` runs the working tree with live reload. `prod` runs images built from the committed `main` branch.
- In a git worktree, the environment gets its own name, URLs and data automatically.

## Rules when editing compose files

1. Every service needs `mem_limit` (and ideally `cpus`).
2. No named volumes. Persist data with `${HOMENV_DATA}/<name>:/path` bind mounts.
3. No `ports:`. To expose a service, add `service:port` to `ROUTES` in `.homenv/config`.
4. Run `homenv validate` after every change.

## Ask the user first

- `homenv destroy`, and anything that deletes `.homenv/data`.
- Any change to the prod environment's data.
- Pushing to a remote.

If the homenv skill is installed, it has the full reference (layouts, routing, branching, troubleshooting).
