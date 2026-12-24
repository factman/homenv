# Run by `homenv check` and by the pre-push hook. Stops at the first failure.
homenv run app node --test
homenv build prod --working-tree
