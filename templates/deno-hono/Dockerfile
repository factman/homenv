FROM denoland/deno:alpine AS base
WORKDIR /app

# dev: the source folder is bind-mounted over /app; downloaded modules are kept in
# .homenv/data/dev/cache so they survive restarts.
FROM base AS dev
ENV DENO_DIR=/cache/deno
CMD ["deno", "task", "dev"]

FROM base AS prod
COPY . .
RUN deno cache main.ts
USER deno
CMD ["deno", "run", "--allow-net", "--allow-env", "main.ts"]
