---
title: homenv verify
parent: Commands
nav_order: 11.5
---

# homenv verify

Check that the copy of homenv on this machine is a genuine release and that none of its files
were changed.

## Synopsis

```bash
homenv verify
```

## Description

`verify` answers three questions about the folder homenv runs from:

| Check | Passes when |
|---|---|
| Release | The version checked out is a release tag signed by a release key, or one of the releases up to 0.7.0 at its known commit |
| Files | No file was added or changed since that version was checked out |
| Checksums | Every file matches `release/SHA256SUMS` (releases after 0.7.0) |

A copy installed as a package (npm, npx, JSR, GitHub Packages) has no git tag, so it is checked
another way:

| Check | Passes when |
|---|---|
| Release | `release/SHA256SUMS.sig` is a signature over the checksum list by a release key |
| Checksums | Every file in the package matches `release/SHA256SUMS` |

The list also names files a package leaves out, such as the docs and tests; those are not
compared. `package.json` is not compared either, because each registry carries its own package
name in it.

It exits with status 1 when a check fails on a release. On a development copy (one that is ahead
of the newest release) there is no signature to check; it lists the changed files and exits 0.

Run it when you want to be sure nothing altered homenv or the agent skill it ships, for example
after another tool had access to your home folder. [`homenv doctor`](doctor.md) shows the release
line of the same check.

## Arguments and options

None.

## Examples

```text
$ homenv verify
release v0.8.0: genuine (signed by a release key)
files: unchanged since checkout
checksums: all 212 files match release/SHA256SUMS
```

## How it works

1. It finds the tag that points at the checked-out commit.
2. It runs `git verify-tag` with `release/allowed_signers` from the running copy as the list of
   accepted keys. Signatures are SSH signatures; `ssh-keygen` does the check.
3. It runs `git status` to list changed and added files.
4. It checks each file against `release/SHA256SUMS` with `sha256sum` or `shasum`.

See also [`homenv update`](update.md) and [Security](../guides/security.md).

---

[← homenv doctor](doctor.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv approve →](approve.md)
