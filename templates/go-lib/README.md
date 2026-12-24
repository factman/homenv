# __PROJECT__

A Go library. Nothing is served, so the dev container is a toolchain you run commands in.

```bash
homenv up dev                       # start the toolchain container
homenv exec app go test ./...       # run the tests
homenv check                        # vet and test
```
