---
title: Install
parent: Getting started
nav_order: 1
---

# Install

homenv is one shell script. There are three ways to get it: as a package from npm, as a package
from JSR for Deno, or as a git checkout. The package is `@arcstack/homenv`; the command it
installs is `homenv`. All three give you the same `homenv` command.

homenv is in beta. A beta version looks like `0.9.0-beta.1`, and every package is published
under the `beta` tag, so you ask for it by name.

## Requirements

| Need | Notes |
|---|---|
| Docker with the Compose plugin | Docker Desktop on macOS. Other Docker engines work on Linux |
| git | Used for branches, the prod snapshot and worktrees |
| bash and curl | Already on macOS and most Linux systems |
| Node.js with npm, or Deno | Only for the package installs below |

Nothing else. The certificate tool for HTTPS is downloaded by homenv if you turn HTTPS on.

## With npm

```bash
npm install -g @arcstack/homenv@beta
```

This works the same whether Node.js comes from nvm, Homebrew or an installer. With nvm, a global
package belongs to the Node version that was active when you installed it: after `nvm use` of
another version, install it again there, or bring your global packages along with
`nvm install NEW --reinstall-packages-from=OLD`.

To keep homenv inside one project instead of installing it for the whole machine, add it to
that project and run it with npx there:

```bash
npm install --save-dev @arcstack/homenv@beta
```

```bash
npx homenv doctor
```

To run it once without installing, use npx:

```bash
npx @arcstack/homenv@beta doctor
```

npx downloads the package into npm's cache and runs it from there. That suits a first look.
For daily use install it, so `homenv` is a command of its own and Tab completion can find it.

[`homenv update`](../commands/update.md) asks the registry for the newest version and installs
it: globally for a global install, into the project for a copy inside one. `homenv update --check`
only reports. Use `--global` or `--local` to say which install you mean.

## With Deno

```bash
deno install -g -A -n homenv jsr:@arcstack/homenv@VERSION
```

Or run it once:

```bash
deno run -A jsr:@arcstack/homenv@VERSION doctor
```

Replace `VERSION` with the version on the [Release](../release.md) page, for example
`0.9.0-beta.1`. JSR has no `beta` tag: a beta is a pre-release version there, and you name it.

The JSR package is a small Deno module. On the first run of a version it downloads that
release's archive from JSR, checks it against the checksum published with the module, and
unpacks it into `~/.cache/homenv/jsr/VERSION`. homenv itself still runs in bash.

## From GitHub Packages

The same package is also on GitHub Packages, under the arcstack organization. It is private
unless the organization makes it public: you need access to it there and a GitHub token with
the `read:packages` scope.

```bash
npm login --scope=@arcstack --registry=https://npm.pkg.github.com
```

```bash
npm install -g @arcstack/homenv@beta
```

## Check what you installed

```bash
homenv verify
```

On a package, [`homenv verify`](../commands/verify.md) checks that the release's checksum list
is signed by the release key and that every file in the package matches the list.

## With git

```bash
git clone https://github.com/factman/homenv ~/.homenv
```

```bash
~/.homenv/install.sh
```

Run this way, the installer uses the checkout you just cloned as it is, which is the
development line. Run `homenv update` afterwards to move to the latest release. When the
installer does the download itself (the one-line install, once the repository is public), it
checks out the latest release tag, and falls back to the development line only when there is no
release yet.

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

`homenv update` moves to the newest release. Every project uses the new version at once,
because the command is global. `homenv update --check` only tells you whether there is one.

| Command | Moves homenv to |
|---|---|
| `homenv update` | The newest release |
| `homenv update --to v0.6.0` | That release, and stays there |
| `homenv update --main` | The development line: the newest code, not a release |

A copy that is ahead of the newest release, such as a development checkout, is left alone.
Releases after 0.7.0 are signed. `homenv update` and the installer accept a release only when its
signature checks out; [`homenv verify`](../commands/verify.md) checks the copy you have.

To install a chosen version from the start, clone that tag:

```bash
git clone --branch v0.6.0 https://github.com/factman/homenv ~/.homenv
```

`HOMENV_REF` does the same when the installer does the download itself: it names the branch or
tag to install, and the default is the latest release. It has no effect on a checkout that
already exists.

See [`homenv update`](../commands/update.md).

## Uninstalling

Run [`homenv destroy`](../commands/destroy.md) in each project you want cleaned up, then
`homenv proxy down`, delete `~/.homenv` and `~/.config/homenv`, and remove the PATH line.

---

[← Getting started](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Quick start →](quick-start.md)
