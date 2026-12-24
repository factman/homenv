---
title: Publishing options
parent: Guides
nav_order: 9.6
---

# Publishing options

Publishing gives something running on your machine an address on the public internet for a
while. The usual reasons are a demo, a test on a phone, and webhooks: a payment or messaging
provider can only call an address it can reach.

```bash
homenv publish
```

## What is built in

| | Cloudflare quick tunnel | ngrok |
|---|---|---|
| Command | `homenv publish` | `homenv publish --via ngrok` |
| Needs an account | No | Yes, free |
| Needs anything installed | No | No. The ngrok program is optional |
| Setup in advance | None | Your authtoken, once |
| Address | Random each run | Random, or fixed with `--domain` |
| Extras | None | Request inspection and replay in the ngrok dashboard |

Both run as a container beside your service, so homenv starts and removes them itself.

### Which one for webhooks

A provider stores the address you register. With a random address you must re-register after
every restart.

| Situation | Choice |
|---|---|
| One quick test | `homenv publish dev api`, paste the address into the provider |
| Ongoing work on a webhook | ngrok with a fixed domain: register once, reuse every day |

```bash
homenv publish dev api --via ngrok --domain myapp.ngrok.app
```

Make ngrok the default for a project so nobody has to remember the flag:

```yaml
# homenv.yaml
publish_via: ngrok
```

## Working with an existing ngrok setup

If you already use ngrok, there is nothing to migrate.

| You have | What happens |
|---|---|
| Run `ngrok config add-authtoken` before | homenv reads the token from ngrok's own settings file |
| `NGROK_AUTHTOKEN` exported in your shell | homenv passes it to the tunnel container |
| A reserved ngrok domain | Pass it with `--domain` |

The difference from running `ngrok http 3000` yourself is where the tunnel points. homenv aims
it at the service inside the environment's private network, so it works whichever port the
service has on your machine, including when ports are switched off and only domain names are
used.

You can still run the ngrok program directly against a homenv port. [`homenv url`](../commands/url.md)
prints the port:

```bash
ngrok http 3000
```

## Other methods

These are not built in. They work with homenv because a homenv service is an ordinary
`localhost` port.

| Method | Needs | Good for |
|---|---|---|
| Cloudflare named tunnel | A Cloudflare account and a domain on it, `cloudflared` installed | A stable address on your own domain |
| Tailscale Funnel | A Tailscale account, Tailscale installed | Sharing within or beyond your own devices |
| An SSH reverse tunnel | A server you control | Full control, no third party |
| localtunnel and similar | Node.js or a small binary | A quick try with nothing to sign up for |

Point any of them at the address from `homenv url`.

## Staying safe

- A published service is open to anyone who has the link. There is no password in front of it.
- Publish the service that needs it, not the whole project: `homenv publish dev api`.
- Development servers show stack traces and debug pages. Check what yours exposes.
- Stop publishing when you are done. Ctrl-C ends it, and [`homenv stop --global`](../commands/stop.md)
  ends any that is left.

## Publishing is not deploying

A tunnel depends on your machine being on. For something that should stay up, build images
with [`homenv deploy`](../commands/deploy.md) and run them on a host: see [Deploying](deploying.md).

See [`homenv publish`](../commands/publish.md) for every option and for how the tunnel works.

---

[← Deploying](deploying.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Templates →](templates.md)
