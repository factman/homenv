# __PROJECT__

A Rust command-line tool. Nothing is served, so the dev container is a toolchain you run commands in.

```bash
homenv up dev                          # start the toolchain container
homenv exec app cargo run -- You       # run the tool from source
homenv exec app cargo test             # run the tests
homenv run --env prod app You          # run the release binary built from main
homenv check                           # test and release build
```
