---
title: Release
nav_order: 6
---

# Current release

{% assign r = site.data.release %}
| Detail | Value |
|---|---|
| Version | **{{ r.version }}** |
| Released | {{ r.date }} |
| Tag | [`{{ r.tag }}`](https://github.com/factman/homenv/releases/tag/{{ r.tag }}), signed |
| Signing key | `SHA256:vgeoB/R4n7o4HSbAZs0oNEALz7MugfnL+A6dLUr4q8A` |

What changed in this and earlier versions is in the
[changelog](https://github.com/factman/homenv/blob/main/CHANGELOG.md).

## Checksums

Every release carries `release/SHA256SUMS`, a list with the SHA-256 checksum of each of its
{{ r.files }} files. These are the checksums for {{ r.version }}:

| File | SHA-256 |
|---|---|
| `release/SHA256SUMS` | <code class="hv-sum">{{ r.sums_sha256 }}</code> |
| `bin/homenv` | <code class="hv-sum">{{ r.homenv_sha256 }}</code> |
| `install.sh` | <code class="hv-sum">{{ r.install_sha256 }}</code> |

The first line covers the whole release: if the list has this checksum and every file matches
the list, the copy is the one that was released.

## Check your copy

[`homenv verify`](commands/verify.md) checks the tag's signature and every file against the list:

```bash
homenv verify
```

To compare by hand, run this in the folder homenv is installed in and compare the result with
the first line of the table:

```bash
shasum -a 256 release/SHA256SUMS
```

On Linux the command is `sha256sum release/SHA256SUMS`.

This page describes the release named above. A copy on `main` that is ahead of the newest
release has other checksums; `homenv verify` reports it as a development copy.
