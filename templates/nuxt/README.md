# __PROJECT__

A Nuxt app: Vue pages rendered on the server, with API routes under `server/api`.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # build checks
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
