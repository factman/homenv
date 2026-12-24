# Run by `homenv check` and by the pre-push hook. Stops at the first failure.
homenv run app sh -c "npm install --no-audit --no-fund && npm run typecheck && npm test"
homenv build prod --working-tree
