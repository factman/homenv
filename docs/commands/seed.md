---
title: homenv seed
parent: Commands
nav_order: 29.5
---

# homenv seed

Run the project's seed commands again: the ones that fill a new environment with starting data.

## Synopsis

```text
homenv seed [ENV]
```

## Description

`seed` in `homenv.yaml` is a list of shell commands that give a new environment its starting
data:

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

You rarely run them yourself. [`homenv up`](up.md) runs them **once per environment**, right
after that environment's first successful start. So a new clone, a new `staging`, or an
environment whose data was deleted comes up with tables and sample data in place.

`homenv seed [ENV]` runs the same commands again on demand. The environment must be running.

Seed commands run on your machine, as you. homenv runs them only after you approved them, and
asks again when the `seed:` or `check:` lines change. See [`homenv trust`](trust.md).

| Command | When the commands are not approved |
|---|---|
| `homenv up` | The environment starts, seeding is skipped, and a warning says so: `'dev' was not seeded. Approve the commands, then run: homenv seed dev` |
| `homenv seed` | Stops with `the seed commands are not approved` |

On a terminal both show the commands and ask instead. Without one they print the hint
`approve in your own terminal with:  homenv trust`. A project made with `homenv new` from one
of homenv's own templates starts approved. The approval covers the lines and each project file
they name, as they are now. It does not cover what those start further down, such as a package
script. A line that holds control characters or Unicode text-direction marks is refused.

Inside a seed command, `homenv exec` and `homenv run` address the environment being seeded, so
the same list works for `dev`, `staging` and `prod` without naming any of them. The
environment's name is also available as `$HOMENV_ENV`.

### What belongs in seed

Starting data that every copy of the project needs, and that a command can create:

| Kind | Examples |
|---|---|
| Structure | Schema migrations, collections, indexes |
| Sample content | Demo users, sample products, a test tenant |
| Service setup | A search index in Meilisearch, a bucket in object storage, a queue or exchange |

It works for anything a command can fill: PostgreSQL, MySQL, MariaDB, MongoDB, Redis,
Meilisearch, object storage. homenv does not care what the command does.

What does not belong there:

- **Secrets.** `homenv.yaml` is committed. A seed command must not contain a password or a key.
  Read them from the container's environment instead.
- **Real customer data.** Bring that in with [`homenv db copy`](db.md) or
  [`homenv db restore`](db.md).

Write seed commands so that running them twice is harmless, for example "create if missing".

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |

## Examples

Seed dev again after changing the seed script:

```bash
homenv seed
```

Seed staging:

```bash
homenv seed staging
```

Start over with fresh data:

```bash
homenv down dev
```

```bash
rm -rf .homenv/data/dev
```

```bash
homenv up dev
```

## How it works

1. It reads the `seed` list from the `homenv.yaml` in the project folder. `homenv seed` stops
   with an error when the list is empty or missing; `homenv up` just skips seeding.
2. `homenv seed` checks that the environment has a running container.
3. It checks that the commands are approved: the hash of the project's `seed:` and `check:`
   lines must match the one stored in `~/.config/homenv/trust/`. If not, it prints the commands,
   with control characters removed. On a terminal it asks, and a yes stores the approval. The
   commands it then runs are the approved text, not a second read of the file. Otherwise `homenv seed` stops with an
   error, and `homenv up` warns and carries on without seeding.
4. Each item runs as its own `bash -euo pipefail -c '<item>'`, from the project folder, with no
   terminal input. `HOMENV_ENV` is set to the environment being seeded. The homenv install's
   `bin` folder is first on `PATH`, so `homenv exec ...` calls the same homenv, and
   `homenv exec` and `homenv run` default to the environment being seeded instead of `dev`.
5. Each step is printed as `seed N: <command>` before it runs. The first one that fails stops
   the run with `seeding failed at: <command>`.
6. When every step passed, it writes the marker file `.homenv/data/<env>/.seeded`.

On `homenv up`, seeding runs after the readiness check passed, and only when the marker file is
missing. If a seed command fails there, `up` exits with an error, no marker is written, and the
next `up` tries again. When seeding was skipped because the commands are not approved, no marker
is written either, so the next `up` tries again. `homenv seed` ignores the marker.

Because the marker lives in the data folder, deleting the data (by hand, or with
`homenv destroy --data`) makes the next start seed again.

## Notes

- `homenv up --attach` does not seed. `homenv up --no-wait` does not seed either, because
  the services may not be ready: it tells you to run `homenv seed ENV` once they are.
- Seed commands run on your machine, not in a container. Use `homenv exec` or `homenv run` in
  them to reach a service. That is why they need your approval: see [`homenv trust`](trust.md).

## See also

- [homenv check](check.md)
- [homenv trust](trust.md)
- [homenv snapshot](snapshot.md)
- [homenv.yaml](../configuration/homenv-yaml.md)

---

[← homenv check](check.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv trust →](trust.md)
