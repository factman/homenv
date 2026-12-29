FROM node:24-alpine AS base
WORKDIR /app

# dev: the source folder is bind-mounted over /app, so node_modules lands in your project.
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
ENV NODE_ENV=production
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci --omit=dev; else npm install --omit=dev; fi
COPY --from=build /app/dist ./dist
USER node
CMD ["node", "dist/main.js"]
