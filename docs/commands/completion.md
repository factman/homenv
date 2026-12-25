---
title: homenv completion
parent: Commands
nav_order: 9
---

# homenv completion

Turn Tab completion on or off in your shell, or print its script.

## Synopsis

```text
homenv completion install | uninstall
homenv completion bash|zsh
```

## Description

Prints a script that makes the Tab key complete homenv commands, options, environment names,
service names, templates and add-ons.

The installer and [`homenv setup`](setup.md) turn it on for you, so most people never run this
command. `install` does the same by hand: it adds one line to your shell profile so every new
terminal has completion. `uninstall` takes that line out again.

Completion covers the short name `henv` as well.

Names offered on Tab come from your files: environments, services, templates and add-ons. The
hidden helper behind the script, `homenv __complete`, drops any name that is not made of plain
characters (letters, digits, dots, dashes and underscores, starting with a letter or digit), so
a file with an odd name cannot make the shell run something when you press Tab.

## Arguments and options

| Name | Meaning |
|---|---|
| `install` | Add completion to the profile of your shell (`$SHELL`): `~/.zshrc` for zsh, `~/.bash_profile` on macOS or `~/.bashrc` on Linux for bash. Does nothing if it is already there |
| `uninstall` | Remove what `install` added |
| `bash` | Print the script for bash |
| `zsh` | Print the script for zsh |

## Examples

Turn it on, then open a new terminal:

```bash
homenv completion install
```

To load it yourself, in a profile homenv does not know about:

```bash
eval "$(homenv completion zsh)"
```

## How it works

The script defines one shell function, `_homenv`, and registers it with
`complete -F _homenv homenv henv`. For zsh it first prints three lines that load `compinit` and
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

`install` appends two lines to the profile: the comment `# homenv tab completion` and
`command -v homenv >/dev/null 2>&1 && eval "$(homenv completion zsh)"` (or `bash`). The comment
is how it recognises its own line, so running it twice adds nothing and `uninstall` removes
exactly those two lines. A shell other than bash or zsh gets a warning and no change.

## Notes

Environment and service names are completed from the project you are in.

## See also

- [Install](../getting-started/install.md)

---

[← homenv update](update.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv skill →](skill.md)
