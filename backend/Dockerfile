FROM golang:1.26.5-alpine AS builder

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/bitepin-api ./cmd/api

FROM alpine:3.22

RUN addgroup -S -g 65532 nonroot && adduser -S -D -H -u 65532 -G nonroot nonroot

WORKDIR /app
COPY --from=builder --chown=nonroot:nonroot /out/bitepin-api ./bitepin-api

USER nonroot
EXPOSE 8080
ENTRYPOINT ["./bitepin-api"]
