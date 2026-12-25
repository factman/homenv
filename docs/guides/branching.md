---
title: Branches and environments
parent: Guides
nav_order: 6
---

# Branches and environments

## The model

Each environment is tied to one source: a git branch, or your working tree.

| Environment | Runs | From |
|---|---|---|
| `dev` | your files, with live reload | the working tree, whatever branch is checked out |
| `prod` | self-contained images | the last commit on `main` |
| any you add, such as `staging` | what its compose file builds | the last commit on its own branch |

The link between environments and branches is written in `homenv.yaml`:

```yaml
branches:
  prod: main
  staging: staging
```

An environment that is not listed runs the working tree. That is `dev`: it follows whatever you
have checked out, so switching branches switches what dev shows.

`homenv new` creates the `main` and `dev` branches and leaves you on `dev`.

## Why prod is built from a branch

```bash
homenv up prod
```

homenv exports the committed tree of `main` into `.homenv/build/prod/src` and builds from
there. Three things follow:

- You never switch branches to run prod. Dev keeps running from your working tree meanwhile.
- Uncommitted work cannot leak into it.
- What runs is exactly what a commit says, so a problem can be traced to a commit.

The same holds for every environment tied to a branch.

## Promoting dev to prod

To promote is to move a version one step closer to real use. Here it means: bring what is
committed on your dev branch onto `main`, and rebuild prod from it.

```bash
homenv promote dev prod
```

[`homenv promote`](../commands/promote.md) does the git work without switching the branch you
have checked out, then runs `homenv up prod`. It is the same as this by hand:

```bash
git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

What it is careful about:

- Only committed work moves. It warns when you have uncommitted changes.
- When the two branches conflict, it changes nothing and tells you to merge by hand.
- It never pushes. `git push` stays your decision.
- It moves code, not data. [`homenv db copy`](../commands/db.md) moves a database.

| Want | Command |
|---|---|
| Prod from current, uncommitted files | `homenv up prod --working-tree` |
| Prod from a tag or another branch | `homenv up prod --from v1.2.0` |
| A different prod branch | Change `prod:` under `branches:` in `homenv.yaml` |

## More environments

```bash
homenv env add staging
```

This creates `compose.staging.yaml` (a copy of prod's), a `staging:` section under `config:`,
the line `staging: staging` under `branches:`, and the git branch `staging` if there is none.
The environment gets its own address (`myapp-staging.localhost`), ports, data folder and
`.env.staging` file without further setup.

A branch environment is built from committed files, so the two changed files must be on its
branch before it can start. `--commit` does that in the same step:

```bash
homenv env add staging --commit
```

```bash
homenv up staging
```

homenv commits `compose.staging.yaml` and `homenv.yaml`, and nothing else, and moves the
`staging` branch to that commit when the branch is new or has no commits of its own. If the
branch has its own commits, it is left alone and you run `homenv promote dev staging`.

On a terminal, `homenv env add staging` without the flag asks whether to commit. In a script it
commits nothing and prints the steps; `--no-commit` says so explicitly.

A typical flow with three environments:

| Step | Command |
|---|---|
| Work | on `dev`, with `homenv up` |
| Hand over for testing | `homenv promote dev staging` |
| Release | `homenv promote staging prod` |
| Ship | [`homenv package prod`](../commands/package.md) |

All three can run at the same time.

| Kind of environment | Command |
|---|---|
| Built from its own branch | `homenv env add staging` |
| Built from an existing branch | `homenv env add demo --branch main` |
| Live, like dev, with separate data | `homenv env add scratch --live` |
| Copied from dev instead of prod | `homenv env add testing --like dev` |

[`homenv env list`](../commands/env.md) shows every environment and what it runs.
`homenv env list --json` prints the same for scripts.

## Removing an environment

```bash
homenv env remove staging
```

This removes the environment's containers, `compose.staging.yaml`, and its entries under
`config:` and `branches:` in `homenv.yaml`. It closes any public link of the environment. It
asks first; `--yes` skips the question. Started by a script or a coding agent it waits for
[`homenv approve`](../commands/approve.md) instead, and so does `homenv promote`.

Kept on purpose: the data in `.homenv/data/staging/`, snapshots, the `.env.staging` files and
the git branch. So adding the environment again brings it back with its data. `dev` cannot be
removed.

## Parallel work with git worktrees

In a git worktree, the environment gets its own name, ports, addresses and data. A worktree
folder `myapp-fix-login` gives `myapp-dev-fix-login`, so two branches run at once, both live.

Use a worktree to work on two branches side by side. Use an extra environment for a stage that
code passes through.

## The check before pushing

The pre-push hook runs [`homenv check`](../commands/check.md). A typical list runs the tests
and proves that prod still builds. Pushing stays your decision; the check makes it a safe one.

---

[← Data and volumes](data-and-volumes.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layouts →](layouts.md)
