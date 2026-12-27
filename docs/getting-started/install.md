---
title: Install
parent: Getting started
nav_order: 1
---

# Install

homenv is one shell script. The package is `@arcstack/homenv` and the command is `homenv`.
Every method below gives you the same command. Pick one.

homenv is in beta. A beta version looks like `0.9.0-beta.1` and is published under the `beta`
tag, so you ask for it by name.

## Requirements

| Need | Notes |
|---|---|
| macOS or Linux | The package installs on these two only |
| Docker with the Compose plugin | Docker Desktop on macOS. Other Docker engines work on Linux |
| git | Used for branches, the prod snapshot and worktrees |
| bash and curl | Already on macOS and most Linux systems |
| Node.js or Deno | Only for the package installs below |

## npm

```bash
npm install -g @arcstack/homenv@beta
```

| To | Run |
|---|---|
| Try it once, with no install | `npx @arcstack/homenv@beta doctor` |
| Keep it inside one project | `npm install --save-dev @arcstack/homenv@beta`, then `npx homenv doctor` there |

With nvm, a global package belongs to the Node version that was active at install. After
`nvm use` of another version, install it again there.

## pnpm

```bash
pnpm add -g @arcstack/homenv@beta
```

Inside one project: `pnpm add -D @arcstack/homenv@beta`, then `pnpm exec homenv doctor`.

## yarn

```bash
yarn global add @arcstack/homenv@beta
```

Inside one project: `yarn add -D @arcstack/homenv@beta`, then `yarn homenv doctor`.
`yarn global` is a command of Yarn 1.

## Deno

```bash
deno install -g -A -n homenv jsr:@arcstack/homenv@VERSION
```

Replace `VERSION` with the version on the [Release](../release.md) page, for example
`0.9.0-beta.1`. JSR has no `beta` tag, so you name the version. To run it once:

```bash
deno run -A jsr:@arcstack/homenv@VERSION doctor
```

On the first run of a version, the Deno module downloads that release from JSR, checks it
against the published checksum and unpacks it into `~/.cache/homenv/jsr/VERSION`. homenv itself
still runs in bash.

## GitHub Packages

The same package, under the arcstack organization. It is private unless the organization makes
it public: you need access and a GitHub token with the `read:packages` scope.

```bash
npm login --scope=@arcstack --registry=https://npm.pkg.github.com
```

```bash
npm install -g @arcstack/homenv@beta
```

## git

```bash
git clone https://github.com/factman/homenv ~/.homenv
```

```bash
~/.homenv/install.sh
```

The installer adds homenv's `bin` folder to your PATH in `~/.zshrc` or `~/.bashrc`, and turns on
Tab completion. Open a new terminal afterwards.

| To | Do |
|---|---|
| Move from the cloned development line to the latest release | `homenv update` |
| Install a chosen version | `git clone --branch v0.6.0 https://github.com/factman/homenv ~/.homenv` |
| Have the installer print the PATH line and not write it | Set `HOMENV_NO_PROFILE=1` |
| Skip Tab completion | Set `HOMENV_NO_COMPLETION=1` |

## After installing

```bash
homenv setup
```

```bash
homenv doctor
```

[`homenv setup`](../commands/setup.md) asks how you want to reach your apps and stores the
answers. [`homenv doctor`](../commands/doctor.md) confirms everything is in place.

## Check what you installed

```bash
homenv verify
```

On a package, [`homenv verify`](../commands/verify.md) checks that the release's checksum list
is signed by the release key and that every file matches the list.

## Tab completion

The git installer turns it on. For a package install, or to change it later:

```bash
homenv completion install
```

```bash
homenv completion uninstall
```

`homenv setup` also offers it when it is not set up. See
[`homenv completion`](../commands/completion.md).

## The short name: henv

`henv` is installed next to `homenv` and is the same command: `henv up` is `homenv up`. The
documentation, scripts and AI agents use the full name.

## Update

```bash
homenv update
```

| Command | Result |
|---|---|
| `homenv update --check` | Only says whether there is a newer release |
| `homenv update` | Moves to the newest release. For an npm install it runs the install for you |
| `homenv update --global` or `--local` | Says which npm install you mean: the machine's or the project's |
| `homenv update --to v0.6.0` | That release, and stays there |
| `homenv update --main` | A git install only: the development line, not a release |

Every project uses the new version at once. Releases after 0.7.0 are signed, and
`homenv update` accepts a release only when its signature checks out. With Deno, `homenv update`
prints the command for the new version. With a global pnpm or yarn install, running the install
command again always works. See [`homenv update`](../commands/update.md).

## Uninstall

1. Run [`homenv destroy`](../commands/destroy.md) in each project you want cleaned up.
2. Run `homenv proxy down`.
3. Remove the command: `npm uninstall -g @arcstack/homenv` (or the pnpm, yarn or Deno
   equivalent). For a git install, delete `~/.homenv` and remove the PATH line from your shell
   profile.
4. Delete `~/.config/homenv`.

---

[← Getting started](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Concepts →](concepts.md)
