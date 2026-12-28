# __PROJECT__

A SvelteKit app with the Node adapter: pages rendered on the server, endpoints under `src/routes`.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # build checks
homenv stop dev      # release the memory
```

Read variables in server code from `process.env`, as `src/routes/health/+server.js` does: for
example `process.env.DATABASE_URL`, or `process.env.HOMENV_LINK_API_URL` for a project under
`links:`. homenv puts them in the container's environment, and `process.env` sees them in
`dev` and in `prod` alike. `homenv check` builds into `build/`, which git ignores.

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
