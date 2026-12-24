# Hostnames and routing

## Scheme

```
<scheme>://<service>.<project>-<env>.<domain>
http://web.myapp-dev.localhost
http://api.myapp-prod.localhost
http://app.myapp-dev-fix-login.localhost      (git worktree "fix-login")
https://app.myapp-dev.localhost               (when HTTPS is on)
```

A service is routed only if `.homenv/config` lists it:

```
ROUTES="web:3000 api:4000"
```

The number is the port the process listens on **inside** the container. The process must listen
on `0.0.0.0`, not `127.0.0.1`. After changing `ROUTES`, run `homenv up` again.

## What happens on `homenv up`

1. homenv reads `ROUTES` and writes a generated compose override (`.homenv/run/<name>.yaml`).
   For each routed service it adds the proxy labels and attaches the service to the shared
   `homenv-proxy` network. Unrouted services (databases, workers) stay on the project's private
   network only.
2. It starts the proxy if needed. The proxy is one Traefik container that watches Docker and
   picks up the labels within a second or two.
3. A request to `web.myapp-dev.localhost` resolves to `127.0.0.1`, reaches the proxy on port 80
   (or 443), and the proxy forwards it to that container by its hostname.

Never write Traefik labels, `ports:` or networks by hand. Read URLs from `homenv url`,
`homenv status --json` or the `HOMENV_URL_<SERVICE>` variables.

## The proxy

It binds `127.0.0.1` only, so nothing is exposed to the local network.
`homenv proxy up|down|status|logs` manages it; `homenv proxy down` stops it when nothing needs it.

If a port is taken, the user can run `homenv setup --http-port 8080` (or `--https-port 8443`);
URLs then carry the port. That is a machine-wide change: ask first.

## HTTPS

Off by default. The user turns it on once with `homenv setup --https`. It uses mkcert:

- mkcert creates a local certificate authority and adds it to the system trust store. That step
  (`mkcert -install`) changes security settings and asks for the user's password. **Never run it
  yourself; the user does it through `homenv setup`.**
- On `homenv up`, homenv creates one certificate per environment (for `*.myapp-dev.localhost`),
  because a wildcard covers a single level of names. Certificates live beside the homenv config
  in `~/.config/homenv/certs`.
- Every routed service is then served on `https://`, and plain `http://` redirects to it.
- Calls between services inside a project stay plain HTTP by service name.

If a container must call an `https://` homenv URL, it does not trust the local authority by
default. Mount the authority and point the runtime at it, for example for Node:

```yaml
services:
  app:
    volumes:
      - ${HOMENV_CAROOT}/rootCA.pem:/etc/homenv-ca.pem:ro
    environment:
      NODE_EXTRA_CA_CERTS: /etc/homenv-ca.pem
```

`homenv doctor` reports whether HTTPS is on and whether the authority exists.

## Domain

`localhost` is the default and needs no DNS: browsers and curl resolve any `*.localhost` name to
the local machine. Some programs running directly on the host (not in a browser) may not; for
those, use a `test` domain or call the service from inside a container.

The domain is set machine-wide by `homenv setup --domain <d>` and can be overridden per project
with `DOMAIN=` in `.homenv/config`. Anything other than `localhost` needs name resolution that the
user sets up (see "Custom domains" in the homenv README). Do not use `.local`; use `.dev` only
with HTTPS on.

## Inside versus outside

| Caller | Address to use |
|---|---|
| Browser, curl on the host | `HOMENV_URL_<SERVICE>` |
| Another service in the same project | `http://<service>:<port>` |
| A service in another project | proxy hostname plus `extra_hosts` (see `layouts.md`) |

Server-side code in a frontend framework runs inside the container, so it uses the internal
address; code that runs in the browser uses the public URL.
