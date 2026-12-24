---
title: homenv url
parent: Commands
nav_order: 14
---

# homenv url

Print the addresses of the routed services.

## Synopsis

```text
homenv url [ENV]
```

## Description

One line per routed service, tab-separated: the service, then its domain name and its
localhost address (one column only when a single routing mode is in use). It works whether or
not the environment is running.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |

## Examples



```bash
homenv url
```

Open the dev app in a browser (macOS):

```bash
open "$(homenv url dev | head -1 | cut -f2)"
```

## Notes

Ports can shift when another environment holds them, so read addresses from here rather than assuming them.

---

[← homenv status](status.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv env →](env.md)
