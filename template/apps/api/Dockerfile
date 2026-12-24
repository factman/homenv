FROM node:24-alpine AS base
WORKDIR /app

# dev: the source folder is bind-mounted over /app by compose.dev.yaml
FROM base AS dev
CMD ["sh", "-c", "if [ -f package-lock.json ]; then npm ci; else npm install; fi && npm run dev"]

FROM base AS prod
ENV NODE_ENV=production
COPY package*.json ./
RUN npm install --omit=dev
COPY . .
USER node
CMD ["node", "server.js"]
