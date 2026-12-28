---
title: homenv publish
parent: Commands
nav_order: 19
---

# homenv publish

Put a running service on the internet behind a temporary public link, and see or close the
links that are open.

## Synopsis

```text
homenv publish [ENV] [SERVICE] [--detach] [--expire TIME] [--via cloudflare|ngrok]
               [--domain NAME] [--keep-host]
homenv publish list
homenv publish stop [ENV] [SERVICE] [--all]
```

`publish ls` is short for `publish list`.

## Description

Opens a tunnel from the public internet to one service of a running environment and prints its
`https://` address. Use it to show work to someone, test on a phone, or receive webhooks from a
payment or messaging provider.

| Form | What it does |
|---|---|
| `homenv publish [ENV] [SERVICE]` | Opens a link and stays in the foreground. The link lasts until you press Ctrl-C. It closes by itself after 8 hours, or after the time given with `--expire` |
| `homenv publish [ENV] [SERVICE] --detach` | Opens a link, prints it and returns. The link stays open in the background and closes by itself after 8 hours, or after the time given with `--expire` |
| `homenv publish list` | Shows everything that is published on this machine, with the links and when each closes |
| `homenv publish stop` | Closes links: of this project, of one environment or service, or all of them |

Nothing is installed on your machine: the tunnel program runs in a container.

**Anyone who has the link can reach the service while it is published. There is no password on
it.** homenv says so each time it opens one.

Requests also arrive at your app as if they came from `localhost`, because the `Host` header is
rewritten unless you pass `--keep-host`. So a visitor sees what a browser on your machine sees,
debug pages and dev tools included. Do not publish a service that shows secrets or runs
commands. Publish `dev` only when what it shows is safe to be seen.

Every link has a time limit: 8 hours unless you set another time with `--expire`, in the
foreground and with `--detach`. A link with no limit (`--expire 0`), or one longer than 30
days, can only be opened from a terminal:

```text
error: a link with no time limit, or one longer than 30 days, can only be opened from your own terminal
```

A link opened with `--detach` stays open after you close the terminal. Check
`homenv publish list` and close what you no longer need.

When a script or a coding agent starts `homenv publish` without a terminal, the command waits
for you: it stops with `This command waits for a person` until you ran
[`homenv approve`](approve.md) in your own terminal. `publish list` and `publish stop` do not
wait.

A foreground link belongs to the `homenv publish` command that opened it. If that command is
killed without a chance to clean up, the tunnel is closed the next time any
`homenv publish ...` command runs, `homenv publish list` included.

## Providers

| | `cloudflare` (default) | `ngrok` |
|---|---|---|
| Account | None | A free ngrok account |
| Setup in advance | None | Your ngrok authtoken, once (see below) |
| Address | Random, new on every run | Random, or a fixed one with `--domain` |
| Good for | Quick demos, a one-off webhook test | Webhooks you register once and keep, request inspection in the ngrok dashboard |
| Image used | `cloudflare/cloudflared:2026.12.2` | `ngrok/ngrok:3.39.17-alpine` |

Choose with `--via`, or set a default for the project in `homenv.yaml`:

```yaml
publish_via: ngrok
```

`HOMENV_PUBLISH_VIA` in your shell sets it for the whole machine, and wins over `homenv.yaml`.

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

You do not need to install the ngrok program. homenv never prints the token. It hands the token
to the tunnel container through a private file, not as a container variable that
`docker inspect` would show:

| | |
|---|---|
| File | `~/.config/homenv/publish/homenv-publish-<project>-<env>-<service>.yml` |
| Access | The folder has mode 700 and the file mode 600: only your user reads it |
| In the container | Mounted read-only |
| Removed | When the link closes: on Ctrl-C, `homenv publish stop`, expiry, or when the environment stops. A token file whose link is gone is removed by the next `homenv publish ...` command |

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE` | A service listed under `routes`. Defaults to the main service |
| `--detach, -d` | Start the tunnel, print the link and return. The tunnel keeps running, for 8 hours unless `--expire` says otherwise |
| `--expire TIME` | Close the link by itself after this long: a number with an optional `s`, `m`, `h` or `d`, such as `30m`, `8h`, `2d` or `600`. `0` means never. Anything else is an error; a typo does not mean "never". Default: `8h`, with and without `--detach`. `0` and anything over 30 days are accepted only from a terminal |
| `--via cloudflare\|ngrok` | The tunnel provider. Defaults to `HOMENV_PUBLISH_VIA` when set, else `publish_via` in `homenv.yaml`, else `cloudflare` |
| `--domain NAME` | ngrok only: the fixed domain to publish on. Must be a plain host name |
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

Publish in the background and carry on working. The link closes after 8 hours:

```bash
homenv publish dev api --detach
```

Publish in the background for half an hour:

```bash
homenv publish dev api --detach --expire 30m
```

A value that is not a time is refused:

```text
error: --expire takes a time such as 30m, 8h or 2d (0 = never)
```

## homenv publish list

```bash
homenv publish list
```

```text
ENVIRONMENT  SERVICE  VIA         SINCE           CLOSES IN  PUBLIC LINK
myapp-dev    api      cloudflare  12 minutes ago  468 min    https://example-words.trycloudflare.com
shop-dev     web      ngrok       2 hours ago     never      https://shop.ngrok.app
```

`CLOSES IN` is the time left in minutes, or `never` for a link with no limit. Links whose time
is up, and foreground links whose `homenv publish` command is gone, are closed before the list
is printed. The link is printed with control characters removed.

It covers every project on the machine and works from any folder. With nothing published it
prints `Nothing is published.`

## homenv publish stop

```text
homenv publish stop [ENV] [SERVICE] [--all]
```

| Form | What it closes |
|---|---|
| `homenv publish stop` | Every link of the current project, in all its environments |
| `homenv publish stop ENV` | The links of that environment |
| `homenv publish stop ENV SERVICE` | The link of that one service |
| `homenv publish stop --all` | Every link on the machine, from any folder. `--global` means the same |

```bash
homenv publish stop
```

```bash
homenv publish stop dev api
```

```bash
homenv publish stop --all
```

`publish stop` also ends the background timer of a link that had a time limit, and removes its
token file.

Links are also closed for you when their environment goes away: [`homenv stop`](stop.md),
[`homenv down`](down.md), [`homenv env remove`](env.md), [`homenv destroy`](destroy.md) and
[`homenv prune`](prune.md) close the public links of the environments they stop or remove, and
print `Closed the public link(s) of <name>.` A detached tunnel would otherwise outlive its app.

## How it works

1. homenv finds the running container of the service and the environment's private network,
   `<project>-<env>_default`.
2. It starts one extra container, `homenv-publish-<project>-<env>-<service>`, on that network,
   with a 128 MB memory limit, all Linux capabilities dropped (`--cap-drop ALL`),
   `no-new-privileges`, and these labels:

   | Label | Value |
   |---|---|
   | `homenv.publish` | The environment's Compose project name, `<project>-<env>` |
   | `homenv.publish.project` | The project name |
   | `homenv.publish.service` | The service |
   | `homenv.publish.via` | `cloudflare` or `ngrok` |
   | `homenv.publish.expires` | When the link closes, as a Unix time. Absent for a link with no limit |
   | `homenv.publish.owner` | The process id of the `homenv publish` command that holds a foreground link open. Absent with `--detach` |

   Because it sits on the same network, it reaches your service by
   its service name and container port (`app:3000`). No port on your machine is opened for it.
3. The tunnel program in that container dials out to the provider and receives a public address.
   homenv reads the address from the container's log, removes control characters from it and
   prints it.
4. Requests to the public address travel provider → tunnel container → your service. The `Host`
   header is rewritten to `localhost` unless you pass `--keep-host`.
5. In the foreground, homenv waits on the container. On Ctrl-C the tunnel container is removed
   and the address stops working. With `--detach`, homenv returns once the link is printed and
   leaves the container running. If no link arrives within 40 seconds, the container is removed
   in both cases.
6. A time limit is enforced in two ways. When the link opens, homenv starts a background timer
   on your machine that removes the tunnel container when the time is up, and records the
   timer's process id in `~/.config/homenv/publish/<container name>.timer`. And every
   `homenv publish ...` command first removes any tunnel whose `homenv.publish.expires` label is
   in the past, which covers a timer that did not survive a restart of the machine. `--expire`
   is checked first: it must be a number of at most nine digits with an optional `s`, `m`, `h`
   or `d`.
7. The same clean-up removes a tunnel whose `homenv.publish.owner` process no longer exists,
   which covers a foreground `homenv publish` that was killed. Then it ends the timers and
   deletes the token files of links that are gone.
8. `homenv publish list` runs `docker ps --filter label=homenv.publish` and reads each link back
   from the container's log. `homenv publish stop` runs `docker rm -f` on the containers that
   match the labels, then runs the clean-up of step 7, which ends their timers and removes
   their token files. Neither keeps a record of the links anywhere else, so the list is always
   what is really running.

Publishing the same service again replaces its earlier tunnel.

Both tunnel images are pinned to an exact version and change only with a homenv release:
`cloudflare/cloudflared:2026.12.2` and `ngrok/ngrok:3.39.17-alpine`. `HOMENV_PUBLISH_IMAGE` in
your shell names another image.

For ngrok, the tunnel is started with `--config` (the private token file),
`--log stdout --log-format logfmt`, `--host-header` and, for a fixed domain, `--url`. ngrok
marks `--host-header` as deprecated; it still works in the pinned version. These flags were
checked against that image. A run with a real ngrok account is still untested.

The environment itself is not changed: no compose file, port or proxy rule is touched.

## Notes

The environment must be running. A random address changes on every run. Cloudflare quick
tunnels are meant for testing and come with no uptime promise; both providers' use falls under
their own terms. Free ngrok accounts show visitors a warning page before a site opens in a
browser; calls from other programs, such as webhooks, are not affected.

[`homenv stop --global`](stop.md) and [`homenv down --global`](down.md) also end any publishing
that is still running.

For an app that should stay online, publishing is the wrong tool: build images with
[`homenv package`](package.md) and run them on a server.

## See also

- [Publishing options](../guides/publishing.md)
- [Security](../guides/security.md)
- [homenv up](up.md)
- [Routing](../guides/routing.md)

---

[← homenv open](open.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv env →](env.md)
