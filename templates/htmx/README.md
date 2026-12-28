# __PROJECT__

Server-rendered pages with htmx, from a Node.js server with no framework. The server returns HTML fragments and htmx swaps them into the page.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # tests and a production build
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
