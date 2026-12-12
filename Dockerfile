# Dockerfile
FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS build
WORKDIR /src

ENV CGO_ENABLED=0

RUN apk add --no-cache ca-certificates

COPY src/go.mod src/go.sum* ./
RUN --mount=type=cache,target=/go/pkg/mod \
    go mod download

COPY src/ ./
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    go test -mod=readonly ./...

ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    mkdir -p /out/etc/ssl/certs && \
    cp /etc/ssl/certs/ca-certificates.crt /out/etc/ssl/certs/ && \
    GOOS=$TARGETOS GOARCH=$TARGETARCH go build -mod=readonly -trimpath \
    -ldflags="-s -w -X=main.version=${VERSION:?}" -o /out/server .

COPY LICENSE /out/

FROM scratch
COPY --from=build /out/ /
EXPOSE 8080

HEALTHCHECK --start-period=30s --start-interval=250ms \
    --interval=15s --timeout=3s --retries=2 \
    CMD ["/server", "healthcheck"]

ENTRYPOINT ["/server"]
