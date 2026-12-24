---
title: homenv status
parent: Commands
nav_order: 13
---

# homenv status

Show the state and addresses of a project's environments.

## Synopsis

```text
homenv status [ENV] [--json] [--all]
homenv ps ...
```

## Description

Lists each service with its state and addresses. Without `ENV` it covers every environment
the project defines.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Show only this environment. Default: all of them |
| `--json` | Machine-readable output, for scripts and coding agents |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |

## Examples



```bash
homenv status
```

For a script:

```bash
homenv status dev --json
```

## Notes

The JSON has this shape:

```json
{"project":"myapp","root":"/path/myapp","routing":"both","domain":"localhost","https":false,
 "environments":[{"env":"dev","name":"myapp-dev","services":[
   {"service":"app","state":"running","url":"http://myapp-dev.localhost","local_url":"http://localhost:3000"}]}]}
```

## See also

- [`homenv url`](url.md)
- [`homenv list`](list.md) for the whole machine

---

[← homenv restart](restart.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv url →](url.md)
