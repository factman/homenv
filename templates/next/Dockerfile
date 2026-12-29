FROM node:24-alpine AS base
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1

# dev: the source folder is bind-mounted over /app by compose.dev.yaml,
# so node_modules is installed into your project folder on first start.
FROM base AS dev
# Packages are installed at the first start, and again only when they are missing: a start
# with them in place needs no internet. After a change to package.json: homenv run SERVICE npm install
CMD ["sh", "-c", "if [ ! -f node_modules/.package-lock.json ]; then if [ -f package-lock.json ]; then npm ci; else npm install; fi; elif [ package.json -nt node_modules/.package-lock.json ]; then echo 'package.json is newer than the installed packages. To install them: homenv run SERVICE npm install'; fi && npm run dev"]

FROM base AS build
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi
COPY . .
RUN npm run build

FROM base AS prod
ENV NODE_ENV=production HOSTNAME=0.0.0.0 PORT=3000
COPY --from=build /app/.next/standalone ./
COPY --from=build /app/.next/static ./.next/static
USER node
CMD ["node", "server.js"]
