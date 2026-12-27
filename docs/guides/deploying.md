---
title: Deploying
parent: Guides
nav_order: 9.3
---

# Deploying

homenv does not deploy. It packages: [`homenv package`](../commands/package.md) builds images
that run on anything that runs Docker, and a bundle for hosts that run Docker Compose.

## In short

| | |
|---|---|
| Images | One per service that has a Dockerfile, named `<project>:<tag>` or `<project>-<service>:<tag>` |
| A bundle | `.homenv/package/<env>/` with `compose.yaml`, `.env`, `app.env` and `README.txt` |
| Default environment | `prod`: the production build |

## Get the images to a host

| Way | Command |
|---|---|
| A registry | `homenv package --registry docker.io/yourname --push` |
| A file, no registry | `homenv package --save` |
| Build on the host | Clone the repository there and build |

```bash
homenv package prod --registry docker.io/yourname --tag 1.0.0 --push
```

An Apple silicon Mac builds `arm64` images. Most servers are `amd64`: add
`--platform linux/amd64`.

## Run them

| Host | What to do |
|---|---|
| A server or VPS with Docker | Copy the bundle, set the required values in `.env`, fill in `app.env`, `docker compose up -d` |
| A container platform (Render, Fly.io, Cloud Run and the like) | Point it at the pushed image and set the variables in its dashboard |
| Kubernetes | Use the image name in your manifests |

## Settings on the host

| File | Read by | Fill in |
|---|---|---|
| `.env` | Docker Compose | Every name under `REQUIRED` (passwords and keys), then public addresses, ports and sizes |
| `app.env` | Your app | The variables your app reads. Only the names are listed |

## Good to know

- Nothing secret leaves your machine. The values of your `.env` files are not copied.
- Passwords and keys have no default in a bundle. Compose refuses to start until each is set.
  Set them before the first `docker compose up`.
- On the server, run `chmod 600 .env app.env`.
- The bundle serves plain HTTP. Put a reverse proxy with a certificate in front, and open only
  the ports you need.
- Pages of added services (Adminer, Mailpit and the like) stay on `127.0.0.1` on the server.
  Reach them through an SSH tunnel.

## More detail

- [Deploying in detail](../reference/deploying.md): registries, a server with no registry,
  the settings files, the checklist before a server, versions.
- [`homenv package`](../commands/package.md) and [Security](security.md).
- For a temporary public link, see [Publishing options](publishing.md).

---

[← Adding services](add-ons.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Publishing options →](publishing.md)
