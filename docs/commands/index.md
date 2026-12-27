---
title: Commands
nav_order: 3
has_children: true
has_toc: false
---

# Commands

Every homenv command, one page each, with all of its arguments and options.

Commands marked with * ask questions when run on a terminal. Every answer also has a flag, and `--yes` accepts the defaults, so scripts never get a prompt. Two things are different. [`homenv trust`](trust.md) is answered by a person only. And the commands that delete data, reach other projects, publish or change what an environment runs wait for [`homenv approve`](approve.md) when a script or an agent starts them.

## Machine-wide

| Command | What it does |
|---|---|
| [`homenv setup`](setup.md) * | Set the machine-wide defaults: how apps are reached, the domain, HTTPS and memory. |
| [`homenv new`](new.md) * | Create a new project from a template. |
| [`homenv init`](init.md) * | Add homenv to an existing project without overwriting anything. |
| [`homenv templates`](templates.md) | List the project templates. |
| [`homenv list`](list.md) | Show every homenv environment on the machine, with memory use. |
| [`homenv prune`](prune.md) * | Clear homenv's own leftovers: orphaned environments, old image layers, stale certificates. |
| [`homenv proxy`](proxy.md) | Control the shared proxy that serves domain names. |
| [`homenv update`](update.md) | Move homenv to the latest release, a chosen version, or the development line. |
| [`homenv completion`](completion.md) | Print the tab-completion script for your shell. |
| [`homenv skill`](skill.md) | Install the homenv agent skill for coding agents. |
| [`homenv doctor`](doctor.md) | Check that homenv and its requirements are working. |
| [`homenv verify`](verify.md) | Check that this copy of homenv is a genuine, unchanged release. |
| [`homenv approve`](approve.md) * | Let a command run that a script or a coding agent asked for. |
| [`homenv audit`](audit.md) | Show what was run with homenv, where, and whether a person was at a terminal. |
| [`homenv help`](help.md) | Show the command summary or the version. |

## Inside a project

| Command | What it does |
|---|---|
| [`homenv up`](up.md) | Build and start an environment, and wait until the app answers. |
| [`homenv stop`](stop.md) | Stop an environment and keep its containers. `--global` stops every one on the machine. |
| [`homenv down`](down.md) | Stop an environment and remove its containers. |
| [`homenv restart`](restart.md) | Restart the services of a running environment. |
| [`homenv status`](status.md) | Show the state and addresses of a project's environments. |
| [`homenv url`](url.md) | Print the addresses of the routed services. |
| [`homenv open`](open.md) | Open the app in your browser. |
| [`homenv publish`](publish.md) | Put a running service on the internet behind a temporary public link; list and close links. |
| [`homenv env`](env.md) * | Show an environment's settings; add, list and remove environments. |
| [`homenv promote`](promote.md) | Move code forward from one environment to the next, such as dev to staging. Needs a `homenv check` pass. |
| [`homenv logs`](logs.md) | Show the logs of an environment, and follow them on a terminal. |
| [`homenv run`](run.md) | Run a one-off command in a fresh container of a service. |
| [`homenv exec`](exec.md) | Run a command in a running container. |
| [`homenv build`](build.md) | Build an environment's images without starting it. |
| [`homenv add`](add.md) | Add a ready-made service: database, cache, storage, mail catcher and more. |
| [`homenv remove`](remove.md) | Take out a service that was added with `homenv add`. |
| [`homenv db`](db.md) * | Back up, restore and copy an environment's database. |
| [`homenv snapshot`](snapshot.md) * | Save all data of an environment, and go back to it later. |
| [`homenv package`](package.md) | Build an environment into images and a bundle that run on any Docker host. |
| [`homenv validate`](validate.md) | Check the compose files and homenv.yaml against the rules. |
| [`homenv check`](check.md) | Run the project's checks: tests, lint, a production build. `--last` shows the latest runs. |
| [`homenv seed`](seed.md) | Fill an environment with starting data again. Runs by itself on a first start. |
| [`homenv trust`](trust.md) * | Show and approve what a project asks for: commands on your machine, compose settings that reach outside the project, and agent settings. |
| [`homenv destroy`](destroy.md) * | Remove everything homenv created for a project. |

Inside a project, `ENV` defaults to `dev`.

---

[← With a coding agent](../quick-start/with-an-agent.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv setup →](setup.md)
