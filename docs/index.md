---
title: Home
nav_order: 1
permalink: /
---

<div class="hv-hero">
  <img src="assets/images/logo-dark.svg" alt="homenv">
  <p class="hv-tag">Run your whole project on your own machine.</p>
  <p class="hv-sub">homenv gives every project its own isolated environment on Docker Compose: front end, API and database, with dev and prod side by side. Push to the cloud when you choose to, not because the pipeline needs it.</p>
  <div class="hv-actions">
    <a class="hv-btn" href="quick-start/">Quick start</a>
    <a class="hv-btn hv-ghost" href="commands/">Commands</a>
    <a class="hv-btn hv-ghost" href="https://github.com/factman/homenv">GitHub</a>
  </div>
</div>

## Requirements

| Need | Notes |
|---|---|
| macOS or Linux | With Docker and the Compose plugin. Docker Desktop on macOS |
| git, bash and curl | Already on macOS and most Linux systems |
| Node.js or Deno | Only for the package installs |

## Install

homenv is in beta, so you ask for the `beta` tag.

```bash
npm install -g @arcstack/homenv@beta
```

```bash
pnpm add -g @arcstack/homenv@beta
```

```bash
yarn global add @arcstack/homenv@beta
```

With Deno. `VERSION` is on the [Release](release.md) page, for example `0.9.0-beta.1`:

```bash
deno install -g -A -n homenv jsr:@arcstack/homenv@VERSION
```

From GitHub Packages, which needs a token with the `read:packages` scope:

```bash
npm login --scope=@arcstack --registry=https://npm.pkg.github.com
npm install -g @arcstack/homenv@beta
```

With git:

```bash
git clone https://github.com/factman/homenv ~/.homenv
~/.homenv/install.sh
```

Then, once on each machine:

```bash
homenv setup      # how you reach your apps: ports, names or both
homenv doctor     # confirms everything is in place
```

Details, updating and uninstalling: [Install](getting-started/install.md)

## Create and start an app

```bash
homenv new myapp --template react
cd myapp
homenv up dev
```

```text
myapp-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

```bash
homenv up prod         # the committed main branch, next to dev, at http://myapp.localhost
homenv add postgres    # a database, private to the project
homenv stop            # stop dev. Data stays in the project folder
```

Pick the recipe for your project: [Quick starts](quick-start/index.md).

## Features

<div class="hv-grid">
  <div class="hv-card"><h3>Isolated</h3><p>Each project has its own containers, private network, addresses and memory caps.</p></div>
  <div class="hv-card"><h3>Dev and prod together</h3><p>Dev runs your working tree. Prod is built from the main branch, alongside it.</p></div>
  <div class="hv-card"><h3>Ports, names, or both</h3><p>localhost:3000 as usual, and myapp-dev.localhost on top, with optional HTTPS.</p></div>
  <div class="hv-card"><h3>Nothing hidden</h3><p>All data lives in the project folder. Delete the folder and it is gone.</p></div>
  <div class="hv-card"><h3>One settings file</h3><p>homenv.yaml at the project root, with editor completion and no secrets.</p></div>
  <div class="hv-card"><h3>Settings and variables</h3><p>Sizes and limits live in homenv.yaml. Your .env files reach the containers with no dotenv package.</p></div>
  <div class="hv-card"><h3>29 templates</h3><p>React, Vue, Angular, Svelte, htmx, Node, Deno, Go, Rust, or a blank workspace.</p></div>
  <div class="hv-card"><h3>Agent-ready</h3><p>Ships a skill and machine-readable commands for coding agents.</p></div>
</div>

## Contents

### [Getting started](getting-started/index.md)

[Install](getting-started/install.md) · [Concepts](getting-started/concepts.md) · [Compare the workflows](getting-started/comparison.md)

### [Quick starts](quick-start/index.md)

[One app](quick-start/standalone.md) · [A project you already have](quick-start/existing-project.md) · [A monorepo](quick-start/monorepo.md) · [Several repositories](quick-start/polyrepo.md) · [Microservices](quick-start/microservices.md) · [With a coding agent](quick-start/with-an-agent.md)

### [Commands](commands/index.md)

[setup](commands/setup.md) · [new](commands/new.md) · [init](commands/init.md) · [templates](commands/templates.md) · [list](commands/list.md) · [prune](commands/prune.md) · [proxy](commands/proxy.md) · [update](commands/update.md) · [completion](commands/completion.md) · [skill](commands/skill.md) · [doctor](commands/doctor.md) · [up](commands/up.md) · [stop](commands/stop.md) · [down](commands/down.md) · [restart](commands/restart.md) · [status](commands/status.md) · [url](commands/url.md) · [open](commands/open.md) · [publish](commands/publish.md) · [env](commands/env.md) · [promote](commands/promote.md) · [logs](commands/logs.md) · [run](commands/run.md) · [exec](commands/exec.md) · [build](commands/build.md) · [add](commands/add.md) · [remove](commands/remove.md) · [db](commands/db.md) · [snapshot](commands/snapshot.md) · [package](commands/package.md) · [validate](commands/validate.md) · [check](commands/check.md) · [seed](commands/seed.md) · [trust](commands/trust.md) · [destroy](commands/destroy.md) · [help](commands/help.md)

### [Configuration](configuration/index.md)

[homenv.yaml](configuration/homenv-yaml.md) · [Settings and variables](configuration/environment-variables.md) · [Machine-wide settings](configuration/machine-settings.md) · [Rules](configuration/rules.md) · [Project layout](configuration/project-layout.md)

### [Guides](guides/index.md)

[Routing](guides/routing.md) · [HTTPS](guides/https.md) · [Custom domains](guides/custom-domains.md) · [Memory](guides/memory.md) · [Data and volumes](guides/data-and-volumes.md) · [Branches and environments](guides/branching.md) · [Project layouts](guides/layouts.md) · [Groups and links](guides/groups-and-links.md) · [Editing compose files](guides/compose-files.md) · [Adding services](guides/add-ons.md) · [Deploying](guides/deploying.md) · [Publishing options](guides/publishing.md) · [Templates](guides/templates.md) · [Your own templates](guides/custom-templates.md) · [Coding agents](guides/coding-agents.md) · [Security](guides/security.md) · [Troubleshooting](guides/troubleshooting.md) · [Developing homenv](guides/developing.md)

### [Reference](reference/index.md)

[How addresses are named](reference/address-names.md) · [Routing in detail](reference/routing.md) · [Project layouts in detail](reference/layouts.md) · [A monorepo in detail](reference/monorepo.md) · [Several repositories in detail](reference/polyrepo.md) · [Groups and links in detail](reference/groups-and-links.md) · [Branches and environments in detail](reference/branching.md) · [Data, volumes and snapshots](reference/data-and-snapshots.md) · [Add-on settings](reference/add-ons.md) · [Deploying in detail](reference/deploying.md) · [Publishing in detail](reference/publishing.md) · [Coding agents in detail](reference/coding-agents.md) · [Security model](reference/security-model.md) · [Developing and releasing homenv](reference/developing.md)

### [Release](release.md)

The current version, its signature and its checksums.

### Licence

homenv is open source under the Apache License 2.0. The source, the issues and how to contribute are on [GitHub](https://github.com/factman/homenv).
