---
title: homenv deploy
parent: Commands
nav_order: 27.5
---

# homenv deploy

Build an environment into Docker images that run on any Docker host, with or without a registry.

## Synopsis

```text
homenv deploy [ENV] [--tag TAG] [--registry NAME] [--push] [--platform P] [--save]
              [--working-tree | --from REF]
```

## Description

Compiles an environment into self-contained images: your code, its dependencies and the command
that starts it are all inside. The images need neither homenv nor your project folder to run.

Each run produces two things:

| Result | What it is |
|---|---|
| Images | One per service that has a Dockerfile. A project with one such service gives `<project>:<tag>`; with several, `<project>-<service>:<tag>` |
| A bundle | `.homenv/deploy/<env>/`: a plain `compose.yaml`, a `.env` to fill in, and a `README.txt`. Copy it to a server and run `docker compose up -d` |

`ENV` defaults to `prod`. Any environment can be deployed, `dev` included.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | The environment to build. Defaults to `prod` |
| `--tag TAG` | The image tag. Defaults to `latest` for prod and to the environment name for others |
| `--registry NAME` | Where the images belong: `docker.io/yourname` (Docker Hub), `ghcr.io/yourname`, `registry.example.com/team`. Becomes part of the image name. Defaults to `registry` in `homenv.yaml` |
| `--push` | Push the images to the registry after building |
| `--platform P` | The processor the images are for: `linux/amd64`, `linux/arm64`, or both separated by a comma. Defaults to this machine's |
| `--save` | Also write the images to `images.tar.gz` in the bundle, to move them without a registry |
| `--working-tree` | Build from your current files instead of the environment's branch |
| `--from REF` | Build from another branch, tag or commit |

## Examples

Build prod from the `main` branch:

```bash
homenv deploy
```

Build a version and push it to Docker Hub:

```bash
docker login
```

```bash
homenv deploy prod --registry docker.io/yourname --tag 1.4.0 --push
```

Build for an ordinary cloud server from an Apple silicon Mac:

```bash
homenv deploy prod --platform linux/amd64 --registry ghcr.io/yourname --push
```

Build for both processor types at once (needs `--push`):

```bash
homenv deploy prod --platform linux/amd64,linux/arm64 --registry docker.io/yourname --push
```

No registry: carry the images in a file.

```bash
homenv deploy prod --save
```

Build the dev environment as an image:

```bash
homenv deploy dev
```

## Running the result

A single-service project is one image, and one command runs it anywhere:

```bash
docker run -p 3000:3000 yourname/myapp:1.4.0
```

A project with more services (an app and a database, say) uses the bundle:

1. Copy `.homenv/deploy/prod/` to the server.
2. If you used `--save`, load the images: `gunzip -c images.tar.gz | docker load`. If you
   pushed, they are pulled on the first start.
3. Edit `.env`: set the public addresses and fill in your app's variables.
4. Run `docker compose up -d`.

Data is written to `./data` beside the compose file.

## How it works

1. **Source.** For an environment tied to a branch, homenv exports that branch's committed files
   to `.homenv/build/<env>/src` and builds from there, as [`homenv up`](up.md) does. Uncommitted
   work is left out unless you pass `--working-tree`.
2. **Check.** The compose files are validated against the [rules](../configuration/rules.md).
3. **Build.** homenv writes a small override that names each built service's image
   (`<registry>/<project>[-<service>]:<tag>`), sets the platforms, and adds labels: the project,
   the environment and the commit. It then runs `docker compose build`. The build uses a
   separate Compose project name, `<project>-deploy-<env>`, so a running environment is not
   disturbed.
4. **Source that is mounted, not built in.** In `dev`, most templates mount your project folder
   into the container instead of copying it into the image. An image like that would be empty
   on a server. So for each built service that mounts the project folder, homenv adds one more
   layer that copies the folder to the mount point (`COPY . /app`). Your `.dockerignore`
   applies. The image then starts the same dev command with the code inside it.
5. **Push.** With `--push`, each image is pushed with `docker push`. For several platforms the
   build and push happen in one step, because a multi-platform image cannot be kept locally.
6. **Bundle.** homenv merges your compose files into one `compose.yaml` and changes only what a
   server needs:

   | Change | Why |
   |---|---|
   | `build:` is replaced by `image:` | The server pulls or loads the image; it has no source |
   | Mounts of the project folder are removed | The code is in the image |
   | Routed services get `ports:` (`${HOMENV_PORT_APP:-3000}:3000`) | There is no homenv proxy on the server |
   | `restart: unless-stopped` on every service | Services come back after a reboot |
   | Data folders become `./data/...` | `HOMENV_DATA=./data` in the bundle's `.env` |

   `${NAME}` references are kept as they are, so the server's `.env` decides the values.
7. **Settings.** The bundle's `.env` holds the environment's `config:` settings from
   `homenv.yaml`, the `HOMENV_*` values, and the *names* of the variables found in your `.env`
   files, commented out. **Values from your `.env` files are never copied**, so no secret from
   your machine ends up in the bundle or in an image.

## Notes

- **One image or several.** An image holds one service. A project with a database gets an image
  for your app and uses the database's public image; the bundle's `compose.yaml` ties them
  together. That is how Docker is meant to be used, and it lets you swap the database for a
  managed one by changing one variable.
- **Variables are not baked in.** Give them to the container when it runs: the bundle's `.env`,
  `docker run -e`, or your host's settings page. The exception is front-end variables that a
  build fixes (`VITE_*`, `NEXT_PUBLIC_*`): pass those as build arguments, see
  [Settings and variables](../configuration/environment-variables.md).
- **Processor type.** A Mac with Apple silicon builds `arm64` images. Most cloud servers are
  `amd64`, so pass `--platform linux/amd64` for them. homenv reminds you.
- **Dev images** start the dev server, with live reload and development dependencies. Use them
  for previews and debugging, not for real traffic.
- **Signing in.** homenv never handles registry passwords. Run `docker login` yourself first.
- Files that a compose file mounts from the project by a relative path, such as a config file,
  are not part of the bundle. Copy them next to `compose.yaml` on the server.
- [`homenv destroy`](destroy.md) removes the images and the bundle.

## See also

- [Deploying](../guides/deploying.md)
- [homenv build](build.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv db](db.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv validate →](validate.md)
