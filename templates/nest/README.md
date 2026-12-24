# __PROJECT__

A NestJS 11 API. Dev runs `nest start --watch`; prod runs the compiled output.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # tests and a production build
homenv stop dev      # release the memory
```

The app is served at the URL printed by `homenv up` (run `homenv url` to see it again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
