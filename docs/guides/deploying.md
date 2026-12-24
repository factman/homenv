---
title: Deploying
parent: Guides
nav_order: 9.3
---

# Deploying

homenv is a local tool. It does not run your servers. What it does is hand you a finished
product: images that contain your app and run on anything that runs Docker.

```bash
homenv deploy
```

## What comes out

| | |
|---|---|
| Images | One per service that has a Dockerfile, named `<project>:<tag>` or `<project>-<service>:<tag>` |
| A bundle | `.homenv/deploy/<env>/` with `compose.yaml`, `.env` and `README.txt` |

The image is the part that travels. The bundle is the instruction sheet for hosts that run
Docker Compose.

## Three ways to get the images to a host

| Way | Command | Use it when |
|---|---|---|
| A registry | `homenv deploy --registry docker.io/yourname --push` | The normal case. Docker Hub, GitHub's registry, or your cloud's |
| A file | `homenv deploy --save` | No registry, an offline machine, or a one-off hand-over |
| Build on the host | Clone the repository there and build | You would rather not move images at all |

### Docker Hub

1. Create the repository on hub.docker.com, or let the first push create it.
2. Sign in once: `docker login`.
3. Push:

```bash
homenv deploy prod --registry docker.io/yourname --tag 1.0.0 --push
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
| A server or VPS with Docker | Copy the bundle, edit `.env`, `docker compose up -d` |
| A platform that runs containers (Render, Fly.io, Railway, Cloud Run, Azure Container Apps, AWS App Runner) | Point it at the pushed image and set the variables in its dashboard |
| Kubernetes | Use the image name in your manifests |
| Another developer's machine | `docker run -p 3000:3000 yourname/myapp:1.0.0` |

## Which environment

| Deploy | You get |
|---|---|
| `prod` (default) | The production build: small, no development tools. Use this for real traffic |
| `dev` | The dev server with live reload and development dependencies, with your code copied in. Use it for previews and debugging |
| Any other, such as `staging` | Whatever its compose file builds |

## Settings and secrets on the host

Nothing secret leaves your machine. The bundle's `.env` lists the **names** of the variables
your app uses, without values, so you can see what the host needs:

```bash
# Variables your app reads. The values on your machine were NOT copied: fill in the ones
# this server needs.
# STRIPE_SECRET_KEY=
# DATABASE_URL=
```

The addresses in that file start as `http://localhost:<port>`. Change `HOMENV_URL_<SERVICE>`
and `HOMENV_ORIGINS_<SERVICE>` to the public ones.

## The processor question

An Apple silicon Mac builds `arm64` images; most servers are `amd64`. An image for the wrong
one fails to start with `exec format error`.

```bash
homenv deploy prod --platform linux/amd64 --registry docker.io/yourname --push
```

Building for another processor is slower, because it is emulated.

## What is left to you

homenv stops at the image. HTTPS, a public domain, backups and updates on the server are the
host's side. On a plain server, put a reverse proxy such as Caddy or Traefik in front for HTTPS.

## Versions

Tag what you ship, and let the image tag follow the git tag:

```bash
git tag v1.4.0
```

```bash
homenv deploy prod --from v1.4.0 --tag 1.4.0 --registry docker.io/yourname --push
```

Each image carries the commit it was built from as the label `org.opencontainers.image.revision`.

See [`homenv deploy`](../commands/deploy.md) for every option and for how the build works.

---

[← Adding services](add-ons.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Publishing options →](publishing.md)
