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

## See also

- [Templates](../guides/templates.md)
- [Your own templates](../guides/custom-templates.md)

---

[← homenv init](init.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv list →](list.md)
