---
title: HTTPS
parent: Guides
nav_order: 2
---

# HTTPS

HTTPS is off by default and applies to domain names. Localhost ports stay plain `http`.

## Turn it on

```bash
homenv setup --https
```

1. homenv downloads a pinned release of [mkcert](https://github.com/FiloSottile/mkcert) for
   your machine into `~/.config/homenv/bin` and verifies its checksum. A file that does not
   match is deleted, not used. A mkcert already on your PATH is used instead.
2. It offers to create a local certificate authority and trust it. Your system asks for your
   password once. No tool can skip this step, because it changes what your machine trusts.
3. From then on [`homenv up`](../commands/up.md) creates a certificate per environment, serves
   routed services on `https://`, and redirects `http://` names to it.

The certificate covers the environment's base name and the names one level below it:
`myapp.localhost` and `*.myapp.localhost` for prod, `myapp-dev.localhost` and
`*.myapp-dev.localhost` for dev. In a [group](groups-and-links.md) each project has its own, for
example `api.shop.localhost` and `*.api.shop.localhost`. When an address changes, the next
`homenv up` makes a new certificate. See [How addresses are named](../reference/address-names.md).

## Turn it off

```bash
homenv setup --no-https
```

## Limits

- Only this machine trusts the certificates. Another device on your network will warn.
- Firefox on Linux needs the `nss` tools installed for the trust step to cover it.
- A container that calls an `https://` homenv address does not trust the authority by default.
  Mount it and point the runtime at it:

```yaml
services:
  app:
    volumes:
      - ${HOMENV_CAROOT}/rootCA.pem:/etc/homenv-ca.pem:ro
    environment:
      NODE_EXTRA_CA_CERTS: /etc/homenv-ca.pem
```

Calls between services of one project use plain HTTP by service name and need none of this.
Neither do calls from one project to another that it links to in a
[group](groups-and-links.md): they use plain HTTP on a network of the two projects' own, for
example `http://api.shop.internal:4000`.

## The certificate authority and its key

The trust step creates a certificate authority that belongs to your machine. Your system and
browsers then accept any certificate it signs, for any site name. Two files make it up, in the
folder `mkcert -CAROOT` prints:

| File | What it is | Rule |
|---|---|---|
| `rootCA.pem` | The public certificate | Safe to mount into a container, as above |
| `rootCA-key.pem` | The private key | Never mount it, copy it, commit it or send it to anyone |

Whoever has the key can make certificates your machine trusts for any site, and so read or
change your HTTPS traffic. That is why the example above mounts the one file `rootCA.pem`, not
the folder. With HTTPS on, [`homenv validate`](../commands/validate.md) and `homenv up` refuse a
compose file that mounts the folder or the key:

```text
error: service "app" mounts /path/to/mkcert, which holds the private key of your local certificate authority (mount only rootCA.pem)
```

To remove the authority from your system and browsers when you no longer want it:

```bash
mkcert -uninstall
```

If mkcert is not on your PATH, homenv's copy is `~/.config/homenv/bin/mkcert`. After that,
delete the folder that `mkcert -CAROOT` prints to destroy the key. See [Security](security.md).

---

[← Routing](routing.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Custom domains →](custom-domains.md)
