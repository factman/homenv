---
title: Microservices
parent: Quick starts
nav_order: 5
---

# Microservices

For a system where some services must stay private. The example has three services:

| Service | Reached by |
|---|---|
| `web` | The browser |
| `api` | The browser, and `web` |
| `upload` | `api` only. No browser, and not `web` |

It is shown twice: as one repository, and as three.

## A. As a monorepo

```text
            browser
           /       \
   shop.localhost   api.shop.localhost
         |               |
  +------+---------------+-----------------+
  |  project: shop                         |
  |    web  ------>  api  ------>  upload  |
  |                       http://upload:3000
  +----------------------------------------+
```

One project. `upload` is left out of `routes:`, so it has no address:

```yaml
# homenv.yaml
project: shop
routes:
  - web:3000
  - api:4000
main: web
```

The services of one project share one network, so `web` could still call `upload`. To close
that too, give `api` and `upload` a network of their own:

```yaml
# compose.yaml
services:
  web:
    networks: [default]
  api:
    networks: [default, uploads]
  upload:
    networks: [uploads]
networks:
  uploads: {}
```

```bash
homenv up dev
```

`api` calls `http://upload:3000`. Nothing needs approval.

## B. As separate repositories

```text
        browser
       /       \
web.shop.localhost   api.shop.localhost
      |                   |
 +---------+  link  +---------+  link + allow  +-----------+
 | web     | -----> | api     | -------------> | upload    |
 +---------+        +---------+                +-----------+
       http://api.shop.internal:3000      http://upload.shop.internal:3000
```

Three projects in one group. `web` links to `api`, `api` links to `upload`:

```yaml
# web/homenv.yaml
project: web
group: shop
routes:
  - app:3000
links:
  - api

# api/homenv.yaml
project: api
group: shop
routes:
  - app:3000
links:
  - upload

# upload/homenv.yaml
project: upload
group: shop
private:
  - app:3000
allow:
  - api
```

If you tried the first form, remove that project before you start these (`homenv down` for each
of its environments): a project named `shop` cannot run next to a group named `shop`, because
its prod address `shop.localhost` would contain the group's addresses.

`private:` replaces `routes:` in `upload`: the service is offered to the group and has no
address for browsers. `allow:` names the only project that may call it.

Approve each project in your own terminal (`homenv trust` asks once per environment), then start them:

```bash
homenv trust
```

```bash
cd upload && homenv up dev
```

```text
Inside the group 'shop', containers of api reach it at:
  app  ->  http://upload.shop.internal:3000   (private: no address for browsers)
```

```bash
cd ../api && homenv up dev
cd ../web && homenv up dev
```

`api` reads the address from `HOMENV_LINK_UPLOAD_INTERNAL_URL`. From a container of `web`,
`http://upload.shop.internal:3000` does not resolve.

## The two side by side

| | Monorepo | Separate repositories |
|---|---|---|
| Projects | One | One per repository |
| Public addresses, prod | `shop.localhost`, `api.shop.localhost` | `web.shop.localhost`, `api.shop.localhost` |
| Public addresses, dev | `shop-dev.localhost`, `api.shop-dev.localhost` | `web-dev.shop.localhost`, `api-dev.shop.localhost` |
| A service calls another | By service name: `http://upload:3000` | By group name: `http://upload.shop.internal:3000`, from `HOMENV_LINK_*` |
| A service stays private | Leave it out of `routes:` | List it under `private:` |
| Only `api` may call it | A compose network of their own | `allow:` in `upload` |
| Approvals | None | `homenv trust` in each project, again after a change |
| Start | One `homenv up` | One `homenv up` per project |
| Choose it when | One team, one release, one repository | Each service has its own repository and release |

A link is a network path, not a login. Let `upload` check a token as well.

## Next

- [A monorepo](monorepo.md) and [Several repositories](polyrepo.md): each form step by step.
- [Security](../guides/security.md): what is and is not protected.
- [homenv.yaml](../configuration/homenv-yaml.md), [`homenv trust`](../commands/trust.md)

---

[← Several repositories](polyrepo.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [With a coding agent →](with-an-agent.md)
