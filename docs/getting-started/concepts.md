---
title: Concepts
parent: Getting started
nav_order: 3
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

- **dev** runs your working tree with live reload.
- **prod** runs self-contained images built from the committed `main` branch.

See [Branches and environments](../guides/branching.md).

## Routes

A service is reachable from your machine only if it is listed under `routes`. Routed services
get a localhost port, a domain name, or both. Everything else, such as a database, stays on the
project's private network. See [Routing](../guides/routing.md).

## Data

Everything an environment writes goes under `.homenv/data/<env>/` inside the project folder.
Nothing is hidden elsewhere, so deleting the folder deletes the data. See
[Data and volumes](../guides/data-and-volumes.md).

## Isolation

Projects cannot see each other's containers or databases, and every service has a memory cap.
One busy project cannot starve another. See [Memory](../guides/memory.md).

Each environment has its own network, and no network is shared between projects. Commands that
a project wants to run on your machine itself (`seed` and `check`) need your approval first. So
do compose settings that reach outside the project, such as a mount outside the project folder.
See [Security](../guides/security.md) for what is and is not protected.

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

[← Quick start](quick-start.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Commands →](../commands/index.md)
