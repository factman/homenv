---
title: homenv prune
parent: Commands
nav_order: 6
---

# homenv prune

Clear homenv's own leftovers that pile up over time.

## Synopsis

```text
homenv prune [--cache] [--yes]
```

## Description

Removes, across the machine:

- environments whose project folder no longer exists (their containers and locally built images)
- HTTPS certificates of environments whose project folder no longer exists
- leftover image layers from old builds of homenv projects: Docker's "dangling" images that
  carry the `homenv.project` label

It only removes what homenv made. Images of other Docker projects on the machine are left alone.
The certificate of an environment that is merely stopped or removed with `homenv down` is kept.

It lists what it will remove and asks first. Project data, running environments and tagged
images are not touched.

When a script or a coding agent starts `homenv prune` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `--cache` | Also clear Docker's whole build cache. This frees the most space. It is the one part that is not limited to homenv: the next build of every Docker project on the machine is slower. homenv says so before it asks |
| `--yes` | Do not ask for confirmation. Required when there is no terminal |

## Examples

Clean up:

```bash
homenv prune
```

Free as much disk as possible:

```bash
homenv prune --cache
```

## How it works

1. It asks Docker for every container with a `homenv.project` label and reads each one's
   `homenv.root` label, the project folder recorded at `up`. An environment is orphaned only
   when that label is an absolute path and the folder no longer holds a `homenv.yaml`. A
   container whose label is empty or is not an absolute path is left alone.
2. It prints what it will do and asks, unless `--yes` is given.
3. For each orphaned environment it deletes the proxy's route file, disconnects the proxy from
   the environment's network,
   closes any public link (the tunnel containers labelled `homenv.publish=<name>`) and runs
   `docker compose -p <name> down --remove-orphans --rmi local`.
4. It goes through the certificates in `~/.config/homenv/certs`. Each has a `<name>.root` file
   that records its project folder. Where that folder no longer holds a `homenv.yaml`, it deletes the certificate, its key and the proxy's
   `dynamic/<name>.yaml` entry.
5. It runs `docker image prune -f --filter label=homenv.project`, which removes untagged images
   that carry that label and nothing else. With `--cache` it also runs
   `docker builder prune -f`.

homenv puts the `homenv.project` label on every image it builds. Images built by a homenv
version from before that change have no label, so `prune` does not remove them. Clear those
once with `docker image prune`, which covers every project on the machine.

## Notes

To remove one project completely, use [`homenv destroy`](destroy.md) inside it.

## See also

- [homenv list](list.md)
- [homenv destroy](destroy.md)

---

[← homenv list](list.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv proxy →](proxy.md)
