# __PROJECT__

An Express 5 API in TypeScript. Node runs the `.ts` files directly; `tsc` only type-checks.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # tests and a production build
homenv stop dev      # release the memory
```

The app is served at the URL printed by `homenv up` (run `homenv url` to see it again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
