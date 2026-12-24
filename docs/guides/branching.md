---
title: Branches and environments
parent: Guides
nav_order: 6
---

# Branches and environments

## The model

| Environment | Runs | From |
|---|---|---|
| `dev` | your files, with live reload | the working tree, whatever branch is checked out |
| `prod` | self-contained images | the last commit on `main` |

`homenv new` creates both branches and leaves you on `dev`.

## Promoting dev to prod

```bash
git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

homenv exports the committed tree of `main` into `.homenv/build/prod/src` and builds from
there. You never switch branches to run prod, and uncommitted work cannot leak into it.

| Want | Command |
|---|---|
| Prod from current, uncommitted files | `homenv up prod --working-tree` |
| Prod from a tag or another branch | `homenv up prod --from v1.2.0` |
| A different prod branch | `prod_branch:` in `homenv.yaml` |

## Parallel work with git worktrees

In a git worktree, the environment gets its own name, ports, addresses and data. A worktree
folder `myapp-fix-login` gives `myapp-dev-fix-login`, so two branches run at once.

## The check before pushing

The pre-push hook runs [`homenv check`](../commands/check.md). A typical list runs the tests
and proves that prod still builds. Pushing stays your decision; the check makes it a safe one.

## More environments

Add `compose.staging.yaml` and `env/staging.env`, then `homenv up staging`.

---

[← Data and volumes](data-and-volumes.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Project layouts →](layouts.md)
