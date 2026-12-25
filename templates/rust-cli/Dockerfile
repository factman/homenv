FROM rust:1-alpine AS base
RUN apk add --no-cache musl-dev
WORKDIR /app

# dev: source is bind-mounted over /app. The cargo registry and the build output are
# kept in .homenv/data/dev/cache, so rebuilds are incremental.
FROM base AS dev
ENV CARGO_HOME=/cache/cargo CARGO_TARGET_DIR=/cache/target
CMD ["sleep", "infinity"]

FROM base AS build
COPY . .
RUN cargo build --release

FROM alpine:3.25 AS prod
COPY --from=build /app/target/release/app /usr/local/bin/app
USER nobody
ENTRYPOINT ["app"]
