---
title: homenv completion
parent: Commands
nav_order: 9
---

# homenv completion

Print the tab-completion script for your shell.

## Synopsis

```text
homenv completion bash|zsh
```

## Description

Prints a script that makes the Tab key complete homenv commands, options, environment names,
service names, templates and add-ons.

Load it from your shell profile so every new terminal has it.

## Arguments and options

| Name | Meaning |
|---|---|
| `bash` | Script for bash |
| `zsh` | Script for zsh |

## Examples

For zsh, add this line to `~/.zshrc`:

```bash
eval "$(homenv completion zsh)"
```

For bash, add this line to `~/.bashrc`:

```bash
eval "$(homenv completion bash)"
```

## How it works

The script defines one shell function, `_homenv`, and registers it with
`complete -F _homenv homenv`. For zsh it first prints three lines that load `compinit` and
`bashcompinit`, so the same function works in both shells.

Command names, option names and fixed choices (such as `ports domains both` after `--routing`)
are written into the script. Names that depend on your machine or project are asked for at the
moment you press Tab, through a hidden command:

| Call | Returns |
|---|---|
| `homenv __complete templates` | Template folders, built-in and your own |
| `homenv __complete addons` | Folders in `addons/services` of the install |
| `homenv __complete envs` | One name per `compose.<env>.yaml` in the project |
| `homenv __complete services` | Service names read from `compose.yaml` and `compose.d/*.yaml` |
| `homenv __complete added` | One name per file in `compose.d/` |

When nothing matches after `new`, `init`, `db`, `--out` or `--target`, it falls back to file
names.

## Notes

Environment and service names are completed from the project you are in.

## See also

- [Install](../getting-started/install.md)

---

[← homenv update](update.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv skill →](skill.md)
