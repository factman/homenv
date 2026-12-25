---
title: homenv trust
parent: Commands
nav_order: 29.7
---

# homenv trust

Show and approve the commands a project wants to run on your machine.

## Synopsis

```text
homenv trust [--yes]
homenv trust --revoke
```

## Description

The `seed:` and `check:` lines in `homenv.yaml` are shell commands. They run on your machine, as
you, not in a container. So homenv runs them only after you have seen and approved them, and it
asks again whenever those lines change.

| Form | What it does |
|---|---|
| `homenv trust` | Shows the commands. On a terminal it asks whether to allow them. If they are already approved, it says so |
| `homenv trust --yes` | Shows the commands and approves them without asking |
| `homenv trust --revoke` | Withdraws the approval |

The approval is kept outside the project, in homenv's own folder, so a project cannot approve
itself. It is tied to the project folder's path and to the exact text of the lines.

| Situation | Approved? |
|---|---|
| A project made with [`homenv new`](new.md) | Yes, from the start. Its commands come from homenv's own template |
| A project with no `seed:` and no `check:` lines | Nothing to approve |
| A project you cloned | No. Read the lines, then approve |
| A project set up with [`homenv init`](init.md) | No. The starter file has a `check:` line, and `init` tells you to review it |
| You, a teammate or a pulled commit changed a `seed:` or `check:` line | No. The approval covered the old lines |
| The project folder was moved, renamed or copied | No. The approval was for the old path |

### What happens without approval

| Command | Behaviour |
|---|---|
| [`homenv up`](up.md) | Starts the environment and skips seeding, with the warning `'dev' was not seeded. Approve the commands, then run: homenv seed dev`. On a terminal it shows the commands and asks instead |
| [`homenv seed`](seed.md) | Refuses with `the seed commands are not approved`. On a terminal it asks first |
| [`homenv check`](check.md) | Refuses with `the check commands are not approved`. On a terminal it asks first. The pre-push hook runs `homenv check`, so a push is refused the same way |

Where there is no terminal to ask on, each of them prints the commands and this hint:

```text
Not approved yet. Read them, then approve with:  homenv trust --yes
```

Approve only what you have read. A seed or check command can do anything you can do on this
machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `--yes, -y` | Approve the commands without asking. For scripts, and for a terminal where you have already read them |
| `--revoke` | Withdraw the approval for this project folder |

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
Allow them? [y/N]:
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
   then one line `check: <command>` for each item of the `check` list. With no such lines it
   says there is nothing to approve and stops.
3. It works out the SHA-256 hash of that text, and the SHA-256 hash of the project folder's
   path.
4. The approval is one small file, `~/.config/homenv/trust/<hash of the path>`, that holds the
   hash of the text. The commands count as approved when the file exists and the two hashes
   match. Any change to a `seed:` or `check:` line gives another hash, so the approval no
   longer matches.
5. Approving (by answering yes, or with `--yes`) writes that file. `--revoke` deletes it.
6. Without `--yes`, and with no terminal, it prints the commands and exits with an error.

Nothing is written inside the project. The approval is per machine and per user: it is not
committed and not shared with teammates.

## Notes

- The approval covers `seed:` and `check:` only. The compose files and Dockerfiles of a project
  are code too, and `homenv up` builds and runs them without this question. See
  [Security](../guides/security.md) before you run a project you did not write.
- `HOMENV_CONFIG` moves homenv's folder. The approvals live in the `trust` folder next to that
  file.
- A coding agent must not run `homenv trust --yes` on its own. It shows you the commands and
  asks. Projects' `.claude/settings.json` puts `homenv trust` on the list of commands Claude
  Code asks about. See [Coding agents](../guides/coding-agents.md).

## See also

- [homenv seed](seed.md)
- [homenv check](check.md)
- [Security](../guides/security.md)
- [homenv.yaml](../configuration/homenv-yaml.md)

---

[← homenv seed](seed.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv destroy →](destroy.md)
