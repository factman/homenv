---
title: Branches and environments in detail
parent: Reference
nav_order: 7
---

# Branches and environments in detail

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

- In a project with a `check:` list, it promotes only files that passed
  [`homenv check`](../commands/check.md). See [Check, then promote](#check-then-promote).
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
The environment gets its own address (`myapp-staging.localhost`; only `prod` has the plain
`myapp.localhost`), ports, data folder and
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
| Check | `homenv check`, then commit |
| Hand over for testing | `homenv promote dev staging` |
| Release | `homenv promote staging prod` |
| Ship | [`homenv package prod`](../commands/package.md) |

All three can run at the same time.

One command does both promotions. It promotes dev to staging, rebuilds staging, then promotes
staging to prod and rebuilds prod, and it stops at the first step that fails:

```bash
homenv promote dev staging prod
```

Started by a coding agent, the chain is one command, so it waits for one
[`homenv approve`](../commands/approve.md) from you.

## Check, then promote

In a project with a `check:` list, `homenv promote` refuses a branch whose files have not
passed [`homenv check`](../commands/check.md):

```text
error: the 'dev' branch at 3f2a91c has not passed 'homenv check', so it is not promoted. Check out 'dev', run 'homenv check', then promote again. To promote without the checks: homenv promote dev staging --unchecked
```

Every `homenv check` run is recorded with the exact files it checked. So the order is: run
`homenv check`, commit, merge into the dev branch if you worked elsewhere, promote.
`homenv check --last` shows whether the files as they are now passed.

| Situation | What to do |
|---|---|
| You checked, then committed the same files | Promote. The pass counts |
| You checked a feature branch and merged it, and the merged files are what you checked | Promote. The pass counts |
| The merge changed the files, because the dev branch had other work | Run `homenv check` again on the dev branch |
| A chain, and staging only moves forward to the same commit | Nothing. The one pass covers both steps |
| A chain, and staging has commits of its own | Check out the staging branch after the first step and run `homenv check`, or decide on `--unchecked` |

`--unchecked` promotes without the checks and prints a warning. That is your decision, not an
agent's. A project with no `check:` list is not gated.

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

In a git worktree, the environment gets its own name, ports, addresses and data, so two
branches run at once, both live.

The name is `<project>-<env>-<worktree folder name>`. The folder name is put in lower case,
every run of other characters than letters and digits becomes one dash, and it is cut to 24
characters. A leading `<project>-` is dropped.

| Project | Worktree folder | Environment name | Address |
|---|---|---|---|
| `myapp` | `fix-login` | `myapp-dev-fix-login` | `myapp-dev-fix-login.localhost` |
| `myapp` | `myapp-fix-login` | `myapp-dev-fix-login` | `myapp-dev-fix-login.localhost` |
| `todo` | `todo-ui` | `todo-dev-ui` | `todo-dev-ui.localhost` |
| `myapp` | `Feature_X.2` | `myapp-dev-feature-x-2` | `myapp-dev-feature-x-2.localhost` |
| `myapp`, `prod` | `fix-login` | `myapp-prod-fix-login` | `myapp-prod-fix-login.localhost` |
| `web` in the group `shop` | `fix-login` | `web-dev-fix-login` | `web-dev-fix-login.shop.localhost` |

A worktree keeps the environment in its address, `prod` included. The plain name
(`myapp.localhost`) belongs to prod of the main checkout. See
[How addresses are named](address-names.md).

In a [group](groups-and-links.md), a worktree only calls. Its services can call the projects
it links to (`http://api.shop.internal:4000`), where the project itself is let in. It offers nothing and
gets no name there, so the main checkout keeps answering. Other projects' `links:` point at
the main checkout too.

A worktree of a project you approved on this machine is approved too, with no question, when
the files that steer agents are identical to the ones you approved in the main checkout:
`.claude/settings.json`, `.mcp.json` and the files under `.claude/hooks`, `commands`, `agents`
and `skills`. homenv says:

```text
This folder is a git worktree of /home/you/code/myapp, which is approved on this machine: that approval is used here too.
```

The `seed:` and `check:` lists are approved there when they are the same lines as approved in
the main checkout. What is not taken over:

- Compose settings that need approval, such as `privileged` or a Docker socket mount, and the
  `homenv.yaml` settings that need it, such as `group:` with its `allow:`, `links:` and `private:` lists. Run
  [`homenv trust`](../commands/trust.md) in the worktree folder.
- A worktree whose agent files differ, or whose main checkout was never approved. It needs
  your `homenv trust` in the worktree folder. An agent gets
  `nobody has approved this project on this machine yet`.
- A copied or moved folder. Only a worktree made with `git worktree add` from the approved
  repository counts.

The record of `homenv check` runs is shared by all worktrees of a repository. A pass in a
worktree counts for `homenv promote` in the main checkout when the files are the same.

Use a worktree to work on two branches side by side. Use an extra environment for a stage that
code passes through.

## After a checkout, merge or rebase

`dev` reloads when files change. One case needs a restart. A `git checkout`, merge or rebase
can delete a folder and create it again. When that folder is mounted into a running service by
itself, as in a monorepo with a mount such as `./packages:/repo/packages`, the container keeps
the old, now empty folder: files that exist on your machine are missing inside it. `homenv check`
still passes, because it builds fresh images.

```bash
homenv restart dev api
```

Mounting the whole project folder avoids it.

## The check before pushing

The pre-push hook runs [`homenv check`](../commands/check.md). A typical list runs the tests
and proves that prod still builds. Pushing stays your decision; the check makes it a safe one.

---

[← Groups and links in detail](groups-and-links.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Data, volumes and snapshots →](data-and-snapshots.md)
