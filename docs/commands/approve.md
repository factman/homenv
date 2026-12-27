---
title: homenv approve
parent: Commands
nav_order: 11.6
---

# homenv approve

Let a command run that a script or a coding agent asked for.

## Synopsis

```text
homenv approve
homenv approve --clear
```

## Description

Some commands delete data, reach other projects, publish, or change what an environment runs.
When one of them is started without a terminal, by a script or a coding agent, `--yes` is not
taken as your consent. The command stops and waits for you:

```text
This command waits for a person:  homenv destroy --yes
It deletes data, reaches other projects, publishes, or changes what an environment runs, and it was started without a terminal.
If you are an agent: do not try another way. Tell the user what you want to do and why, and ask them to run this in their own terminal:
    homenv approve
One run of it, in any folder, shows every waiting command of every project on this machine.
Then run the same command again (the approval lasts 15 minutes and is used once).
```

It exits with status 4 and has done nothing. You run `homenv approve` in your own terminal. It
lists each waiting command with its folder and asks about it. The script or agent then runs the
same command again.

The list is for the whole machine, not for one folder. One run of `homenv approve`, in any
folder, shows every waiting command of every project. When nothing waits it prints
`No commands are waiting for approval, in any project on this machine.`

| Command | Waits for a person |
|---|---|
| [`homenv destroy`](destroy.md), [`homenv prune`](prune.md), [`homenv promote`](promote.md) | Always |
| [`homenv update`](update.md) | Every form except `--check` |
| [`homenv stop`](stop.md), [`homenv down`](down.md) | With `--global` or `-g` |
| [`homenv db`](db.md) | `restore` and `copy` |
| [`homenv snapshot`](snapshot.md) | `restore`, `delete` and `rm` |
| [`homenv env`](env.md) | `remove` and `rm` |
| [`homenv publish`](publish.md) | Every form except `publish list` and `publish stop` |
| [`homenv package`](package.md) | With `--push` |

An approval is for one command line. A promotion through several environments is one command,
`homenv promote dev staging prod`, so it waits for one approval, not one for each step.

A command you type in a terminal yourself never waits. It asks its own question, or takes
`--yes`, as before.

| An approval | |
|---|---|
| Lasts | 15 minutes from your yes. Running `homenv approve` again in that time keeps it: it is listed as `already approved and not used yet: N min left` and you are not asked again |
| Is used | Once. The next run of the same command waits again |
| Is bound to | The exact command line and the folder it was run in. Another flag or another folder is another command |
| Is given | Only at a terminal. Without one, `homenv approve` refuses |

### Switching it off

The step is a machine-wide setting, on by default:

```bash
homenv setup --agent-confirm off
```

Use this on a CI machine or for your own scripts, where no person is there to answer. Only a
person at a terminal can switch it off; switching it on again works anywhere. With it off,
`--yes` is enough again. See [`homenv setup`](setup.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `--clear` | Drop every waiting command, and every approval not used yet, without asking. Like `homenv approve` itself, it needs a terminal |

## Examples

An agent ran `homenv snapshot restore dev before-migration --yes` and told you so. Look at what
waits, and answer:

```bash
homenv approve
```

```text
homenv snapshot restore dev before-migration --yes
    in /home/you/code/myapp, asked 1 min ago by a script or an agent
Let it run once? [y/N]: y
Approved for 15 minutes.
```

Run it again before the agent used the approval, and the approval is still there:

```text
homenv snapshot restore dev before-migration --yes
    in /home/you/code/myapp, already approved and not used yet: 14 min left
```

Drop everything that waits:

```bash
homenv approve --clear
```

## How it works

1. Before it runs a command, homenv checks three things: the command is one of those in the
   table, there is no terminal, and `AGENT_CONFIRM` in `~/.config/homenv/config` is not `off`.
2. It hashes the folder and the exact arguments, and looks for
   `~/.config/homenv/pending/<hash>`. If that file holds an approval less than 15 minutes old,
   it deletes the file and runs the command.
3. Otherwise it writes the file with the time, the folder and the command line, prints the
   message above and exits with status 4. Values after `-e` are not stored.
4. `homenv approve` reads every file in that folder, whatever project it came from. For each
   waiting one it prints the command and the folder and asks. A yes marks the file approved with
   the current time. A no deletes it. A file that has waited for more than a day is deleted.
   A file that is approved and not used yet is listed with the minutes it has left and is kept.
   An approval older than 15 minutes is deleted.

## Notes

- Read the command and the folder before you answer. They are printed with control characters
  removed.
- This is a speed bump and a record, not a sandbox. An agent that runs as you with unrestricted
  shell access could write to `~/.config/homenv/` itself. The permission file that ships with
  a project denies reading and editing that folder and denies `homenv approve`, and
  [`homenv audit`](audit.md) records every command. See the limits in
  [Security](../guides/security.md).
- Approving a project is a different step: see [`homenv trust`](trust.md).

## See also

- [homenv audit](audit.md)
- [homenv trust](trust.md)
- [Coding agents](../guides/coding-agents.md)
- [Security](../guides/security.md)

---

[← homenv verify](verify.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv audit →](audit.md)
