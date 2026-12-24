# Run by `homenv check` and by the pre-push hook. Stops at the first failure.
# Add your own lint and test commands, for example:
#   homenv run web npm run lint
#   homenv run api npm test

homenv build prod --working-tree
