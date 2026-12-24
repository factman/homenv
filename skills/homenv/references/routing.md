# Hostnames and routing

## Scheme

```
http://<service>.<project>-<env>.<domain>
http://web.myapp-dev.localhost
http://api.myapp-prod.localhost
http://web.myapp-dev-fix-login.localhost      (git worktree "fix-login")
```

A service is routed only if `.homenv/config` lists it:

```
ROUTES="web:3000 api:4000"
```

The number is the port the process listens on **inside** the container. The process must listen
on `0.0.0.0`, not `127.0.0.1`. After changing `ROUTES`, run `homenv up` again.

## The proxy

One Traefik container, `homenv-proxy`, shared by all projects. It binds `127.0.0.1` only, so
nothing is exposed to the local network. `homenv up` starts it when a project has routes.
`homenv proxy down` stops it when nothing needs it.

If port 80 is taken, the user can run `homenv setup --http-port 8080`; URLs then carry `:8080`.
That is a machine-wide change: ask first.

## Domain

`localhost` is the default and needs no DNS: browsers and curl resolve any `*.localhost` name to
the local machine. Some programs running directly on the host (not in a browser) may not; for
those, use a `test` domain or call the service from inside a container.

The domain is set machine-wide by `homenv setup --domain <d>` and can be overridden per project
with `DOMAIN=` in `.homenv/config`. Anything other than `localhost` needs name resolution that the
user sets up (see "Custom domains" in the homenv README). Do not use `.local` or `.dev`.

HTTPS is not provided yet; all URLs are plain HTTP.

## Inside versus outside

| Caller | Address to use |
|---|---|
| Browser, curl on the host | `HOMENV_URL_<SERVICE>` |
| Another service in the same project | `http://<service>:<port>` |
| A service in another project | proxy hostname plus `extra_hosts` (see `layouts.md`) |

Server-side code in a frontend framework runs inside the container, so it uses the internal
address; code that runs in the browser uses the public URL.
