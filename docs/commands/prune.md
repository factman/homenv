---
title: homenv prune
parent: Commands
nav_order: 6
---

# homenv prune

Clear leftovers that pile up over time.

## Synopsis

```text
homenv prune [--cache] [--yes]
```

## Description

Removes, across the machine:

- environments whose project folder no longer exists (their containers and locally built images)
- HTTPS certificates of environments that no longer exist
- leftover image layers from old builds. These are Docker's "dangling" images and may come from
  any project on the machine, not only homenv ones

It lists what it will remove and asks first. Project data, running environments and tagged
images are not touched.

## Arguments and options

| Name | Meaning |
|---|---|
| `--cache` | Also clear Docker's build cache. This frees the most space, and makes the next build of every project slower |
| `--yes` | Do not ask for confirmation |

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
   `homenv.root` label, the project folder recorded at `up`. An environment is orphaned when
   that folder no longer holds a `homenv.yaml`.
2. It prints what it will do and asks, unless `--yes` is given.
3. For each orphaned environment it runs
   `docker compose -p <name> down --remove-orphans --rmi local`.
4. It goes through the certificates in `~/.config/homenv/certs`. Where no container of that
   environment exists any more, it deletes the certificate, its key and the proxy's
   `dynamic/<name>.yaml` entry.
5. It runs `docker image prune -f`. With `--cache` it also runs `docker builder prune -f`.

Step 4 also covers an environment you removed with [`homenv down`](down.md), since it has no
containers. Its certificate is created again on the next `homenv up`.

## Notes

To remove one project completely, use [`homenv destroy`](destroy.md) inside it.

## See also

- [homenv list](list.md)
- [homenv destroy](destroy.md)

---

[← homenv list](list.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv proxy →](proxy.md)
