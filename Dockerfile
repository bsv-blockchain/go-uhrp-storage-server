# Base images are pinned to their multi-arch index digests (not a per-platform
# manifest digest), so the same pin resolves to linux/amd64 and linux/arm64.
# Dependabot updates the tag and digest together.
FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS builder

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /uhrp-storage-server ./cmd/server

FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk add --no-cache ca-certificates
WORKDIR /app
COPY --from=builder /uhrp-storage-server .
# PUBLIC_DIR defaults to "public" in the working directory, so uploads land in
# /app/public/cdn (the volume docker-compose.yml mounts there).
COPY public ./public

EXPOSE 8080
CMD ["./uhrp-storage-server"]
