---
title: homenv trust
parent: Commands
nav_order: 29.7
---

# homenv trust

Show and approve what a project asks for on your machine: the project itself, the commands it
runs on your machine, the compose settings that reach outside it, and its agent settings.

## Synopsis

```text
homenv trust
homenv trust --revoke
```

## Description

`homenv trust` is answered by a person at a terminal. It has no `--yes`. A script or a coding
agent can run it to see the list, but only your answers approve anything.

One run reviews four things and asks about each part that is not approved yet:

| Part | What it shows | Asked again when |
|---|---|---|
| The project | Whether this project folder has been used on this machine before. One made here with [`homenv new`](new.md) or [`homenv init`](init.md) has | The folder is moved, copied or destroyed |
| Commands on your machine | The `seed:` lines and the `check:` lines of `homenv.yaml`, each list on its own, and each project file those lines name, as `file:  path hash` | A line of that list changes, or a file it names changes. The other list stays approved |
| Compose settings | For each environment, the settings that reach outside the project or lift a container's limits. See [`homenv validate`](validate.md) | That environment's list changes. The entries carry their values, so a changed value counts |
| Agent files | `.claude/settings.json`, `.mcp.json`, and every file under `.claude/hooks`, `.claude/commands`, `.claude/agents` and `.claude/skills` that is new, changed or removed since you approved | One of them changes |

It ends with warnings about the project's agent settings. They ask nothing; they are for you to
read:

| Warning | Meaning |
|---|---|
| `.claude/settings.json defines hooks` | Programs that run on your machine while an agent works here |
| `.claude/settings.json sets environment variables for the agent's commands` | An `env` section |
| `.claude/settings.json changes the permission mode, adds folders or switches on MCP servers` | The agent asks you less, or reaches more |
| `.claude/settings.json lets an agent run any command without asking` | A bypass mode, or a rule that allows every shell command |
| `.claude/settings.json is not the one homenv ships` | It differs from the file a new project gets. Compare the two |
| `.mcp.json names MCP servers` | Programs an agent may start on your machine. Not shown for an empty `.mcp.json`, such as the one homenv puts over the file inside containers |
| `.claude/hooks holds programs for an agent to run` | Read them |
| `.claude/settings.local.json is in git` | It holds one person's own permissions and should not be shared |

### The project

A project that was cloned, unpacked or copied has not been seen on this machine. Starting it
builds and runs its code in containers, which get the variables from its `.env` files and can
reach the internet. So [`homenv up`](up.md), [`run`](run.md), [`exec`](exec.md),
[`build`](build.md), [`check`](check.md), [`seed`](seed.md) and [`package`](package.md) ask once:

```text
This project has not been used on this machine before: /home/you/code/myapp
Starting it builds and runs its code in containers, which get the variables from its .env files and can reach the internet.
Did you get this project from a source you trust, and do you want to work with it here? [y/N]:
```

Where there is no terminal, for a script or an agent, they refuse:

```text
error: nobody has approved this project on this machine yet, so homenv does not start it for a script or an agent. Run 'homenv trust' in your own terminal first.
```

The same commands stop when an agent file changed since you approved it. At a terminal they
list the changes and ask `Accept these changes?`. Elsewhere:

```text
error: these changes need a person: run 'homenv trust' in your own terminal.
```

### Commands on your machine

The `seed:` and `check:` lines in `homenv.yaml` are shell commands. They run on your machine, as
you, not in a container. So homenv runs them only after you have seen and approved them, and it
asks again whenever those lines change.

The two lists are approved apart. `homenv trust` shows and asks for the seed commands, then for
the check commands. Adding or changing a `seed:` line leaves `homenv check` working, and a new
`check:` line does not stop seeding.

A line that names a file of the project, such as `./scripts/seed.sh` or `sh tools/check.sh`, is
approved together with that file as it is now, in the list that names it. `homenv trust` lists it as `file:` with its
hash. When the file changes, homenv asks again.

The approval does not cover what those lines and files start further down. A package script
behind `npm run db:migrate`, or a Makefile target, can change later without a new question.
Read those too.

A `seed:` or `check:` line that holds control characters, or Unicode marks that reorder or hide
text, is refused, because they can hide what the line does:

```text
error: a seed line in /home/you/code/myapp/homenv.yaml holds control characters or hidden text marks, which can hide what it does. Remove them.
```

The lists are printed with control characters removed.

### Compose settings

Some settings let a container reach outside the project: `privileged`, the host network,
`cap_add`, a mounted Docker socket, a mount outside the project folder, a network or volume
that is not the project's own, and the others listed under [`homenv validate`](validate.md).
These `homenv.yaml` settings count as well: `protect_repo: false`, `no_new_privileges: false`,
`named_volumes: true`, each name under `pass_env:`, and `group:` with its `allow:`, `links:` and
`private:` lists. homenv starts an environment that has
such settings only after you approved the exact list for that environment.

A project that names a group is listed like this, for each of its environments. Here the
project `upload`, which only `api` may call:

```text
The compose files of 'dev' ask for more than a normal container gets:
    homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: only api. Projects it links to, and calls when they are in that group and let it in: none. Services offered to the group only, with no address for browsers: app:3000
Allow these for 'dev'? [y/N]:
```

| Part of the line | From | Reads |
|---|---|---|
| `joins the group 'shop'` | `group:` | The group's name |
| `as the project 'upload'` | `project:` | The name the project has in the group. Others name it under `links:` and `allow:`, so a new name asks again |
| `Who may call this project's services from their containers:` | `allow:` | `only api`, or `every project of that group that links to it` when there is no `allow:` list |
| `Projects it links to, and calls when they are in that group and let it in:` | `links:` | The names, or `none` |
| `Services offered to the group only, with no address for browsers:` | `private:` | The `service:port` entries. Left out when there are none |

Read who may call the project before you approve: their containers can then open any port its
offered services listen on. A database or any other added service is never offered. Changing
`group`, `allow` or `private`, or `links` in a project that has a group, changes the line, so
it needs a new `homenv trust` for each environment. `links:` in a project without a group
needs no approval. See [Groups and links](../guides/groups-and-links.md).

### Git worktrees

A linked git worktree of a project you approved holds the same project on another branch. It
is approved too, with no question, when the agent files in it are identical to the ones you
approved in the main checkout:

```text
This folder is a git worktree of /home/you/code/myapp, which is approved on this machine: that approval is used here too.
```

| Part | In a worktree |
|---|---|
| The project | Approved, when the main checkout is approved and the agent files (`.claude/settings.json`, `.mcp.json`, `.claude/hooks`, `commands`, `agents`, `skills`) are the same as approved there |
| `seed:` and `check:` commands | Approved, each list on its own, when its lines and the files they name are the same as approved in the main checkout |
| Compose settings, and the `homenv.yaml` settings that count with them, such as `group:` with `allow:`, `links:` and `private:` | Not taken over. Run `homenv trust` in the worktree folder |

When the agent files differ, or the main checkout was never approved, the worktree needs your
`homenv trust` in its own folder, like any unknown project. Only a real worktree counts, one
made with `git worktree add` from the approved repository. A copied or moved folder is still
unknown.

### What is approved when

| Situation | Approved? |
|---|---|
| A project made with [`homenv new`](new.md) from a template shipped with homenv | Yes, from the start: the project and its commands. They come from homenv's own template |
| A project made with `homenv new` from your own templates folder | The project is known. Its commands are not approved: `new` tells you to review them with `homenv trust` |
| A project set up with [`homenv init`](init.md) | Yes: the project, and the one `check:` line of the starter file, which is homenv's own |
| A project you cloned or unpacked | No. `up` asks at a terminal and refuses elsewhere |
| A git worktree of a project approved on this machine | Yes, when its agent files and command lines are the same as approved in the main checkout. Compose settings are not taken over. See [Git worktrees](#git-worktrees) |
| A project with no `seed:` and no `check:` lines | No commands to approve |
| You, a teammate or a pulled commit changed a `seed:` or `check:` line, or a file such a line names | No, for that list. The approval covered the old text. The other list stays approved |
| A compose setting that needs approval was added, changed or removed | No, for that environment. The approval covered the old list |
| An agent file was added, changed or removed, also by a pulled commit | No. The approval covered the old files |
| The project folder was moved, renamed or copied | No. The approval was for the old path |
| The project was removed with [`homenv destroy`](destroy.md) | No. `destroy` deletes the approval records, so a folder made there later starts unapproved |
| You updated from an older homenv | Asked once more. `trust` now also covers the project itself, the files that `seed:` and `check:` lines name, and the values of compose settings, and it approves the `seed:` and `check:` lists apart |

### What happens without approval

| Command | Behaviour |
|---|---|
| [`homenv up`](up.md), [`run`](run.md), [`exec`](exec.md), [`build`](build.md), [`check`](check.md), [`seed`](seed.md), [`package`](package.md) in a project new to this machine, or with changed agent files | Ask at a terminal. Refuse elsewhere |
| [`homenv up`](up.md) with unapproved `seed:` lines | Starts the environment and skips seeding, with the warning `'dev' was not seeded. Approve the commands, then run: homenv seed dev`. On a terminal it shows the commands and asks instead |
| [`homenv seed`](seed.md) | Refuses with `the seed commands are not approved`. On a terminal it asks first |
| [`homenv check`](check.md) | Refuses with `the check commands are not approved`. On a terminal it asks first. The pre-push hook runs `homenv check`, so a push is refused the same way |
| [`homenv up`](up.md), [`run`](run.md), [`build`](build.md), [`package`](package.md) with unapproved compose settings | Stop with `these settings are not approved. A person reads them and approves in their own terminal with:  homenv trust`. On a terminal they show the list and ask `Start 'dev' with them?` instead |
| [`homenv validate`](validate.md) | Prints each compose setting as `needs approval:`, or as `approved:` once approved. It does not fail on them |

Some settings are never started, approved or not: a mount of `/`, your home folder, `~/.ssh`,
`~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg`, `~/.docker` or the certificate
authority's key, a service with `provider:`, and a network named `homenv-*`. `homenv trust`
does not offer them. See [`homenv validate`](validate.md).

Approve only what you have read. A seed or check command can do anything you can do on this
machine, and so can a container with these settings.

## Arguments and options

| Name | Meaning |
|---|---|
| `--revoke` | Withdraw every approval for this project folder: the project itself, the commands, the compose settings of all its environments and the agent files. Needs a terminal |

There is no `--yes`. `homenv trust --yes` and `homenv trust -y` stop with:

```text
error: an approval is a person's answer, so 'homenv trust' has no --yes. Run 'homenv trust' in your own terminal and answer its questions.
```

## Examples

See what the project asks for, and answer the questions:

```bash
homenv trust
```

In a cloned project it starts with the project itself:

```text
This project has not been used on this machine before. Starting it builds and runs its code in containers.
Did you get it from a source you trust, and do you want to work with it here? [y/N]:
```

Then the commands:

```text
This project wants to run these seed commands on your machine, as you:
    seed:  ./scripts/seed.sh
    file:  scripts/seed.sh <SHA-256 of the file>
The approval covers these lines and the project files listed under 'file:' as they are now.
Allow them? [y/N]:
This project wants to run these check commands on your machine, as you:
    check: homenv run app npm test
The approval covers these lines and the project files listed under 'file:' as they are now.
Allow them? [y/N]:
```

With a compose setting that needs approval, it goes on:

```text
The compose files of 'dev' ask for more than a normal container gets:
    service "web" mounts /srv/shared at /shared, which is outside the project folder
Allow these for 'dev'? [y/N]:
```

After a pulled commit changed an agent file:

```text
The files that decide what an agent may do here changed since you approved them:
    changed: .claude/settings.json
    new:     .mcp.json
Accept these changes? [y/N]:
Worth knowing about this project's agent settings:
    .mcp.json names MCP servers: programs an agent may start on this machine
```

Withdraw the approval:

```bash
homenv trust --revoke
```

## How it works

1. It finds the project by looking for `homenv.yaml` in the current folder and above.
2. It looks in the approval store for a note that this folder was accepted on this machine. If
   there is none and the folder is a linked git worktree, it looks at the main checkout, as
   described under [Git worktrees](#git-worktrees). If there is still none, it asks.
3. It builds the text to approve, once for the `seed` list and once for the `check` list: one
   line `seed:  <command>` or `check: <command>` for each item, then one line
   `file:  <path> <hash>` for each word in those commands that names an existing file of the
   project. A word that starts with `-` or `/`, or holds `..`, is not looked up, and a
   symbolic link is skipped. It stops with an error if a line holds a control character or a
   text-direction mark.
4. It works out the SHA-256 hash of that text, and the SHA-256 hash of the project folder's
   path, with `shasum` or `sha256sum`. If neither tool exists it stops with
   `no SHA-256 tool (shasum or sha256sum) was found, so approvals cannot be checked`. It never
   approves without a hash.
5. The approval store is one small file per project folder,
   `~/.config/homenv/trust/<hash of the path>`. It holds one line per approved thing: `origin`
   for the project itself, `seed` and `check`, each with the hash of that list's text, and `compose-<env>` and
   the hash of that environment's list of settings. Something counts as approved when its
   line is there and the hash matches.
6. When Docker is running, it resolves the compose files of each environment, as
   [`homenv validate`](validate.md) does, and collects the settings that need approval,
   sorted, with control characters removed. An environment with none is skipped. Without
   Docker this part is left out.
7. It lists the agent files with a hash of each and compares the list with the one kept in
   `~/.config/homenv/agentfiles/<hash of the path>`. Accepting the changes stores the new list.
8. Answering yes writes the matching line to the store. `--revoke` deletes the project's file
   in `trust/` and in `agentfiles/`.
9. With no terminal it prints everything, approves nothing, and ends with
   `Not approved yet. A person reads the above and approves in their own terminal with:  homenv trust`
   and an error status when something is not approved. With nothing to show it says
   `Nothing in this project needs your approval.`

Nothing is written inside the project. The approval is per machine and per user: it is not
committed and not shared with teammates. homenv refuses to work when its settings folder is
inside the project folder, because a project could then approve itself.

## Notes

- The approval covers the project as a whole, the `seed:` and `check:` lines with the files
  they name, the listed compose settings and the agent files. The rest of the compose files,
  and the Dockerfiles, are code too, and `homenv up` builds and runs them without a further
  question. See [Security](../guides/security.md) before you run a project you did not write.
- `HOMENV_CONFIG` moves homenv's folder. The approvals live in the `trust` folder next to that
  file.
- A coding agent must not approve anything on its own. It shows you what `homenv trust` lists,
  and you run `homenv trust` in your own terminal. Projects' `.claude/settings.json` puts plain
  `homenv trust` on the list of commands Claude Code asks about, and denies `homenv trust` with
  any option. See [Coding agents](../guides/coding-agents.md).
- An agent that runs as you with unrestricted shell access could write to the approval store.
  The permission file that ships with a project denies that, and
  [`homenv audit`](audit.md) records what was run. See the limits in
  [Security](../guides/security.md).

## See also

- [homenv approve](approve.md)
- [homenv seed](seed.md)
- [homenv check](check.md)
- [Security](../guides/security.md)
- [homenv.yaml](../configuration/homenv-yaml.md)

---

[← homenv seed](seed.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv destroy →](destroy.md)
