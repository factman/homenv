FROM node:24-alpine AS base
WORKDIR /app

# dev: the source folder is bind-mounted over /app, so node_modules lands in your project.
FROM base AS dev
CMD ["sh", "-c", "if [ -f package-lock.json ]; then npm ci; else npm install; fi && npm run dev"]

FROM base AS build
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi
COPY . .
RUN npm run build

FROM base AS prod
ENV NODE_ENV=production
COPY --from=build /app/.output ./.output
USER node
CMD ["node", ".output/server/index.mjs"]
