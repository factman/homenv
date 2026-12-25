---
title: homenv package
parent: Commands
nav_order: 27.5
---

# homenv package

Build an environment into Docker images and a bundle that run on any Docker host.

## Synopsis

```text
homenv package [ENV] [--tag TAG] [--registry NAME] [--push] [--platform P] [--save]
               [--working-tree | --from REF]
```

## Description

Compiles an environment into self-contained images: your code, its dependencies and the command
that starts it are all inside. The images need neither homenv nor your project folder to run.

`homenv package` builds and bundles. It does not put anything on a server: you copy the bundle
there, or push the images to a registry with `--push`.

Each run produces two things:

| Result | What it is |
|---|---|
| Images | One per service that has a Dockerfile. A project with one such service gives `<project>:<tag>`; with several, `<project>-<service>:<tag>` |
| A bundle | `.homenv/package/<env>/`: a plain `compose.yaml`, two settings files (`.env` and `app.env`), and a `README.txt`. Copy it to a server and run `docker compose up -d` |

`ENV` defaults to `prod`. Any environment can be packaged, `dev` included.

### The two settings files

| File | Who reads it | What is in it |
|---|---|---|
| `.env` | Docker Compose only, to fill the `${NAME}` places in `compose.yaml`. Nothing in it is passed into a container | The `config:` settings from `homenv.yaml`, `HOMENV_DATA=./data`, the other `HOMENV_*` values, the port and address of each routed service, a `REQUIRED` list of passwords and keys with empty values, such as `POSTGRES_PASSWORD=`, and a commented list of the other names `compose.yaml` refers to. Written with mode 600 |
| `app.env` | Your app. It is passed into the containers of your own services, and not into added services such as a database | The *names* of the variables found in your `.env` files, commented out and with no values. Written with mode 600 |

Every name in the commented list of `.env` has a working default.

**Values from your `.env` files are never copied**, so no secret from your machine ends up in
the bundle or in an image. Fill in `app.env` on the server.

### Safe by default

A bundle goes to a machine that other people can reach, so it is stricter than your local
environment:

| In the bundle | Detail |
|---|---|
| Passwords and keys have no default | Locally, an added database starts with the password `localdev`. In the bundle every `${NAME:-default}` whose name looks like a secret becomes `${NAME:?set NAME in .env}`. The names are listed in `.env` under a `REQUIRED` heading with empty values, and `docker compose up` refuses to start until each one is set |
| Only your own services are published | A routed service of yours gets a port on the server's network. The routed pages of added services (Adminer, the Mailpit inbox, the RabbitMQ console, the Meilisearch preview) are bound to `127.0.0.1` on the server. Reach them through an SSH tunnel |
| `no-new-privileges` on every service | A process in a container cannot gain more rights than it started with. This is set in the bundle whatever `no_new_privileges` says in `homenv.yaml` |
| `.env` and `app.env` are private | Both are written with mode 600, readable by their owner only |

A name looks like a secret when it contains `PASSWORD`, `PASSWD`, `SECRET`, `TOKEN`,
`CREDENTIAL`, `APIKEY` or `JWT`, contains `KEY` at its end or before an underscore (`API_KEY`,
`KEY_ID`), or ends in `_PASS`, `_PWD`, `_SALT` or `_DSN`. `README.txt` in the bundle repeats
these points.

### `.env` files never go into an image

An image is copied to other machines, so a build must not pick up your variable files. The
templates' `.dockerignore` has these lines, and [`homenv init`](init.md) adds them:

```text
.env
.env.*
!.env.example
**/.env
**/.env.*
!**/.env.example
```

The `**/` lines cover `.env` files in sub-folders, such as `apps/api/.env`.

`homenv package` checks each folder that a service of the environment is built from. It finds
every `.env` and `.env.*` file there, sub-folders included, other than `.env.example`. Then it
replays the whole `.dockerignore` of that folder, or `Dockerfile.dockerignore` when there is
one, against each file, and honours `!` lines. If one file would still be copied, it refuses:

```text
error: this build would copy .env files from /path/to/myapp, secrets included, into the image. Add these lines to /path/to/myapp/.dockerignore (and remove any line that brings them back) and run it again:
.env
.env.*
!.env.example
**/.env
**/.env.*
!**/.env.example
```

So listing only `.env`, or bringing a file back with a line such as `!.env.local`, does not
pass. Add the lines and run it again. [`homenv validate`](validate.md) warns about the same
thing.

The templates' `.dockerignore` also leaves out files that hold credentials or steer tools on
your machine: `.claude`, `**/.npmrc`, `**/.netrc`, `**/*.pem`, `**/*.key`, `**/id_rsa*` and
`**/id_ed25519*`.

In a project that has not been used on this machine before, such as a fresh clone, `homenv package`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

When a script or a coding agent starts `homenv package --push` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

For each built service, the `.env` check reads the ignore file Docker really uses:
`<Dockerfile name>.dockerignore` when it exists, also for a Dockerfile with another name, and
`.dockerignore` otherwise.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | The environment to build. Defaults to `prod` |
| `--tag TAG` | The image tag. Defaults to `latest` for prod and to the environment name for others |
| `--registry NAME` | Where the images belong: `docker.io/yourname` (Docker Hub), `ghcr.io/yourname`, `registry.example.com/team`. Becomes part of the image name. Defaults to `registry` in `homenv.yaml` |
| `--push` | Push the images to the registry after building. Needs a registry |
| `--platform P` | The processor the images are for: `linux/amd64`, `linux/arm64`, or both separated by a comma (both needs `--push`). Defaults to this machine's |
| `--save` | Also write `images.tar.gz` into the bundle, holding every image the bundle needs, to move them without a registry |
| `--working-tree` | Build from your current files instead of the environment's branch |
| `--from REF` | Build from another branch, tag or commit |

## Examples

Build prod from the `main` branch:

```bash
homenv package
```

Build a version and push it to Docker Hub:

```bash
docker login
```

```bash
homenv package prod --registry docker.io/yourname --tag 1.4.0 --push
```

Build for an ordinary cloud server from an Apple silicon Mac:

```bash
homenv package prod --platform linux/amd64 --registry ghcr.io/yourname --push
```

Build for both processor types at once (needs `--push`):

```bash
homenv package prod --platform linux/amd64,linux/arm64 --registry docker.io/yourname --push
```

No registry: carry the images in a file.

```bash
homenv package prod --save
```

Build the dev environment as an image:

```bash
homenv package dev
```

## Running the result

A single-service project is one image, and one command runs it anywhere:

```bash
docker run -p 3000:3000 yourname/myapp:1.4.0
```

A project with more services (an app and a database, say) uses the bundle:

1. Copy `.homenv/package/prod/` to the server.
2. If you used `--save`, load the images: `gunzip -c images.tar.gz | docker load`. If you
   pushed, they are pulled on the first start.
3. Edit `.env`: set every name under `REQUIRED` to a long random value, then the public
   addresses, ports and sizes.
4. Edit `app.env`: the variables your app reads.
5. Keep both files private: `chmod 600 .env app.env`.
6. Run `docker compose up -d`.

If a required value is missing, Compose stops and names it, for example
`set POSTGRES_PASSWORD in .env`.

To open a page of an added service, such as Adminer on port 8080, tunnel to it from your own
machine and open `http://localhost:8080`:

```bash
ssh -L 8080:127.0.0.1:8080 you@server
```

Data is written to `./data` beside the compose file.

## How it works

1. **Source.** For an environment tied to a branch, homenv exports that branch's committed files
   to `.homenv/build/<env>/src` and builds from there, as [`homenv up`](up.md) does. Uncommitted
   work is left out unless you pass `--working-tree`.
2. **Check.** The compose files are validated against the [rules](../configuration/rules.md).
   Before building, homenv also finds the `.env` and `.env.*` files in each build folder,
   sub-folders included (`node_modules`, `.git` and `.homenv` are skipped). It replays the
   ignore file line by line against each one: a line that matches leaves the file out, a later
   `!` line that matches brings it back. If a file other than `.env.example` ends up copied,
   it stops with the error shown above.
3. **Build.** homenv writes a small override, `.homenv/run/<project>-package-<env>.package.yaml`,
   that names each built service's image (`<registry>/<project>[-<service>]:<tag>`), sets the
   platforms, and adds labels: `homenv.project`, `homenv.env` and the commit. It then runs
   `docker compose build`. The build uses a separate Compose project name,
   `<project>-package-<env>`, so a running environment is not disturbed.
4. **Source that is mounted, not built in.** In `dev`, most templates mount your project folder
   into the container instead of copying it into the image. An image like that would be empty
   on a server. So for each built service that mounts the project folder, homenv adds one more
   layer that copies the folder to the mount point (`COPY . /app`). This copy uses its own
   ignore file: your `.dockerignore`, plus `.homenv`, `.git`, the six `.env` lines above, and
   `.claude`, `**/.npmrc`, `**/.netrc`, `**/.pypirc`, `**/*.pem`, `**/*.key`, `**/id_rsa*`,
   `**/id_ed25519*`, `**/.aws` and `**/.ssh`. So the variable files and key files are left out
   here whatever your `.dockerignore` says.
   The image then starts the same dev command with the code inside it. This works for
   one platform at a time.
5. **Push.** With `--push`, each image is pushed with `docker push`. For several platforms the
   build and push happen in one step, because a multi-platform image cannot be kept locally.
6. **Bundle.** homenv merges your compose files into one `compose.yaml` in
   `.homenv/package/<env>/` and changes only what a server needs:

   | Change | Why |
   |---|---|
   | `build:` is replaced by `image:` | The server pulls or loads the image; it has no source |
   | Mounts of the project folder are removed | The code is in the image |
   | Your routed services get `ports:` (`${HOMENV_PORT_APP:-3000}:3000`) | There is no homenv proxy on the server |
   | Routed added services get `ports:` on `127.0.0.1` (`127.0.0.1:${HOMENV_PORT_ADMINER:-8080}:8080`) | A database console or mail inbox should not be open to the internet |
   | `restart: unless-stopped` on every service | Services come back after a reboot |
   | `security_opt: no-new-privileges:true` on every service | A process cannot gain more rights than it started with |
   | `${NAME:-default}` becomes `${NAME:?set NAME in .env}` for names that look like secrets | A password with a built-in default is a known password |
   | Data folders become `./data/...` | `HOMENV_DATA=./data` in the bundle's `.env` |
   | Your own services get `env_file: app.env`, and `HOMENV_ENV`, `HOMENV_PROJECT` and `HOMENV_URL_<SERVICE>` under `environment:` | The app receives its variables as it does locally |

   Services labelled `homenv.inject_env: "false"` (every added service) do not get `app.env`,
   and they are the ones whose routed ports are bound to `127.0.0.1`. Other `${NAME}`
   references are kept as they are, so the server's `.env` decides the values.
7. **Settings.** homenv writes `.env`: the environment's `config:` settings, `HOMENV_DATA=./data`,
   `HOMENV_ENV`, `HOMENV_PROJECT`, `HOMENV_NAME`, `HOMENV_DOMAIN`, `HOMENV_HOST`, `HOMENV_ROOT`,
   and for each routed service `HOMENV_PORT_<SERVICE>`, `HOMENV_URL_<SERVICE>` and
   `HOMENV_ORIGINS_<SERVICE>`. Below them, under a `REQUIRED` heading, come the names that have
   no default any more, each as `NAME=` with an empty value. Every other `${NAME}` that
   `compose.yaml` uses is listed last, commented out. The file gets mode 600. Then it writes `app.env` with the variable names from your `.env` files,
   commented out and without values, also with mode 600.
8. **Images in a file.** With `--save`, homenv asks Compose which images the bundle uses, pulls
   the ones that are not on this machine (a database image, for example), and writes all of them
   to `images.tar.gz` with `docker save`. A server with no registry access can then run the
   bundle after `docker load`. With `--platform`, some Docker setups cannot save a pulled image
   for another processor type. In that case only the images built here are saved, and a warning
   says the server will pull the rest itself.
9. **README.** `README.txt` in the bundle lists the images and the steps to run them,
   including the required values, `chmod 600`, and the pages that listen on `127.0.0.1`.
10. **Clean up.** It removes its working files, `.homenv/run/<project>-package-<env>.*`.

## Notes

- **One image or several.** An image holds one service. A project with a database gets an image
  for your app and uses the database's public image; the bundle's `compose.yaml` ties them
  together. That is how Docker is meant to be used, and it lets you swap the database for a
  managed one by changing one variable.
- **Variables are not baked in.** Give them to the container when it runs: the bundle's
  `app.env`, `docker run -e`, or your host's settings page. The exception is front-end variables
  that a build fixes (`VITE_*`, `NEXT_PUBLIC_*`): pass those as build arguments, see
  [Settings and variables](../configuration/environment-variables.md).
- **Processor type.** A Mac with Apple silicon builds `arm64` images. Most cloud servers are
  `amd64`, so pass `--platform linux/amd64` for them. homenv reminds you.
- **Dev images** start the dev server, with live reload and development dependencies. Use them
  for previews and debugging, not for real traffic.
- **Signing in.** homenv never handles registry passwords. Run `docker login` yourself first.
- **Nothing to build.** If no service of the environment has a Dockerfile, the command stops:
  the images are public ones and are pulled as they are.
- Files that a compose file mounts from the project by a relative path, such as a config file,
  are not part of the bundle. Copy them next to `compose.yaml` on the server.
- [`homenv destroy`](destroy.md) removes `.homenv/package` and the images `homenv package` made.

## See also

- [Deploying](../guides/deploying.md)
- [Security](../guides/security.md)
- [homenv build](build.md)
- [homenv promote](promote.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv snapshot](snapshot.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv validate →](validate.md)
