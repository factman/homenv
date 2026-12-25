---
title: Install
parent: Getting started
nav_order: 1
---

# Install

homenv is one shell script. Installing it means cloning the repository and putting its `bin`
folder on your PATH.

## Requirements

| Need | Notes |
|---|---|
| Docker with the Compose plugin | Docker Desktop on macOS. Other Docker engines work on Linux |
| git | Used for branches, the prod snapshot and worktrees |
| bash and curl | Already on macOS and most Linux systems |

Nothing else. The certificate tool for HTTPS is downloaded by homenv if you turn HTTPS on.

## Steps

```bash
git clone https://github.com/factman/homenv ~/.homenv
```

```bash
~/.homenv/install.sh
```

The installer adds homenv's `bin` folder to your PATH, in `~/.zshrc` or `~/.bashrc`. Set
`HOMENV_NO_PROFILE=1` to have it print the line instead of writing it.

Open a new terminal, then:

```bash
homenv setup
```

```bash
homenv doctor
```

[`homenv setup`](../commands/setup.md) asks how you want to reach your apps and stores the
answers. [`homenv doctor`](../commands/doctor.md) confirms everything is in place.

## Tab completion

The installer turns it on: next to the PATH line it adds one line to your shell profile
(`~/.zshrc`, or `~/.bash_profile` / `~/.bashrc` for bash) that loads completion in every new
terminal. Nothing else is needed.

- Skip it at install with `HOMENV_NO_COMPLETION=1`. `HOMENV_NO_PROFILE=1` leaves the profile
  alone altogether.
- Turn it on or off later with `homenv completion install` and `homenv completion uninstall`.
  [`homenv setup`](../commands/setup.md) also offers it when it is not set up.

See [`homenv completion`](../commands/completion.md).

## The short name: henv

`henv` is installed next to `homenv` and is the same command: `henv up`, `henv logs`,
`henv stop`. Tab completion covers it too. It is a convenience for typing; nothing depends on
it. The documentation, scripts and AI agents use the full name `homenv`, which cannot be
mistaken for another program.

## Updating

```bash
homenv update
```

Every project uses the new version at once, because the command is global.
`homenv update --check` only tells you whether there is one.

To stay on one version, pin it: `homenv update --to v0.6.0`. A plain `homenv update` returns to
the latest. To install a chosen version from the start, set `HOMENV_REF` when you run the
installer:

```bash
HOMENV_REF=v0.6.0 ~/.homenv/install.sh
```

See [`homenv update`](../commands/update.md).

## Uninstalling

Run [`homenv destroy`](../commands/destroy.md) in each project you want cleaned up, then
`homenv proxy down`, delete `~/.homenv` and `~/.config/homenv`, and remove the PATH line.

---

[← Getting started](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Quick start →](quick-start.md)
