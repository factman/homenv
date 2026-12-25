---
title: Developing homenv
parent: Guides
nav_order: 14
---

# Developing homenv

Notes for working on homenv itself.

## Layout of the repository

| Path | What it holds |
|---|---|
| `bin/homenv` | The whole command: one bash script, written for bash 3.2 and later |
| `templates/` | Project templates. `_common/` is copied into every new project |
| `addons/services/` | The services offered by [`homenv add`](../commands/add.md) |
| `addons/init/` | The starter files for [`homenv init`](../commands/init.md) |
| `proxy/` | The shared proxy's compose files |
| `schema/` | Editor schema for `homenv.yaml` |
| `skills/homenv/` | The agent skill |
| `docs/` | This site |
| `test/run.sh` | The tests |

## Tests

```bash
test/run.sh
```

runs the fast tests: settings parsing, every template, every add-on, completion. No container
is started and it takes about a minute.

```bash
test/run.sh --docker
```

also validates every template and add-on with Docker Compose, then builds and runs a real
project: dev, prod, variables, an add-on, database backup and copy, destroy. It needs a running
Docker and takes a few minutes.

Name one or more groups to run only those: `basics`, `yaml`, `templates`, `addons`, `env`,
`completion`, `compose`, `docker`.

The tests use a throwaway folder and their own homenv settings, so your projects and your
machine-wide settings are not touched. The Docker tests do start and stop the shared proxy.

The same suite runs on GitHub for every push: the full run on Linux, the fast one on macOS.

## Adding an add-on

Create `addons/services/<name>/` with:

| File | Content |
|---|---|
| `addon.conf` | `DESCRIPTION`, `KIND`, and optionally `ROUTE` (the port of its web page), `GIVES` (variables a connected service receives), `SETTINGS` (variables that tune it) |
| `service.yaml` | The service, indented as it sits under `services:`. Use `__NAME__` for its name |
| `connect.yaml` | Optional. What a connected service gets: its `environment:` and `depends_on:` |

Give it a `mem_limit`, keep data under `${HOMENV_DATA}/__NAME__`, and give every setting a
default so it works as added. `test/run.sh addons compose` checks it.

## Releasing

1. In `CHANGELOG.md`, rename `## Unreleased` to `## 0.8.0 - DATE`. Commit.
2. Run `test/run.sh --docker`.
3. Run `scripts/release.sh 0.8.0`. It sets the version in `bin/homenv` and
   `.claude-plugin/plugin.json`, writes `release/SHA256SUMS` and `docs/_data/release.yml` (what
   the [Release](../release.md) page shows), commits, creates the tag `v0.8.0` signed with your
   SSH key, and checks the signature against `release/allowed_signers`. Run without a terminal
   and with a key that has a passphrase, it stops after the commit and prints the commands
   that create the tag.
4. Run what it tells you to: push `main`, push the tag, then create the GitHub release with
   `gh release create`. `scripts/release.sh notes 0.8.0` prints that version's section of
   `CHANGELOG.md`, which becomes the release notes.

The signing key is the one in git's `user.signingkey` (set once with
`git config user.signingkey ~/.ssh/YOUR_KEY`), or `HOMENV_SIGNING_KEY`. Its public half must be in
`release/allowed_signers`. To change keys, add the new public key to that file in a release
signed with the old key; from the next release on, either key is accepted, and the old one can
be removed a release later. `scripts/release.sh sums` only rewrites the checksum list. `docs/_data/release.yml` is not in
that list, because it holds the list's own checksum.

[`homenv update`](../commands/update.md) on other machines moves to the newest tag that starts
with `v`, so a change reaches users only when it is tagged. `homenv update --main` follows
`main` instead. `update` accepts only signed releases.

The images homenv starts are pinned in three places: `IMAGE_*` at the top of `bin/homenv`,
`proxy/compose.yaml`, and each add-on's `service.yaml`. Raise them in a release, and list the
change in `CHANGELOG.md`.

---

[← Troubleshooting](troubleshooting.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Home →](../index.md)
