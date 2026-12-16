# Busnes-app build of Maddy (`kypost-maddy`)

This fork exists for one reason: KyPost's hosted MX runs Maddy as its SMTP engine, and the hosted
Krotri cells run only images our own pipeline built from source. Maddy is © its upstream authors
and licensed GPL-3.0 (`COPYING`). Upstream is [foxcpp/maddy](https://github.com/foxcpp/maddy);
report Maddy bugs there.

## What is here

- `krotri` (the build branch) is upstream tag `v0.9.5`, unchanged, plus files that only build it:
  `krotri/`, `.github/workflows/krotri.yml`, `.github/dependabot.yml`, `CLAUDE.md`, and short notes
  at the top of `README.md` and `AGENTS.md`. No upstream source file is modified.
- `krotri/Dockerfile` compiles `./cmd/maddy` with upstream's own `build.sh --static`, in a pinned
  toolchain: Go 1.26.3 (`golang:1.26.3-alpine`'s `/usr/local/go`) on Alpine 3.24 with
  `gcc=15.2.0-r5`, `musl-dev=1.2.6-r3` and `binutils=2.45.1-r1`. That reproduces upstream's
  `maddy-0.9.5-x86_64-linux-musl` release binary byte for byte.
- `krotri/compile.sh` runs the build offline and refuses any binary whose sha256 is not
  `krotri/maddy.sha256` (`6ea4b951…`). That is the hash KyPost's launcher
  (`scripts/start-receiving.sh`) checks before it executes the engine, so the image cannot carry
  any other bytes.
- The image is BusyBox (pinned by digest) plus `/maddy` (root-owned, 0555), the GPL text at
  `/usr/share/doc/maddy/COPYING`, user `1000:1000`. KyPost's MX pod does not run it: its `prep-mx`
  init copies `/maddy` into the engine volume with BusyBox `install`
  (ky-kubernetes `cell/apps/render.py`, `mx()`).

## Pipeline

`.github/workflows/krotri.yml` runs upstream's unit and integration tests in the same toolchain,
builds the image and checks it. On a push to `krotri` it publishes
`ghcr.io/busnes-app/kypost-maddy:<sha>` and attests it (`actions/attest-build-provenance`). The
private ky-kubernetes `hosted-build` admits that commit and image, rebuilds the engine on two
hosts, compares, and pushes the signed `ghcr.io/busnes-app/hosted/kypost-maddy@sha256:…` the cell
pins (ky-kubernetes `docs/HOSTED-BUILD.md`).

## Upstream sync and toolchain

Changing the Maddy version or any toolchain input changes the engine's bytes, and KyPost refuses an
engine it has not qualified. So neither moves on its own:

1. KyPost-Server qualifies the new upstream release (its `docs/RECEIVING_SETUP.md`) and changes its
   pinned hash.
2. A PR here merges the upstream tag into `krotri`, sets `krotri/maddy.sha256` to that release's
   binary, and adjusts the pinned toolchain until `compile.sh` reproduces it (start from the
   upstream release job's `alpine:edge` on the tag date and its `go version -m`).
3. The hosted pipeline rebuilds from the new `krotri` commit.

Dependabot updates only the workflow's actions. When Alpine retires one of the pinned package
revisions, the build fails closed at `apk add`. Move to the new revision only if `compile.sh` still
reproduces the hash.

Never push `v*` tags to this fork. Upstream's `release.yml` runs on them and publishes to upstream's
registries. Upstream's `test.yml` runs only on `master` and `dev`. The fork's `master` mirrors
upstream and is not built.
