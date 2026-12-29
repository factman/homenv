---
title: homenv destroy
parent: Commands
nav_order: 30
---

# homenv destroy

Remove everything homenv created for a project.

## Synopsis

```text
homenv destroy [--yes] [--data]
```

## Description

Removes the containers, networks and locally built images of every environment of the
project (worktree environments and check builds included), its HTTPS certificates, and the
`.homenv/build`, `.homenv/run` and `.homenv/package` folders, with the images
[`homenv package`](package.md) made. Public links of the project's environments are closed.
Data is kept unless you add `--data`.

Always kept, with or without `--data`: database backups in `.homenv/backups/` and snapshots in
`.homenv/snapshots/`. homenv says so when one of the two folders exists:

```text
  Snapshots (.homenv/snapshots) and database dumps (.homenv/backups) are kept either way; delete those folders yourself to remove them.
```

It acts only on environments that belong to this folder. It goes by homenv's own record of
what it started from this folder, kept outside the project, and by the labels on containers.
File names inside the project do not decide what is removed. A name whose containers were
started from another folder, or not by homenv, is left alone. It also removes the project's
approval records (see [`homenv trust`](trust.md)), so a folder made at the same path later
starts unapproved.

It lists what will be removed and asks you to type the project name.

When a script or a coding agent starts `homenv destroy` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `--data` | Also delete `.homenv/data` and any named volumes: databases and uploads. This cannot be undone |
| `--yes, -y` | Do not ask for confirmation. Required when there is no terminal |

## Examples

Keep the data:

```bash
homenv destroy
```

Remove everything, then delete the folder:

```bash
homenv destroy --data
```

## How it works

1. It stops if `.homenv`, one of its folders or one of homenv's files is a symbolic link (see
   the note below), or if the containers of `<project>-dev` were started from another folder.
   Then it collects the Compose project names that belong to this folder: every container
   labelled `homenv.root=<project folder>`, plus every name in homenv's own record for this
   folder, `~/.config/homenv/owned/<hash of the path>`, which homenv adds to each time it
   prepares an environment. That is how stopped environments, worktree environments and check
   builds are found. A name counts only when it starts with the project name and every
   container of that name was started by homenv from this folder (the `homenv.root` label).
2. It prints the list and asks for the project name, unless `--yes` is given.
3. For each name it deletes the proxy's route file, disconnects the proxy from the
   environment's network and removes the tunnel
   containers labelled `homenv.publish=<name>`, which closes the environment's public links. Then it runs `docker compose -p <name> down --remove-orphans --rmi local`, then
   removes any image still labelled with that Compose project. With `--data` it adds
   `--volumes` and removes the named volumes labelled with the project.
4. For each name it deletes the certificate, its key and the proxy's
   `dynamic/<name>.yaml` entry from `~/.config/homenv/`.
5. It deletes `.homenv/build`, `.homenv/run` and `.homenv/package`. With `--data` it also
   deletes `.homenv/data`. `.homenv/snapshots` and `.homenv/backups` are left in place.
6. It deletes this project folder's files from `~/.config/homenv/trust/`,
   `~/.config/homenv/owned/` and `~/.config/homenv/agentfiles/`, and the folder
   `~/.config/homenv/known/<project>/`. It removes the group networks that are left with one
   project only.

Your source files, `homenv.yaml`, the compose files and the `.env` files are not touched.

In a git worktree, `destroy` removes that worktree's environments only. The main checkout keeps
running, and so does the record of its addresses.

## Notes

After `destroy --data`, deleting the project folder leaves no containers, images, data,
certificates or approvals behind. The approval file of [`homenv trust`](trust.md) is removed
too. The record of `homenv check` runs in `~/.config/homenv/checks/` and the lines in the audit
log stay.

If another folder uses the same `project:` name and has containers, `destroy` stops like every
other project command:

```text
error: 'myapp-dev' is already used by the project in /path/to/other. Two folders cannot share a project name: change 'project:' in /path/to/myapp/homenv.yaml, or run 'homenv destroy' there first.
```

`destroy` deletes folders, so it never follows a link. If `.homenv`, or one of `data`,
`data/dev`, `build`, `build/dev`, `run`, `package`, `snapshots`, `snapshots/dev` or `backups`
inside it, is a symbolic link, homenv stops before removing anything:

```text
error: /path/to/myapp/.homenv/data is a symbolic link. homenv writes and deletes there, so it refuses to follow a link. Replace it with a real file or folder.
```

Every project command makes this check, so nothing outside the project folder is deleted.

Deleting `.homenv/data` also deletes the seed markers, so the next first start of each
environment runs the [`seed`](seed.md) commands again.

---

[← homenv trust](trust.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv help →](help.md)
