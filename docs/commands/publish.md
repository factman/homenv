---
title: homenv publish
parent: Commands
nav_order: 19
---

# homenv publish

Put a running service on the internet behind a temporary public link.

## Synopsis

```text
homenv publish [ENV] [SERVICE] [--via cloudflare|ngrok] [--domain NAME] [--keep-host]
```

## Description

Opens a tunnel from the public internet to one service of a running environment and prints its
`https://` address. Use it to show work to someone, test on a phone, or receive webhooks from a
payment or messaging provider.

The link lasts until you press Ctrl-C. Nothing is installed on your machine: the tunnel program
runs in a container.

**Anyone who has the link can reach the service while it is published.** Publish `dev` only when
what it shows is safe to be seen.

## Providers

| | `cloudflare` (default) | `ngrok` |
|---|---|---|
| Account | None | A free ngrok account |
| Setup in advance | None | Your ngrok authtoken, once (see below) |
| Address | Random, new on every run | Random, or a fixed one with `--domain` |
| Good for | Quick demos, a one-off webhook test | Webhooks you register once and keep, request inspection in the ngrok dashboard |
| Image used | `cloudflare/cloudflared` | `ngrok/ngrok` |

Choose with `--via`, or set a default for the project in `homenv.yaml`:

```yaml
publish_via: ngrok
```

`HOMENV_PUBLISH_VIA` in your shell sets it for the whole machine.

### Setting up ngrok

1. Create an account at ngrok.com and copy the authtoken from its dashboard.
2. Give homenv the token in one of these ways. It checks them in this order:

   | Where | How |
   |---|---|
   | Your shell | `export NGROK_AUTHTOKEN=...` in your shell profile |
   | ngrok's own settings | `ngrok config add-authtoken TOKEN`, if you have the ngrok program installed. homenv reads the token from ngrok's settings file, so an existing ngrok setup works with no further step |
   | The project | `NGROK_AUTHTOKEN=...` in `.env.local` |

3. For an address that stays the same, claim a domain in the ngrok dashboard and pass it with
   `--domain`.

You do not need to install the ngrok program. The token is handed to the tunnel container through
its environment and is never printed or written to a file by homenv.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE` | A service listed under `routes`. Defaults to the main service |
| `--via cloudflare\|ngrok` | The tunnel provider. Defaults to `publish_via` in `homenv.yaml`, else `cloudflare` |
| `--domain NAME` | ngrok only: the fixed domain to publish on |
| `--keep-host` | Pass the public host name through to your app. By default the app sees `localhost`, because dev servers refuse host names they do not know |

## Examples

Publish the dev app:

```bash
homenv publish
```

Publish the API so a provider can call your webhook:

```bash
homenv publish dev api
```

Publish through ngrok on a fixed address:

```bash
homenv publish dev api --via ngrok --domain myapp.ngrok.app
```

Publish prod and keep the public host name:

```bash
homenv publish prod --keep-host
```

## How it works

1. homenv finds the running container of the service and the environment's private network,
   `<project>-<env>_default`.
2. It starts one extra container, `homenv-publish-<project>-<env>-<service>`, on that network,
   with a 128 MB memory limit. Because it sits on the same network, it reaches your service by
   its service name and container port (`app:3000`). No port on your machine is opened for it.
3. The tunnel program in that container dials out to the provider and receives a public address.
   homenv reads the address from the container's log and prints it.
4. Requests to the public address travel provider → tunnel container → your service. The `Host`
   header is rewritten to `localhost` unless you pass `--keep-host`.
5. On Ctrl-C the tunnel container is removed and the address stops working.

The environment itself is not changed: no compose file, port or proxy rule is touched.

## Notes

The environment must be running. A random address changes on every run. Cloudflare quick
tunnels are meant for testing and come with no uptime promise; both providers' use falls under
their own terms. Free ngrok accounts show visitors a warning page before a site opens in a
browser; calls from other programs, such as webhooks, are not affected.

[`homenv stop --global`](stop.md) also ends any publishing that is still running.

For an app that should stay online, publishing is the wrong tool: build images with
[`homenv deploy`](deploy.md) and run them on a server.

## See also

- [Publishing options](../guides/publishing.md)
- [homenv up](up.md)
- [Routing](../guides/routing.md)

---

[← homenv open](open.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv env →](env.md)
