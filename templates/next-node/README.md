# __PROJECT__

A Next.js frontend (`apps/web`) and a Node API (`apps/api`), as two services.

```bash
homenv up dev        # start both, with live reload
homenv logs dev      # follow the output
homenv check         # the API's tests and a production build
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
