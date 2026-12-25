---
title: homenv up
parent: Commands
nav_order: 12
---

# homenv up

Build and start an environment, and wait until the app answers.

## Synopsis

```text
homenv up [ENV] [--open] [--no-wait | --timeout SECONDS] [--attach] [--all]
          [--working-tree | --from REF]
```

## Description

Checks the project against the [rules](../configuration/rules.md), assigns localhost ports,
creates the HTTPS certificate if needed, starts the proxy if domain names are in use, then
builds and starts every service. It prints the addresses, then waits until every routed service
answers.

Once they answer, it looks at **every** service, routed or not. A service that exited with an
error, or that Docker reports as `unhealthy`, is named:

```text
warning: these services are not running properly: worker(stopped,exit-1) db(unhealthy). See why with: homenv logs dev SERVICE
```

In that case `up` does not say `Ready.` and counts the start as not ready: it does not seed and
does not open the browser. The environment is left running, and `up` exits with code 1, as
it does when the wait runs out, so a script or an agent does not carry on as if it worked. See
what is wrong with [`homenv status --json`](status.md) and [`homenv logs`](logs.md). A project without
routes gets the same check. A service that exited with code 0, such as a one-off migration job,
is fine.

If a routed service stops while starting, `up` fails and tells you which logs to read. If the
wait runs out, it warns and leaves the environment running: a first start can take minutes while
dependencies install.

On an environment's **first** successful start, `up` then runs the `seed` commands from
`homenv.yaml`, which fill it with starting data. Later starts skip them. See
[`homenv seed`](seed.md).

`dev` runs the files in your working tree. An environment listed under `branches` in
`homenv.yaml` (for example `prod: main`) is built from that committed branch, exported to
`.homenv/build/`, so you never have to switch branches.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--open` | Open the app in the browser once it answers. Same as running [`homenv open`](open.md) afterwards |
| `--timeout SECONDS` | How long to wait for the app to answer. Defaults to 120 |
| `--no-wait` | Return as soon as the containers are started. No readiness or service check is made |
| `--attach` | Stay attached and stream the logs; Ctrl-C stops the environment |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |
| `--working-tree` | Build a snapshot environment from the current files instead of the committed branch |
| `--from REF` | Build a snapshot environment from another branch, tag or commit |

## Examples

Start dev:

```bash
homenv up
```

Start dev and open it in the browser:

```bash
homenv up --open
```

Start prod from the main branch:

```bash
homenv up prod
```

Try prod with uncommitted changes:

```bash
homenv up prod --working-tree
```

Run prod from a release tag:

```bash
homenv up prod --from v1.2.0
```

Start every project in a monorepo:

```bash
homenv up dev --all
```

## How it works

1. It reads `homenv.yaml` and the machine-wide settings, and works out the Compose project name:
   `<project>-<env>`, plus a suffix in a linked git worktree.
2. For an environment that has a branch under `branches`, it empties
   `.homenv/build/<env>/src` and exports the branch into it with `git archive`. That folder is
   the source. Otherwise the source is the project folder.
3. It gives each routed service a localhost port and saves the result in
   `.homenv/run/<name>.ports`. A service keeps its saved port when that is still free; otherwise
   it gets the port from the route or the next free one. Ports held by other homenv
   environments are skipped, even while those are stopped.
4. It writes the `config:` settings for this environment to `.homenv/run/<name>.config` and
   collects the `.env` files. Then it runs `docker compose config` on `compose.yaml`,
   `compose.<env>.yaml` and any `compose.d/*.yaml` to get the resolved services.
5. It writes `.homenv/run/<name>.yaml`, a generated override that is passed to Compose last. It
   gives every service a default `mem_limit` where none is set, the `.env` files as `env_file`
   (unless `inject_env: false`, and never for a service labelled `homenv.inject_env: "false"`,
   which every added service is), `HOMENV_ENV`, `HOMENV_PROJECT` and `HOMENV_URL_<SERVICE>` under
   `environment:` for the same services, a `homenv.project` label on every image it builds, and
   the labels `homenv.project`, `homenv.env` and
   `homenv.root`. A routed service also gets its `127.0.0.1:<port>` mapping, the Traefik labels
   for its host name, and the shared `homenv-proxy` network.
6. It runs the rule checks on the resolved services and stops on an error.
7. When domain names are in use, it creates the certificate with mkcert in
   `~/.config/homenv/certs` (HTTPS only) and runs `docker compose up -d` on the proxy.
8. It runs `docker compose -p <name> up -d --build --remove-orphans`. Then it asks each routed
   service for a page with `curl` once a second. Any HTTP answer counts, even an error page
   from the app.
9. It runs `docker inspect` on every container of the environment. A container that exited with
   a non-zero code, or whose health check reports `unhealthy`, makes the start count as not
   ready. With no routes, this check runs two seconds after the start.
10. If the start counts as ready and `.homenv/data/<env>/.seeded` does not exist, it runs the
    `seed` commands and writes that marker file. A failing seed command stops `up` with an
    error; the next `up` tries again.

With `--attach`, step 8 runs without `-d`, and there is no wait, no service check and no
seeding.

## Notes

Running `up` again is safe: it applies whatever changed.

## See also

- [Routing](../guides/routing.md)
- [homenv seed](seed.md)
- [homenv promote](promote.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv doctor](doctor.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv stop →](stop.md)
