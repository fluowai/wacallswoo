FROM node:22-alpine AS client
WORKDIR /src/client
COPY client/package*.json ./
RUN npm ci
COPY client/ ./
RUN npm run build

FROM golang:1.26-alpine AS server
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/wacalls ./cmd/server

FROM alpine:3.22
RUN addgroup -S wacalls && adduser -S wacalls -G wacalls
COPY --from=server /out/wacalls /usr/local/bin/wacalls
COPY --from=client /src/client/dist /app/client/dist
RUN mkdir -p /data && chown -R wacalls:wacalls /data /app
USER wacalls
WORKDIR /app
VOLUME ["/data"]
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/wacalls"]
