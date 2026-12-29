FROM node:24-alpine AS dev
WORKDIR /app
# The source folder is bind-mounted over /app. The container installs dependencies,
# then re-runs the tests whenever a file changes (see `homenv logs`).
# Packages are installed at the first start, and again only when they are missing: a start
# with them in place needs no internet. After a change to package.json: homenv run SERVICE npm install
CMD ["sh", "-c", "if [ ! -f node_modules/.package-lock.json ]; then if [ -f package-lock.json ]; then npm ci; else npm install; fi; elif [ package.json -nt node_modules/.package-lock.json ]; then echo 'package.json is newer than the installed packages. To install them: homenv run SERVICE npm install'; fi && npm run dev"]
