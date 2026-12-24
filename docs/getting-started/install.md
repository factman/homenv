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

Add this line to `~/.zshrc` (or `~/.bashrc`):

```bash
export PATH="$HOME/.homenv/bin:$PATH"
```

Open a new terminal, then:

```bash
homenv setup
```

```bash
homenv doctor
```

[`homenv setup`](../commands/setup.md) asks how you want to reach your apps and stores the
answers. [`homenv doctor`](../commands/doctor.md) confirms everything is in place.

## Updating

```bash
git -C ~/.homenv pull
```

Every project uses the new version at once, because the command is global.

## Uninstalling

Run [`homenv destroy`](../commands/destroy.md) in each project you want cleaned up, then
`homenv proxy down`, delete `~/.homenv` and `~/.config/homenv`, and remove the PATH line.

---

[← Getting started](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Quick start →](quick-start.md)
