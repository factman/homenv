---
title: homenv audit
parent: Commands
nav_order: 11.7
---

# homenv audit

Show what was run with homenv, where, and whether a person was at a terminal.

## Synopsis

```text
homenv audit [--agents] [--tail N] [--path]
```

## Description

homenv records every command it is given in one file, `~/.config/homenv/audit.log`. `audit`
prints the newest entries.

| Recorded | Example |
|---|---|
| Time | `2026-12-24 10:31:07` |
| Terminal or not | `terminal`, or `no-terminal` for a script or an agent |
| Who started it | The agent, when homenv can tell: `claude-code`, `cursor`, `codex` or `gemini`. Otherwise the parent process, such as `zsh` |
| Folder | `/home/you/code/myapp` |
| Command | `homenv up dev`. A value after `-e` is replaced by `...` |
| How it ended | `-> ok`, `-> failed (exit 1)`. See the table below |

The file is readable by you only. When it grows past about 2 MB, homenv keeps the newest 5000
lines. `help`, `version`, `completion` and `audit` itself are not recorded.

A command is recorded when it starts, so a command that was refused is in the list too. How it
ended is added when it ends:

| Ending | Meaning |
|---|---|
| `-> ok` | It finished without an error |
| `-> failed (exit N)` | It stopped with exit status `N` |
| `-> waited for a person (exit 4)` | It needs your [`homenv approve`](approve.md) and did nothing |
| `-> interrupted` | It was stopped with Ctrl-C |
| `-> ok, used a person's approval` | A command that waits for a person ran, on your `homenv approve`. The note follows any ending |
| `-> no end recorded (still running, or stopped from outside)` | The command is still running, or it was killed before it could write its ending |

An entry written by an older homenv has no ending.

## Arguments and options

| Name | Meaning |
|---|---|
| `--agents` | Only commands that ran without a terminal. Also spelled `--no-terminal` |
| `--tail N`, `-n N` | Show the last `N` entries. Default 40 |
| `--path` | Print the path of the file and stop |

## Examples

The last 40 commands:

```bash
homenv audit
```

```text
2026-12-24 10:31:07  terminal    zsh          homenv up dev
    /home/you/code/myapp   -> ok
2026-12-24 10:42:55  no-terminal claude-code  homenv run api npm test
    /home/you/code/myapp   -> failed (exit 1)
2026-12-24 10:44:10  no-terminal claude-code  homenv destroy --yes
    /home/you/code/myapp   -> waited for a person (exit 4)
2026-12-24 10:46:02  no-terminal claude-code  homenv destroy --yes
    /home/you/code/myapp   -> ok, used a person's approval
```

What scripts and agents ran, further back:

```bash
homenv audit --agents --tail 200
```

Where the file is:

```bash
homenv audit --path
```

## How it works

1. Every homenv command appends one tab-separated line to the file before it does anything
   else, and a second line with its exit status when it ends. The file is created with access for its owner only. homenv does not write through a
   symbolic link there.
2. "Terminal" means that input and messages are connected to a terminal and
   `HOMENV_NONINTERACTIVE` is not set.
3. The agent is read from variables that the agent sets for the commands it starts. An agent
   that sets none shows up by its parent process.
4. `audit` reads the file, removes control characters and prints two lines per entry.

## Notes

- The record helps you see afterwards what an agent did. It does not stop anything.
- A program that runs as you can edit or delete the file. The permission file that ships with a
  project denies an agent reading and editing `~/.config/homenv/`. See the limits in
  [Security](../guides/security.md).
- `HOMENV_CONFIG` moves homenv's folder, and the file with it.

## See also

- [homenv approve](approve.md)
- [Coding agents](../guides/coding-agents.md)
- [Security](../guides/security.md)

---

[← homenv approve](approve.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv up →](up.md)
