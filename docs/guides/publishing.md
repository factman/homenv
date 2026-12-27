---
title: Publishing options
parent: Guides
nav_order: 9.6
---

# Publishing options

Publishing gives a service on your machine a public address for a while: for a demo, a test on
a phone, or webhooks.

## In short

| | Cloudflare quick tunnel | ngrok |
|---|---|---|
| Command | `homenv publish` | `homenv publish --via ngrok` |
| Needs an account | No | Yes, free |
| Address | Random each run | Random, or fixed with `--domain` |

Nothing needs installing: the tunnel runs as a container beside your service.

## Open and close a link

```bash
homenv publish dev api
```

Ctrl-C closes it. To keep it open in the background:

```bash
homenv publish dev api --detach --expire 2h
```

```bash
homenv publish list
```

```bash
homenv publish stop
```

| Want | Use |
|---|---|
| One quick webhook test | `homenv publish dev api` |
| Ongoing webhook work | `homenv publish dev api --via ngrok --domain myapp.ngrok.app` |
| ngrok as the project default | `publish_via: ngrok` in `homenv.yaml` |
| Close every link on the machine | `homenv publish stop --all` |

## Good to know

- A published service is open to anyone who has the link. There is no password in front.
- Requests arrive as if they came from `localhost`. Do not publish a service that shows
  secrets, a debug console or an admin page.
- Every link closes after 8 hours by default. Set a shorter time with `--expire`. Do not use
  `--expire 0` for a link you might forget.
- A script or a coding agent cannot open a link by itself. It waits for your
  [`homenv approve`](../commands/approve.md).
- Stopping or removing an environment closes its links.

## More detail

- [Publishing in detail](../reference/publishing.md): time limits, an existing ngrok setup,
  other tunnel methods, the full safety list.
- [`homenv publish`](../commands/publish.md).
- For something that should stay up, see [Deploying](deploying.md).

---

[← Deploying](deploying.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Templates →](templates.md)
