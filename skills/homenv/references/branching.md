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
homenv promote FROM_ENV TO_ENV [--no-up]
```

To promote is to move code one step closer to real use: `dev` to `staging`, `staging` to `prod`.
The command brings FROM's git branch into TO's branch, then runs `homenv up TO_ENV` to rebuild
it. `--no-up` skips the rebuild.

```bash
homenv check                    # lint, tests, production build of the working tree
homenv promote dev staging      # committed dev work -> the staging branch, rebuild staging
homenv promote staging prod     # ask the user first: this changes what prod runs
```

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
own `.homenv/data`. Several agents can each run `homenv up dev` in their own worktree without
colliding. When finished with a worktree, its environment should be removed before the folder is:
`homenv destroy` there affects only that worktree's environment and removes its containers and
images. `destroy` is on the "ask first" list: ask the user, then run `homenv destroy --yes`.
It then waits for the user's `homenv approve`; run it once more after they approved.

## The check

`homenv check` runs the `check` commands in `homenv.yaml`, in order. Keep it as the single definition of "ready to ship":
lint, tests (`homenv run SERVICE ...`) and `homenv build prod --working-tree`. This replaces a
cloud pipeline as the gate; a cloud pipeline can still exist as a second opinion.

The `check` commands run on the user's machine, so they run only after the user approved them
with `homenv trust`. Until then `homenv check`, and a `git push` through the hook, stop with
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
