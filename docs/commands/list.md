---
title: homenv list
parent: Commands
nav_order: 5
---

# homenv list

Show every homenv environment on the machine, with memory use.

## Synopsis

```text
homenv list
homenv ls
```

## Description

One row per service, across all projects: environment, service, state, current memory use
against its limit, and addresses. Use it to see what is running and what to stop.

## Examples



```bash
homenv list
```

## See also

- [`homenv status`](status.md) for one project
- [Memory](../guides/memory.md)

---

[← homenv templates](templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv proxy →](proxy.md)
