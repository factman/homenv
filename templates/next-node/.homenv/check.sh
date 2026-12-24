# Run by `homenv check` and by the pre-push hook. Stops at the first failure.
# Everything runs in containers, against the files as they are on disk.

homenv run api node --test
homenv build prod --working-tree
