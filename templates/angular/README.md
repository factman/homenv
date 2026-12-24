# __PROJECT__

An Angular single-page app. In prod the built files are served by nginx.

```bash
homenv up dev        # start, with live reload
homenv logs dev      # follow the output
homenv check         # build checks
homenv stop dev      # release the memory
```

`homenv up` prints the addresses (run `homenv url` to see them again). `prod` is built from the `main` branch: merge, then `homenv up prod`.

With a custom domain, add it to `allowedHosts` under `serve` in `angular.json`.
