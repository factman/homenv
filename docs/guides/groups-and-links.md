---
title: Groups and links
parent: Guides
nav_order: 7.6
---

# Groups and links

Four settings in `homenv.yaml` connect projects that live in separate folders, and keep a
service private.

## In short

| Setting | What it does | Opens a network path | Needs approval |
|---|---|---|---|
| `group:` | Puts the project's addresses under a shared base name (`web.shop.localhost`) | No, not by itself | Yes |
| `links:` | Gives the project the addresses of other projects, as variables. Inside a group it also asks for a path to each of them | Only inside a group, and only when the other project lets this one in | Inside a group |
| `allow:` | Names the projects of the group that may call this one. Without it, every project of the group that links to this one may | It narrows who gets a path | Yes |
| `private:` | Offers a service to the projects that are let in, with no address for browsers | For those projects only | Yes |

A path between two projects exists only when both are in the same group, one names the other
under `links:`, and the other lets it in.

## Example: web, api and a private upload service

The browser uses `web` and `api`. Only `api` may call `upload`.

```yaml
# web/homenv.yaml
project: web
group: shop
routes:
  - app:3000
links:
  - api
```

```yaml
# api/homenv.yaml
project: api
group: shop
routes:
  - app:4000
links:
  - upload
```

```yaml
# upload/homenv.yaml
project: upload
group: shop
private:
  - app:3000
allow:
  - api
```

| From | To | Result |
|---|---|---|
| Your browser | `web`, `api` | Yes: `http://web-dev.shop.localhost`, `http://api-dev.shop.localhost` |
| Your browser | `upload` | No. It has no address and is not in the proxy |
| A container of `web` | `api` | Yes: `http://api.shop.internal:4000` |
| A container of `api` | `upload` | Yes: `http://upload.shop.internal:3000` |
| A container of `web` | `upload` | No, also after `web` adds a link. `upload` does not name `web` under `allow:` |

## Use it

```bash
homenv trust
```

```bash
homenv up dev
```

Approve in each project, in your own terminal. The address for calls between containers
arrives as `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, the public one as `HOMENV_LINK_<PROJECT>_URL`.
`homenv env dev` shows them. If the linked project was not running, start it, then run
`homenv up` here once more.

## Good to know

- **A link is a network path, not a login.** A caller's containers can open any port the
  offered container listens on, and the path also works backwards. Keep a check in the
  service, for example a shared token.
- **Use `allow:` on anything that is not for the whole group.** Without it, every approved
  project of the group that links to this one is let in.
- **Databases and other added services never join.** They are reachable only through their
  own project's app.
- **Private means "no address", not "invisible".** The project and service names show in
  `homenv up` output.
- Same machine and same environment only. `homenv run` containers are not joined: use
  `homenv exec`. A git worktree only calls.

## More detail

- [Groups and links in detail](../reference/groups-and-links.md): every rule, the variables,
  approval, limits, security and troubleshooting.
- [Microservices quick start](../quick-start/microservices.md) and
  [Several repositories in detail](../reference/polyrepo.md).
- [Security](security.md) and [`homenv trust`](../commands/trust.md).

---

[← Project layouts](layouts.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Editing compose files →](compose-files.md)
