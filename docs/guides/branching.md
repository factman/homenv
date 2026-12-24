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

```bash
git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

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

Commit the new files and bring them onto the branch, then start it:

```bash
git add -A && git commit -m "Add staging environment"
```

```bash
git checkout staging && git merge dev && git checkout dev
```

```bash
homenv up staging
```

A typical flow with three environments:

| Step | Command |
|---|---|
| Work | on `dev`, with `homenv up` |
| Hand over for testing | `git checkout staging && git merge dev && git checkout dev`, then `homenv up staging` |
| Release | `git checkout main && git merge staging && git checkout dev`, then `homenv up prod` |

All three can run at the same time.

| Kind of environment | Command |
|---|---|
| Built from its own branch | `homenv env add staging` |
| Built from an existing branch | `homenv env add demo --branch main` |
| Live, like dev, with separate data | `homenv env add scratch --live` |
| Copied from dev instead of prod | `homenv env add testing --like dev` |

[`homenv env list`](../commands/env.md) shows every environment and what it runs.
[`homenv env remove`](../commands/env.md) takes one out and keeps its data.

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
