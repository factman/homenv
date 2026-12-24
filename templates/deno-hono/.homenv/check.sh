# Run by `homenv check` and by the pre-push hook. Stops at the first failure.
homenv run app sh -c "deno check main.ts && deno task test"
homenv build prod --working-tree
