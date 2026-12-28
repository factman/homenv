---
title: Troubleshooting
parent: Guides
nav_order: 13
---

# Troubleshooting

Start with:

```bash
homenv doctor
```

| Symptom | Cause and fix |
|---|---|
| `cannot reach the Docker daemon - is Docker Desktop running?` | Docker Desktop is not running. Start it |
| `cannot reach the Docker daemon: this process is not allowed to use the Docker socket (permission denied)` | Docker may well be running. The shell is sandboxed, as a coding agent's can be, and may not reach Docker. Run homenv outside the sandbox. See [Coding agents](coding-agents.md) |
| `homenv stopped at line N of its own script, at: ...` | A bug in homenv, not in your project. Report it with that line |
| `no homenv project here` | No `homenv.yaml` at or above this folder. `cd` into the project, or run `homenv new` / `homenv init` |
| `This command waits for a person`, exit status 4 | A script or a coding agent started a command that deletes data, reaches other projects, publishes or changes what an environment runs: `destroy`, `prune`, `promote`, `update`, `stop --global`, `down --global`, `db restore`, `db copy`, `snapshot restore`, `snapshot delete`, `env remove`, `publish` or `package --push`. Without a terminal `--yes` is not consent. Run [`homenv approve`](../commands/approve.md) in your own terminal, then run the same command again within 15 minutes. One run, in any folder, shows the waiting commands of every project. For CI and scripts, run `homenv setup --agent-confirm off` once in a terminal on that machine |
| `'homenv approve' is for a person at a terminal` | `homenv approve` was run by a script or an agent. Run it yourself |
| `only a person at a terminal can switch the confirmation step off` | `homenv setup --agent-confirm off` was run without a terminal. Run it yourself |
| `This project has not been used on this machine before` | The project was cloned or unpacked, not made here with `homenv new` or `homenv init`. At a terminal, `up`, `run`, `exec`, `build`, `check`, `seed` and `package` ask once whether you want to work with it. Answer after you looked at the project. See [Security](security.md) |
| `nobody has approved this project on this machine yet, so homenv does not start it for a script or an agent` | The same, without a terminal. Run [`homenv trust`](../commands/trust.md) in your own terminal first |
| `The files that decide what an agent may do here changed since you approved them` / `these changes need a person` | `.claude/settings.json`, `.mcp.json` or a file under `.claude/hooks`, `.claude/commands`, `.claude/agents` or `.claude/skills` is new, changed or removed, for example after a pull. Read the listed files, then accept the change with `homenv trust` |
| `an approval is a person's answer, so 'homenv trust' has no --yes` | `homenv trust --yes` no longer exists. Run `homenv trust` in a terminal and answer its questions |
| `run 'homenv trust --revoke' in your own terminal` | `--revoke` needs a terminal too |
| `the address shop.localhost overlaps web.shop.localhost, which belongs to the running environment 'web-prod'` | This environment's address equals, contains or lies inside the address of another environment, running or stopped. A project named like a group does this: the prod address of the project `shop` is `shop.localhost`, and the group `shop` has `web.shop.localhost`. Change `project:`, `group:` or `domain:` in `homenv.yaml`, or remove the other environment with `homenv down` in its project (a stopped one keeps its address) |
| `myapp-prod.localhost` no longer answers | Prod now answers at the project's plain name, `myapp.localhost`. Update what stored the old address: an `.env.prod` file, an OAuth callback, a bookmark. See [How addresses are named](../reference/address-names.md) |
| A container cannot resolve a group name such as `api.shop.internal` | This project does not name the other under `links:`, the other does not let it in (`allow:`), the other is not up in the same environment, the two do not name the same `group:`, or the container was recreated with plain `docker compose`. Check the two files and run `homenv up` in both projects. A `homenv run` container is never joined. See [Groups and links](../reference/groups-and-links.md#troubleshooting) |
| `'upload' does not let this project call it ('allow:' in its homenv.yaml does not name 'web'), so this project gets its public address only` | The linked project has an `allow:` list without this project. Add it there and approve with `homenv trust`, or accept that the call is not meant to work |
| A service must not be reachable from a browser, and it has an address | It is under `routes:`. In one project, take it out of `routes:`. For calls from another project, list it under `private:` instead. See [Groups and links](../reference/groups-and-links.md#private) |
| "What is the user and password of my database?" | Run [`homenv env`](../commands/env.md#service-settings). It shows each setting with its default, and for a value you set only the file it is in. Change one in `.env.local` |
| A new database password in `.env.local` is refused | Most databases fix the password when the data folder is first created. Change it with the database's own command, or delete that service's folder in `.homenv/data/<env>/` and start again |
| `could not create the network between this project and 'api'` | Each pair of linked projects uses one Docker network, and Docker's default address pools are used up. Run `docker network prune`, then `homenv up` again |
| `'api' has no 'dev' environment running on this machine, so its services and ports are not known` | A project under `links:` is not running in that environment. Start it, then run `homenv up` here again |
| A `HOMENV_LINK_*` variable is missing or empty | The linked project was never started on this machine, or, for an `_INTERNAL_URL`, it was not running at this project's last `homenv up`, the two are not in the same group, or the linked project does not let this one in. A private service has no `_URL`, only the `_INTERNAL_URL`. Run `homenv env dev` to see what is set, then `homenv up` again |
| `'api' is not in the group 'shop', so this project gets its public address only` | The linked project names another group or none. Its containers cannot be called from this project's containers |
| `'egress: none' needs 'routing: domains' or 'both'` | A closed network cannot publish localhost ports. Set `routing: domains` or `both`, or remove `egress: none` |
| A download or install fails inside a container, with no route to the internet | `egress: none` is set in `homenv.yaml`, so the containers have no internet access. Do the download in the image build, or set `egress: open` |
| A `${NAME}` from your shell is empty in a compose file | Compose runs without your shell's variables. Name the variable under [`pass_env`](../configuration/homenv-yaml.md#pass_env) in `homenv.yaml` and approve it, or put the value in a `.env` file |
| `v0.6.0 was made before releases were signed` from `homenv update --to` | Releases v0.1.0 to v0.7.0 need `--allow-unsigned` |
| `... is a symbolic link. homenv does not write through links` from `homenv init` | `.homenv`, `.gitignore`, `.dockerignore`, `.claude`, `AGENTS.md`, `CLAUDE.md`, `compose.yaml`, `compose.d` or `homenv.yaml` in the folder is a link. Replace it with a real file or folder first |
| `could not start the proxy` | Port 80 is taken. Run `homenv setup --http-port 8080`, or use ports only with `homenv setup --routing ports` |
| `the shared proxy on this machine was started by another homenv, with its settings in ...` from `homenv up` or `homenv proxy up` | A machine has one proxy, and another homenv that keeps its settings in another folder started it: another user folder, or a test copy with its own `HOMENV_CONFIG`. This homenv does not replace it. Stop the environments of that homenv from that homenv (`homenv stop --global`), or use localhost ports here: `homenv setup --routing ports` |
| `the proxy that is running was started by another homenv` from `homenv proxy down` | The same. Stop the proxy from the homenv that started it |
| `proxy: running on port 80, but the settings say port 8080` in `homenv proxy status` or `homenv doctor` | The line shows the ports the proxy really publishes. The settings changed after it started. Run `homenv proxy up` to apply them |
| Browser shows `404 page not found` | The proxy has no route for that name. Check the service is under `routes` and running: `homenv status` |
| A domain name answers `404` after the proxy was restarted or recreated | The recreated proxy is not connected to the environment's network. Run `homenv up` again, or `homenv proxy up`, which joins the networks again |
| `proxy: stopped` in `homenv doctor` although nothing is wrong | The proxy stops by itself when the last routed environment is stopped. `homenv up` starts it again |
| `'dev' first started before this project had a seed list, so it was not seeded` | The `seed:` list was added after this environment's first start, and a list added later does not fill an environment that already exists. Run `homenv seed dev` if it should get the data |
| `the 'dev' branch at ... has not passed 'homenv check', so it is not promoted` | The project has a `check:` list, and the files of the branch you promote have no recorded pass. Check out the branch, run `homenv check`, promote again. See [`homenv promote`](../commands/promote.md) |
| A file that exists on your machine is missing inside a running dev container, after a `git checkout`, merge or rebase | The folder was deleted and created again, and it is mounted into the service by itself. Run `homenv restart dev SERVICE`. See [Branches and environments](../reference/branching.md#after-a-checkout-merge-or-rebase) |
| `'dev' was not seeded. Approve the commands, then run: homenv seed dev` | The project's `seed:` commands are not approved on this machine. Read them with [`homenv trust`](../commands/trust.md), approve, then run `homenv seed dev` |
| `the seed commands are not approved` / `the check commands are not approved` (also on `git push`, from the pre-push hook) | The `seed:` or the `check:` lines, or a project file they name, are new or changed, or you updated homenv and it now covers more. Each list is approved on its own. Read them with `homenv trust` in your own terminal, and answer yes |
| `these settings are not approved` from `up`, `run`, `build` or `package`, or `needs approval:` in `validate` | A compose file has a setting that reaches outside the project: a mount outside the folder, `privileged`, the Docker socket, a network or volume that is not the project's own and the like. Or `homenv.yaml` joins a group (`group:`), or sets `protect_repo: false`, `no_new_privileges: false`, `named_volumes: true` or a `pass_env` name. Read the list, then approve it with [`homenv trust`](../commands/trust.md), or remove the setting. The question comes back whenever the list changes, also when only a value in it changes |
| `These compose settings are never started by homenv` | A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg`, `~/.docker` or the certificate authority's key, directly or through a link, a service with `provider:`, or a network named `homenv-*`. There is no approval for these. Remove the setting |
| `a seed line ... holds control characters or hidden text marks` (or `a check line`) | A `seed:` or `check:` line holds an invisible character or a Unicode text-direction mark, which can hide what it does. Retype the line |
| `no SHA-256 tool (shasum or sha256sum) was found` | homenv cannot check approvals without one, so it refuses. Install `shasum` or `sha256sum` |
| `... is a symbolic link` | `.homenv`, one of its folders, `compose.d`, `homenv.yaml`, `.gitignore`, `.dockerignore`, a compose file, a `.env*` file, or a file under `.homenv` or `compose.d` is a link. homenv refuses to read, write or delete through it. Replace it with a real file or folder. `.claude` and `AGENTS.md` may be links, except for `homenv init`, which refuses to write through them |
| `'myapp-dev' is already used by the project in /other/folder` | Two folders have the same `project:` name, and the other one has containers. Change `project:` in one of them, or run `homenv destroy` in the other folder first |
| `'myapp-dev' is the name of a Compose project that homenv did not start` | Containers with that Compose project name exist and are not homenv's. Change `project:` in `homenv.yaml`, or remove the other project |
| `'myapp-dev' was not started by homenv from this folder` from `homenv exec` | The containers of that name came from another folder or from another tool. Run `homenv up` here first |
| `'project' in homenv.yaml cannot be 'homenv'` | That name is homenv's own. Pick another |
| `homenv run does not pass '-v' on to Docker` (or `homenv exec`, or another option) | Only `-T`, `--no-deps`, `-e NAME=VALUE` and `-w DIR` may come before the service name. Put mounts, users and privileges in the compose files, where `homenv validate` sees them |
| `-e needs NAME=VALUE (a bare name would copy the value from your shell)` | `homenv run -e NAME` and `homenv exec -e NAME` are refused. Write the value: `-e NAME=VALUE` |
| `'--push' is not passed on to Docker. After -- homenv takes service names only.` | After `--`, `build`, `logs` and `restart` accept service names, not options. Remove the option |
| `'x' is not a service of this project` from `homenv run` | The name is not a service in the compose files. The message lists the services |
| `--out must be a file inside the project folder` / `already exists` from `homenv db dump` | A dump is written only to a new file inside the project. Pick another name, or leave `--out` out to write to `.homenv/backups/`. Copy the dump elsewhere yourself |
| `--out needs a name ending in .sql, .dump, .archive, .gz or .bak` / `--out needs a file name that does not start with a dot` / `--out cannot write into a hidden folder` | `homenv db dump --out` takes a plain file name with one of those endings, outside hidden folders (except `.homenv/backups`) and outside `compose.d` |
| `Read-only file system` when a container writes to `.git`, `.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, `.github`, `.vscode`, `.idea`, `.husky`, `homenv.yaml`, a compose file or `.dockerignore` | Intended: code in a container cannot plant git hooks, change agent permissions or change what homenv starts. Run git on your machine, and also any formatter or generator that rewrites those files. If a tool in the container must write there, set `protect_repo: false` in `homenv.yaml` and approve it with `homenv trust`. See [`protect_repo`](../configuration/homenv-yaml.md#protect_repo) |
| `403 Forbidden` from the proxy inside a container | The proxy answers only your machine's own `127.0.0.1` port. A request from a container that reaches the proxy directly, over a project network, gets `403 Forbidden`; a request for a name the proxy does not serve gets `404`. From a container, call a service of the same project by its service name (`http://api:4000`). Projects share no network |
| An empty `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` appears in the project while an environment runs | Intended. The file did not exist, a dev service mounts the whole project folder, and homenv masks the name so a container cannot create it. Docker leaves an empty file of that name. homenv lists it in `.git/info/exclude` while it exists, so `git status` stays clean, and removes both once nothing of the project runs. Leave it alone. To add a real one, create it while the environment is stopped, or create it and run `homenv up` again. See [Security](security.md) |
| `this repository's own git settings name a program that would run on your machine` | `.git/config`, or a file it includes, names a filter, a merge or diff driver, an ssh command, a credential helper or a similar program. `up` of a branch environment, `promote` and `env add --commit` do not run git there. Remove the setting from `.git/config`; your own `~/.gitconfig` is not checked. git-lfs is allowed |
| `... is not an ordinary git repository (it has no .git of its own), so homenv does not run git in it` | git reports a top folder that holds no `.git` file or folder. homenv runs git only in a repository with its own `.git`. Run the command from a normal checkout |
| `a route in homenv.yaml must look like service:port or service:port:host-port` | A `routes:` entry has something other than a service name and digits. Correct it |
| `a branch name in 'branches' of homenv.yaml is not usable` | A `branches:` value is not a plain branch name, for example it starts with `-`. Correct it |
| `homenv's settings folder (...) is inside this project` | `HOMENV_CONFIG` points into the project folder. Unset it |
| `--global acts on every project on this machine: add --yes to confirm` | `stop --global` and `down --global` need `--yes` when there is no terminal, and then wait for `homenv approve` |
| `--expire takes a time such as 30m, 8h or 2d (0 = never)` | `--expire` of `homenv publish` must be a number with an optional `s`, `m`, `h` or `d` |
| `a link with no time limit, or one longer than 30 days, can only be opened from your own terminal` | `homenv publish --expire 0`, or a very long time, was run by a script or an agent. Use a shorter time, or run it yourself |
| A public link closed after 8 hours | Every link closes by itself after 8 hours, in the foreground too. Pass `--expire` for another time |
| Deno: `blocked by the minimum dependency age policy` | Deno does not use a version published less than 24 hours ago. Add `--minimum-dependency-age=0` after `-A`, or wait a day |
| `this build cannot read <folder>, which belongs to the service that keeps its data there` | Linux only. `.dockerignore` has a `!` line with a `*` in it, such as `!**/.env.example`, which older versions of homenv added. Such a line makes Docker read every folder, ignored ones included, and it cannot read a database's files in `.homenv/data`. Remove the line and run the command again |
| `this build would copy .env files from <folder>, secrets included, into the image` | A `.dockerignore` lets a `.env` file through, in the folder or a sub-folder. Add the lines `.env`, `.env.*`, `!.env.example`, `**/.env` and `**/.env.*`, remove any line that brings one back (such as `!.env.local`), then run `homenv package` again |
| `agent skill: ... differs from this release` or `is a link` in `homenv doctor` | The installed skill is not the one this release ships. Run `homenv skill install` to replace it with a copy |
| On a server: `set POSTGRES_PASSWORD in .env` (or another name) | The bundle has no default passwords. Set every name under `REQUIRED` in the bundle's `.env` |
| `'domain' in homenv.yaml must be a plain domain name` | `domain` holds something other than letters, digits, dots and dashes. Correct it |
| `the project folder's path holds a quote, backtick, dollar sign, backslash or colon` | Rename or move the project folder |
| A program that uses `sudo` fails in a container | homenv starts services with `no-new-privileges`. If the image needs setuid programs, set `no_new_privileges: false` in `homenv.yaml` |
| Browser shows `Bad Gateway` | The container is up but the app is not listening yet, or it listens on `127.0.0.1` instead of `0.0.0.0` |
| The port is not the one expected | Another environment or program held it. Read `homenv url`; pin one with the third part of a route. A port is chosen at the first `homenv up`: before that, `homenv url` shows `-` for it |
| `'myapp-dev' has not been started yet, so it has no localhost port` from `homenv url` | Not an error. The localhost port is chosen at the first start. Run `homenv up dev`, then read `homenv url` again. The domain name is known before the start |
| Dev server says the host is not allowed | Allow `.localhost` in the dev server config. See [Routing](routing.md) |
| Service exits with code 137 | It hit its memory limit. Raise it under `config:` in `homenv.yaml` |
| The app exits with `PUBLIC_KEY_RETRIEVAL_NOT_ALLOWED` | The `mysql` add-on is MySQL 8.4, and the client refuses its sign-in over a plain connection. Connect with TLS without verifying the certificate, or use the `mariadb` add-on. See [Add-ons](../reference/add-ons.md#mysql-84-and-the-sign-in-step) |
| `no answer yet from: app` after `homenv up` | The app is still starting (a first start installs dependencies) or it crashed. Read `homenv logs dev app`. Raise the wait with `--timeout 600` |
| A variable is missing in the container | Run [`homenv env`](../commands/env.md) to see which sources are read. Variables come from `.env` files; a `config:` setting is not passed into containers |
| `over the project budget` | Lower service limits or raise `memory` in `homenv.yaml` |
| `uses a named volume` | Bind-mount under `${HOMENV_DATA}`, or set `named_volumes: true`, which then needs your approval with `homenv trust` |
| `'prod' is built from 'main', which does not exist` | Commit and create the branch, or use `--working-tree` |
| A variable is missing in the app | Run [`homenv env`](../commands/env.md), then `homenv up` to recreate the container |
| Browser warns about the certificate | The authority is not trusted yet. Run `homenv setup --https` in a terminal and accept the trust step |
| First start is very slow | Dependencies are installing inside the container. Follow it with `homenv logs` |

---

[← Security](security.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Developing homenv →](developing.md)
