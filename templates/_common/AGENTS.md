# Working in this project

This project runs entirely on the local machine through **homenv** (Docker Compose under the hood).
Do not start services with bare `docker` or `npm run dev` on the host: use the commands below.

## Commands

| Task | Command |
|---|---|
| Start the dev environment (waits until the app answers) | `homenv up dev` |
| Start the local prod environment (built from the `main` branch) | `homenv up prod` |
| See state and addresses (machine-readable) | `homenv status --json` |
| Read recent logs (returns at once for an agent) | `homenv logs dev [service] --tail 200` |
| Run a one-off command in a service | `homenv run SERVICE CMD...` |
| Add a database, cache, storage, mail catcher... | `homenv add` (lists them), `homenv add NAME` |
| See the settings and which `.env` files supply variables | `homenv env dev` |
| List the environments and the branch each is built from | `homenv env list` |
| Add an environment such as staging (ready to start) | `homenv env add staging --commit` |
| Move committed code from one environment to the next | `homenv promote dev staging` |
| Back up the database | `homenv db dump dev` |
| Save all data of an environment before a risky change | `homenv snapshot save dev NAME` |
| Fill a running environment with its starting data again | `homenv seed dev` |
| See or close public links | `homenv publish list`, `homenv publish stop` |
| Build images and a bundle that run on any Docker host | `homenv package` (never `--push` without asking) |
| Check the compose files and settings after editing them | `homenv validate` |
| Run lint, tests and a production build | `homenv check` |
| Stop and release memory | `homenv stop dev` |

Always type `homenv` in full. A short name, `henv`, exists for people typing by hand; do not use
it in commands, scripts or `homenv.yaml`, because another program may answer to it elsewhere.

## Facts

- Project name: `__PROJECT__`. Settings live in `homenv.yaml` at the project root (tracked in git, never secrets).
- Environments are the `compose.<env>.yaml` files present (libraries have `dev` only).
- Each service listed under `routes` in `homenv.yaml` is reachable at a localhost port (`http://localhost:3000`),
  at a domain name (`http://<service>.__PROJECT__-<env>.localhost`), or both, depending on the `routing` setting.
  The `main` service (or the only routed one) also answers on `http://__PROJECT__-<env>.localhost`.
- Ports can shift when another environment holds them. Never hardcode addresses: run `homenv url`,
  or read `HOMENV_URL_<SERVICE>` / `HOMENV_ORIGINS_<SERVICE>` inside compose files.
- Inside the project network, services reach each other by service name (`http://api:4000`).
- All runtime data (databases, uploads) is in `.homenv/data/<env>/` and is not in git.
- `dev` runs the working tree with live reload. Every other environment is built from the committed
  branch named for it under `branches:` in `homenv.yaml` (`prod` from `main`), so a change reaches it
  only after it is merged into that branch.
- After changing a compose file, a `.env` file or `homenv.yaml`, run `homenv up` again; `restart` does
  not apply such changes.
- In a git worktree, the environment gets its own name, addresses and data automatically.

## Rules when editing compose files

1. Give each service a `mem_limit` (one without it gets the default). The limits must fit the project's `memory` budget.
2. Persist data with `${HOMENV_DATA}/<name>:/path` bind mounts. Named volumes are refused unless `homenv.yaml` sets `named_volumes: true`.
3. No `ports:`. To expose a service, add `service:port` under `routes` in `homenv.yaml`; homenv publishes it.
4. Settings for an environment (memory, CPUs, commands) go under `config:` in `homenv.yaml`; compose
   files use them as `${NAME}`. Variables the app reads go in `.env` files at the project root
   (`.env`, `.env.<env>`, `.env.local`), secrets included. Those files are git-ignored and are
   passed into every container automatically: do not add a dotenv package, and never commit them.
5. Run `homenv validate` after every change.

## Ask the user first

- `homenv destroy`, and anything that deletes `.homenv/data`.
- Any change to the prod environment's data, including `homenv db restore` and `homenv db copy`.
- `homenv publish` (it gives the app a public link), `homenv package --push` (it uploads images) and
  `homenv stop --global` (other projects).
- `homenv snapshot restore` (it replaces all data of an environment), `homenv env remove`, and
  `homenv promote` into `prod`.
- `homenv trust --yes`. The `seed:` and `check:` lines in `homenv.yaml` run on the user's machine,
  so only the user approves them: show the lines and ask. Never approve them yourself.
- Anything that weakens a safeguard: `no_new_privileges: false`, removing the `.env` lines from
  `.dockerignore`, `privileged`, host networking, or mounting the Docker socket.
- Pushing to a remote.

If the homenv skill is installed, it has the full reference (layouts, routing, branching, troubleshooting).
