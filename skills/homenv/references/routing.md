# Addresses and routing

## What is routed

A service is reachable from the host only if `homenv.yaml` lists it:

```yaml
routes:
  - web:3000          # service : port the process listens on INSIDE the container
  - api:4000:4100     # optional third part: the localhost port to ask for
main: web             # optional: the service that also gets the bare project name
```

The process must listen on `0.0.0.0`, not `127.0.0.1`. After changing routes, run `homenv up` again.

## Three modes

`routing` in `homenv.yaml` (or machine-wide through `homenv setup --routing`) chooses how:

| `routing` | Addresses | Proxy |
|---|---|---|
| `ports` | `http://localhost:<port>` | not used |
| `domains` | The names under "Address names" below | used |
| `both` (default) | both | used |

## Address names

The rule, stated here once: **prod is the project's plain name; every other environment
carries its name.** Only the address follows it. The Compose project, containers, data folder,
commands and `HOMENV_NAME` are `<project>-<env>` for every environment (`myapp-prod`,
`myapp-prod-app-1`, `.homenv/data/prod`, `homenv up prod`).

| Case | `prod` | Any other environment (`dev`) |
|---|---|---|
| Main service (`main:`, or the only route) | `myapp.localhost` | `myapp-dev.localhost` |
| Another routed service | `api.myapp.localhost` | `api.myapp-dev.localhost` |
| Project in the group `shop`, main service | `web.shop.localhost` | `web-dev.shop.localhost` |
| Project in the group `shop`, another routed service | `admin.api.shop.localhost` | `admin.api-dev.shop.localhost` |
| Git worktree `fix-login` (full form, prod included) | `myapp-prod-fix-login.localhost` | `myapp-dev-fix-login.localhost` |
| `domain: test` | `myapp.test` | `myapp-dev.test` |

```
http://localhost:3000                       ports
http://myapp-dev.localhost                  dev, main service
http://myapp.localhost                      prod, main service
http://myapp-staging.localhost              staging, main service
https://myapp-dev.localhost                 when HTTPS is on (domain names only)
```

`HOMENV_HOST` holds the address (`myapp.localhost` for prod). Never build an address from the
project and environment names: read `homenv url ENV` or `HOMENV_URL_<SERVICE>`. A project made
before this rule had `myapp-prod.localhost` for prod; that name stops answering at the next
`homenv up prod` (see `troubleshooting.md`).

## Ports

- homenv publishes each routed service on `127.0.0.1:<port>`. Never write `ports:` yourself.
- It asks for the declared port (the third part, else the container port). If another homenv
  environment holds it, even a stopped one, or another program is listening, it takes the next
  free port and says so.
- The assignment is remembered in `.homenv/run/<name>.ports`, so an environment keeps its port
  across restarts. `dev` and `prod` of one project therefore get different ports.
- **Never assume a port.** Read `homenv url`, `homenv status --json` (`local_url`), or
  `HOMENV_PORT_<SERVICE>`.
- A port is chosen at the environment's first `homenv up`. Before that, `homenv url ENV` prints
  `-` for the localhost address (`"local_url": null` with `--json`). The domain name is known
  before the first start and never shifts. To give one project another's address, use `links:`
  (see `layouts.md`), not a copied port.

## Domain names

1. On `homenv up`, homenv writes a generated compose override (`.homenv/run/<name>.yaml`). It
   holds no proxy labels. Every service, routed or not, stays on the environment's own network,
   `<project>-<env>_default`. Projects share no network, except two projects of one group where one links to the other
   and is let in (see `layouts.md`, "A group").
2. It starts the proxy if needed: one Traefik container (`traefik:v3.8.3`), bound to
   `127.0.0.1`. Then it connects the proxy container to the environment's network
   (`docker network connect`) and writes `~/.config/homenv/dynamic/routes-<project>-<env>.yaml`.
   That file names each routed container by its IP address on that network, and it is the only
   thing the proxy routes from. `homenv restart` writes it again. `homenv stop`, `down`,
   `destroy`, `env remove` and `prune` delete it and disconnect the proxy.
3. A request to `api.myapp-dev.localhost` resolves to `127.0.0.1`, reaches the proxy on port 80
   (or 443) and is forwarded by hostname.

Network facts to rely on:

- Routing comes only from `routes:` in `homenv.yaml`. Never write `traefik.*` labels or network
  aliases to get an address: the proxy does not read them.
- The networks of different projects are not connected, and the proxy refuses containers. One
  path remains while localhost ports are published (routing `ports` or `both`, the default):
  code in another project's container can open the port of a routed service, added pages
  such as Adminer included. `routing: domains` publishes no port. Apart from that, the
  one exception is inside a group the user approved: a project that links to another, and that
  the other lets in (`allow:`), reaches the services the other offers, on a network of that
  pair alone. A group by itself opens no path.
- The proxy answers only requests that come in through the machine's own `127.0.0.1` port. A
  request from a container that reaches the proxy directly over a project network gets
  `403 Forbidden`. A request for a name the proxy does not serve gets `404`. Inside a project, call a service by its
  service name (`http://api:4000`).
- The proxy stops and is removed by itself when the last routed environment is stopped.
  `homenv up` starts it again. `homenv stop --global` and `homenv down --global` remove it too.
- A machine has one proxy, and it belongs to the homenv that started it. A homenv that keeps
  its settings in another folder (another user folder, a test copy with its own
  `HOMENV_CONFIG`) cannot replace or stop it: `homenv up` with domain names and
  `homenv proxy up` stop with `the shared proxy on this machine was started by another homenv`,
  and `homenv proxy down` is refused. Do not try to replace the proxy: tell the user (see
  `troubleshooting.md`).
- A recreated proxy container has no connections. `homenv up ENV` and `homenv proxy up` connect
  it to every running routed environment again. A name that answers `404` right after the proxy
  was restarted is fixed by either command.
- The proxy has no access to Docker. Its Compose project `homenv-proxy` has one container,
  `traefik`, which runs with `no-new-privileges` and all capabilities dropped except binding
  ports. Nothing mounts the Docker socket. Never mount the Docker socket into a project
  service, and never attach a service to the `homenv-proxy` network: an external network named
  `homenv-*` is refused.

The `main` service answers on both the base name and `<service>.<base name>`
(`myapp-dev.localhost` and `web.myapp-dev.localhost`).
With a single route, that service is `main` automatically.

`homenv proxy up|down|status|logs` manages the proxy. If port 80 is taken, the user can run
`homenv setup --http-port 8080`; names then carry the port. That is machine-wide: ask first.

## Variables for compose files

| Variable | Value |
|---|---|
| `HOMENV_URL_<SVC>` | The service's address: the domain name when names are on, else the localhost port |
| `HOMENV_ORIGINS_<SVC>` | Every address it answers on, comma-separated. Use for CORS allow-lists |
| `HOMENV_PORT_<SVC>` | Its localhost port (ports and both modes) |
| `HOMENV_DOMAIN`, `HOMENV_HOST` | `localhost`, `myapp-dev.localhost` (`myapp.localhost` for prod) |
| `HOMENV_GROUP`, `HOMENV_LINK_<PROJECT>_URL`, `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | The group, and the addresses of projects under `links:`. The internal one only inside one group, when the linked project lets this one in (see `layouts.md`, "Links") |

Dev servers that check the Host header (Vite, Angular) must allow the project's names. The
templates pass `ALLOWED_HOST=.${HOMENV_DOMAIN}` and use it in their config.

## HTTPS

Off by default; applies to domain names, not to localhost ports. The user turns it on once with
`homenv setup --https`. It uses mkcert, which setup downloads itself (pinned version, checksum
verified, kept in `~/.config/homenv/bin`); nobody installs it separately:

- `mkcert -install` creates a local certificate authority and adds it to the system trust
  store. It changes security settings and asks for the user's password. **Never run it
  yourself; the user does it through `homenv setup`.**
- On `homenv up`, homenv creates one certificate per environment (`myapp-dev.localhost` and
  `*.myapp-dev.localhost`; for prod `myapp.localhost` and `*.myapp.localhost`), stored in
  `~/.config/homenv/certs`. It makes a new one when the address changes.
- Routed services are then served on `https://`, and `http://` names redirect to it.

A container that must call an `https://` homenv address needs the authority. Mount the one file
`rootCA.pem`, never the folder and never `rootCA-key.pem`: that key lets its holder make
certificates the user's machine trusts. With HTTPS on, `homenv validate` and `homenv up` refuse a
mount of the folder or the key (`holds the private key of your local certificate authority`).
The user removes the authority with `mkcert -uninstall`; never do that yourself either.

```yaml
services:
  app:
    volumes:
      - ${HOMENV_CAROOT}/rootCA.pem:/etc/homenv-ca.pem:ro
    environment:
      NODE_EXTRA_CA_CERTS: /etc/homenv-ca.pem
```

## Domain

`localhost` is the default and needs no DNS. The domain is set machine-wide by
`homenv setup --domain <d>` and per project with `domain:` in `homenv.yaml`. Anything else needs
name resolution the user sets up (see "Custom domains" in the homenv README). Do not use
`.local`; use `.dev` only with HTTPS on.

## Inside versus outside

| Caller | Address to use |
|---|---|
| Browser, curl on the host | `HOMENV_URL_<SERVICE>` or the localhost port |
| Another service in the same project | `http://<service>:<port>` |
| An offered service (routed or `private:`) of a project in the same group that this project links to and that lets it in | `HOMENV_LINK_<PROJECT>_INTERNAL_URL`: `http://<project>.<group>.internal:<container port>`, for example `http://api.shop.internal:4000` (see `layouts.md`) |
| A service in another project with no shared group, no link, or no `allow` | No path from a container: the proxy answers `403 Forbidden` to a container that reaches it directly. The browser uses `HOMENV_LINK_<PROJECT>_URL` |
| Another project's database, or any service it added with `homenv add` | No path, in a group or not |

Server-side code in a frontend framework runs inside the container, so it uses the internal
address; code that runs in the browser uses the public one.
