---
title: Compare the workflows
parent: Getting started
nav_order: 3
---

# Compare the workflows

The same job done three ways: by hand on your machine, through a cloud pipeline, and with
homenv. Read across a row to find the homenv command for a step you already know.

| | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Where the app runs | Straight on your machine | On the provider's servers | In containers on your machine |
| Where the checks run | Wherever you remember to run them | On the provider's runners | On your machine, recorded |
| Cost of a try | Nothing, but nothing is isolated | A push, a queue, minutes of waiting | Seconds, nothing leaves the machine |

## Starting a project

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Create the project | Run a generator, install the language and tools by hand | Create a repository from a template, clone it | `homenv new myapp --template react` |
| Add homenv to existing code | | | `homenv init` |
| Install dependencies | `npm install` on your machine, your versions | Done on the runner at every build | Done inside the image, same versions for everyone |
| Add a database | Install it on the machine, create a user and a database | Order a managed database, copy its address into secrets | `homenv add postgres` |
| Find the database user and password | Whatever you typed months ago | The provider's dashboard | `homenv env` |
| Set variables and secrets | A `.env` file and a dotenv package | The provider's secrets page | `.env`, `.env.<env>`, `.env.local`. No package needed |

## Running it

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Start for development | `npm run dev`, plus the database, plus whatever else | A preview deployment per push | `homenv up dev` |
| The address | `localhost:3000`, and port clashes between projects | A generated preview URL | `localhost:3000` and `myapp-dev.localhost` |
| See a change | Save the file | Push and wait for the build | Save the file |
| Run the production build | Rarely done before it ships | The deployment itself | `homenv up prod`, next to dev, at `myapp.localhost` |
| A staging environment | A second machine or nothing | A second deployment and its settings | `homenv env add staging`, then `homenv up staging` |
| Logs | The terminal you started it in | The provider's log page | `homenv logs` |
| A command inside the app | Run it on the machine | A one-off job or a remote shell | `homenv run app npm test`, `homenv exec app sh` |
| Two projects at once | Change ports by hand | Separate deployments | Nothing to do. Each project is isolated |
| Stop everything | Find and stop each process | Pause or delete deployments | `homenv stop`, or `homenv stop --global` |

## Checking the code

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Define the checks | A habit, or a script | A workflow file for the provider | The `check` list in `homenv.yaml` |
| Run tests, lint and build | By hand, when you remember | Push, then wait for the runner | `homenv check` |
| Know that it passed | Your memory | A green tick on the commit | A recorded result for exactly those files: `homenv check --last` |
| Stop a bad push | Nothing does | The pipeline goes red after the push | The pre-push hook runs `homenv check` before the push |
| Wait time | None | Queue plus build, each time | The run itself |

## Branches, review and merging

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Commit | `git commit` | `git commit` | `git commit` |
| Try a branch without leaving yours | Stash, switch, reinstall | Push it and open a preview | A git worktree with its own environment: `homenv up dev` inside it |
| Run a branch as it is in git | Check it out | Push it | `homenv up staging --from my-branch` |
| Ask for review | Send a patch or a message | Open a pull request | Open a pull request, as before. homenv does not replace review |
| Gate before merging | Trust | Required checks must be green | `homenv promote` refuses without a passing `homenv check` for those files |
| Merge dev into staging | `git checkout staging`, `git merge dev`, rebuild by hand | Merge the pull request, wait for the deployment | `homenv promote dev staging` |
| Staging into production | The same again, by hand | Merge to main, wait for the pipeline | `homenv promote staging prod` |
| The whole chain | Three merges, three rebuilds | Two pull requests, two pipelines | `homenv promote dev staging prod` |
| Override the gate | Nothing to override | An admin bypass | `--unchecked`, which prints a warning |

## Data

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Where data lives | Somewhere in the system's folders | In the managed service | In the project folder, under `.homenv/data/<env>` |
| Starting data | A script you run by hand | A migration job | The `seed` list, run at an environment's first start: `homenv seed` |
| Back up a database | The database's own dump tool | A provider snapshot | `homenv db dump` |
| Copy prod data into dev | Dump, download, restore | Export, download, import | `homenv db copy prod dev` |
| Save a state to return to | Copy folders and hope | A paid snapshot | `homenv snapshot save dev before-migration` |
| Start clean | Drop and recreate by hand | Delete and reorder the service | `homenv destroy --data` |

## Sharing and shipping

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Show someone your work | Screen share | Send the preview URL | `homenv publish`, a temporary public link |
| Receive a webhook | Set up a tunnel by hand | Point it at the preview | `homenv publish` |
| Build the release | A build script on someone's machine | The pipeline builds the image | `homenv package` |
| Send it to a registry | `docker push` by hand | The pipeline pushes | `homenv package --push --registry R` |
| Run it on a server | Copy files, restart | The provider deploys | Copy the bundle to any Docker host and start it |

## Several services

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Front end, API and worker in one repository | Three terminals | Three deployments | One project, one `homenv up` |
| Services in separate repositories | Hard-coded `localhost` ports | Service discovery or environment settings | `group:` and `links:` in each `homenv.yaml` |
| One base name for the system | A hosts file | A domain and DNS records | `group: shop` gives `web.shop.localhost`, `api.shop.localhost` |
| A service only the API may call | A firewall rule nobody writes locally | A private network or a security group | `private:` and `allow:` |

## Coding agents

| Step | Traditional local | Cloud pipeline | homenv |
|---|---|---|---|
| Let an agent run the project | It runs commands on your machine | It pushes and reads pipeline output | It runs `homenv` commands with JSON output, inside the project's limits |
| Keep it from risky actions | Watch it | Branch protection | Risky settings need `homenv trust`, some commands need `homenv approve`, both by a person |
| See what it did | Scroll the terminal | The pipeline history | `homenv audit --agents` |

## What homenv does not replace

- **Code review.** Pull requests stay where your team reviews code.
- **A shared record.** A cloud pipeline shows everyone the result. A `homenv check` result is on your machine.
- **Real hosting.** homenv runs the production build locally and packages it. The server is yours to choose.

You can use both: homenv for the fast loop on your machine, and a small pipeline as the last
check on the shared branch.

## Next

- [Quick starts](../quick-start/index.md), one per kind of project
- [Branches and environments](../guides/branching.md)
- [`homenv check`](../commands/check.md) and [`homenv promote`](../commands/promote.md)

---

[← Concepts](concepts.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Quick starts →](../quick-start/index.md)
