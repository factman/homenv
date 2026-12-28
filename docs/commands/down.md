---
title: homenv down
parent: Commands
nav_order: 14
---

# homenv down

Stop an environment and remove its containers.

## Synopsis

```text
homenv down [ENV] [--all]
homenv down --global
```

## Description

Stops and removes the containers and the private network. Data under `.homenv/data/<env>/` is kept, and so are the built images.

When a script or a coding agent starts `homenv down --global` (or `-g`) without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |
| `--global` | Remove the containers of every homenv environment on this machine, whatever folder you are in. Also stops and removes the shared proxy and closes any running [`homenv publish`](publish.md). Without a terminal it needs `--yes` |

## Examples



```bash
homenv down dev
```

Everything in a monorepo:

```bash
homenv down dev --all
```

## How it works

1. It reads `homenv.yaml` only to work out the Compose project name: `<project>-<env>`, plus a
   suffix in a linked git worktree.
2. It deletes the environment's route file, `~/.config/homenv/dynamic/routes-<name>.yaml`, so
   the proxy drops its addresses, and disconnects the proxy from the environment's network
   (`docker network disconnect <name>_default homenv-proxy-traefik-1`). The next
   [`homenv up`](up.md) writes the file and connects it again. If no route file of any
   environment is left, the proxy has nothing to do: it is stopped and removed, and the next
   `homenv up` starts it. It removes any tunnel container labelled `homenv.publish=<name>`, so a public link from
   [`homenv publish --detach`](publish.md) does not outlive its app, and prints
   `Closed the public link(s) of <name>.`
3. It runs `docker compose -p <name> down --remove-orphans`. The environment is addressed by
   name and no compose file is read, so this works even if the files changed since `up`.
4. It deletes the record that other projects' `links:` read,
   `~/.config/homenv/links/<project>-<env>`, and removes every network between two projects of a group
   (`homenv-group-<group>.<a>.<b>.<env>`) of which one project has no containers any more. See
   [Groups and links](../guides/groups-and-links.md).

The files in `.homenv/run/` stay, including `<name>.ports`, so the next
[`homenv up`](up.md) tries the same localhost ports again.

`--all` finds every `homenv.yaml` up to six folders below the current one (skipping
`node_modules`, `.git` and `.homenv`) and runs the command in each.

`--global` does not read any project. It asks Docker for every container with a
`homenv.project` label, runs `docker compose -p <name> down --remove-orphans` for each Compose
project found, removes containers labelled `homenv.publish`, deletes every route file, and stops and removes
the proxy. It also deletes every record in `~/.config/homenv/links/` and removes the group
networks. Where there is no terminal it needs `--yes`:

```text
error: --global acts on every project on this machine: add --yes to confirm
```

## See also

- [`homenv destroy`](destroy.md) to remove images and data too

---

[← homenv stop](stop.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv restart →](restart.md)
