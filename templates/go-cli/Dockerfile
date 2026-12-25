FROM golang:1-alpine AS base
WORKDIR /app
ENV GOFLAGS=-buildvcs=false

# dev: a toolchain container. Source is bind-mounted over /app and the Go caches are
# kept in .homenv/data/dev/cache. Use `homenv exec app go ...` or `homenv run app go ...`.
FROM base AS dev
ENV GOCACHE=/cache/go-build GOMODCACHE=/cache/go-mod
CMD ["sleep", "infinity"]

FROM base AS build
COPY go.* ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/app .

FROM alpine:3.25 AS prod
COPY --from=build /out/app /usr/local/bin/app
USER nobody
ENTRYPOINT ["app"]
