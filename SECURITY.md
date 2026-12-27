# Security

## Report a problem

Please do not open a public issue for a security problem.

Report it privately on GitHub: open the repository's **Security** tab and choose
**Report a vulnerability**. Say which version you use (`homenv version`), what you did and what
happened. A small project that shows the problem helps most.

You get an answer as soon as the maintainer can give one. A fix is released as a new signed
version, and the report is credited in the changelog unless you ask otherwise.

## Which versions get fixes

The newest release. `homenv update` moves a copy to it, and `homenv verify` checks that a copy
is a genuine, unchanged release.

## What homenv protects, and what it does not

homenv keeps projects on one machine apart from each other and from the machine: nothing
listens on your network, projects share no network unless you approved a group and a link,
and what a project wants to run on your machine waits for your approval.

It is a tool for one person's own machine, not a sandbox for hostile code. The limits are
written down, with the reason for each:

- [Security](docs/guides/security.md): the short version
- [Security model](docs/reference/security-model.md): every protection and every known limit

A report that one of the documented limits exists is welcome when you know a way to close it.
