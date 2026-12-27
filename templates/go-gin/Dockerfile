FROM golang:1-alpine AS base
WORKDIR /app
ENV GOFLAGS=-buildvcs=false

# dev: source is bind-mounted over /app; `air` rebuilds and restarts on change.
# Module and build caches are kept in .homenv/data/dev/cache.
FROM base AS dev
RUN go install github.com/air-verse/air@latest
ENV GOCACHE=/cache/go-build GOMODCACHE=/cache/go-mod
CMD ["air", "--build.cmd", "go build -o /tmp/app .", "--build.bin", "/tmp/app", "--build.include_ext", "go,tpl,tmpl,html,mod,sum"]

FROM base AS build
COPY go.* ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/app .

FROM alpine:3.25 AS prod
COPY --from=build /out/app /usr/local/bin/app
USER nobody
CMD ["app"]
