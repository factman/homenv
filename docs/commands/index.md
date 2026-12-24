---
title: Commands
nav_order: 3
has_children: true
has_toc: false
---

# Commands

Every homenv command, one page each, with all of its arguments and options.

Commands marked with * ask questions when run on a terminal. Every answer also has a flag, and `--yes` accepts the defaults, so scripts never get a prompt.

## Machine-wide

| Command | What it does |
|---|---|
| [`homenv setup`](setup.md) * | Set the machine-wide defaults: how apps are reached, the domain, HTTPS and memory. |
| [`homenv new`](new.md) * | Create a new project from a template. |
| [`homenv init`](init.md) * | Add homenv to an existing project without overwriting anything. |
| [`homenv templates`](templates.md) | List the project templates. |
| [`homenv list`](list.md) | Show every homenv environment on the machine, with memory use. |
| [`homenv proxy`](proxy.md) | Control the shared proxy that serves domain names. |
| [`homenv skill`](skill.md) | Install the homenv agent skill for coding agents. |
| [`homenv doctor`](doctor.md) | Check that homenv and its requirements are working. |
| [`homenv help`](help.md) | Show the command summary or the version. |

## Inside a project

| Command | What it does |
|---|---|
| [`homenv up`](up.md) | Build and start an environment. |
| [`homenv stop`](stop.md) | Stop an environment and keep its containers. |
| [`homenv down`](down.md) | Stop an environment and remove its containers. |
| [`homenv restart`](restart.md) | Restart the services of a running environment. |
| [`homenv status`](status.md) | Show the state and addresses of a project's environments. |
| [`homenv url`](url.md) | Print the addresses of the routed services. |
| [`homenv env`](env.md) | Show which env files an environment loads. |
| [`homenv logs`](logs.md) | Follow the logs of an environment. |
| [`homenv run`](run.md) | Run a one-off command in a fresh container of a service. |
| [`homenv exec`](exec.md) | Run a command in a running container. |
| [`homenv build`](build.md) | Build an environment's images without starting it. |
| [`homenv validate`](validate.md) | Check the compose files and homenv.yaml against the rules. |
| [`homenv check`](check.md) | Run the project's checks: tests, lint, a production build. |
| [`homenv destroy`](destroy.md) * | Remove everything homenv created for a project. |
| [`homenv migrate`](migrate.md) | Convert a project from the old settings layout to homenv.yaml. |

Inside a project, `ENV` defaults to `dev`.

---

[← Concepts](../getting-started/concepts.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv setup →](setup.md)
