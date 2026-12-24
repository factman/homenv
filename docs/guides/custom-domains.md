---
title: Custom domains
parent: Guides
nav_order: 3
---

# Custom domains

`localhost` needs no setup and is the right choice for most people. To use another suffix, its
names must resolve to `127.0.0.1`.

## `test`

Reserved for testing, so it can never clash with a real site.

1. Run a local DNS responder for `*.test`, for example dnsmasq with `address=/test/127.0.0.1`.
2. On macOS, create `/etc/resolver/test` containing `nameserver 127.0.0.1`.
3. Tell homenv:

```bash
homenv setup --domain test
```

Steps 1 and 2 need administrator rights once.

## A domain you own

Add a wildcard DNS record such as `*.dev.example.com` pointing to `127.0.0.1`, then:

```bash
homenv setup --domain dev.example.com
```

Lookups then need an internet connection.

## Per project

```yaml
domain: test
```

## Avoid

- `.local`: clashes with network discovery on macOS.
- `.dev`: browsers force HTTPS on it, so it works only with [HTTPS](https.md) on.

---

[← HTTPS](https.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Memory →](memory.md)
