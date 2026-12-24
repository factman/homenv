# Deploying and publishing

Two different things:

| | `homenv deploy` | `homenv publish` |
|---|---|---|
| Result | Docker images and a bundle that run on another machine | A temporary public address for a service running on this machine |
| Lasts | Until deleted | Until the command is interrupted |
| Leaves the machine | Only with `--push` | Yes, at once: the service is on the internet |

## homenv deploy

```text
homenv deploy [ENV] [--tag TAG] [--registry NAME] [--push] [--platform P] [--save]
              [--working-tree | --from REF]
```

`ENV` defaults to `prod`. Any environment works.

| Flag | Meaning | Default |
|---|---|---|
| `--tag` | Image tag | `latest` for prod, the environment name otherwise |
| `--registry` | Prefix of the image name: `docker.io/user`, `ghcr.io/user`, `host:5000/team` | `registry:` in `homenv.yaml`, else none |
| `--push` | Push after building. Needs a registry. Uploads: ask the user first | off |
| `--platform` | `linux/amd64`, `linux/arm64`, or both with a comma (both needs `--push`) | this machine's |
| `--save` | Also write the images to `images.tar.gz` in the bundle | off |
| `--working-tree` | Build from files on disk instead of the environment's branch | off |

What it produces:

- **Images**, one per service that has a `build:`. One such service: `[registry/]<project>:<tag>`.
  Several: `[registry/]<project>-<service>:<tag>`. Services that use a public image (a database)
  are not rebuilt.
- **`.homenv/deploy/<env>/`**: `compose.yaml` (uses the images, has `ports:`, `restart:
  unless-stopped`, data under `./data`), `.env` (the `config:` settings, `HOMENV_*` values, and
  the names of the app's variables commented out with no values), `README.txt`, and
  `images.tar.gz` with `--save`.

Facts to rely on:

- A branch environment is built from the committed branch. Uncommitted changes are not in the
  image unless `--working-tree` is passed.
- Values from `.env` files are never copied into an image or the bundle.
- An environment that mounts the source (dev) gets the source copied into the image, so the
  image is self-contained. It still starts the dev command.
- On Apple silicon the image is `arm64`. For ordinary servers pass `--platform linux/amd64`.
- It fails with a clear message if no service has a `build:`.
- homenv never signs in to a registry. If a push is refused, tell the user to run `docker login`
  themselves. Never ask for or handle their registry password.
- `homenv destroy` removes these images and the bundle.

Typical requests:

| User says | Run |
|---|---|
| "Build an image of the app" | `homenv deploy` |
| "Build what I have now, uncommitted" | `homenv deploy prod --working-tree` |
| "Make an image for a Linux server" | `homenv deploy prod --platform linux/amd64` |
| "Give me a file I can copy to the server" | `homenv deploy prod --platform linux/amd64 --save` |
| "Push version 1.2 to Docker Hub as user" (after confirming) | `homenv deploy prod --registry docker.io/user --tag 1.2 --platform linux/amd64 --push` |

Running the result elsewhere: one image, `docker run -p 3000:3000 <image>`; the bundle, copy the
folder, fill in `.env`, `docker compose up -d`.

## homenv publish

```text
homenv publish [ENV] [SERVICE] [--via cloudflare|ngrok] [--domain NAME] [--keep-host]
```

Only when the user asks for a public link. The environment must be running. `SERVICE` must be
under `routes`; the main service is the default.

It runs in the foreground: it prints the address, then blocks until interrupted. Start it as a
background task, read the address from its output (the line after `Public link`), and stop that
task when the user is done. Do not leave it running unasked.

| Provider | Needs | Address |
|---|---|---|
| `cloudflare` (default) | Nothing | Random `https://<words>.trycloudflare.com`, new each run |
| `ngrok` | The user's ngrok authtoken | Random, or fixed with `--domain NAME` |

The ngrok token is looked for in `NGROK_AUTHTOKEN`, then in ngrok's own settings file (written
by `ngrok config add-authtoken`), then in the project's `.env` files. If it is missing, the
command says so: relay that to the user. Never ask them to paste the token into the chat; they
set it themselves. `publish_via: ngrok` in `homenv.yaml` makes ngrok the project's default.

By default the app sees the host `localhost`, because dev servers reject unknown hosts.
`--keep-host` passes the public host through, for apps that build links from it.

For webhooks: publish the service that receives them (`homenv publish dev api`), and give the
provider `<public address>/<webhook path>`. With a random address this must be repeated after
each restart; a fixed ngrok domain avoids that.

`homenv stop --global` ends any publish left running.
