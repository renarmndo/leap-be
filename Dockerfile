# syntax=docker/dockerfile:1

# --- Development stage (hot reload with Air) ---
FROM golang:1.27-alpine AS dev

RUN apk add --no-cache git ca-certificates tzdata

WORKDIR /app

RUN go install github.com/air-verse/air@latest

COPY go.mod go.sum* ./
RUN go mod download

EXPOSE 8080

CMD ["air", "-c", ".air.toml"]

# --- Build stage ---
FROM golang:1.27-alpine AS builder

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY go.mod go.sum* ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/bin/api ./cmd/api

# --- Production stage ---
FROM alpine:3.21 AS prod

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY --from=builder /app/bin/api ./api
COPY --from=builder /app/migrations ./migrations

EXPOSE 8080

CMD ["./api"]
