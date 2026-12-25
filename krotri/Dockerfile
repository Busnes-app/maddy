# The kypost-maddy engine image: BusyBox plus Maddy 0.9.8 compiled from this checkout. The binary
# must be byte-identical to the release KyPost qualified (krotri/maddy.sha256); compile.sh refuses
# anything else. Build from the repository root: docker build -f krotri/Dockerfile .
# Every input is pinned: a toolchain change changes the bytes, so bump these only by hand
# (krotri/README.md, "Toolchain").
ARG GO_IMAGE=docker.io/library/golang:1.27.4-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280
ARG ALPINE_IMAGE=docker.io/library/alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
ARG BUSYBOX_IMAGE=docker.io/library/busybox:1.37@sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec

FROM ${GO_IMAGE} AS go

# Upstream built 0.9.8 in alpine:edge of November 2026; Alpine 3.25 carries the same C toolchain.
FROM ${ALPINE_IMAGE} AS toolchain
COPY --from=go /usr/local/go /usr/local/go
ENV PATH=/usr/local/go/bin:$PATH GOTOOLCHAIN=local GOFLAGS=-mod=readonly CGO_ENABLED=1
RUN apk add --no-cache gcc=15.2.0-r9 musl-dev=1.2.6-r7 binutils=2.45.1-r1

# Source and every module, checked against go.sum. The hosted pipeline runs compile.sh in this
# stage under --network none (ky-kubernetes docs/HOSTED-BUILD.md).
FROM toolchain AS hosted-deps
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download && go mod verify
COPY . .

# Upstream's tests (CI): the PAM helper needs the PAM headers, which the engine build does not use.
FROM hosted-deps AS test
RUN apk add --no-cache linux-pam-dev=1.7.3-r0

FROM hosted-deps AS build
RUN --network=none mkdir /out && krotri/compile.sh /out

FROM ${BUSYBOX_IMAGE}
LABEL org.opencontainers.image.source=https://github.com/Busnes-app/maddy \
      org.opencontainers.image.licenses=GPL-3.0-or-later \
      org.opencontainers.image.title="kypost-maddy"
COPY --from=build /src/COPYING /usr/share/doc/maddy/COPYING
COPY --from=build --chmod=0555 /out/maddy /maddy
USER 1000:1000
CMD ["/maddy", "version"]
