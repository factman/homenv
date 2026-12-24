---
title: homenv templates
parent: Commands
nav_order: 4
---

# homenv templates

List the project templates.

## Synopsis

```text
homenv templates
```

## Description

Prints every template with its kind (`service`, `cli` or `library`), whether the database
add-on applies, and a one-line description. Your own templates from
`~/.config/homenv/templates` are included and win over built-in ones of the same name.

## Examples



```bash
homenv templates
```

## How it works

It scans two folders for sub-folders that hold a `template.conf`: `templates/` in the homenv
install and `~/.config/homenv/templates`. A folder without that file, such as the shared
`templates/_common`, is not a template.

`template.conf` is a file of `KEY=VALUE` lines. The table is built from it:

| Key | Used for |
|---|---|
| `DESCRIPTION` | The description column |
| `KIND` | The kind column. `service` when missing |
| `DB_SERVICE` | The service that add-ons connect to. When set, the database column says `yes` |
| `ORDER` | Sort position, lowest first, then by name. 90 when missing |

## See also

- [Templates](../guides/templates.md)
- [Your own templates](../guides/custom-templates.md)

---

[← homenv init](init.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv list →](list.md)
