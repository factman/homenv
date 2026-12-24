---
title: homenv migrate
parent: Commands
nav_order: 23
---

# homenv migrate

Convert a project from the old settings layout to homenv.yaml.

## Synopsis

```text
homenv migrate
```

## Description

Projects created with homenv 0.2 or earlier keep their settings in `.homenv/config` and
`.homenv/check.sh`. `migrate` writes an equivalent `homenv.yaml` at the project root. Review it,
then delete the two old files and replace the `.homenv` lines in `.gitignore` with `.homenv/`.

## Examples



```bash
homenv migrate
```

---

[← homenv destroy](destroy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv help →](help.md)
