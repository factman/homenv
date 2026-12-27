# Contributing to homenv

Thank you for helping. homenv is one bash script with templates, add-ons, docs and tests.

## Before you start

- For a bug, open an issue with the command you ran, what you expected and what happened.
  `homenv doctor` and `homenv version` output helps.
- For a new feature, open an issue first, so the idea can be agreed before you write it.
- For a security problem, do not open an issue. Follow [SECURITY.md](SECURITY.md).

## Set up

You need Docker with the Compose plugin, git and bash. Clone the repository and run homenv
from the clone:

```bash
git clone https://github.com/factman/homenv.git
```

```bash
homenv/bin/homenv doctor
```

## Rules for a change

| Rule | Why |
|---|---|
| `bin/homenv` runs on bash 3.2 | That is the bash macOS ships. No associative arrays, no `mapfile`, no `${var,,}` |
| Every change has a test in `test/run.sh` | The tests are the gate for a release |
| A change a user can see has a line in `CHANGELOG.md` under `## Unreleased` | |
| A changed command or setting is changed in `docs/` and in `skills/homenv/` too | Agents work from the skill alone |
| Docs are plain English, short, with tables where they help | |
| No secret, token or personal path in any file | |

## Run the tests

```bash
test/run.sh
```

The fast tests: no container is started, about a minute.

```bash
test/run.sh --docker
```

Also builds and runs real projects. It needs a running Docker, takes several minutes, and
refuses to start while the shared proxy is in use (`homenv stop --global` first).

Both must pass before you open a pull request.

## Pull requests

- One subject per pull request, with a title that says what changes for a user.
- Say how you tested it.
- By sending a pull request you agree that your contribution is licensed under the
  [Apache License 2.0](LICENSE), like the rest of homenv.

More on the layout of the repository and on releases:
[Developing homenv](docs/guides/developing.md).
