---
title: Publishing in detail
parent: Reference
nav_order: 11
---

# Publishing in detail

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

Both run as a container beside your service, so homenv starts and removes them itself. The
images are pinned to exact versions (`cloudflare/cloudflared:2026.12.2` and
`ngrok/ngrok:3.39.17-alpine`) and change only with a homenv release. The tunnel container runs
with every Linux capability dropped and `no-new-privileges`.

## Foreground or background

| | Command | The link lasts |
|---|---|---|
| Foreground | `homenv publish` | Until you press Ctrl-C, and 8 hours at most unless you give `--expire` |
| Background | `homenv publish --detach` | 8 hours, then it closes by itself. Or until you close it, or stop the environment |

`--expire TIME` sets the limit for either kind: a number with an optional `s`, `m`, `h` or `d`,
such as `30m`, `8h`, `2d` or `600`. Anything else is an error. `0` means never, which leaves a
public link open until someone remembers it. Prefer a time. No limit, or more than 30 days, is
accepted only from a terminal.

A script or a coding agent cannot open a link by itself. Without a terminal, `homenv publish`
stops with `This command waits for a person` until you ran
[`homenv approve`](../commands/approve.md) in your own terminal.

A foreground link whose `homenv publish` command was killed is closed the next time any
`homenv publish ...` command runs.

```bash
homenv publish dev api --detach --expire 2h
```

A background link is easy to forget. Besides the time limit, homenv gives you the two commands
to stay in control:

```bash
homenv publish list
```

```text
ENVIRONMENT  SERVICE  VIA         SINCE           CLOSES IN  PUBLIC LINK
myapp-dev    api      cloudflare  12 minutes ago  108 min    https://example-words.trycloudflare.com
```

```bash
homenv publish stop
```

`publish list` shows every link on the machine, from any folder. `publish stop` closes the
links of the current project; `publish stop dev api` closes one; `publish stop --all` closes
every link on the machine.

Stopping or removing an environment closes its links too: `homenv stop`, `homenv down`,
`homenv env remove`, `homenv destroy` and `homenv prune` all do it.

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

If you already use ngrok, it works as it is.

| You have | What happens |
|---|---|
| Run `ngrok config add-authtoken` before | homenv reads the token from ngrok's own settings file |
| `NGROK_AUTHTOKEN` exported in your shell | homenv hands it to the tunnel container in a private file |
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
  homenv prints this warning each time.
- Requests arrive at your app as if they came from `localhost`, because the `Host` header is
  rewritten unless you pass `--keep-host`. A visitor sees what a browser on your machine sees.
  An app that treats `localhost` as trusted, for example by showing a debug console or an admin
  page only there, shows it to the visitor too. Do not publish a service that shows secrets or
  runs commands.
- Publish the service that needs it, not the whole project: `homenv publish dev api`.
- Development servers show stack traces and debug pages. Check what yours exposes.
- Give a link a time limit. Every link closes after 8 hours by default; set a shorter
  one with `--expire`. Do not use `--expire 0` for a link you might forget.
- Stop publishing when you are done. Ctrl-C ends a foreground link. For background links, run
  `homenv publish list` to see what is open and `homenv publish stop --all` to close everything.
  [`homenv stop --global`](../commands/stop.md) also ends any that is left.
- Your ngrok token is not put in the tunnel container's variables. homenv writes it to a file
  only you can read (mode 600, under `~/.config/homenv/publish/`), mounts that file read-only,
  and removes it when the link closes.
- The ngrok flags homenv uses were checked against the pinned ngrok image. One of them,
  `--host-header`, is marked deprecated by ngrok and still works in that version. A run with a
  real ngrok account is still untested.

## Publishing is not deploying

A tunnel depends on your machine being on. For something that should stay up, build images
with [`homenv package`](../commands/package.md) and run them on a host: see [Deploying](deploying.md).

See [`homenv publish`](../commands/publish.md) for every option and for how the tunnel works.

---

[← Deploying in detail](deploying.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Coding agents in detail →](coding-agents.md)
