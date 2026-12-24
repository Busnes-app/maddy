# krotri/ — kypost-maddy build

## Purpose

Builds the Maddy engine KyPost's hosted MX uses, from this fork's source, as the public
`ghcr.io/busnes-app/kypost-maddy:<sha>` image that ky-kubernetes `hosted-build` admits. The full
explanation is in `README.md` here.

## Ownership

- Owns `krotri/` plus `.github/workflows/krotri.yml` and `.github/dependabot.yml`.
- Upstream Maddy source, `build.sh` and upstream workflows belong to upstream. Never edit them
  here; changes go upstream.

## Local Contracts

- The engine's sha256 is `maddy.sha256`, and it must equal KyPost-Server's pin (`c4f9fe43…` for
  Maddy 0.9.8). `compile.sh` refuses any other bytes. Change it only together with a KyPost
  requalification (README, "Upstream sync and toolchain").
- Every toolchain input in `Dockerfile` (image digests, apk versions) is pinned. A bump is a
  reviewed change proven by a matching hash, never a Dependabot update.
- The final image is BusyBox, `/maddy` 0555 root-owned, `USER 1000:1000`. The MX init needs
  `sh`, `install`, `chown`, `chmod` and `mkdir` from it.
- The publisher is `.github/workflows/krotri.yml` on `refs/heads/krotri`. ky-kubernetes
  `hosted/apps.json` pins that workflow, branch and image name. Rename none of them without
  changing that entry.
- No `v*` tags on the fork. They trigger upstream's `release.yml`.

## Work Guidance

- Commits end with the Co-Authored-By line from the session instructions. PRs target `krotri`.
- Cap heavy local builds with `systemd-run --user --scope -q -p MemoryMax=6G -p MemorySwapMax=0 --`.

## Verification

- `docker build -f krotri/Dockerfile .` from the repository root (fails unless the hash matches).
- `docker build -f krotri/Dockerfile --target test -t t .`, then `docker run --rm --network none -e GOPROXY=off t go test ./...`
  and `docker run --rm --network none -e GOPROXY=off -w /src/tests t ./run.sh`.
