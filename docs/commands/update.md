---
title: homenv update
parent: Commands
nav_order: 8
---

# homenv update

Move homenv to the latest release, to a chosen version, or to the development line.

## Synopsis

```text
homenv update [--check] [--beta] [--global | --local] [--to VERSION [--allow-unsigned] | --main]
```

## Description

Fetches the newest release into the folder homenv was installed in and switches to it. Every
project uses the new version at once, because the command is global.

| Form | What it does |
|---|---|
| `homenv update` | Moves to the newest release tag |
| `homenv update --check` | Only says whether a newer release is available |
| `homenv update --beta` | Counts betas (`vX.Y.Z-beta.N`) as releases. A copy that is itself a beta does this without the option |
| `homenv update --to VERSION` | Switches to one release and stays there, for a team that wants everyone on the same version, or to go back after a bad update |
| `homenv update --main` | Follows the development line: the newest code, which is not a release |

A plain `homenv update` after `--to` moves to the newest release again.

## A copy installed as a package

A copy from npm or JSR has no git history to move along, so `update` asks the registry which
version is newest and installs it with the tool that installed this copy. What it does depends
on where the copy sits:

| This copy is | `homenv update` |
|---|---|
| A global npm install | Runs `npm install -g @arcstack/homenv@VERSION` |
| Inside a project's `node_modules` | Runs the install in that project, with the tool whose lock file is there: `npm install`, `pnpm add`, `yarn add` or `bun add`. A development dependency stays one |
| Run through npx | Installs nothing; prints the `npx` command for the new version |
| From JSR, with Deno | Installs nothing; prints the `deno install` and `deno run` commands with the new version filled in |

It prints which install it is about to change and the exact command before running it. After
the install it runs [`homenv verify`](verify.md) on the new copy and refreshes the agent skill
copies.

| Form | What it does on a package |
|---|---|
| `homenv update --check` | Asks the registry and says whether a newer version is available. Installs nothing |
| `homenv update --global` | Updates the global install, even when the copy you ran is inside a project |
| `homenv update --local` | Updates the copy in a project. From a global copy, run it in the folder that holds the project's `package.json` |
| `homenv update --to VERSION` | Installs that version |

A copy that is a beta is offered betas and releases; `--beta` does the same for a copy that is
not. `--main` is for git checkouts only. `--global` and `--local` are for packages only.

`update` contacts the registry only when you run it. homenv never checks for new versions on its
own.

A copy that is ahead of the newest release, such as a development checkout, is left alone:
`update` says so and changes nothing.

It refuses to change a copy that has local changes.

After it has moved to another version, it refreshes the agent skill in every folder that
[`homenv skill install`](skill.md) copied it into, and prints
`Updated the agent skill in <folder>/homenv.` for each.

A release is a tag of the form `vX.Y.Z`, or `vX.Y.Z-beta.N` for a beta, signed with a key listed in `release/allowed_signers`.
`update` checks the signature against the list in the copy you are running, before it changes
anything, and stops if the tag is unsigned or signed with another key. Releases up to 0.7.0 were
made before signing and are accepted only at their exact commits. Switching to one of them with
`--to` also needs `--allow-unsigned`, because they lack later security fixes:

```text
error: v0.6.0 was made before releases were signed, and it lacks later security fixes. To install it anyway: homenv update --to v0.6.0 --allow-unsigned
```
 `--main` is not a release and
is not checked. [`homenv verify`](verify.md) checks the copy you have. See
[Security](../guides/security.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `--check` | Only report. Prints `Release vX is available` when there is a newer release. With `--main` it reports new changes on the development line |
| `--to VERSION` | Switch to a release tag, such as `v0.8.0`, and stay there |
| `--allow-unsigned` | With `--to`: accept a release from before signing (v0.1.0 to v0.7.0) |
| `--main` | Follow the development line instead of releases |

`--to` and `--main` are two different choices. Give one of them.

## Examples

See if there is a new release:

```bash
homenv update --check
```

Update to it:

```bash
homenv update
```

Go back to an older version. One from before signing needs the extra flag:

```bash
homenv update --to v0.6.0 --allow-unsigned
```

Return to the newest release:

```bash
homenv update
```

Follow the development line:

```bash
homenv update --main
```

## How it works

homenv is installed as a git checkout, and a release is a git tag named `v<version>`.

1. It checks that the install folder is a git repository. If not, it stops and tells you to
   reinstall with `install.sh`.
2. It runs `git fetch --tags origin`.
3. With `--to VERSION` it checks that the tag exists (if not, it lists the versions that do),
   stops if `git status` shows a local change, verifies the tag's signature if it has one,
   stops for a release from before signing unless `--allow-unsigned` is given, and runs
   `git checkout` on the tag. It stops here.
4. With `--main`: if the install folder is on a release (no branch checked out), `--check` says
   so and stops; otherwise `update` checks out the main branch. It then counts the commits the
   upstream branch has that your copy does not. Zero means up to date. With `--check` it reports
   that number and stops. Otherwise it stops on a local change, and runs `git merge --ff-only`
   to the upstream branch. It never creates a merge commit. It stops here.
5. Otherwise it takes the newest tag that starts with `v`, sorted as a version. If the install
   folder is exactly on that tag, it says `homenv X (vX) is the latest release` and stops.
6. If the install folder holds that tag's commit plus newer ones, it is a development checkout.
   `update` says `This copy is ahead of the latest release` and changes nothing.
7. With `--check` it prints `Release vX is available` and stops.
8. It stops if `git status` shows any local change in the install folder.
9. It verifies the tag's signature if it has one. A failed check stops the update with
   the reason, for example `vX is not signed by a release key, so nothing was changed. If you trust it anyway, check it out with git yourself.`
10. It runs `git checkout` on the tag. The install folder is then on no branch.
11. After a change of version, in this form and with `--to` and `--main`, the new copy of
    homenv copies its skill again into each folder listed in `~/.config/homenv/skill-targets`
    that still holds a copy. A folder where the skill is a link, or is gone, is left alone.

The git commands run with hooks, the file system monitor and pagers switched off, like every
git command homenv runs.

When a script or a coding agent starts `homenv update` without a terminal, every form except
`--check` waits for you: it stops with `This command waits for a person` until you ran
[`homenv approve`](approve.md) in your own terminal.

Nothing in Docker changes, and running environments are not touched. The pinned images of the
proxy, the tunnels and the add-ons change only when a release changes them, so they take effect
at the next `homenv up`, `homenv proxy up` or `homenv publish`.

## Notes

What changed in each version is listed in `CHANGELOG.md` at the top of the repository.

When the installer downloads homenv itself, it installs the newest release as well. To get
another version or a branch that way, set `HOMENV_REF` for the installer, for example
`HOMENV_REF=v0.6.0` or `HOMENV_REF=main`. The installer leaves an existing checkout as it is.
See [Install](../getting-started/install.md).

A copy with no release tags at all cannot update this way. `update` says so and points to
`homenv update --main`.

## See also

- [Install](../getting-started/install.md)
- [Security](../guides/security.md)

---

[← homenv proxy](proxy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv completion →](completion.md)
