# Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `cannot reach the Docker daemon` | Docker Desktop is not running. Ask the user to start it. |
| `no homenv project here` | No `homenv.yaml` above the current folder. `cd` into the project, or scaffold. |
| `'prod' is built from 'main', which does not exist` | Nothing committed to `main`. Commit, or use `--working-tree`. |
| Proxy fails to start, port in use | Something else holds port 80. Ask the user about `homenv setup --http-port 8080`. |
| Browser shows `404 page not found` | The proxy has no route: service not under `routes`, container not running, or wrong hostname. Check `homenv status --json`. |
| A domain name answers `404` after the proxy was restarted or recreated | The new proxy container is not connected to the environment's network. Run `homenv up ENV` again, or `homenv proxy up`: both join the networks of the running routed environments again. |
| `warning: 'dev' was not seeded. Approve the commands, then run: homenv seed dev` | The project's `seed:` commands are not approved on this machine (a cloned project, or a `seed:`/`check:` line changed). The environment is running. Show the user the commands printed above the warning and ask them to run `homenv trust` or `homenv trust --yes`. Never approve them yourself. After approval: `homenv seed dev`. |
| `error: the seed commands are not approved` from `homenv seed` | Same cause. The user approves with `homenv trust`; then run `homenv seed ENV` again. |
| `error: the check commands are not approved` from `homenv check`, or on `git push` (the pre-push hook runs `homenv check`) | The `check:` or `seed:` lines are new or changed, or the project was cloned, moved or set up with `homenv init`. Show the user the listed commands; they run `homenv trust` or `homenv trust --yes`. Then run `homenv check` again. Do not bypass the hook. |
| `error: <path> is a symbolic link. homenv writes and deletes inside .homenv, so it refuses to follow a link there. Replace it with a real folder.` | `.homenv` or one of its folders (`data`, `data/<env>`, `build`, `build/<env>`, `run`, `package`, `snapshots`, `snapshots/<env>`, `backups`) is a link. Every project command stops. Tell the user: they replace the link with a real folder (moving the data back if they want it). Do not delete what the link points at. |
| `error: this build would copy your .env files, secrets included, into the image` from `homenv package` | `.dockerignore` in the build folder does not leave out the `.env` files. Add these three lines to it and run `homenv package` again: `.env`, `.env.*`, `!.env.example`. For a branch environment the build folder is the exported branch, so commit the `.dockerignore` change to that branch (or use `--working-tree`). `homenv validate` warns about the same thing. |
| On the server, `docker compose up` stops with `set POSTGRES_PASSWORD in .env` (or another name) | A bundle has no default passwords. The user sets every name under `REQUIRED` in the bundle's `.env` to a long random value. Never copy `localdev` or a value from the local `.env` files there. |
| An add-on's page (Adminer, Mailpit, RabbitMQ, Meilisearch) is not reachable on the server | In a bundle those pages are bound to `127.0.0.1` on purpose. The user opens an SSH tunnel: `ssh -L 8080:127.0.0.1:8080 user@server`. Do not change the binding. |
| `'domain' in homenv.yaml must be a plain domain name` (or `'main' ... must be a service name`, `'memory' ... must be a size`) | The setting has the wrong form. Correct it in `homenv.yaml`. |
| `the project folder's path holds a quote, backtick, dollar sign or backslash` | homenv refuses such a path. The user renames or moves the folder. |
| `sudo` or another setuid program fails inside a container | homenv starts every service with `no-new-privileges`. Prefer a fix that needs no `sudo` (run the command with `homenv run`, or change the Dockerfile). Setting `no_new_privileges: false` in `homenv.yaml` weakens a safeguard: ask the user first. |
| `error: service "app" mounts ..., which holds the private key of your local certificate authority. Mount only rootCA.pem` | A compose file mounts the mkcert folder or `rootCA-key.pem`. Mount the single file `${HOMENV_CAROOT}/rootCA.pem` instead. |
| A public link is gone after some hours | A link opened with `--detach` closes by itself after 8 hours, or after its `--expire` time. `homenv publish list` shows `CLOSES IN`. Publish again if the user still needs it. |
| Browser shows `Bad Gateway` | The container is up but nothing listens on the routed port, or it listens on `127.0.0.1`. Check `homenv logs`. Dev servers can take a while on first start while dependencies install. |
| Service killed, exit code 137 | It hit `mem_limit`. Raise the cap under `config:` in `homenv.yaml`. |
| `homenv up` warns `these services are not running properly: worker(stopped,exit-1) db(unhealthy)` | After the routed services answered, `up` checked every service. One exited with an error or its health check fails. `up` did not print `Ready.`, did not seed, and exited 1. Read `homenv logs ENV SERVICE --tail 200` for each named service, fix the cause, run `homenv up ENV` again. Exit code 137 means memory. A service that exits with code 0 (a one-off job) is not reported. |
| `'app' stopped while starting` | A routed service crashed during the wait; `up` exits non-zero. Read `homenv logs ENV app`. |
| `homenv up` warns `no answer yet from: app` | The app is still starting or crashed. Read `homenv logs dev app`; raise the wait with `--timeout 600` for a first start. |
| `sets X, which looks like a secret` | `homenv.yaml` holds settings only. Move that value to `.env.local`. Do not rename the setting or reshape the value to make the message go away: if it is not a secret, tell the user and let them decide. The check looks at the name (`PASSWORD`, `SECRET`, `TOKEN`, `API_KEY`, `PRIVATE_KEY`, `ACCESS_KEY`, `CREDENTIAL`) and at the value (prefixes such as `sk_live_`, `ghp_`, `github_pat_`, `glpat-`, `xoxb-`, `AKIA`, `AIza`, `-----BEGIN `, or a JWT). If it is a false alarm on a harmless setting, rename the setting or, for a `.env` file, git-ignore the file. It is a heuristic: a pass does not prove there is no secret. |
| `seeding failed at: <command>` | A `seed:` command exited with an error. The environment is running; no marker was written. Run the command by hand to see why (`homenv exec SERVICE ...`), fix it, then `homenv seed ENV`. Common causes: the command names an environment as its first word (write `homenv exec app ...`; the first word after `exec` is the service); a migration tool missing from the prod image; the database not ready because `up` ran with `--no-wait`; a seed that is not safe to run twice. |
| `no seed commands` from `homenv seed` | `homenv.yaml` has no `seed:` list. Add one, or there is nothing to run. |
| Seed did not run on `homenv up` | It runs only on the first successful start. `.homenv/data/<env>/.seeded` exists, or `up` did not get to `Ready.`, or `--attach` was used. Run `homenv seed ENV`. |
| App in an add-on container does not see a `.env` variable | Add-ons are labelled `homenv.inject_env: "false"` and do not receive the app's variables. Map the one it needs under `environment:` in its `compose.d/` file. |
| `'SRC' and 'DST' have conflicting changes` from `homenv promote` | Both branches changed the same lines. Nothing was changed. Tell the user; if they ask you to resolve it: `git checkout DST && git merge SRC`, fix the files, commit, `git checkout` back, then `homenv up TO_ENV`. |
| `'staging' runs your working tree, so there is nothing to promote into` | The target of `homenv promote` must be tied to a branch (`homenv env list`). |
| `could not prepare a merge of 'DST' (is it checked out in another worktree?)` | The target branch is checked out in another git worktree. Merge there by hand. |
| `Committed here, but 'staging' has commits of its own, so it was not moved` after `env add --commit` | Run `homenv promote dev staging`, then `homenv up staging`. |
| `homenv prune` did not remove old images | It only removes dangling images labelled `homenv.project`. Images built by homenv before it added that label, tagged images, and images of other Docker projects are left. The user can clear every dangling image on the machine with `docker image prune` (their call: it covers all projects). `homenv destroy` removes one project's images. |
| `homenv prune` kept a certificate | Certificates are removed only when the project folder no longer has a `homenv.yaml`. A stopped environment keeps its certificate. |
| `'dev' has no data yet` from `snapshot save` | `.homenv/data/<env>` does not exist: the environment never ran, or uses only named volumes, which snapshots do not cover. |
| `already has a snapshot named 'X'` | Snapshots are never overwritten. Pick another name or `homenv snapshot delete ENV X`. |
| Database will not start after `snapshot restore` | The snapshot is from another major version of the service image. A snapshot only restores into the same versions. |
| Public link stopped working | `homenv stop`, `down`, `env remove`, `destroy` and `prune` close the links of the environments they stop. Check `homenv publish list`; publish again after `homenv up`. A cloudflare link is new each time. |
| Dev server does not see file changes | File events can be missed on bind mounts. Enable the framework's polling watcher (for Next.js set `WATCHPACK_POLLING=true` in `compose.dev.yaml`). |
| Browser warns the certificate is not trusted | HTTPS is on but the local authority is not trusted. The user runs `homenv setup --https` (or `mkcert -install`) once, then restarts the browser. |
| Rust or Go change not picked up | Go templates rebuild automatically (`air`). Rust has no reloader: `homenv restart dev`. |
| `validate` reports a named volume | Replace it with a `${HOMENV_DATA}/...` bind mount, or, if the user wants named volumes, set `named_volumes: true`. |
| `HTTPS is on but mkcert is missing` | Ask the user to run `homenv setup --https`, which downloads it. Do not install or trust anything yourself. |
| `service memory limits add up to X, over the budget of Y for 'ENV'` | Lower the limits under `config:` in `homenv.yaml`, or, with the user's agreement, raise `memory` or `BUDGET_MEMORY` in that environment's `config:` section. |
| `service CPU limits add up to X, over the budget of Y for 'ENV'` | Lower the services' `cpus`, or, with the user's agreement, raise `cpus` in `homenv.yaml` or `BUDGET_CPUS` in that environment's `config:` section. |
| Port is not the one expected | Another environment or program held it, so homenv moved to the next free one. Read `homenv url`. To pin one, write it as the third part of the route. |
| Vite or Angular says the host is not allowed | The dev server checks the Host header. Allow `.localhost` (or the custom domain) in its config; the templates read `ALLOWED_HOST`. |
| Database will not start after an image upgrade | Data on disk is from another major version. Ask the user before touching `.homenv/data`. |
| Host name does not resolve from a script on the host | Not every program resolves `*.localhost`. Run the script in a container with `homenv run`, or use a custom domain. |
| Changes not visible in prod | Prod runs `main`. Commit, then `homenv promote dev prod` (ask first), or merge by hand and `homenv up prod`. |
| `is built from the 'staging' branch, which does not have compose.staging.yaml yet` | The environment was added but its files are not on its branch. Run `homenv env add` with `--commit` next time; now commit `compose.staging.yaml` and `homenv.yaml`, run `homenv promote dev staging`, or use `--working-tree`. |
| Changes not visible in an added environment | It runs its branch (`homenv env list` shows which). Run `homenv promote dev ENV`, or merge into that branch and `homenv up ENV`. |
| `no service of 'prod' is built from a Dockerfile` from `homenv package` | Every service uses a public image, so there is nothing to build. Packaging needs a service with `build:`. |
| `only the images built here are in the file` from `package --save --platform` | This Docker cannot save the pulled images for that platform. The bundle works; the server pulls those images itself, so it needs registry access. |
| Packaged app on the server has no variables | The bundle's `app.env` lists names only. The user fills in the values on the server. Compose settings go in the bundle's `.env`, and so do the add-on passwords, which are required there. |
| Packaged image fails with `exec format error` | It was built for another processor. Rebuild with `--platform linux/amd64` (or `arm64`). |
| Push refused: `denied` or `unauthorized` | The user is not signed in to the registry or does not own that name. They run `docker login`; never handle their password. |
| `--expire takes a time such as 30m, 8h or 2d (0 = never)` | The value of `--expire` is not a time. Use `30m`, `8h`, `2d` or plain seconds. |
| `ngrok needs your own token` | The user sets `NGROK_AUTHTOKEN` or runs `ngrok config add-authtoken`. Or use the default: `homenv publish --via cloudflare`. |
| `the tunnel stopped before giving a link` | No internet, a blocked outbound connection, or an invalid ngrok token. |

Useful inspection commands: `homenv status --json`, `homenv logs ENV SERVICE --tail 200`,
`homenv env list --json`, `homenv list --json`, `homenv url --json`, `homenv publish list`,
`homenv snapshot list`, `homenv proxy logs`, `homenv doctor`.

Retiring a project: `homenv destroy` (ask first), then delete the folder. `destroy` keeps
`.homenv/snapshots` and `.homenv/backups`; they go with the folder. Shared base images remain on
the machine until the user prunes them with `docker image prune`.
| `these settings are not approved` / `needs approval:` in `validate` | A compose file asks for something that reaches outside the project (a mount outside the folder, `privileged`, the Docker socket, ...). Only the user approves, with `homenv trust` in their terminal. Do not remove safeguards or rewrite the setting to avoid the question; say what the setting is and ask whether it is wanted. |
| `These compose settings are never started by homenv` | A mount of the home folder, of key folders (`~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg`), of the certificate authority's key, a `provider:` service, or a `homenv-` network. There is no approval for these. Remove the setting. |
| `Read-only file system` when a container writes to `.git`, `.claude` or `.homenv` | Intended: code in a container cannot plant git hooks or change agent permissions. Run git on the host. If a tool in the container must write to `.git`, the user can set `protect_repo: false` in `homenv.yaml`. |
| `--out must be a file inside the project folder` / `already exists` from `db dump` | A dump is written only to a new file inside the project. Pick another name, or use the plain `homenv db dump ENV`, which writes to `.homenv/backups/`. |
| `'-v' is not accepted here` from `run` or `exec` | Only `-T`, `-e NAME=VALUE` and `-w DIR` may come before the service name. Mounts, users and privileges are set in the compose files, where `validate` sees them. |
| `the name 'X' is already used by the project in /other/folder` | Two folders have the same `project:` name and the other one has containers. Change `project:` in one of them, or destroy the other's environments from its own folder. |
| `403 Forbidden` from the proxy inside a container | The shared proxy answers the machine's own browser only. From a container, call the other service by its service name (`http://api:4000`); projects share no network, by design. |
| `a link ... is refused` / `must not be a symbolic link` | homenv does not read or write through symbolic links among its own files (`.homenv/`, `compose.d/`, `homenv.yaml`, `.env*`, compose files). Replace the link with a real file or folder. |
