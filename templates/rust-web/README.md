# __PROJECT__

A Rust HTTP server using only the standard library.

```bash
homenv up dev        # compile and start
homenv logs dev      # follow the output
homenv restart dev   # recompile after a change
homenv check         # tests and a release build
```

Rust has no built-in reloader: after a change run `homenv restart dev`, which recompiles incrementally. The first build is the slow one.

The app is served at the URL printed by `homenv up` (run `homenv url` to see it again). `prod` is built from the `main` branch: merge, then `homenv up prod`.
