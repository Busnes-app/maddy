#!/bin/sh
# compile.sh OUT_DIR: build Maddy from this checkout, offline, exactly as upstream's release did
# (build.sh --static), and write OUT_DIR/maddy only if its bytes match krotri/maddy.sha256.
set -eu
out=${1:?usage: compile.sh OUT_DIR}
src=$(cd "$(dirname "$0")/.." && pwd)
want=$(cat "$src/krotri/maddy.sha256")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$src"
# No VCS stamp and the bare .version, as in upstream's release (its checkout had no .git).
GOFLAGS="-mod=readonly -buildvcs=false" GOPROXY=off \
  ./build.sh --builddir "$tmp" --version "$(cat .version)" --static build >&2
got=$(sha256sum "$tmp/maddy" | cut -d' ' -f1)
[ "$got" = "$want" ] || { echo "compile.sh: built sha256:$got, KyPost qualifies sha256:$want" >&2; exit 1; }
install -m 0555 "$tmp/maddy" "$out/maddy"
echo "compile.sh: sha256:$got" >&2
