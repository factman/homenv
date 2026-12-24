# Branches and environments

## Model

| Environment | Runs | Source |
|---|---|---|
| `dev` | live-reloading containers | the working tree, whatever branch is checked out |
| `prod` | self-contained images | the last commit on `main` (`prod_branch` in `homenv.yaml`) |

Both run at the same time with separate containers, hostnames and data
(`.homenv/data/dev`, `.homenv/data/prod`).

## How prod is built

`homenv up prod` exports the committed tree of `main` into `.homenv/build/prod/src` and builds
from that copy. Consequences:

- Uncommitted changes and other branches never leak into prod.
- You do not switch branches to run prod.
- Compose and env files are also taken from `main`. A change to them reaches prod only after it
  is merged.
- Secrets in `env/prod.local.env` are read from the working folder (they are not in git).

Variants: `homenv up prod --from release-1.2` builds another ref; `homenv up prod --working-tree`
builds from the files on disk (useful to try a prod build before committing).

## Promotion flow

```bash
git checkout dev            # daily work, `homenv up dev`
homenv check                # lint, tests, production build of the working tree
git checkout main && git merge dev && git checkout dev
homenv up prod              # rebuilds prod from the new main
```

Pushing to a remote is optional and separate. The pre-push hook runs `homenv check` so nothing
unverified leaves the machine. Ask the user before pushing.

## Worktrees and parallel agents

In a linked git worktree, homenv appends the worktree folder name to the environment:
`myapp-dev-fix-login`, with URLs `web.myapp-dev-fix-login.localhost` and data in that worktree's
own `.homenv/data`. Several agents can each run `homenv up dev` in their own worktree without
colliding. When finished with a worktree, run `homenv destroy --yes` there before removing it: it only
affects that worktree's environment, and removes its containers and images.

## The check

`homenv check` runs the `check` commands in `homenv.yaml`, in order. Keep it as the single definition of "ready to ship":
lint, tests (`homenv run SERVICE ...`) and `homenv build prod --working-tree`. This replaces a
cloud pipeline as the gate; a cloud pipeline can still exist as a second opinion.
