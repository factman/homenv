FROM node:24-alpine AS dev
WORKDIR /app
# The source folder is bind-mounted over /app. The container installs dependencies,
# then re-runs the tests whenever a file changes (see `homenv logs`).
CMD ["sh", "-c", "if [ -f package-lock.json ]; then npm ci; else npm install; fi && npm run dev"]
