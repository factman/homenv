---
title: Concepts
parent: Getting started
nav_order: 2
---

# Concepts

## Project

A project is any folder that contains a [`homenv.yaml`](../configuration/homenv-yaml.md). Its
services are described in ordinary Docker Compose files next to it. Commands act on the nearest
project at or above the folder you are in.

## Environment

An environment is one running copy of a project. Each `compose.<env>.yaml` file defines one:
`compose.dev.yaml` gives you `dev`, `compose.prod.yaml` gives you `prod`, and you can add more.
Every environment has its own containers, private network, addresses and data folder, named
`<project>-<env>`, for example `myapp-dev`.

The address follows one rule. Prod is the project's plain name, `myapp.localhost`. Every other
environment carries its name: `myapp-dev.localhost`, `myapp-staging.localhost`.

- **dev** runs your working tree with live reload.
- **prod** runs self-contained images built from the committed `main` branch.

See [Branches and environments](../guides/branching.md).

## Routes

A service is reachable from your machine only if it is listed under `routes`. Routed services
get a localhost port, a domain name, or both. The main service answers at the environment's
name, and every other routed service at a subdomain of it, such as `api.myapp-dev.localhost`.
Everything else, such as a database, stays on the project's private network. See
[Routing](../guides/routing.md).

## Data

Everything an environment writes goes under `.homenv/data/<env>/` inside the project folder.
Nothing is hidden elsewhere, so deleting the folder deletes the data.

## Isolation

Projects cannot see each other's containers or databases, and every service has a memory cap.
One busy project cannot starve another.

Each environment has its own network, and no network is shared between projects, unless you
put them in one group. Commands that
a project wants to run on your machine itself (`seed` and `check`) need your approval first. So
do compose settings that reach outside the project, such as a mount outside the project folder.
See [Security](../guides/security.md) for what is and is not protected.

## Groups and links

Some systems are several projects, each in its own repository. Four settings in `homenv.yaml`
connect them:

| Setting | Effect |
|---|---|
| `group: shop` | The project's addresses move under the group's name: `web.shop.localhost` for prod, `web-dev.shop.localhost` for dev. It opens no network path by itself. Needs your approval |
| `links:` | The project gets the addresses of the projects it names, as `HOMENV_LINK_<PROJECT>_URL` variables. Without a group no network path is opened. Inside a group, its containers can also call each linked project that lets it in, for example at `http://api.shop.internal:4000` |
| `allow:` | The projects of the group that may call this one. Without it, every project of the group that links to this one may |
| `private:` | A service that the projects let in can call, with no address for browsers |

A group is for separate repositories what a monorepo is for one. In a monorepo the same system
is one project with several services, and needs none of these settings. See the quick starts
[A monorepo](../quick-start/monorepo.md), [Several repositories](../quick-start/polyrepo.md)
and [Microservices](../quick-start/microservices.md).

## The shared proxy

Domain names are served by one small Traefik container shared by all projects. It starts on
demand and listens on your own machine only. It joins the network of each running environment
to reach its routed services. It has no access to Docker: it reads route files that homenv
writes in its own folder. It answers your machine only, so a request from inside a container
gets `403 Forbidden`. It stops by itself when the last routed environment is stopped. Projects
that use ports alone never start it.

## What homenv generates

On every `homenv up`, homenv writes a small Compose override into `.homenv/run/` that adds
ports, default memory limits and env files. You never edit it, and the whole
`.homenv/` folder is git-ignored.

---

[← Install](install.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Compare the workflows →](comparison.md)
