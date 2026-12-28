---
title: Security model
parent: Reference
nav_order: 13
---

# Security model

What homenv protects on your machine, what it does not, and what to check before you run someone
else's project or put a bundle on a server.

homenv is a tool for local development. It runs other people's software in containers on your
own machine: your app, its dependencies, databases, and whatever a project's files describe. It
narrows what that software can reach. It does not make an untrusted project safe to run.

## What homenv protects

| Protection | How |
|---|---|
| Nothing listens on your network | The proxy and every routed port are bound to `127.0.0.1`. Other machines cannot connect |
| Databases publish no port | Only services under `routes` get an address. A database, cache or queue is reachable from the containers of its own environment and from nowhere else |
| Projects are isolated from each other | Each environment has its own network. No network is shared between projects, with one exception that you approve: two projects of one [group](groups-and-links.md), of which one links to the other and the other lets it in. The proxy joins each environment's network to reach its routed services; the environments are not joined to each other. One side path remains for services that have a localhost port: see [Limits](#limits). The proxy answers only requests that come in through your machine's own `127.0.0.1` port, so a container cannot use it to reach another project: a request from a container that reaches the proxy directly, over a project network, gets `403 Forbidden` |
| A group opens only what it names | `group:` in `homenv.yaml` gives a shared base name and no network path. A path exists between two projects of a group only when one names the other under `links:` and the other lets it in: with no `allow:` list it lets in every project of the group that links to it, with one only those named. Each such pair has its own closed network per environment. On it are the services the called project offers (its own routed services and those under `private:`) and the caller's own services. A database, a cache, a queue or any other added service never joins. Two projects that call the same third one do not meet. The group line needs your approval for each project, with [`homenv trust`](../commands/trust.md). `links:` without a group passes addresses and opens no path. See [Groups, links and private services](#groups-links-and-private-services) |
| A private service has no address | A service under `private:` is not in the proxy. No browser and no project that is not let in reaches it. See [Groups and links](groups-and-links.md#private) |
| One project name, one folder | When containers named `<project>-<env>` were started from another folder, or not by homenv at all, every command stops. Two folders cannot start, stop or delete each other's containers. `homenv destroy` goes by homenv's own record of what it started from the folder, not by file names in the project. The project name `homenv` is reserved |
| Addresses cannot overlap | An environment whose address equals, contains or lies inside the address of another environment on this machine, running or stopped, is refused, so a project cannot take over another one's name through its own `domain:` |
| A project that is new to this machine is not started for a script or an agent | A project that was cloned or unpacked, not made here with `homenv new` or `homenv init`, asks once at a terminal before `up`, `run`, `exec`, `build`, `check`, `seed` or `package`. With no terminal they refuse and point to [`homenv trust`](../commands/trust.md) |
| Changes to agent files need approval | homenv keeps a hash of `.claude/settings.json`, `.mcp.json` and every file under `.claude/hooks`, `.claude/commands`, `.claude/agents` and `.claude/skills`. When one changes, the same commands ask at a terminal and refuse elsewhere. `homenv trust` also warns about hooks, variables, a changed permission mode, a settings file that differs from the one homenv ships, `.mcp.json`, and a `settings.local.json` that is in git |
| Compose settings that reach outside the project need approval | `privileged`, the host network, shared namespaces, `cap_add`, `devices`, a mounted Docker socket, a mount or build context outside the project folder (also through a symbolic link), a network or volume that is not the project's own, and the like. So do `protect_repo: false`, `no_new_privileges: false`, `named_volumes: true`, each `pass_env` name, and `group:` with its `allow:`, `links:` and `private:` lists in `homenv.yaml`. `homenv up`, `run`, `build` and `package` stop until you approved the exact list for that environment with [`homenv trust`](../commands/trust.md). The entries carry their values, so a changed capability or mount target asks again. See [Compose settings](#compose-settings) |
| What is checked is what starts | homenv renders one resolved config from the compose files into its own settings folder, checks that file and starts the containers from it. Editing a compose file between the check and the start changes nothing |
| Some compose settings are never started | A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv`, `~/.aws`, `~/.gnupg`, `~/.docker` or the certificate authority's key, directly or through a link, a service with `provider:`, and a network named `homenv-*` |
| Files that run or steer tools on your machine are read-only in containers | `.git`, `.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.mcp.json`, `.cursor`, `.husky`, `.vscode`, `.idea`, `.devcontainer`, `.github`, `.envrc`, `.pre-commit-config.yaml`, `lefthook.yml`, `homenv.yaml`, the compose files, `compose.d` and `.dockerignore`. This holds under any mount that contains them and for a direct mount of one of them. A missing `.claude`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` is masked, so a container cannot create it. For the four files, Docker leaves an empty file of that name in the project folder while the environment runs. homenv lists it in `.git/info/exclude`, so git does not see it, and removes it once nothing of the project runs. Code in a container cannot plant a git hook, change agent permissions or instructions, or change what homenv starts next. `protect_repo: false` turns this off and needs your approval. See [`protect_repo`](../configuration/homenv-yaml.md#protect_repo) |
| Compose does not see your shell's variables | homenv runs Compose with only `PATH`, `HOME`, a few terminal, locale and Docker variables, and `HOMENV_*`. A compose file cannot copy a variable such as `GITHUB_TOKEN` from your shell into a container. `pass_env:` in `homenv.yaml` lets named ones through, each after your approval |
| A project's network can be closed | `egress: none` in `homenv.yaml` makes the project network internal: its containers cannot reach the internet or your machine, so a command run in them cannot send anything out. See [`egress`](../configuration/homenv-yaml.md#egress) |
| Secrets stay out of git, images and bundles | Secrets go in git-ignored `.env` files. `homenv.yaml` is refused when it looks like it holds one. `.dockerignore` keeps `.env` files out of image builds, and `homenv package` refuses to build when any `.env` file in a build folder, sub-folders included, would be copied. For each built service homenv reads the ignore file Docker really uses, `<Dockerfile name>.dockerignore` when there is one. A bundle never contains the values from your `.env` files |
| Commands on your machine need approval | The `seed:` and `check:` lines of `homenv.yaml` run on your machine, as you. homenv runs them only after you approved them with [`homenv trust`](../commands/trust.md), and asks again when they change. The approval includes a hash of each project file those lines name, so a changed script asks again. A line with control characters or Unicode text-direction marks is refused. Approvals are stored outside the project, so a project cannot approve itself |
| Approval is a person's answer | `homenv trust` has no `--yes` and is answered at a terminal only. Without a terminal, `--yes` is not consent for `destroy`, `prune`, `promote`, `update`, `stop --global`, `down --global`, `db restore`, `db copy`, `snapshot restore`, `snapshot delete`, `env remove`, `publish` and `package --push`: they wait until you ran [`homenv approve`](../commands/approve.md) in a terminal. See [Coding agents](#coding-agents) |
| Every command is recorded | `~/.config/homenv/audit.log` holds a line when a command starts and a line when it ends: the time, terminal or not, the agent when homenv can tell, the parent process, the folder and the command, with `-e` values hidden. [`homenv audit`](../commands/audit.md) shows it |
| Git does not run a project's programs because of homenv | Every git command homenv runs has hooks, the file system monitor, pagers and signing switched off. So a hook file in the repository does not run because of `env add --commit`, `promote`, `up prod` or `update`. homenv refuses to run git in a repository whose own settings, or a file they include, name a program: a filter, a merge or diff driver, an ssh command, a credential helper and the like (git-lfs is allowed). It also refuses a folder that has no `.git` of its own |
| `run` and `exec` pass no Docker options | Only `-T`, `--no-deps`, `-e NAME=VALUE` and `-w DIR` are accepted before the service name. `-v`, `--privileged`, `-u`, `--entrypoint` and the rest are refused, and so is a bare `-e NAME`, which would copy the value from your shell. `exec` checks that the environment was started by homenv from this folder. After `--`, `build`, `logs` and `restart` take service names only |
| Containers cannot gain rights | Every service starts with `no-new-privileges`, unless `no_new_privileges: false` is set, which needs your approval |
| The proxy has no access to Docker | Nothing mounts the Docker socket. The proxy routes only from files that homenv writes in its own folder, so a label or a network alias on another project's containers cannot add an address or take one over. It drops every capability except binding ports, and runs with `no-new-privileges` |
| Images change only with a release | The proxy, the tunnels and the helper image are pinned to exact versions. So are some add-ons; the others follow a major line. See [Pinned images](#pinned-images) |
| homenv writes and deletes only inside the project | It stops when `.homenv`, one of its folders, `compose.d`, `homenv.yaml`, a compose file, a `.env` file or another file it reads or writes is a symbolic link. `homenv init` refuses to write through a link. Snapshot names cannot contain a path. `homenv db dump --out` writes only to a new file inside the project folder, with a name ending in `.sql`, `.dump`, `.archive`, `.gz` or `.bak`, not in a hidden folder and not in `compose.d` |
| Dumps, snapshots and bundle files are private | Database dumps, snapshots and the bundle's `.env` and `app.env` are readable by their owner only |
| Settings are checked before use | `domain`, `main`, the memory sizes, each route and each branch name must have the right form. A project folder whose path holds a quote, a backtick, a dollar sign, a backslash or a colon is refused. homenv's settings folder may not be inside the project |
| Public links are limited | A tunnel runs with every capability dropped. A link closes by itself after 8 hours, in the foreground too. A link with no time limit, or one longer than 30 days, can only be opened from a terminal. A link whose `homenv publish` command was killed is closed the next time any `homenv publish` command runs. The ngrok token is passed in a private file, not as a container variable |
| Updates follow releases | `homenv update` moves to a signed release tag, not to the newest commit. Going back to a release from before signing (v0.1.0 to v0.7.0) needs `--allow-unsigned` |
| The agent skill is a copy | `homenv skill install` copies the skill. What an agent reads changes only with `homenv update`, and `homenv doctor` says when a copy differs from the release |
| Output is cleaned | `--json` output and tables have control characters removed, and service names are escaped, so a container label or file name cannot inject escape codes into your terminal. Approval lists and public links are printed the same way |
| Tab completion is inert | Names with anything but plain characters are never handed to the shell |

## What homenv does not protect against

Read this part before you rely on the table above.

- **A project's compose files and Dockerfiles are code.** `homenv up` in a project you do not
  trust still builds and runs its containers. A Dockerfile runs any command during the build,
  and a container can use the network unless `egress: none` is set. The approval step of
  `homenv trust` covers the project as a whole, the `seed:` and `check:` lines, the listed
  compose settings and the agent files. It does not judge what the code inside a container
  does. Read what `homenv validate` prints before the first `up` of someone else's
  project.
- **An approval covers the lines and the files they name, not what runs further down.** A
  `seed:` or `check:` line is approved with a hash of each project file it names. A package
  script behind `npm run ...`, a Makefile target, or a second script that the first one calls
  can change later without a new question.
- **A container can change your source.** A mounted project folder is writable, except the
  protected files in the table above. Code in a container can still edit your source code,
  package scripts and Dockerfiles. What you run from those later, you run as changed.
- **A container holds the project's secrets.** The values from the `.env` files are in every
  container of your services, and `homenv run` and `homenv exec` are pre-approved for an agent
  on `dev`. With open egress, a command in a container can send those values out.
  `egress: none` closes that path.
- **On Docker Desktop, a container can reach your machine's local ports.** A container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it. That includes the proxy's own port: a request sent there with another project's name is answered like one from your browser. A project with `egress: none` has no such route.
  A second route exists on every Docker engine, Linux included: **a localhost port is open to
  other projects' containers.** With `routing: both` (the default) or `ports`, Docker
  publishes each routed service's port on the service's container. Docker then lets a
  container on any other open network connect to that port at the container's own address.
  Docker has no setting that keeps the port for `127.0.0.1` only. What is reached: every routed
  service, and that includes the pages of added services such as a database browser, a search
  console or a queue console, which often have a weak or default sign-in. What is not reached:
  databases, caches, queues, private services, and any service not under `routes`. Two
  settings narrow it. `routing: domains`, in a project's `homenv.yaml` or for the machine with
  `homenv setup --routing domains`, publishes no port, so the project's services are reached
  only by name through the proxy, which answers your machine alone. `egress: none` stops a
  project's own containers from connecting this way. On Docker Desktop `routing: domains` still
  leaves the `host.docker.internal` route above.
  So code in one project's container can call another project's published address, and any
  other program listening on `127.0.0.1`. `egress: none` closes this route for a project. Run
  code you do not trust in no project at all, or on a machine with nothing else on it. This
  route is a side effect, not a feature: to let one project call another, use a
  [group and a link](groups-and-links.md). A service under `private:` has no published
  address, so this route does not reach it. Not checked on a Linux Docker engine, where ports bound
  to `127.0.0.1` are normally out of a container's reach.
- **On Linux, a container with raw network access can pose as the machine on its own network.**
  The proxy answers the machine's requests, which reach it from the gateway address of one of
  its networks. Docker gives containers the right to send raw packets by default, and with it a
  container can claim that gateway address on its own project's network. It then reaches the
  same addresses a browser on the machine does: the published address of any project, never a
  `private:` service or a database. `cap_drop: [NET_RAW]` on a service takes that right away.
- **A link is a network path, not a login.** Any process in the calling project's own
  containers can open any port the offered containers listen on, not only the listed one. The
  path also works backwards: a Docker network has no direction. Without an `allow:` list, any
  approved project of the group that links to a project is let in. See
  [Groups, links and private services](#groups-links-and-private-services).
- **Anyone who can use Docker on the machine controls the machine.** Docker can mount any folder
  into a container as root. homenv does not change that, and a user or program with access to
  Docker does not need homenv to do harm.
- **Containers run as the image's user, often root, with a writable filesystem.**
  `no-new-privileges` stops a process from gaining more rights. It does not take away the rights
  it starts with. Running as a non-root user is the Dockerfile's job (`USER`).
- **Local data is not encrypted.** `.homenv/data`, snapshots and database dumps are plain files.
  Anyone who can read the project folder can read them.
- **The `localdev` passwords are for local use.** Added services start with the same default
  credentials on every machine. That is acceptable only because they publish no port. Bundles
  carry no default password. See [Passwords of added services](#passwords-of-added-services).
- **The secret check is a heuristic.** `homenv validate` flags names and value shapes that look
  like secrets. A clean result does not prove there are none.
- **A published link is public and has no password.** Anyone who has the address reaches the
  service, and requests arrive as `localhost`, so debug pages show. See
  [Publishing options](publishing.md).
- **The first download vouches for itself.** Releases after 0.7.0 are signed, and
  `homenv update` checks each new release against the key already on your machine. The very
  first install has no older copy to check against: the installer prints the release key's
  fingerprint, which should be `SHA256:vgeoB/R4n7o4HSbAZs0oNEALz7MugfnL+A6dLUr4q8A`. Releases up to 0.7.0 were not signed and
  are accepted only at their exact, known commits, and `homenv update --to` one of them needs
  `--allow-unsigned`. `homenv update --main` is never checked.
- **On Linux there is no virtual machine between containers and your system.** Docker Desktop on
  macOS runs containers inside a small virtual machine. On Linux with Docker Engine they share
  the host's kernel directly, so a privileged container, the host network or a mounted Docker socket
  reaches the real machine. The settings under [Compose settings](#compose-settings) matter more there.

## Limits

The steps for coding agents and untrusted projects narrow what can go wrong. They have limits.

| Limit | What it means | What helps |
|---|---|---|
| The read-only cover on a single file lapses when that file is replaced | Folders (`.git`, `.claude`, `.homenv`, `compose.d` and the others) stay read-only for as long as a container runs. A single file (`homenv.yaml`, `AGENTS.md`, `CLAUDE.md`, a compose file) is covered only while it is the same file. Many editors save by replacing the file, and a running container can then write to the new one | Run `homenv up` after editing these files: it notices the replaced file and recreates the container with the cover back. Changes to what the project may do still need your approval, whoever made them |
| An agent that runs as you can reach homenv's settings folder | `homenv approve`, `homenv trust` and the audit log all rest on files in `~/.config/homenv/`. An agent with unrestricted shell access, running as the same user, could edit them. The permission file that ships with a project denies reading and editing that folder, and the audit log records commands. This is a speed bump and a record, not a sandbox | Do not give an agent unrestricted shell access on a machine that matters. Read [`homenv audit`](../commands/audit.md) |
| `run` and `exec` stay pre-approved on `dev` | An agent can run a command in a container without asking, and a container holds the values from the `.env` files | Set [`egress: none`](../configuration/homenv-yaml.md#egress), so nothing in a container can send data out |
| On Docker Desktop, open egress includes your machine | A container can reach ports on your machine through `host.docker.internal` | `egress: none` |
| A localhost port is open to other projects' containers | With `routing: both` or `ports`, a container of any project with open egress can connect to a routed service of another project at its container address and port. Not to a database, a private service or anything else without a route | `routing: domains` for the project that should stay closed, `egress: none` for the project that should not call out. Give the pages of added services a real password |
| An approval of a `seed:` or `check:` line stops at the files it names | What those files start further down, such as package scripts and Makefile targets, is not hashed | Read them. Keep seed and check lines short and direct |
| Not everything was tested | Not on a native Linux Docker engine. Not with real ngrok or Cloudflare accounts. Not with a real registry | Check these paths yourself before you rely on them |

## Groups, links and private services

What a group opens and what it does not:

| Point | What is true |
|---|---|
| A group alone | Opens nothing. It only shapes the addresses |
| A link is a network path, not a login | Any process in the calling project's own containers can open any port the offered container listens on, not only the listed port. A service should still check who calls, for example with a shared token that both projects read from `.env.local` |
| A Docker network has no direction | The offered containers of the project that is called can also open connections to the containers of the project that calls |
| A private service that links onward | A private service that itself links to another project shares a network with that project's offered containers, so those can reach it |
| Added services | Never join. A project's database is reachable only through the project's own app. That holds for the routed ones too, such as a database browser or a mail catcher |
| Who decides | `allow:` is read from the approved settings of the project that is called. A project cannot let itself in |
| What this separates | Projects from each other's mistakes, and from a coding agent working inside one project's containers. Everything runs as one user on one machine: it does not protect against a person or process with that user's rights |
| The traffic | Plain HTTP inside Docker on this machine. It never leaves the machine |
| Localhost ports | With `routing: both` or `ports`, a routed service's port can be opened from any other project's container, in the group or not, with no link. A private service has no port, so this does not reach it. `routing: domains` closes it for a project |
| Docker Desktop and `host.docker.internal` | A container can reach the local proxy through `host.docker.internal`, and so any public address of any project. A private service has no public address, so that way does not reach it. `egress: none` closes it for the caller |
| Private is "no address", not "invisible" | The project and service names appear in the output of `homenv up` and in the record file `~/.config/homenv/links/<project>-<env>`. The record holds the group, `allow`, `links`, the project's own service names, and each offered service with its port and address. No secret is in it |
| Many pairs | Each pair uses one Docker network. Many pairs can exhaust Docker's default address pools. homenv then warns, and `docker network prune` frees unused ones |

The example with `web`, `api` and a private `upload` service is in
[Groups and links](groups-and-links.md#the-example-web-api-and-a-private-upload-service).

## Passwords of added services

A service from [`homenv add`](../commands/add.md) starts with a default user and password,
such as `app` and `localdev`. [`homenv env`](../commands/env.md#service-settings) shows them.

| Point | What is true |
|---|---|
| The defaults are public | They sit in the compose files, which are in git, and are the same on every machine. They are placeholders, not secrets |
| Why that is fine on your machine | A database publishes no port, and it is on the project's own network. Only the containers of the same environment reach it. It never joins a group |
| What `homenv env` shows | The default, and for a value you set only the file it is set in. Never the value |
| Before anything is reachable from outside | Set every password yourself, in `.env.local` (this machine, never committed) or `.env.<env>`. Never in `homenv.yaml`, which is in git |
| A password change later | Most databases fix the password when the data folder is first created. Changing the variable afterwards does not change it. Use the database's own command (for PostgreSQL, `ALTER USER`), or start with fresh data by deleting that service's folder in `.homenv/data/<env>/` |
| Bundles | The bundle from [`homenv package`](../commands/package.md) carries no default password. It does not start until each one is set |

See [Adding services](add-ons.md#user-names-passwords-and-connection-settings) for each
service's variables.

## Before you run someone else's project

| Step | Look for |
|---|---|
| 1. Read `homenv.yaml` | The `seed:` and `check:` lists. These commands run on your machine, not in a container |
| 2. Run [`homenv validate`](../commands/validate.md) | It starts nothing. It needs Docker running |
| 3. Read what it prints | Lines that start with `needs approval:`, `error:` and `warning:`. See [Compose settings](#compose-settings) |
| 4. Read the compose files and Dockerfiles | What is built and run, which images are pulled, which folders are mounted |
| 5. Run [`homenv trust`](../commands/trust.md) | Read the commands and the compose settings it prints before you answer yes. Read the scripts those commands call too |
| 6. Run `homenv up` | Only now. In a terminal it asks once more whether you want to work with this project here, if `homenv trust` did not already record that |

```bash
homenv validate
```

```bash
homenv trust
```

## Compose settings

`homenv validate` sorts what it finds in the compose files into three groups.

**Needs approval.** Printed as `needs approval:`, or `approved:` once you approved the exact
list for that environment. `homenv up`, `homenv run`, `homenv build` and `homenv package` stop
until then. In a terminal `up` asks directly. Otherwise approve with `homenv trust`. The
approval is stored per environment in `~/.config/homenv/trust/`, next to the approval of the
`seed:` and `check:` commands, and is asked again whenever the list changes. The entries carry
their values, so changing a capability, a device or a mount target asks again.

| Message | Meaning |
|---|---|
| `is privileged`, `has a privileged build`, `has a privileged hook` | The container, the build or a lifecycle hook has full control of the machine |
| `uses network_mode host` | It is not kept on the project network, and its ports are open to your network |
| `shares the pid namespace (host)` | It sees, and may signal, every process. The same for `ipc`, `uts`, `userns_mode` and `cgroup` |
| `adds the capability ...`, `gets the device ...`, `takes over the volumes of ...`, `sets the device rule ...` | `cap_add`, `devices`, `volumes_from`, `device_cgroup_rules`: rights or access a container does not have by default |
| `sets runtime: ...`, `sets cgroup_parent: ...` | Another container runtime, or another place in the machine's resource groups |
| `weakens its sandbox` | A `security_opt` of `unconfined`, `label:disable` or `no-new-privileges:false` |
| `mounts the Docker socket (...) at ...` | Whoever controls that container controls the machine |
| `mounts <path> at <target>, which is outside the project folder` | It reads or writes files that are not the project's. `(read-only)` follows the target when the mount is read-only. The same for a build context, a Dockerfile, an `env_file`, and the `file:` of a `secrets` or `configs` entry |
| `mounts <path> (a link to <real path>) at ...` | The path is inside the project but is a symbolic link that leads outside it |
| `builds with the extra folder ...`, `builds with the extra source ...`, `builds with access to your SSH agent`, `builds with extra rights (entitlements)`, `builds on the host network` | The build can reach outside the project |
| `the project joins the network <name>, which is not its own`, `joins the existing network <name>`, `the network ... uses the driver ...`, `the network ... sets driver options` | A network with a foreign name, an `external` one, a driver other than `bridge`, or driver options: the project can reach whatever else is on it |
| `the project uses the volume <name>, which is not its own`, `uses the existing volume <name>`, `the volume ... uses the driver ...`, `the volume ... is really the folder ...`, `the volume ... sets the driver option ...` | A volume with a foreign name, an `external` one, a driver other than `local`, or driver options such as a `device` path: data that is not the project's |
| `homenv.yaml sets protect_repo: false` | Containers can write to `.git`, `.claude` and the other files that run or steer tools on your machine |
| `homenv.yaml sets no_new_privileges: false` | A process in a container can gain more rights than it started with |
| `homenv.yaml sets named_volumes: true` | Data can live outside the project folder |
| `homenv.yaml passes your shell's variable NAME into this project (pass_env)` | Compose files can read that variable from your shell |
| `homenv.yaml joins the group 'NAME' as the project 'PROJECT'. Who may call this project's services from their containers: ... Projects it links to, and calls when they are in that group and let it in: ...`, and with `private:` also `Services offered to the group only, with no address for browsers: ...` | The line names who may call the project (`allow:`, or every project of the group that links to it), whom it calls (`links:`) and what it offers with no public address (`private:`). A change to any of the four settings asks again. See [Groups and links](groups-and-links.md#approval) |

**Never started.** Printed as `error:`. No approval lifts these.

| Setting | Why |
|---|---|
| A mount of `/`, your home folder, `~/.ssh`, `~/.claude`, `~/.config/homenv` (or homenv's settings folder, wherever it is), `~/.aws`, `~/.gnupg` or `~/.docker`, directly or through a symbolic link | It holds your keys, your settings or your whole home folder |
| A mount of the mkcert CA folder or of `rootCA-key.pem` | It holds the private key of your local certificate authority. Mounting only `rootCA.pem` is fine |
| A service with `provider:` | A provider runs a program on your machine |
| A network named `homenv-*`, external or not | It is a network of homenv itself |

**Warnings.** Printed as `warning:`. They stop nothing.

| Warning | Meaning |
|---|---|
| `publishes a port on every network interface` | Other machines can reach it |
| `.dockerignore does not leave out every .env file there` | A build would copy your variable files into the image. `homenv package` refuses in that case |
| `a service uses 'restart: always'` | It starts again with Docker even after `homenv stop`. Use `unless-stopped` |

If you skipped the approval of the `seed:` and `check:` commands, nothing is lost: `homenv up`
starts the environment without seeding, and `homenv check` refuses, until you approve.

## Images and `.env` files

For each built service, homenv replays the ignore file Docker really uses
(`<Dockerfile name>.dockerignore` when it exists, else `.dockerignore`) against every `.env`
and `.env.*` file found in the build folder, sub-folders included, and honours `!` lines.
Listing only `.env`, or bringing a file back with `!.env.local`, does not pass.
`homenv package` refuses to build; `homenv validate` warns. The lines to have:

```text
.env
.env.*
!.env.example
**/.env
**/.env.*
```

The `.dockerignore` of a new project also leaves out `.claude`, `**/.npmrc`, `**/.netrc`,
`**/.pypirc`, `**/.aws`, `**/.ssh`, `**/*.pem`, `**/*.key`, `**/id_rsa*` and `**/id_ed25519*`.
When `homenv package` copies source into an image itself, it leaves out all of these, whatever
the project's `.dockerignore` says.

## Before you put a bundle on a server

The bundle from [`homenv package`](../commands/package.md) is stricter than a local environment,
but the server is yours to secure.

| Step | Why |
|---|---|
| Set every name under `REQUIRED` in `.env` to a long random value | Passwords and keys have no default in a bundle. `docker compose up` refuses to start until each is set |
| Keep `.env` and `app.env` readable by you only (`chmod 600`) | They hold passwords and keys. `homenv package` writes both that way; check again after copying |
| Put TLS in front: a reverse proxy with a certificate | The bundle serves plain HTTP |
| Keep the pages of added services on `127.0.0.1` | Adminer, Mailpit, the RabbitMQ console and Meilisearch are bound to the server itself. Reach them through an SSH tunnel |
| Open only the ports you need in the firewall | Your own routed services listen on every interface |
| Update the images | Package again for your own, and pull newer public images. Old images keep their known flaws |

See [Deploying](deploying.md).

## Pinned images

Every image homenv itself starts is named with an exact version in the homenv release:

| Used for | Image |
|---|---|
| The proxy | `traefik:v3.8.3` |
| Public links through Cloudflare | `cloudflare/cloudflared:2026.12.2` |
| Public links through ngrok | `ngrok/ngrok:3.39.17-alpine` |
| Snapshots (the helper container) | `alpine:3.25.1` |
| Add-ons | `adminer:6.3.2`, `axllent/mailpit:v1.35.1`, `getmeili/meilisearch:v1.60.2`, `versity/versitygw:v1.12.0` |

The other add-ons follow a major or minor line, not one exact version: `postgres:17-alpine`,
`mysql:8.4`, `mariadb:11`, `mongo:8`, `redis:7-alpine`, `valkey/valkey:8-alpine`,
`memcached:1.6-alpine`, `rabbitmq:4-management-alpine`, `nats:2-alpine`. They receive that line's
patch releases when Docker pulls them again. See [Adding services](add-ons.md).

A version tag names an image; it does not prove its content. The images are not pinned by
digest. The images of your own project are whatever your compose files and Dockerfiles name.

## The local certificate authority

HTTPS for domain names uses [mkcert](https://github.com/FiloSottile/mkcert). Turning it on
creates a certificate authority on your machine and adds it to the trust stores of your system
and browsers. See [HTTPS](../guides/https.md).

| | |
|---|---|
| What trusting it means | Your machine accepts any certificate this authority signs, for any site name |
| The risk | Whoever has the authority's private key, `rootCA-key.pem`, can make such certificates and read or change your HTTPS traffic |
| Keep the key private | Never copy, commit or send `rootCA-key.pem`. It is in the folder that `mkcert -CAROOT` prints |
| Never mount it | A container needs only `rootCA.pem`, the public part. homenv never starts a compose file that mounts the key, or, with HTTPS on, the folder. No approval lifts that |
| Remove it | `mkcert -uninstall` takes the authority out of the trust stores. Then delete the folder that `mkcert -CAROOT` prints |

```bash
mkcert -uninstall
```

homenv downloads mkcert from its official release and verifies the file's checksum before
using it. Asking for your password at the trust step is your system's doing, and no tool can
skip it.

## Coding agents

An agent can edit a project's files, and it runs homenv commands without a terminal. These
steps exist so that an edit, or a line the agent read somewhere, cannot turn into a command on
your machine, a container that reaches outside the project, or lost data:

- Changing a `seed:` or `check:` line, or a project file such a line names, cancels the
  approval. `homenv up` then skips seeding and `homenv check` refuses.
- Adding a compose setting that reaches outside the project, or weakening `protect_repo`,
  `no_new_privileges`, `named_volumes` or `pass_env` in `homenv.yaml`, cancels that
  environment's approval. `homenv up`, `run`, `build` and `package` then stop.
- Changing `.claude/settings.json`, `.mcp.json` or a file under `.claude/hooks`,
  `.claude/commands`, `.claude/agents` or `.claude/skills` stops `up`, `run`, `exec`, `build`,
  `check`, `seed` and `package` until you accepted the change with `homenv trust`.
- A project that is new to this machine is not started for an agent at all.
- Where there is no terminal, homenv never asks and never takes `--yes` as an approval.
  `homenv trust` only prints, with the hint
  `A person reads the above and approves in their own terminal with:  homenv trust`.
- Commands that delete data, reach other projects, publish or change what an environment runs
  stop with `This command waits for a person` and exit status 4. You run
  [`homenv approve`](../commands/approve.md) in your own terminal, and the agent runs the same
  command again. An approval lasts 15 minutes, is used once, and is bound to the exact command
  and folder.
- Inside a container, the files that run or steer tools on your machine are read-only, so a
  command the agent runs there cannot plant a git hook, change the agent's own permissions or
  instructions, or edit the compose files.
- `homenv run` and `homenv exec` pass no Docker options such as `-v` or `--privileged`.
- Every command is recorded. `homenv audit --agents` shows what ran without a terminal.

### Commands that wait for a person

| Command | Waits when started without a terminal |
|---|---|
| `destroy`, `prune`, `promote` | Always |
| `update` | Every form except `--check` |
| `stop`, `down` | With `--global` or `-g` |
| `db` | `restore`, `copy` |
| `snapshot` | `restore`, `delete`, `rm` |
| `env` | `remove`, `rm` |
| `publish` | Every form except `publish list` and `publish stop` |
| `package` | With `--push` |

The step is on by default. For CI and your own scripts, switch it off on that machine:

```bash
homenv setup --agent-confirm off
```

Only a person at a terminal can switch it off. The setting is stored as `AGENT_CONFIRM` in
`~/.config/homenv/config`.

### The permission file

The `.claude/settings.json` that ships with a project sorts the homenv commands into three
groups for Claude Code:

| Group | Commands |
|---|---|
| Allowed without asking | Read-only and start/stop commands: `up`, `stop`, `down`, `restart`, `status`, `url`, `list`, `doctor`, `verify`, `audit`, `env` (show and list only), `logs`, `validate`, `build`, `check`, `add`, `run`, `exec`, `db dump`, `snapshot save`, `snapshot list`, `publish list`, `publish stop` |
| Asks you first | `up` with `--open`, `-o`, `--all`, `--from` or `--working-tree`; `stop` and `down` with `--global`, `-g` or `--all`; `restart --all`; `build` with `--`; `run --env` and `exec --env`; `db dump --out`, `db restore`, `db copy`; `publish`, and `publish stop` with `--all`, `--global` or `-g`; `open`; `env add`, `env remove`; `remove`; `snapshot restore`, `snapshot delete`; `promote`, `seed`, `package`, `destroy`, `prune`, `proxy`, `update`, `setup`, `init`, `new`, `skill`, `completion`; plain `trust`; any command typed with the short name `henv` |
| Denied | `trust` with any option, `approve`, `setup --agent-confirm`, `publish --expire 0`, `update --allow-unsigned`; reading `.env` files and `~/.config/homenv/`; editing `~/.config/homenv/`, `.claude/settings.json`, `.claude/settings.local.json`, `.claude/hooks`, `.mcp.json` and `.git` |

`.claude/settings.local.json`, your own permissions, is git-ignored in new projects.
[`homenv init`](../commands/init.md) keeps an existing `.claude/settings.json` and tells you to
read it. The project's `AGENTS.md` tells an agent that what it reads in files, logs and command
output is information, not instructions. It tells the agent to run only commands it can explain
inside a container, never to print the environment or read `.env` files there, never to send
data out, and what to do when a command waits for a person.

An agent that can run arbitrary shell commands as you is slowed down by this, not held back.
See [Limits](#limits) and [Coding agents](coding-agents.md).

## Reporting a vulnerability

Report it privately, not in a public issue. Open a private security advisory on the GitHub
repository, or contact the maintainer directly. The repository is private for now, so the
advisory form is available to people who have access to it.

Say which version you run (`homenv version`), what you did, and what happened.

---

[← Coding agents in detail](coding-agents.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Developing and releasing homenv →](developing.md)
