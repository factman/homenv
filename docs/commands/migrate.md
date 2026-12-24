---
title: homenv migrate
parent: Commands
nav_order: 31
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

## How it works

1. It looks for `.homenv/config` in the current folder and above. It stops if there is none, or
   if that folder already has a `homenv.yaml`.
2. It writes `homenv.yaml` from the old `KEY=VALUE` file: `PROJECT` becomes `project`, each entry
   of `ROUTES` becomes an item under `routes`, and `DOMAIN` becomes `domain` when it was set.
   `PROD_BRANCH` becomes `branches: prod: <branch>`, unless it was `main`, which is the default.
3. Every line of `.homenv/check.sh` that is not blank or a comment becomes one item under
   `check`.
4. It copies the settings schema to `.homenv/homenv.schema.json`.

The old files are left as they are. Nothing in Docker changes.

---

[← homenv destroy](destroy.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv help →](help.md)
