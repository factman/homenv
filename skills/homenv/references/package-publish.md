# Packaging and publishing

Two different things:

| | `homenv package` | `homenv publish` |
|---|---|---|
| Result | Docker images and a bundle that run on another machine | A temporary public address for a service running on this machine |
| Lasts | Until deleted | Until interrupted, or with `--detach` until closed |
| Leaves the machine | Only with `--push` | Yes, at once: the service is on the internet |

homenv has no command that deploys. `homenv package` builds and bundles, and getting the result
onto a server is the user's step. If a user or an old note says "deploy", this is the command
they mean.

## homenv package

```text
homenv package [ENV] [--tag TAG] [--registry NAME] [--push] [--platform P] [--save]
               [--working-tree | --from REF]
```

`ENV` defaults to `prod`. Any environment works.

| Flag | Meaning | Default |
|---|---|---|
| `--tag` | Image tag | `latest` for prod, the environment name otherwise |
| `--registry` | Prefix of the image name: `docker.io/user`, `ghcr.io/user`, `host:5000/team` | `registry:` in `homenv.yaml`, else none |
| `--push` | Push after building. Needs a registry. Uploads: ask the user first | off |
| `--platform` | `linux/amd64`, `linux/arm64`, or both with a comma (both needs `--push`) | this machine's |
| `--save` | Also write `images.tar.gz` into the bundle, with every image the bundle needs | off |
| `--working-tree` | Build from files on disk instead of the environment's branch | off |
| `--from REF` | Build from another branch, tag or commit | the environment's branch |

What it produces:

- **Images**, one per service that has a `build:`. One such service: `[registry/]<project>:<tag>`.
  Several: `[registry/]<project>-<service>:<tag>`. Services that use a public image (a database)
  are not rebuilt.
- **`.homenv/package/<env>/`**, the bundle:

| File | Read by | Content |
|---|---|---|
| `compose.yaml` | Docker Compose | The services with `image:` instead of `build:`, `ports:` for routed services, `restart: unless-stopped`, data under `./data`. `${NAME}` references are kept |
| `.env` | Docker Compose only, to fill `${NAME}` in `compose.yaml`. Nothing in it is passed into a container | The `config:` settings from `homenv.yaml`; `HOMENV_DATA=./data`, `HOMENV_ENV`, `HOMENV_PROJECT`, `HOMENV_NAME`, `HOMENV_DOMAIN`, `HOMENV_HOST`, `HOMENV_ROOT`; per routed service `HOMENV_PORT_<SVC>`, `HOMENV_URL_<SVC>`, `HOMENV_ORIGINS_<SVC>`; then a commented list of the other names `compose.yaml` uses (for example `# POSTGRES_PASSWORD=`), each of which has a working default |
| `app.env` | The app. Passed with `env_file` into the project's own services only, not into add-on services | The variable names found in the project's dotenv files, commented out, with no values |
| `README.txt` | People | The images and the steps to run them |
| `images.tar.gz` | `docker load` | Only with `--save`: every image the bundle needs |

The project's own services also get `HOMENV_ENV`, `HOMENV_PROJECT` and `HOMENV_URL_<SVC>` under
`environment:` in the bundle's `compose.yaml`.

Facts to rely on:

- A branch environment is built from the committed branch. Uncommitted changes are not in the
  image unless `--working-tree` is passed.
- Values from `.env` files are never copied into an image or the bundle. `app.env` has names
  only; the user fills it in on the server. Do not fill it with values from the local `.env`
  files yourself.
- The default passwords of add-on services are for local use. Tell the user to set real ones in
  the bundle's `.env` on the server.
- `--save` includes pulled images such as `postgres`, so a server with no registry access can
  run the bundle after `gunzip -c images.tar.gz | docker load`. Exception: with `--platform`, if
  this Docker cannot save the pulled images for that platform, only the built images are saved
  and a `warning:` says the server pulls the rest itself. Relay that warning.
- An environment that mounts the source (dev) gets the source copied into the image, so the
  image is self-contained. It still starts the dev command. This works for one platform only.
- On Apple silicon the image is `arm64`. For ordinary servers pass `--platform linux/amd64`.
- It fails with a clear message if no service has a `build:`.
- The build uses the Compose project name `<project>-package-<env>`, so a running environment is
  not disturbed.
- homenv never signs in to a registry. If a push is refused, tell the user to run `docker login`
  themselves. Never ask for or handle their registry password.
- `homenv destroy` removes `.homenv/package` and the images `homenv package` made.

Typical requests:

| User says | Run |
|---|---|
| "Build an image of the app" | `homenv package` |
| "Build what I have now, uncommitted" | `homenv package prod --working-tree` |
| "Make an image for a Linux server" | `homenv package prod --platform linux/amd64` |
| "Give me a file I can copy to the server" | `homenv package prod --platform linux/amd64 --save` |
| "Push version 1.2 to Docker Hub as user" (after confirming) | `homenv package prod --registry docker.io/user --tag 1.2 --platform linux/amd64 --push` |
| "Deploy it" | homenv does not deploy. Run `homenv package`, then explain the two ways on: push to a registry (ask first), or copy the bundle |

Running the result elsewhere: one image, `docker run -p 3000:3000 <image>`; the bundle, copy the
folder, load `images.tar.gz` if there is one, edit `.env` (addresses, ports, passwords of added
services) and `app.env` (the app's variables), `docker compose up -d`.

## homenv publish

```text
homenv publish [ENV] [SERVICE] [--detach] [--via cloudflare|ngrok] [--domain NAME] [--keep-host]
homenv publish list
homenv publish stop [ENV] [SERVICE] [--all]
```

Open a link only when the user asks for a public link. The environment must be running.
`SERVICE` must be under `routes`; the main service is the default.

| Form | Behaviour | Safe without asking |
|---|---|---|
| `homenv publish [ENV] [SERVICE]` | Prints the link, then blocks until interrupted. An agent should not use this form | no |
| `homenv publish [ENV] [SERVICE] --detach` (`-d`) | Starts the tunnel, prints the link on stdout, returns. The tunnel keeps running in the background | no |
| `homenv publish list` | Table of everything published on this machine: `ENVIRONMENT`, `SERVICE`, `VIA`, `SINCE`, `PUBLIC LINK`. Prints `Nothing is published.` when empty | yes |
| `homenv publish stop` | Closes every link of the current project | yes |
| `homenv publish stop ENV [SERVICE]` | Closes the links of that environment, or of that one service | yes |
| `homenv publish stop --all` (or `--global`) | Closes every link on the machine, from any folder. Other projects are affected: say so | yes, when the user wants everything closed |

How an agent publishes, once asked:

```bash
homenv publish dev api --detach     # the link is the only line on stdout
homenv publish list                 # confirm; read the link again later
homenv publish stop dev api         # when the user is done
```

Tell the user the link is public and stays open until closed. Do not leave a link open unasked:
close it when the task that needed it is over, and check `homenv publish list` before finishing.

Links are also closed automatically when their environment stops or goes away: `homenv stop`,
`homenv down`, `homenv env remove`, `homenv destroy` and `homenv prune` print
`Closed the public link(s) of NAME.` `homenv stop --global` and `down --global` close all of them.
After `homenv stop` and `homenv up`, publish again: the link is gone and a new random one is issued.

| Provider | Needs | Address |
|---|---|---|
| `cloudflare` (default) | Nothing | Random `https://<words>.trycloudflare.com`, new each run |
| `ngrok` | The user's ngrok authtoken | Random, or fixed with `--domain NAME` |

`--domain` works with ngrok only. The ngrok token is looked for in `NGROK_AUTHTOKEN`, then in
ngrok's own settings file (written by `ngrok config add-authtoken`), then in the project's `.env`
files. If it is missing, the command says so: relay that to the user. Never ask them to paste the
token into the chat; they set it themselves. `publish_via: ngrok` in `homenv.yaml` makes ngrok
the project's default; `HOMENV_PUBLISH_VIA` does it for the machine.

The ngrok flags homenv uses (`--url`, `--log stdout`, `--log-format logfmt`, `--host-header`)
were checked against the current ngrok image. A run with a real ngrok account is still untested,
so if ngrok fails in an unexpected way, show the user the message and fall back to cloudflare.

By default the app sees the host `localhost`, because dev servers reject unknown hosts.
`--keep-host` passes the public host through, for apps that build links from it.

For webhooks: publish the service that receives them (`homenv publish dev api --detach`), and
give the provider `<public address>/<webhook path>`. With a random address this must be repeated
after each restart; a fixed ngrok domain avoids that.

How it is built, for debugging: one container per link, named
`homenv-publish-<project>-<env>-<service>`, on the environment's network, with a 128 MB limit and
the labels `homenv.publish` (the Compose project name, `<project>-<env>`),
`homenv.publish.project`, `homenv.publish.service` and `homenv.publish.via`. `publish list` and
`publish stop` work from those labels. Publishing the same service again replaces its tunnel. If
no link is issued within 40 seconds the tunnel is removed and the command fails.
