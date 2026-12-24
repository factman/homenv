# __PROJECT__

A Go command-line tool. Nothing is served, so the dev container is a toolchain you run commands in.

```bash
homenv up dev                               # start the toolchain container
homenv exec app go run . -name You          # run the tool from source
homenv exec app go test ./...               # run the tests
homenv run --env prod app -name You         # run the release binary built from main
homenv check                                # vet, test, release build
```
