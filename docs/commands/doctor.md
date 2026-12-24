---
title: homenv doctor
parent: Commands
nav_order: 8
---

# homenv doctor

Check that homenv and its requirements are working.

## Synopsis

```text
homenv doctor
```

## Description

Reports the homenv version and install folder, Docker, Compose, whether the Docker daemon is
reachable, git, the proxy, HTTPS and the certificate authority, the machine-wide settings, and
whether homenv is on your PATH. It exits with an error if something required is missing.

## Examples



```bash
homenv doctor
```

## See also

- [Troubleshooting](../guides/troubleshooting.md)

---

[← homenv skill](skill.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv up →](up.md)
