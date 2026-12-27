---
title: Developing homenv
parent: Guides
nav_order: 14
---

# Developing homenv

Notes for working on homenv itself.

## In short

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

## Run the tests

```bash
test/run.sh
```

The fast tests: no container is started, about a minute.

```bash
test/run.sh --docker
```

Also builds and runs a real project. It needs a running Docker and takes a few minutes.

Name one or more groups to run only those: `basics`, `yaml`, `templates`, `addons`, `env`,
`completion`, `compose`, `docker`.

## Release

| Step | Command |
|---|---|
| Rename `## Unreleased` in `CHANGELOG.md`, commit | |
| Test | `test/run.sh --docker` |
| Version, checksums, signature, tag | `scripts/release.sh 0.8.0` |
| Push `main` and the tag, create the GitHub release | What the script tells you |
| Publish the packages | `scripts/publish.sh all` |

## Take part

homenv is open source under the Apache License 2.0. `CONTRIBUTING.md` in the repository says
how to send a change, and `SECURITY.md` how to report a security problem.

## Good to know

- The tests use a throwaway folder and their own settings. Your projects are not touched.
- The Docker tests start and stop the shared proxy, so they refuse to start while it is in
  use. Run `homenv stop --global` first.
- A change reaches users only when it is tagged: `homenv update` moves to the newest signed
  release tag.
- `scripts/publish.sh` holds no tokens and refuses anything but a clean tree at a signed
  release tag.

## More detail

- [Developing and releasing homenv](../reference/developing.md): adding an add-on, the release
  steps in full, packages, the signing key, pinned images.

---

[← Troubleshooting](troubleshooting.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Reference →](../reference/index.md)
