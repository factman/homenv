---
title: homenv trust
parent: Commands
nav_order: 29.7
---

# homenv trust

Show and approve the commands a project wants to run on your machine, and the compose settings
that reach outside the project.

## Synopsis

```text
homenv trust [--yes]
homenv trust --revoke
```

## Description

The `seed:` and `check:` lines in `homenv.yaml` are shell commands. They run on your machine, as
you, not in a container. So homenv runs them only after you have seen and approved them, and it
asks again whenever those lines change.

Some compose settings let a container reach outside the project: `privileged`, the host
network, `cap_add`, a mounted Docker socket, a mount outside the project folder and the others
listed under [`homenv validate`](validate.md). homenv starts an environment that has such
settings only after you approved the exact list for that environment, and it asks again
whenever the list changes. `homenv trust` shows and approves these too, one list per
environment.

| Form | What it does |
|---|---|
| `homenv trust` | Shows the commands, then each environment's compose settings that need approval. On a terminal it asks about each. What is already approved is shown as approved |
| `homenv trust --yes` | Shows them and approves them without asking |
| `homenv trust --revoke` | Withdraws every approval for this project folder |

The approval is kept outside the project, in homenv's own folder, so a project cannot approve
itself. It is tied to the project folder's path and to the exact text of the lines.

The approval covers the lines as written, not what they start. A script or task that a line
calls, such as `npm run db:migrate` or `./scripts/seed.sh`, can change later without a new
question. Read those too.

A `seed:` or `check:` line that holds control characters is refused, because they can hide what
the line does:

```text
error: a seed or check line in /home/you/code/myapp/homenv.yaml holds control characters, which can hide what it does. Remove them.
```

The lists are printed with control characters removed.

| Situation | Approved? |
|---|---|
| A project made with [`homenv new`](new.md) from one of homenv's own templates | Yes, from the start. Its commands come from homenv's own template |
| A project made with `homenv new` from your own templates folder | No. `new` tells you to review its commands with `homenv trust` |
| A project with no `seed:` and no `check:` lines | Nothing to approve |
| A project you cloned | No. Read the lines, then approve |
| A project set up with [`homenv init`](init.md) | Yes, for the one `check:` line of the starter file, which is homenv's own |
| You, a teammate or a pulled commit changed a `seed:` or `check:` line | No. The approval covered the old lines |
| A compose setting that needs approval was added, changed or removed | No, for that environment. The approval covered the old list |
| The project folder was moved, renamed or copied | No. The approval was for the old path |
| The project was removed with [`homenv destroy`](destroy.md) | No. `destroy` deletes the approval record, so a folder made there later starts unapproved |
| You updated from homenv 0.7.0 or older | No. The approval file has a new format, so approve once more |

### What happens without approval

| Command | Behaviour |
|---|---|
| [`homenv up`](up.md) | Starts the environment and skips seeding, with the warning `'dev' was not seeded. Approve the commands, then run: homenv seed dev`. On a terminal it shows the commands and asks instead |
| [`homenv seed`](seed.md) | Refuses with `the seed commands are not approved`. On a terminal it asks first |
| [`homenv check`](check.md) | Refuses with `the check commands are not approved`. On a terminal it asks first. The pre-push hook runs `homenv check`, so a push is refused the same way |

Where there is no terminal to ask on, each of them prints the commands and this hint:

```text
Not approved yet. Read them, then approve in your own terminal with:  homenv trust
```

For compose settings that need approval:

| Command | Behaviour |
|---|---|
| [`homenv up`](up.md), [`homenv run`](run.md), [`homenv build`](build.md) | Stop with `these settings are not approved. Read them, then approve in your own terminal with:  homenv trust`. On a terminal they show the list and ask `Start 'dev' with them?` instead |
| [`homenv validate`](validate.md) | Prints each as `needs approval:`, or as `approved:` once approved. It does not fail on them |

Some settings are never started, approved or not: a mount of `/`, your home folder, `~/.ssh`,
`~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg` or the certificate authority's key, a
service with `provider:`, and an external network named `homenv-*`. `homenv trust` does not
offer them. See [`homenv validate`](validate.md).

Approve only what you have read. A seed or check command can do anything you can do on this
machine, and so can a container with these settings.

## Arguments and options

| Name | Meaning |
|---|---|
| `--yes, -y` | Approve the commands and the compose settings without asking. For a terminal where you have already read them |
| `--revoke` | Withdraw every approval for this project folder: the commands and the compose settings of all its environments |

## Examples

See what the project wants to run, and answer the question:

```bash
homenv trust
```

```text
This project wants to run these commands on your machine, as you:
    seed:  homenv exec app npm run db:migrate
    check: homenv run app npm test
They come from /home/you/code/myapp/homenv.yaml. Approve them only if you trust this project.
The approval covers these lines as written. A script or task they start can change later without a new question.
Allow them? [y/N]:
```

With a compose setting that needs approval, it goes on:

```text
The compose files of 'dev' ask for more than a normal container gets:
    service "web" mounts /srv/shared, which is outside the project folder
A container with these settings can read or change things outside /home/you/code/myapp.
Start 'dev' with them? [y/N]:
```

Approve without a prompt, after reading `homenv.yaml`:

```bash
homenv trust --yes
```

Withdraw the approval:

```bash
homenv trust --revoke
```

## How it works

1. It finds the project by looking for `homenv.yaml` in the current folder and above.
2. It builds the text to approve: one line `seed:  <command>` for each item of the `seed` list,
   then one line `check: <command>` for each item of the `check` list. It stops with an error
   if a line holds a control character.
3. It works out the SHA-256 hash of that text, and the SHA-256 hash of the project folder's
   path, with `shasum` or `sha256sum`. If neither tool exists it stops with
   `no SHA-256 tool (shasum or sha256sum) was found, so approvals cannot be checked`. It never
   approves without a hash.
4. The approval store is one small file per project folder,
   `~/.config/homenv/trust/<hash of the path>`. It holds one line per approved thing: `host`
   and the hash of the command text, and `compose-<env>` and the hash of that environment's
   list of settings. Something counts as approved when its line is there and the hash
   matches. Any change to a `seed:` or `check:` line, or to an environment's list, gives
   another hash, so the approval no longer matches.
5. When Docker is running, it resolves the compose files of each environment, as
   [`homenv validate`](validate.md) does, and collects the settings that need approval,
   sorted, with control characters removed. An environment with none is skipped. Without
   Docker this part is left out.
6. Approving (by answering yes, or with `--yes`) writes the matching line to the file.
   `--revoke` deletes the file.
7. Without `--yes`, and with no terminal, it prints what is not approved and exits with an
   error. With nothing to approve it says so:
   `This project has no 'seed:' or 'check:' commands and no risky compose settings, so there is nothing to approve.`

Nothing is written inside the project. The approval is per machine and per user: it is not
committed and not shared with teammates. homenv refuses to work when its settings folder is
inside the project folder, because a project could then approve itself.

## Notes

- The approval covers the `seed:` and `check:` lines and the listed compose settings. The rest
  of the compose files, and the Dockerfiles, are code too, and `homenv up` builds and runs them
  without this question. See [Security](../guides/security.md) before you run a project you
  did not write.
- `HOMENV_CONFIG` moves homenv's folder. The approvals live in the `trust` folder next to that
  file.
- A coding agent must not approve anything on its own. It shows you what `homenv trust` lists,
  and you run `homenv trust` in your own terminal. Projects' `.claude/settings.json` puts
  `homenv trust` on the list of commands Claude Code asks about, and denies `homenv trust --yes`,
  `homenv trust -y` and `homenv trust --revoke`. See [Coding agents](../guides/coding-agents.md).

## See also

- [homenv seed](seed.md)
- [homenv check](check.md)
- [Security](../guides/security.md)
- [homenv.yaml](../configuration/homenv-yaml.md)

---

[← homenv seed](seed.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv destroy →](destroy.md)
