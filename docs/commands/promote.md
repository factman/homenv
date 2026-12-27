---
title: homenv promote
parent: Commands
nav_order: 20.5
---

# homenv promote

Move code forward from one environment to the next, and rebuild the target.

## Synopsis

```text
homenv promote FROM_ENV TO_ENV [TO_ENV ...] [--no-up] [--unchecked]
```

## Description

To promote is to move a version one step closer to real use: what you have tried in `dev`
goes to `staging`, and what was approved in `staging` goes to `prod`.

```bash
homenv promote dev staging
```

```bash
homenv promote staging prod
```

More names continue the chain. This promotes `dev` to `staging`, rebuilds `staging`, then
promotes `staging` to `prod` and rebuilds `prod`:

```bash
homenv promote dev staging prod
```

Each environment that is tied to a git branch runs what is committed on that branch. So
promoting comes down to bringing the commits of `FROM_ENV`'s branch into `TO_ENV`'s branch, then
rebuilding `TO_ENV`. `homenv promote` does both, without switching the branch you have checked
out.

What it does and does not do:

| | |
|---|---|
| Moves | Committed code, from one branch to another |
| Does not move | Uncommitted changes. It warns when you have some |
| Does not move | Data. Copy a database with [`homenv db copy`](db.md) |
| Never | Pushes to a remote, or rewrites history |

`TO_ENV` must be an environment tied to a branch. `FROM_ENV` can be either kind. For a live
environment such as `dev`, the source is the branch you have checked out.

### The check gate

In a project that has a `check:` list, `promote` refuses unless the files of the source branch
passed [`homenv check`](check.md). It reads the record that `homenv check` keeps. When they
passed, it says so and goes on:

```text
'main' at 3f2a91c passed 'homenv check' (2026-12-26 14:05).
```

When they did not, nothing is changed:

```text
error: the 'main' branch at 3f2a91c has not passed 'homenv check', so it is not promoted. Check out 'main', run 'homenv check', then promote again. To promote without the checks: homenv promote dev staging --unchecked
```

A project with no `check:` list is not gated.

The usual order of work:

1. Run `homenv check`.
2. Commit. Committing first and checking after works too.
3. Merge into the branch that `dev` promotes from, if you worked on another branch.
4. Promote.

A pass belongs to the files, not to the branch name. What that means in practice:

| Situation | Does the pass count? |
|---|---|
| You checked, then committed the same files | Yes |
| You checked a feature branch, then merged it, and the merged files are identical to what was checked | Yes |
| The merge changed the files, because the other branch had work of its own | No. Run `homenv check` again on the merged branch |
| Second step of a chain, and `staging` only moved forward to the same commit | Yes. The one pass covers both steps |
| Second step of a chain, and `staging` has commits of its own, so the step before made a merge | No. Check out the staging branch and run `homenv check`, or decide on `--unchecked` |

`--unchecked` skips the gate and prints a warning. It is your decision. A coding agent must not
add it by itself: it is part of the command line that you approve with
[`homenv approve`](approve.md).

The gate applies when `homenv.yaml` has a `check:` list, on disk or in the branch that is
promoted. Deleting the list from the files on disk does not open it. When neither holds a list
and the project ran checks before, `homenv promote` prints a warning and goes on.

### A chain

`homenv promote dev staging prod` is one command with two steps. Each step is gated, merged
and rebuilt as described here. The chain stops at the first step that fails:

| What fails | What happens |
|---|---|
| The check gate refuses | Nothing is changed in that step. Earlier steps stay done |
| A merge conflict | The merge is undone. Merge by hand |
| The environment does not come up | `'staging' did not start, so the promotion stops here. See why with: homenv logs staging` |

For a coding agent the whole chain is one command, so it needs one
[`homenv approve`](approve.md) from you, not one for each step.

When a script or a coding agent starts `homenv promote` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

homenv does not run git in a repository whose own settings, or a file they include, name a
program: a filter, a merge or diff driver, an ssh command, a credential helper and the like.
`promote` then stops with
`this repository's own git settings name a program that would run on your machine`. Remove the
setting from `.git/config`. git-lfs is allowed.

## Arguments and options

| Name | Meaning |
|---|---|
| `FROM_ENV` | The environment whose code moves forward |
| `TO_ENV` | The environment that receives it. Must have a branch under `branches` in `homenv.yaml` |
| More `TO_ENV` names | Continue the chain: each one receives the code of the one before it |
| `--no-up` | Only update the branches. Do not rebuild |
| `--unchecked` | Promote without asking whether the files passed `homenv check`. Prints a warning |

Any other option is refused with `unknown option`.

## Examples

Bring your committed dev work into staging and start it:

```bash
homenv promote dev staging
```

Release what staging runs to prod:

```bash
homenv promote staging prod
```

Release from dev through staging to prod in one command:

```bash
homenv promote dev staging prod
```

Update the branch now, rebuild later:

```bash
homenv promote dev staging --no-up
```

```bash
homenv up staging
```

## How it works

1. It reads the branch of each environment from `branches` in `homenv.yaml`. For a `FROM_ENV`
   with no branch, it takes the branch that is checked out (`git symbolic-ref HEAD`) and runs
   `git status --porcelain` to warn about uncommitted changes. With no branch checked out, it
   stops.
2. It stops if `TO_ENV` has no branch, if both environments use the same branch, or if the
   source branch does not exist.
3. When `homenv.yaml` has a `check` list and `--unchecked` is not given, it looks up the
   source branch's files (the git tree of the branch's newest commit) in the record of
   `homenv check` runs. With no pass for them it stops here.
4. It brings the source branch into the target branch. The first case that applies is used:

   | Situation | What homenv runs |
   |---|---|
   | The target branch does not exist | `git branch <target> <source>` |
   | The target branch is the one you have checked out | `git merge --no-edit <source>` in your checkout |
   | The target has no commits of its own | `git branch -f <target> <source>`: the branch moves forward |
   | The target already holds everything from the source | Nothing |
   | Both branches have their own commits | `git worktree add` in a temporary folder, `git merge --no-edit <source>` there, then the folder is removed |

5. On a merge conflict it runs `git merge --abort`, removes the temporary folder, changes
   nothing, and tells you to merge by hand.
6. It prints the commit the target branch is now at.
7. Unless `--no-up` is given, it runs [`homenv up TO_ENV`](up.md), which exports the branch and
   rebuilds the environment. When that fails, it stops.
8. With more names it does the same again, from `TO_ENV` to the next one.

The merge in a temporary worktree is why your checkout is never switched and your uncommitted
work is never touched. The temporary folder is removed even when the command is interrupted.

Every git command homenv runs has hooks, the file system monitor and pagers switched off
(`core.hooksPath=/dev/null`, `core.fsmonitor=false`, `core.pager=cat`). So a hook file in the
repository, such as `post-merge` or `post-checkout`, does not run because of a promotion.

## Notes

- A conflict is resolved by hand: `git checkout <target> && git merge <source>`, fix the files,
  commit, then `homenv up TO_ENV`.
- Promoting changes a local branch only. Run `git push` yourself when you want it on the remote.
- The temporary merge cannot be prepared when the target branch is checked out in another git
  worktree. Merge there by hand.

## See also

- [Branches and environments](../guides/branching.md)
- [homenv check](check.md)
- [homenv env](env.md)
- [homenv package](package.md)

---

[← homenv env](env.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv logs →](logs.md)
