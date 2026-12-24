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
| `homenv up` warns `no answer yet from: app` | The app is still starting or crashed. Read `homenv logs dev app`; raise the wait with `--timeout 600` for a first start. |
| `sets X, which looks like a secret` | `homenv.yaml` holds settings only. Move that value to `.env.local`. |
| Dev server does not see file changes | File events can be missed on bind mounts. Enable the framework's polling watcher (for Next.js set `WATCHPACK_POLLING=true` in `compose.dev.yaml`). |
| Browser warns the certificate is not trusted | HTTPS is on but the local authority is not trusted. The user runs `homenv setup --https` (or `mkcert -install`) once, then restarts the browser. |
| Rust or Go change not picked up | Go templates rebuild automatically (`air`). Rust has no reloader: `homenv restart dev`. |
| `validate` reports a named volume | Replace it with a `${HOMENV_DATA}/...` bind mount, or, if the user wants named volumes, set `named_volumes: true`. |
| `HTTPS is on but mkcert is missing` | Ask the user to run `homenv setup --https`, which downloads it. Do not install or trust anything yourself. |
| `uses the old .homenv/config layout` | Run `homenv migrate` in that folder, review `homenv.yaml`, delete the old files. |
| `over the project budget` | The service limits add up to more than `memory`. Lower the limits under `config:` in `homenv.yaml`, or raise `memory` in `homenv.yaml` with the user's agreement. |
| Port is not the one expected | Another environment or program held it, so homenv moved to the next free one. Read `homenv url`. To pin one, write it as the third part of the route. |
| Vite or Angular says the host is not allowed | The dev server checks the Host header. Allow `.localhost` (or the custom domain) in its config; the templates read `ALLOWED_HOST`. |
| Database will not start after an image upgrade | Data on disk is from another major version. Ask the user before touching `.homenv/data`. |
| Host name does not resolve from a script on the host | Not every program resolves `*.localhost`. Run the script in a container with `homenv run`, or use a custom domain. |
| Changes not visible in prod | Prod runs `main`. Merge, then `homenv up prod`. |

Useful inspection commands: `homenv status --json`, `homenv logs ENV SERVICE`, `homenv list`,
`homenv proxy logs`, `homenv doctor`.

Retiring a project: `homenv destroy` (ask first), then delete the folder. Shared base images
remain on the machine until the user prunes them with `docker image prune`.
