---
title: Your own templates
parent: Guides
nav_order: 10
---

# Your own templates

Put a folder in `~/.config/homenv/templates/` and it appears in
[`homenv templates`](../commands/templates.md) and in the `homenv new` menu.

```text
~/.config/homenv/templates/my-stack/
├── template.conf
├── homenv.yaml
├── compose.yaml  compose.dev.yaml  compose.prod.yaml
├── env/dev.env  env/prod.env
└── Dockerfile and source
```

## template.conf

```text
DESCRIPTION="What this template is, in one line"
KIND=service
DB_SERVICE=app
ORDER=15
```

| Key | Meaning |
|---|---|
| `DESCRIPTION` | Shown in the list and the menu |
| `KIND` | `service`, `cli` or `library` |
| `DB_SERVICE` | Service that receives `DATABASE_URL` from `--db`. Leave empty if a database makes no sense |
| `ORDER` | Position in the list; lower comes first |

## Placeholders

`__PROJECT__` anywhere in a text file is replaced by the project name.

## Tips

- Start by copying the closest built-in template from the `templates/` folder of the install.
- A template of yours with the same name as a built-in one wins.
- `AGENTS.md`, `CLAUDE.md`, `.gitignore` and `.dockerignore` are added for you unless your
  template includes its own.

---

[← Templates](templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Coding agents →](coding-agents.md)
