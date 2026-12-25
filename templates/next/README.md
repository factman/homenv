# __PROJECT__

A Next.js app: pages rendered on the server, with API routes under `app/api`.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # build checks
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
