# Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `cannot reach the Docker daemon` | Docker Desktop is not running. Ask the user to start it. |
| `no homenv project here` | No `homenv.yaml` above the current folder. `cd` into the project, or scaffold. |
| `'prod' is built from 'main', which does not exist` | Nothing committed to `main`. Commit, or use `--working-tree`. |
| Proxy fails to start, port in use | Something else holds port 80. Ask the user about `homenv setup --http-port 8080`. |
| Browser shows `404 page not found` | The proxy has no route: service not under `routes`, container not running, or wrong hostname. Check `homenv status --json`. |
| Browser shows `Bad Gateway` | The container is up but nothing listens on the routed port, or it listens on `127.0.0.1`. Check `homenv logs`. Dev servers can take a while on first start while dependencies install. |
| Service killed, exit code 137 | It hit `mem_limit`. Raise the cap under `config:` in `homenv.yaml`. |
| `homenv up` warns `these services are not running properly: worker(stopped,exit-1) db(unhealthy)` | After the routed services answered, `up` checked every service. One exited with an error or its health check fails. `up` did not print `Ready.`, did not seed, and still exited 0. Read `homenv logs ENV SERVICE --tail 200` for each named service, fix the cause, run `homenv up ENV` again. Exit code 137 means memory. A service that exits with code 0 (a one-off job) is not reported. |
| `'app' stopped while starting` | A routed service crashed during the wait; `up` exits non-zero. Read `homenv logs ENV app`. |
| `homenv up` warns `no answer yet from: app` | The app is still starting or crashed. Read `homenv logs dev app`; raise the wait with `--timeout 600` for a first start. |
| `sets X, which looks like a secret` | `homenv.yaml` holds settings only. Move that value to `.env.local`. The check looks at the name (`PASSWORD`, `SECRET`, `TOKEN`, `API_KEY`, `PRIVATE_KEY`, `ACCESS_KEY`, `CREDENTIAL`) and at the value (prefixes such as `sk_live_`, `ghp_`, `github_pat_`, `glpat-`, `xoxb-`, `AKIA`, `AIza`, `-----BEGIN `, or a JWT). If it is a false alarm on a harmless setting, rename the setting or, for a `.env` file, git-ignore the file. It is a heuristic: a pass does not prove there is no secret. |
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
| Packaged app on the server has no variables | The bundle's `app.env` lists names only. The user fills in the values on the server. Compose settings and add-on passwords go in the bundle's `.env`. |
| Packaged image fails with `exec format error` | It was built for another processor. Rebuild with `--platform linux/amd64` (or `arm64`). |
| Push refused: `denied` or `unauthorized` | The user is not signed in to the registry or does not own that name. They run `docker login`; never handle their password. |
| `ngrok needs your own token` | The user sets `NGROK_AUTHTOKEN` or runs `ngrok config add-authtoken`. Or use the default: `homenv publish --via cloudflare`. |
| `the tunnel stopped before giving a link` | No internet, a blocked outbound connection, or an invalid ngrok token. |

Useful inspection commands: `homenv status --json`, `homenv logs ENV SERVICE --tail 200`,
`homenv env list --json`, `homenv list --json`, `homenv url --json`, `homenv publish list`,
`homenv snapshot list`, `homenv proxy logs`, `homenv doctor`.

Retiring a project: `homenv destroy` (ask first), then delete the folder. `destroy` keeps
`.homenv/snapshots` and `.homenv/backups`; they go with the folder. Shared base images remain on
the machine until the user prunes them with `docker image prune`.
