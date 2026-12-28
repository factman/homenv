---
title: homenv stop
parent: Commands
nav_order: 13
---

# homenv stop

Stop an environment and keep its containers.

## Synopsis

```text
homenv stop [ENV] [--all]
homenv stop --global
```

## Description

Stops the containers. Memory is released, the containers and data stay, and the next `homenv up` is quick. The environment keeps its localhost ports reserved.

When a script or a coding agent starts `homenv stop --global` (or `-g`) without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |
| `--global` | Stop every homenv environment on this machine, whatever folder you are in. Also stops and removes the shared proxy and closes any running [`homenv publish`](publish.md). Without a terminal it needs `--yes` |

## Examples



```bash
homenv stop dev
```

Everything in a monorepo:

```bash
homenv stop dev --all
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
3. It runs `docker compose -p <name> stop`. The environment is addressed by name and no compose
   file is read, so this works even if the files changed since `up`.

Step 2 also deletes the record that other projects' `links:` read,
`~/.config/homenv/links/<project>-<env>`. A project that links to this one and runs
`homenv up` while it is stopped gets its public address only, with a warning, and the network
between the two is taken away until this one starts again. `stop` itself removes every
network this environment shares with other projects of its group
(`homenv-group-<group>.<a>.<b>.<env>`), so stopped environments hold none of Docker's network
addresses. See
[Groups and links](../guides/groups-and-links.md).

The ports stay reserved because the stopped containers keep their `homenv.hostports` label.
When another environment starts, [`homenv up`](up.md) reads that label from every homenv
container, stopped ones included, and skips those ports.

`--all` finds every `homenv.yaml` up to six folders below the current one (skipping
`node_modules`, `.git` and `.homenv`) and runs the command in each.

`--global` does not read any project. It asks Docker for every container with a
`homenv.project` label, runs `docker compose -p <name> stop` for each Compose project found,
removes containers labelled `homenv.publish`, deletes every route file, and stops and removes
the proxy. It also removes every network between projects of a group, and the records that
other projects' `links:` read. Where there is no terminal it needs `--yes`:

```text
error: --global acts on every project on this machine: add --yes to confirm
```

## See also

- [`homenv destroy`](destroy.md) to remove images and data too

---

[← homenv up](up.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv down →](down.md)
