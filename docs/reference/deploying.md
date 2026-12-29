---
title: Deploying in detail
parent: Reference
nav_order: 10
---

# Deploying in detail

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
| A server or VPS with Docker | Copy the bundle, set the required values in `.env`, fill in `app.env`, `docker compose up -d` |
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

Set the values under `REQUIRED` in `.env` (see below), then:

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
| `.env` | Docker Compose, to fill the `${NAME}` places in `compose.yaml`. Nothing in it is passed into a container | Every name under `REQUIRED` (passwords and keys), then public addresses, ports and sizes |
| `app.env` | Your app. It is passed into your own services, not into added ones such as the database | The variables your app reads |

A project with `links:` gets no address of the linked projects in a bundle: `app.env` lists
the `HOMENV_LINK_*` names as lines to fill in with the addresses those systems have on the
server, and `README.txt` says so.

`app.env` lists the **names** of the variables found in your `.env` files, without values, so
you can see what the host needs:

```bash
# Variables your app reads. This file is passed into the containers of your own services.
# The values on your machine were NOT copied: fill in the ones this server needs.

# STRIPE_SECRET_KEY=
# SESSION_SECRET=
```

`.env` holds the settings from `config:` in `homenv.yaml`, the `HOMENV_*` values, the required
passwords and keys, and a commented list of the other names `compose.yaml` uses:

```bash
# REQUIRED: passwords and keys of the services. They have no default here, and
# 'docker compose up' refuses to start until each one is set. Use long random values.
POSTGRES_PASSWORD=

# Other names compose.yaml uses. Each has a working default; set the ones you want to change.
# POSTGRES_DB=
# POSTGRES_USER=
```

### Passwords have no default in a bundle

On your machine an added database starts with the password `localdev`, which is fine where no
port is published. A server is different, so the bundle carries no default for any name that
looks like a password or key: one that contains `PASSWORD`, `PASSWD`, `SECRET`, `TOKEN`,
`CREDENTIAL`, `APIKEY` or `JWT`, has `KEY` at its end or before an underscore, or ends in
`_PASS`, `_PWD`, `_SALT` or `_DSN`. Until
you set each one, Compose refuses to start and names what is missing:

```text
set POSTGRES_PASSWORD in .env
```

Make a long random value for each, for example:

```bash
openssl rand -base64 32
```

A database keeps the password it was first started with. Set the passwords before the first
`docker compose up`.

### Keep the files private

homenv writes `.env` and `app.env` with mode 600, readable by their owner only. Copying a
folder to a server can change that, and `app.env` will hold your app's secrets once you fill it
in. On the server:

```bash
chmod 600 .env app.env
```

### `.env` files stay out of the image

`homenv package` refuses to build while a `.dockerignore` lets a `.env` file into an image. It
checks every `.env` and `.env.*` file in each build folder, sub-folders included, against the
whole `.dockerignore`, `!` lines included. The lines to have:

```text
.env
.env.*
!.env.example
**/.env
**/.env.*
```

A project made before the `**/` lines existed needs them added. See
[`homenv package`](../commands/package.md).

### Admin pages stay on the server

Only your own routed services are published on the server's network. The routed pages of added
services are bound to `127.0.0.1` on the server:

| Page | Default port |
|---|---|
| Adminer | 8080 |
| Mailpit inbox | 8025 |
| RabbitMQ management | 15672 |
| Meilisearch | 7700 |

They are not reachable from the internet. Open one through an SSH tunnel from your own machine,
then browse to `http://localhost:8080`:

```bash
ssh -L 8080:127.0.0.1:8080 you@server
```

Leave it that way. A database console open to the internet is a common way in.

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

## Before you put a bundle on a server

| Step | Why |
|---|---|
| Set every name under `REQUIRED` in `.env` to a long random value | The bundle does not start without them |
| `chmod 600 .env app.env` | They hold passwords and keys |
| Put HTTPS in front: a reverse proxy with a certificate | The bundle serves plain HTTP on its ports |
| Keep the pages of added services on `127.0.0.1` | Reach them through an SSH tunnel |
| Open only the ports you need in the server's firewall | Your routed services listen on every interface of the server |
| Update the images: package again and pull, or `docker compose pull` for public images | Old images keep their known flaws |
| Back up `./data` | homenv does not do it on the server |

Every service in the bundle runs with `no-new-privileges`. The containers still run as the user
their image names, which is often root. Running as another user is set in your Dockerfile
(`USER`). See [Security](security-model.md).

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

[← Add-on settings](add-ons.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Publishing in detail →](publishing.md)
