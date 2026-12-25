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
    <a class="hv-btn" href="getting-started/quick-start.html">Quick start</a>
    <a class="hv-btn hv-ghost" href="commands/">Commands</a>
    <a class="hv-btn hv-ghost" href="https://github.com/factman/homenv">GitHub</a>
  </div>
</div>

```bash
homenv new myapp --template react
cd myapp
homenv up dev
```

```text
myapp-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

<div class="hv-grid">
  <div class="hv-card"><h3>Isolated</h3><p>Each project has its own containers, private network, addresses and memory caps.</p></div>
  <div class="hv-card"><h3>Dev and prod together</h3><p>Dev runs your working tree. Prod is built from the main branch, alongside it.</p></div>
  <div class="hv-card"><h3>Ports, names, or both</h3><p>localhost:3000 as usual, and myapp-dev.localhost on top, with optional HTTPS.</p></div>
  <div class="hv-card"><h3>Nothing hidden</h3><p>All data lives in the project folder. Delete the folder and it is gone.</p></div>
  <div class="hv-card"><h3>One settings file</h3><p>homenv.yaml at the project root, with editor completion and no secrets.</p></div>
  <div class="hv-card"><h3>Settings and variables</h3><p>Sizes and limits live in homenv.yaml. Your .env files reach the containers with no dotenv package.</p></div>
  <div class="hv-card"><h3>28 templates</h3><p>React, Vue, Angular, Svelte, htmx, Node, Deno, Go, Rust, or a blank workspace.</p></div>
  <div class="hv-card"><h3>Agent-ready</h3><p>Ships a skill and machine-readable commands for coding agents.</p></div>
</div>

## Contents

### [Getting started](getting-started/index.md)

[Install](getting-started/install.md) · [Quick start](getting-started/quick-start.md) · [Concepts](getting-started/concepts.md)

### [Commands](commands/index.md)

[setup](commands/setup.md) · [new](commands/new.md) · [init](commands/init.md) · [templates](commands/templates.md) · [list](commands/list.md) · [prune](commands/prune.md) · [proxy](commands/proxy.md) · [update](commands/update.md) · [completion](commands/completion.md) · [skill](commands/skill.md) · [doctor](commands/doctor.md) · [up](commands/up.md) · [stop](commands/stop.md) · [down](commands/down.md) · [restart](commands/restart.md) · [status](commands/status.md) · [url](commands/url.md) · [open](commands/open.md) · [publish](commands/publish.md) · [env](commands/env.md) · [promote](commands/promote.md) · [logs](commands/logs.md) · [run](commands/run.md) · [exec](commands/exec.md) · [build](commands/build.md) · [add](commands/add.md) · [remove](commands/remove.md) · [db](commands/db.md) · [snapshot](commands/snapshot.md) · [package](commands/package.md) · [validate](commands/validate.md) · [check](commands/check.md) · [seed](commands/seed.md) · [trust](commands/trust.md) · [destroy](commands/destroy.md) · [help](commands/help.md)

### [Configuration](configuration/index.md)

[homenv.yaml](configuration/homenv-yaml.md) · [Settings and variables](configuration/environment-variables.md) · [Machine-wide settings](configuration/machine-settings.md) · [Rules](configuration/rules.md) · [Project layout](configuration/project-layout.md)

### [Guides](guides/index.md)

[Routing](guides/routing.md) · [HTTPS](guides/https.md) · [Custom domains](guides/custom-domains.md) · [Memory](guides/memory.md) · [Data and volumes](guides/data-and-volumes.md) · [Branches and environments](guides/branching.md) · [Project layouts](guides/layouts.md) · [Editing compose files](guides/compose-files.md) · [Adding services](guides/add-ons.md) · [Deploying](guides/deploying.md) · [Publishing options](guides/publishing.md) · [Templates](guides/templates.md) · [Your own templates](guides/custom-templates.md) · [Coding agents](guides/coding-agents.md) · [Security](guides/security.md) · [Troubleshooting](guides/troubleshooting.md) · [Developing homenv](guides/developing.md)

### [Release](release.md)

The current version, its signature and its checksums.
