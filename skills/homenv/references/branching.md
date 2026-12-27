# Branches and environments

## Model

| Environment | Runs | Source |
|---|---|---|
| `dev` | live-reloading containers | the working tree, whatever branch is checked out |
| `prod` | self-contained images | the last commit on `main` |
| added ones (`staging`, ...) | what their compose file builds | the last commit on their own branch |

The mapping is the `branches:` section of `homenv.yaml` (`prod: main`). An environment that is
not listed there, like `dev`, runs the working tree.

Both run at the same time with separate containers, hostnames and data
(`.homenv/data/dev`, `.homenv/data/prod`).

## How prod is built

`homenv up prod` exports the committed tree of `main` into `.homenv/build/prod/src` and builds
from that copy. Consequences:

- Uncommitted changes and other branches never leak into prod.
- You do not switch branches to run prod.
- Compose files and `homenv.yaml` are also taken from `main`. A change to them reaches prod only after it
  is merged.
- The `.env` files are read from the working folder (they are not in git).

Variants: `homenv up prod --from release-1.2` builds another ref; `homenv up prod --working-tree`
builds from the files on disk (useful to try a prod build before committing).

## More environments

`homenv env add staging` writes `compose.staging.yaml` (copied from prod, or from `--like ENV`),
a `staging:` section under `config:`, `staging: staging` under `branches:`, and creates the git
branch if missing. `--branch B` picks another branch; `--live` makes it run the working tree.
It gets its own address (`myapp-staging.localhost`), ports, data and `.env.staging`.

Because it is built from the branch, `homenv up staging` fails until `compose.staging.yaml` and
the `homenv.yaml` change are committed and on that branch. `--commit` does that:

```bash
homenv env add staging --commit     # commit the two files, put them on the staging branch
homenv up staging
```

| Flag | Effect |
|---|---|
| `--commit` | Runs `git add` and `git commit -m "Add the staging environment"` on `compose.staging.yaml` and `homenv.yaml` only. Then moves the environment's branch to that commit if the branch was just created or has no commits of its own. Prints `Committed, and the 'staging' branch now has the new files.` |
| `--no-commit` | Commits nothing and prints the manual steps |
| neither | Asks on a terminal. Without a terminal (an agent) it commits nothing and prints the steps. So always pass one of the two |

If the branch has its own commits, `--commit` still commits on the current branch but does not
move the environment's branch. It says so; then run `homenv promote dev staging`. A commit is a
change to the user's repository: use `--commit` when the user asked for the environment to be
set up and run, `--no-commit` when they want to review first. `homenv up staging --working-tree`
tries the environment from the files on disk without any commit. A `--live` environment needs no
commit.

`homenv env list` shows all of them. `homenv env list --json` prints:

```json
[{"env":"dev","name":"myapp-dev","host":"myapp-dev.localhost","branch":null,"live":true,"state":"running"},
 {"env":"staging","name":"myapp-staging","host":"myapp-staging.localhost","branch":"staging","live":false,"state":"not created"}]
```

Never edit the `branches:` or `config:` sections by hand to add an environment: use the command.

## Removing an environment

`homenv env remove NAME --yes` is the reverse of `env add`. Ask the user first.

| Removed | Kept |
|---|---|
| Its containers; `compose.NAME.yaml`; its section under `config:` and its line under `branches:`; its certificate; its public links | Its data in `.homenv/data/NAME/`; its snapshots; the `.env.NAME` files; the git branch |

`dev` cannot be removed. Without `--yes` and without a terminal the command refuses. The file
changes are not committed: commit them if the user wants the removal recorded.

## Building images for a server

`homenv package [ENV]` (prod by default) builds self-contained images, `<project>:<tag>` or
`<project>-<service>:<tag>`, and writes `.homenv/package/<env>/` (`compose.yaml`, `.env`,
`app.env`, `README.txt`). It builds from the environment's branch; add `--working-tree` for
current files. `--platform linux/amd64` for ordinary servers, `--save` for an `images.tar.gz`.
Pushing (`--registry R --push`) uploads to a registry: ask the user first, and never run
`docker login`. Values from `.env` files are not copied into the bundle. Details:
`package-publish.md`.

## Promoting code: homenv promote

```text
homenv promote FROM_ENV TO_ENV [TO_ENV ...] [--no-up] [--unchecked]
```

To promote is to move code one step closer to real use: `dev` to `staging`, `staging` to `prod`.
The command brings FROM's git branch into TO's branch, then runs `homenv up TO_ENV` to rebuild
it. `--no-up` skips the rebuild. An unknown option is refused.

```bash
homenv check                    # lint, tests, production build of the working tree; the run is recorded
git commit -am "..."            # only committed work is promoted
homenv promote dev staging      # committed dev work -> the staging branch, rebuild staging
homenv promote staging prod     # ask the user first: this changes what prod runs
homenv promote dev staging prod # both steps as one command: one approval from the user
```

### The check gate

In a project that has a `check:` list, `promote` refuses unless the source branch's files
passed `homenv check`. A project with no `check:` list is not gated.

| Output | Meaning |
|---|---|
| `'BRANCH' at <commit> passed 'homenv check' (<when>).` | The gate is open; the promotion goes on |
| `the 'BRANCH' branch at <commit> has not passed 'homenv check', so it is not promoted. Check out 'BRANCH', run 'homenv check', then promote again. To promote without the checks: homenv promote FROM TO --unchecked` | Nothing was changed. Check out that branch, run `homenv check`, promote again |

A pass is recorded for the exact files checked, not for a branch name (see "The check").

| Situation | Does the pass count? |
|---|---|
| Checked, then committed the same files | Yes |
| Checked on a feature branch, then merged into the dev branch, and the merged files are identical to what was checked | Yes |
| The merge changed the files, because the dev branch had other work | No. Run `homenv check` again on the dev branch |
| Second step of a chain, staging was moved forward (fast-forward) to the same commit | Yes. The one pass covers both steps |
| Second step of a chain, staging has commits of its own, so the first step made a merge | No. Check out the staging branch and run `homenv check`, or the user decides on `--unchecked` |

`homenv check --last` says whether the files as they are now passed.

`--unchecked` skips the gate and prints a warning. Never add it on your own. If the gate
refuses and the checks cannot be run, tell the user and let them decide. The option is part of
the command line they see and approve with `homenv approve`.

### A chain

More environment names continue the promotion. `homenv promote dev staging prod` promotes dev
to staging, rebuilds staging, then promotes staging to prod and rebuilds prod. It stops at the
first step that fails: a refused gate, a merge conflict, or an environment that does not come
up (`'staging' did not start, so the promotion stops here. See why with: homenv logs staging`).
Steps before the failing one stay done.

The whole chain is one command, so it needs one `homenv approve` from the user instead of one
for each step. Use the chain form for a release through staging to prod.

| Fact | Detail |
|---|---|
| Source branch | FROM's branch from `branches:`. For a live environment such as `dev`: the branch that is checked out |
| Only committed work moves | With uncommitted changes it prints `warning: you have uncommitted changes: only what is committed on 'BRANCH' is promoted`. Commit first if the user wants that work included |
| Target | TO must be tied to a branch. Promoting into a live environment is an error |
| How the branch is updated | Created if missing; moved forward (fast-forward) when it has no commits of its own; otherwise merged in a temporary git worktree, so the user's checkout is never switched. If the target branch is the one checked out, the merge runs in the checkout |
| Conflict | Nothing is changed. It prints `'SRC' and 'DST' have conflicting changes. Merge them by hand: ...`. Do not resolve conflicts on your own unless the user asks: report it |
| Never | Pushes, force-moves a branch that has its own commits, or moves data |
| Data | Not moved. `homenv db copy FROM TO --yes` copies a database (ask first) |
| Same branch | If both environments use one branch it stops and says to run `homenv up TO` |

Success prints `'DST' is now at <commit> and holds everything from 'SRC'.`

The same by hand, when the user prefers git:

```bash
git checkout main && git merge dev && git checkout dev
homenv up prod              # rebuilds prod from the new main
```

Pushing to a remote is optional and separate. The pre-push hook runs `homenv check` so nothing
unverified leaves the machine. Ask the user before pushing.

## Worktrees and parallel agents

In a linked git worktree, homenv appends the worktree folder name to the environment:
`myapp-dev-fix-login`, with URLs `web.myapp-dev-fix-login.localhost` and data in that worktree's
own `.homenv/data`. A worktree keeps the environment in its address for prod too
(`myapp-prod-fix-login.localhost`); the plain prod name belongs to the main checkout.

The name is `<project>-<env>-<worktree folder name>`. The folder name is lowercased, each run
of characters other than letters and digits becomes one dash, and it is cut to 24 characters.
A leading `<project>-` in the folder name is dropped.

| Project | Worktree folder | Environment name | Address |
|---|---|---|---|
| `myapp` | `fix-login` | `myapp-dev-fix-login` | `myapp-dev-fix-login.localhost` |
| `myapp` | `myapp-fix-login` | `myapp-dev-fix-login` | `myapp-dev-fix-login.localhost` |
| `todo` | `todo-ui` | `todo-dev-ui` | `todo-dev-ui.localhost` |
| `myapp`, `prod` | `fix-login` | `myapp-prod-fix-login` | `myapp-prod-fix-login.localhost` |
| `web` in the group `shop` | `fix-login` | `web-dev-fix-login` | `web-dev-fix-login.shop.localhost` |

In a group, a worktree only calls: its services join where the project itself is let in, and
it offers nothing. Other projects' links point at the main checkout.

Read the real name and addresses from `homenv status --json`; do not build them by hand.

Approval in a worktree:

| Case | What happens |
|---|---|
| The main checkout is approved on this machine, and the worktree's agent files (`.claude/settings.json`, `.mcp.json`, `.claude/hooks`, `commands`, `agents`, `skills`) are identical to the ones approved there | Approved with no question. homenv prints `This folder is a git worktree of <main>, which is approved on this machine: that approval is used here too.` |
| The `seed:` or `check:` list is the same lines, naming the same files, as approved in the main checkout | That list is approved in the worktree too |
| The agent files differ, or the main checkout was never approved | `nobody has approved this project on this machine yet ... Run 'homenv trust' in your own terminal first.` The user runs `homenv trust` in the worktree folder |
| Risky compose settings (`privileged`, the Docker socket and the like), and `group:`, `allow:`, `links:` (in a group) and `private:` in `homenv.yaml` | Never taken over. The user runs `homenv trust` in the worktree folder |
| A copied or moved folder | Still unknown. Only a worktree made with `git worktree add` from the approved repository counts |

So do not edit the agent files in a worktree: that ends the inherited approval.

The record of `homenv check` runs is kept per project (per repository, and per project folder in a monorepo with several) and shared by its worktrees. A pass in
a worktree counts for a promotion from the main checkout when the files are the same.

A `git checkout`, merge or rebase can delete a folder and create it again. A running dev
service that mounts that folder by itself (per-folder mounts in a monorepo, such as
`./packages:/repo/packages`) then sees it empty, while `homenv check` passes because it builds
fresh images. Fix: `homenv restart dev SERVICE`.

Several agents can each run `homenv up dev` in their own worktree without
colliding. When finished with a worktree, its environment should be removed before the folder is:
`homenv destroy` there affects only that worktree's environment and removes its containers and
images. `destroy` is on the "ask first" list: ask the user, then run `homenv destroy --yes`.
It then waits for the user's `homenv approve`; run it once more after they approved.

## The check

`homenv check` runs the `check` commands in `homenv.yaml`, in order. Keep it as the single definition of "ready to ship":
lint, tests (`homenv run SERVICE ...`) and `homenv build prod --working-tree`. This replaces a
cloud pipeline as the gate; a cloud pipeline can still exist as a second opinion.

Every run is recorded per project: when, pass or fail, commit, branch, and the number of
steps or the failing line. A pass counts for the exact files checked: all tracked and new,
not ignored files as they were when the run started, and also the checked-out commit when no
tracked file is modified. `homenv check --last` prints the last 10 runs and whether the files
as they are now passed (exit 0) or not (exit 1). It runs nothing and needs no approval.

The `check` commands run on the user's machine, so they run only after the user approved them
with `homenv trust`. The `check:` list is approved on its own: a change to a `seed:` line does
not cancel it. Until then `homenv check`, and a `git push` through the hook, stop with
`error: the check commands are not approved`. Show the user the commands; they approve by
running `homenv trust` in their own terminal. You never approve.

`homenv promote`, `homenv env remove` and `homenv destroy` wait for a person when you run them:
they stop with `This command waits for a person` until the user ran `homenv approve` in their
own terminal. Then run the same command again. See `commands.md`.

homenv does not run git in a repository whose own settings (`.git/config` or a file it
includes) name a program such as a filter, a merge or diff driver, an ssh command or a
credential helper. `up` of a branch environment, `promote` and `env add --commit` stop with
`this repository's own git settings name a program that would run on your machine`. Tell the
user; do not edit `.git/config`.
