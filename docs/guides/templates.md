---
title: Templates
parent: Guides
nav_order: 10
---

# Templates

A template is a small, runnable starting point with dev and prod Dockerfile targets.

```bash
homenv new myapp --template react
```

## The list

| Template | Kind | What you get |
|---|---|---|
| `blank` (default) | service | Compose files and a general Node.js container; no imposed structure |
| `vite` | service | Vanilla JavaScript front end with Vite |
| `react` | service | React single-page app with Vite |
| `vue` | service | Vue single-page app with Vite |
| `svelte` | service | Svelte single-page app with Vite |
| `angular` | service | Angular single-page app |
| `astro` | service | Astro content site, static build |
| `nuxt` | service | Nuxt full-stack Vue app, server-rendered |
| `sveltekit` | service | SvelteKit full-stack app, server-rendered |
| `next` | service | Next.js app: pages and API routes, server-rendered |
| `next-node` | service | Next.js front end and a Node API, two services |
| `htmx` | service | htmx pages from a dependency-free Node.js server |
| `htmx-express` | service | htmx pages from an Express server |
| `node` | service | Node.js HTTP server, vanilla JavaScript |
| `node-ts` | service | Node.js HTTP server, vanilla TypeScript |
| `express` | service | Express 5 API in TypeScript |
| `fastify` | service | Fastify 5 API in TypeScript |
| `nest` | service | NestJS 11 API |
| `ts-lib` | library | TypeScript library with tests and a build |
| `deno` | service | Deno HTTP server, vanilla |
| `deno-hono` | service | Deno API with Hono |
| `go-web` | service | Go web server, standard library |
| `go-gin` | service | Go API with Gin |
| `go-cli` | cli | Go command-line tool |
| `go-lib` | library | Go library |
| `rust-web` | service | Rust web server, standard library |
| `rust-axum` | service | Rust API with Axum |
| `rust-cli` | cli | Rust command-line tool |
| `rust-lib` | library | Rust library crate |

## Kinds

- **service**: serves over HTTP. The single-page and Astro templates serve their built files
  with nginx in prod.
- **cli**: nothing is routed. Dev is a toolchain container; prod is the release binary, run
  with `homenv run --env prod app ARGS`.
- **library**: a dev environment only.

## The blank template

It idles until a `package.json` exists, so you can scaffold anything inside it:

```bash
homenv run app npm create vite@latest .
```

```bash
homenv restart dev
```

The dev server must listen on `0.0.0.0:3000`. `DEV_COMMAND` under `config: dev:` in `homenv.yaml` sets what runs.

## Databases

`--with postgres` (or `mysql`, `mariadb`, `mongo`) adds the database and a `DATABASE_URL` for
templates that have a server process. Other services go in the same flag:
`--with postgres,redis,mailpit`. It is a shortcut for [`homenv add`](../commands/add.md), which
works at any time later. On a terminal, `homenv new` offers a database choice when you give no
`--with`.

## First start

The first `homenv up dev` installs dependencies inside the container. Later starts skip the
install while the packages are in place, so they are quick and need no internet. After
`package.json` changed (a `git pull`, say), the log says so: run `homenv run app npm install`. Heavier stacks take a few
minutes that first time; later starts are fast.

---

[← Publishing options](publishing.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Your own templates →](custom-templates.md)
