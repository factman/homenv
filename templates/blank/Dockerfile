# A general Node.js workspace. Swap the base image for any other toolchain you need.
FROM node:24-alpine AS base
WORKDIR /app
RUN apk add --no-cache git

# dev: the project folder is bind-mounted over /app; compose.dev.yaml decides what runs.
FROM base AS dev
CMD ["sleep", "infinity"]

# prod: installs, builds if there is a build script, then runs `npm start`.
FROM base AS prod
COPY . .
RUN if [ -f package.json ]; then npm install && npm run build --if-present; fi
USER node
CMD ["sh", "-c", "if [ -f package.json ]; then npm start; else echo 'Nothing to run yet.'; sleep infinity; fi"]
