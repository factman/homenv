# __PROJECT__

A TypeScript library. There is nothing to serve, so the dev container is a toolchain: it re-runs the tests on every change.

```bash
homenv up dev                    # start the test watcher
homenv logs dev                  # see test results
homenv run app npm run build     # emit dist/ with type declarations
homenv check                     # type-check, test, build
```
