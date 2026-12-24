# homenv

Self-contained local dev environments on Docker Compose. Build, test and run whole projects
(frontend, API, database, storage) on your own machine, and push to the cloud only when you
choose to.

- **One environment per project, per branch.** `dev` and a local `prod` run side by side.
- **Isolated.** Each project has its own containers, private network, hostnames and memory caps.
- **Nothing hidden.** All data lives in the project's `.homenv/` folder. Delete the folder and it is gone.
- **Hostnames, not ports.** `http://web.myapp-dev.localhost`, routed by one small shared proxy.
- **Agent-ready.** Ships a skill so coding agents can scaffold and operate environments.

Status: early, built for personal use. HTTPS is not included yet.

## Requirements

Docker with the Compose plugin (Docker Desktop on macOS), git, bash.

## Install

```bash
git clone <this-repo> ~/.homenv
```

Add to `~/.zshrc`:

```bash
export PATH="$HOME/.homenv/bin:$PATH"
```

Then:

```bash
homenv setup      # choose the domain suffix (default: localhost) and proxy port (default: 80)
homenv doctor
```

Updating is `git -C ~/.homenv pull`. Every project picks up the new version at once.

## Quick start

```bash
homenv new myapp ~/code/myapp --db postgres    # or sqlite (default), mysql
cd ~/code/myapp
homenv up dev          # http://web.myapp-dev.localhost
git checkout main && git merge dev && git checkout dev
homenv up prod         # http://web.myapp-prod.localhost, built from the main branch
homenv list            # everything running, with memory use
homenv stop dev        # release the memory
```

Existing project: `homenv adopt` inside it, then describe your services in `compose.yaml`.

## Commands

Run `homenv help` for the full list.

| Command | What it does |
|---|---|
| `homenv new NAME [PATH] [--db ...]` | Create a project from the template |
| `homenv adopt [PATH]` | Add homenv to an existing project without overwriting anything |
| `homenv up [ENV]` | Build and start (`dev` by default). `--all` starts every project below the current folder |
| `homenv stop` / `down [ENV]` | Stop, or stop and remove containers. Data is kept |
| `homenv status [--json]` / `url` | State and URLs |
| `homenv logs`, `run`, `exec`, `build` | Day-to-day work inside the environment |
| `homenv validate` | Check the compose files against the rules below |
| `homenv check` | Run `.homenv/check.sh`: lint, tests, production build |
| `homenv destroy [--data]` | Remove a project's containers, images and build files |
| `homenv list` | Every environment on the machine |
| `homenv proxy up\|down\|status` | The shared proxy |
| `homenv skill install` | Link the agent skill into `~/.claude/skills` |

## How a project is laid out

```
myapp/
├── .homenv/
│   ├── config        tracked: PROJECT, ROUTES, PROD_BRANCH, optional DOMAIN
│   ├── check.sh      tracked: what `homenv check` runs
│   └── data/ build/ run/     git-ignored: databases, prod source snapshot, generated files
├── compose.yaml          services shared by all environments
├── compose.dev.yaml      dev: source bind-mounted, live reload
├── compose.prod.yaml     prod: self-contained images
├── env/dev.env, prod.env tracked settings (secrets go in env/*.local.env, ignored)
└── apps/...
```

Rules, enforced by `homenv validate`:

1. Every service has a `mem_limit`.
2. No named volumes: data is bind-mounted under `${HOMENV_DATA}`.
3. No published ports: routed services are listed in `ROUTES` as `service:port`.

A project is any folder with `.homenv/config`, so standalone repos, monorepos with one product,
monorepos with several products (one config each) and multi-repo systems all work. See
[skills/homenv/references/layouts.md](skills/homenv/references/layouts.md).

## Branches

`dev` runs your working tree. `prod` is built from the last commit on `main`, exported to
`.homenv/build/prod/src`, so you never switch branches to run it. In a git worktree the
environment gets its own name, URLs and data. Details:
[skills/homenv/references/branching.md](skills/homenv/references/branching.md).

## Custom domains

`localhost` needs no setup. For anything else, names must resolve to `127.0.0.1`:

- **`test`** (recommended alternative): run a local DNS responder for `*.test`, for example
  dnsmasq with `address=/test/127.0.0.1`, and create `/etc/resolver/test` containing
  `nameserver 127.0.0.1`. This needs administrator rights once.
- **A domain you own**: add a wildcard DNS record such as `*.dev.example.com -> 127.0.0.1`,
  then `homenv setup --domain dev.example.com`. Lookups then need an internet connection.

Avoid `.local` (clashes with macOS network discovery) and `.dev` (browsers force HTTPS).

## Resources

Stopped environments use no memory. On macOS all containers share Docker's VM: give it 6–8 GB
on a 16 GB machine, and leave Docker Desktop's Resource Saver on so the VM sleeps when nothing
runs. Keep Docker Desktop's Kubernetes off; it uses memory permanently.

## Using it with coding agents

- Each project gets `AGENTS.md`, `CLAUDE.md` and `.claude/settings.json` that pre-approves the
  non-destructive `homenv` commands.
- `homenv skill install` links [skills/homenv](skills/homenv) into `~/.claude/skills`. Pass
  `--target DIR` for another agent's skills folder.
- This repository is also laid out as a Claude Code plugin (`.claude-plugin/plugin.json`).

## Without homenv

A project still runs with plain Compose if homenv is unavailable:

```bash
HOMENV_DATA="$PWD/.homenv/data/dev" HOMENV_ENV=dev \
  docker compose -p myapp-dev --env-file env/dev.env -f compose.yaml -f compose.dev.yaml up
```

You lose the hostnames (publish ports yourself) but nothing else.

## Removing a project

```bash
homenv destroy        # containers, images, build files; add --data to delete databases too
rm -rf ~/code/myapp
```
