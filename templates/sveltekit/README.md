# __PROJECT__

A SvelteKit app with the Node adapter: pages rendered on the server, endpoints under `src/routes`.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # build checks
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
