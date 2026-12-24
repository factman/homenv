# __PROJECT__

A Go API built with Gin. In dev, `air` rebuilds on every change. After adding an import, run `homenv run app go mod tidy`.

```bash
homenv up dev        # start
homenv logs dev      # follow the output
homenv check         # tests and a production build
homenv stop dev      # release the memory
```

The app is served at the URL printed by `homenv up` (run `homenv url` to see it again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
