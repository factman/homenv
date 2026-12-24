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
| `domains` | `http://<service>.<project>-<env>.<domain>` and the bare name for `main` | used |
| `both` (default) | both | used |

```
http://localhost:3000                       ports
http://myapp-dev.localhost                  main service (or the only routed one)
http://api.myapp-dev.localhost              any routed service
http://myapp-dev-fix-login.localhost        git worktree "fix-login"
https://myapp-dev.localhost                 when HTTPS is on (domain names only)
```

## Ports

- homenv publishes each routed service on `127.0.0.1:<port>`. Never write `ports:` yourself.
- It asks for the declared port (the third part, else the container port). If another homenv
  environment holds it, even a stopped one, or another program is listening, it takes the next
  free port and says so.
- The assignment is remembered in `.homenv/run/<name>.ports`, so an environment keeps its port
  across restarts. `dev` and `prod` of one project therefore get different ports.
- **Never assume a port.** Read `homenv url`, `homenv status --json` (`local_url`), or
  `HOMENV_PORT_<SERVICE>`.

## Domain names

1. On `homenv up`, homenv writes a generated compose override (`.homenv/run/<name>.yaml`) with
   proxy labels for each routed service and attaches it to the shared `homenv-proxy` network.
   Unrouted services (databases, workers) stay on the project's private network only.
2. It starts the proxy if needed: one Traefik container, bound to `127.0.0.1`, that watches
   Docker and picks the labels up within a second or two.
3. A request to `api.myapp-dev.localhost` resolves to `127.0.0.1`, reaches the proxy on port 80
   (or 443) and is forwarded by hostname.

The `main` service answers on both `myapp-dev.localhost` and `<service>.myapp-dev.localhost`.
With a single route, that service is `main` automatically.

`homenv proxy up|down|status|logs` manages the proxy. If port 80 is taken, the user can run
`homenv setup --http-port 8080`; names then carry the port. That is machine-wide: ask first.

## Variables for compose files

| Variable | Value |
|---|---|
| `HOMENV_URL_<SVC>` | The service's address: the domain name when names are on, else the localhost port |
| `HOMENV_ORIGINS_<SVC>` | Every address it answers on, comma-separated. Use for CORS allow-lists |
| `HOMENV_PORT_<SVC>` | Its localhost port (ports and both modes) |
| `HOMENV_DOMAIN`, `HOMENV_HOST` | `localhost`, `myapp-dev.localhost` |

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
  `*.myapp-dev.localhost`), stored in `~/.config/homenv/certs`.
- Routed services are then served on `https://`, and `http://` names redirect to it.

A container that must call an `https://` homenv address needs the authority:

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
| A service in another project | proxy hostname plus `extra_hosts` (see `layouts.md`) |

Server-side code in a frontend framework runs inside the container, so it uses the internal
address; code that runs in the browser uses the public one.
