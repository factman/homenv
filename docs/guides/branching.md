---
title: Branches and environments
parent: Guides
nav_order: 6
---

# Branches and environments

Each environment runs one source: a git branch, or your working tree.

## In short

| Environment | Runs | From |
|---|---|---|
| `dev` | Your files, with live reload | The working tree, whatever branch is checked out |
| `prod` | Self-contained images | The last commit on `main` |
| Any you add, such as `staging` | What its compose file builds | The last commit on its own branch |

- You never switch branches to run prod. Uncommitted work cannot leak into it.
- `homenv promote` moves committed code one step on and rebuilds the target.
- All environments can run at the same time.

## Promote dev to prod

```bash
homenv promote dev prod
```

It merges the dev branch into `main` without switching your checkout, then runs
`homenv up prod`.

## Add an environment

```bash
homenv env add staging --commit
```

```bash
homenv up staging
```

It gets its own address (`myapp-staging.localhost`), ports, data folder and `.env.staging`
file.

## A typical flow

| Step | Command |
|---|---|
| Work | On `dev`, with `homenv up` |
| Check | `homenv check`, then commit |
| Hand over for testing | `homenv promote dev staging` |
| Release | `homenv promote staging prod` |
| Ship | [`homenv package prod`](../commands/package.md) |

`homenv promote dev staging prod` does both promotions in one command.

## Other things you can do

| Want | Command |
|---|---|
| Prod from current, uncommitted files | `homenv up prod --working-tree` |
| Prod from a tag or another branch | `homenv up prod --from v1.2.0` |
| A live environment like dev, with separate data | `homenv env add scratch --live` |
| See every environment | `homenv env list` |
| Remove one (its data is kept) | `homenv env remove staging` |
| Two branches live at once | A git worktree: it gets its own name, ports, addresses and data |

## Good to know

- Only committed work is promoted. `homenv promote` never pushes, and it moves code, not data.
- In a project with a `check:` list, promote refuses files that have not passed
  [`homenv check`](../commands/check.md). `--unchecked` skips that. It is your decision, not
  an agent's.
- Started by a script or a coding agent, `promote` and `env remove` wait for your
  [`homenv approve`](../commands/approve.md).
- A git worktree does not take over compose or group approvals. Run
  [`homenv trust`](../commands/trust.md) in the worktree folder.
- After a `git checkout`, merge or rebase, a folder mounted by itself can be empty in a
  running container. Run `homenv restart dev SERVICE`.

## More detail

- [Branches and environments in detail](../reference/branching.md): the check gate, kinds of
  environment, removing, worktree names and approvals.
- [`homenv promote`](../commands/promote.md), [`homenv env`](../commands/env.md),
  [`homenv check`](../commands/check.md).

---

[← Data and volumes](data-and-volumes.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layouts →](layouts.md)
