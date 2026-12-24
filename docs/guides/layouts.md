---
title: Project layouts
parent: Guides
nav_order: 7
---

# Project layouts

A project is a folder with a `homenv.yaml`. That one rule covers every repository shape.

## Standalone repository

One `homenv.yaml` at the root.

## Monorepo, one product

One `homenv.yaml` at the root; each app is a service.

```text
shop/
├── homenv.yaml       routes: web:3000 and api:4000
├── compose.yaml
├── apps/web
└── apps/api
```

## Monorepo, several products

One `homenv.yaml` per product. Each is a separate project with its own environments.

```text
company/
├── products/billing/homenv.yaml
└── products/portal/homenv.yaml
```

From the repository root, `--all` runs a command in each:

```bash
homenv up dev --all
```

## Several repositories

Each repository is its own project. Start the ones you need.

## Calling another project

Projects are isolated, so a service reaches another project through its domain name, the same
way your browser does. Inside a container that name must point at your machine:

```yaml
services:
  web:
    extra_hosts:
      - "api.billing-dev.localhost:host-gateway"
    environment:
      BILLING_API_URL: http://api.billing-dev.localhost
```

A database is never shared across projects. Expose an API instead.

---

[← Branches and environments](branching.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Editing compose files →](compose-files.md)
