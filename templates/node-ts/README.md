# __PROJECT__

A dependency-free Node.js HTTP server in TypeScript. Node runs the `.ts` files directly, so there is no build step; `tsc` is used only to type-check.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # tests and a production build
homenv stop dev      # release the memory
```

The app is served at the URL printed by `homenv up` (run `homenv url` to see it again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
