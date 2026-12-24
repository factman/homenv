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

---

[← Routing](routing.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Custom domains →](custom-domains.md)
