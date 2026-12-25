---
title: Deploying
parent: Guides
nav_order: 9.3
---

# Deploying

homenv is a local tool. It does not run your servers, and it does not deploy. What it does is
package: [`homenv package`](../commands/package.md) hands you a finished product, images that
contain your app and run on anything that runs Docker. Getting them onto a host is a push or a
copy, described here.

```bash
homenv package
```

## What comes out

| | |
|---|---|
| Images | One per service that has a Dockerfile, named `<project>:<tag>` or `<project>-<service>:<tag>` |
| A bundle | `.homenv/package/<env>/` with `compose.yaml`, `.env`, `app.env` and `README.txt` |

The image is the part that travels. The bundle is the instruction sheet for hosts that run
Docker Compose.

## Three ways to get the images to a host

| Way | Command | Use it when |
|---|---|---|
| A registry | `homenv package --registry docker.io/yourname --push` | The normal case. Docker Hub, GitHub's registry, or your cloud's |
| A file | `homenv package --save` | No registry, an offline machine, or a one-off hand-over. `images.tar.gz` holds every image the bundle needs, pulled ones such as the database included |
| Build on the host | Clone the repository there and build | You would rather not move images at all |

### Docker Hub

1. Create the repository on hub.docker.com, or let the first push create it.
2. Sign in once: `docker login`.
3. Push:

```bash
homenv package prod --registry docker.io/yourname --tag 1.0.0 --push
```

Set the registry once in `homenv.yaml` to leave the flag out:

```yaml
registry: docker.io/yourname
```

### Other registries

The same command with another name: `ghcr.io/yourname` (GitHub), `registry.gitlab.com/group/project`,
`<account>.dkr.ecr.<region>.amazonaws.com` (AWS), `<region>-docker.pkg.dev/<project>/<repo>`
(Google Cloud). Sign in the way that registry documents, then push.

## Where the images can run

| Host | What to do |
|---|---|
| A server or VPS with Docker | Copy the bundle, edit `.env` and `app.env`, `docker compose up -d` |
| A platform that runs containers (Render, Fly.io, Railway, Cloud Run, Azure Container Apps, AWS App Runner) | Point it at the pushed image and set the variables in its dashboard |
| Kubernetes | Use the image name in your manifests |
| Another developer's machine | `docker run -p 3000:3000 yourname/myapp:1.0.0` |

### A server with no registry access

```bash
homenv package prod --save --platform linux/amd64
```

Copy `.homenv/package/prod/` to the server, then:

```bash
gunzip -c images.tar.gz | docker load
```

```bash
docker compose up -d
```

With `--platform`, some Docker setups cannot save a pulled image for another processor type.
homenv then saves only the images it built and warns you; the server pulls the others itself.

## Which environment

| Package | You get |
|---|---|
| `prod` (default) | The production build: small, no development tools. Use this for real traffic |
| `dev` | The dev server with live reload and development dependencies, with your code copied in. Use it for previews and debugging |
| Any other, such as `staging` | Whatever its compose file builds |

## Settings and secrets on the host

Nothing secret leaves your machine. The bundle has two settings files, and each has one reader:

| File | Read by | Fill in |
|---|---|---|
| `.env` | Docker Compose, to fill the `${NAME}` places in `compose.yaml`. Nothing in it is passed into a container | Public addresses, ports, sizes, and the passwords of added services |
| `app.env` | Your app. It is passed into your own services, not into added ones such as the database | The variables your app reads |

`app.env` lists the **names** of the variables found in your `.env` files, without values, so
you can see what the host needs:

```bash
# Variables your app reads. This file is passed into the containers of your own services.
# The values on your machine were NOT copied: fill in the ones this server needs.

# STRIPE_SECRET_KEY=
# SESSION_SECRET=
```

`.env` holds the settings from `config:` in `homenv.yaml`, the `HOMENV_*` values, and a
commented list of the other names `compose.yaml` uses:

```bash
# Other names compose.yaml uses. Each has a working default; set the ones you want to
# change. Set the passwords: the defaults are for local use only.
# POSTGRES_PASSWORD=
```

The addresses in `.env` start as `http://localhost:<port>`. Change `HOMENV_URL_<SERVICE>`
and `HOMENV_ORIGINS_<SERVICE>` to the public ones.

## The processor question

An Apple silicon Mac builds `arm64` images; most servers are `amd64`. An image for the wrong
one fails to start with `exec format error`.

```bash
homenv package prod --platform linux/amd64 --registry docker.io/yourname --push
```

Building for another processor is slower, because it is emulated.

## Before you package

Package what you tested. [`homenv promote staging prod`](../commands/promote.md) brings the
code that staging runs onto prod's branch and rebuilds prod locally. Try it there, then run
`homenv package`.

## What is left to you

homenv stops at the image and the bundle. HTTPS, a public domain, backups and updates on the server are the
host's side. On a plain server, put a reverse proxy such as Caddy or Traefik in front for HTTPS.

## Versions

Tag what you ship, and let the image tag follow the git tag:

```bash
git tag v1.4.0
```

```bash
homenv package prod --from v1.4.0 --tag 1.4.0 --registry docker.io/yourname --push
```

Each image carries the commit it was built from as the label `org.opencontainers.image.revision`.

See [`homenv package`](../commands/package.md) for every option and for how the build works.

---

[← Adding services](add-ons.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Publishing options →](publishing.md)
