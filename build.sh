#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/libfprint"
BUILD="${BUILD_DIR:-$ROOT/build-x415ja}"
STAGE="$ROOT/stage"
LIBDIR="$STAGE/opt/libfprint-elan3128/lib/x86_64-linux-gnu"

if [[ ! -f "$BUILD/build.ninja" ]]; then
  meson setup "$BUILD" "$SRC" \
    --prefix=/usr \
    --libdir=lib/x86_64-linux-gnu \
    -Ddrivers=elanspi \
    -Dintrospection=false \
    -Ddoc=false \
    -Dudev_hwdb=disabled
fi

ninja -C "$BUILD" libfprint/libfprint-2.so.2.0.0
install -D -m 0755 "$BUILD/libfprint/libfprint-2.so.2.0.0" \
  "$LIBDIR/libfprint-2.so.2.0.0"
ln -sfn libfprint-2.so.2.0.0 "$LIBDIR/libfprint-2.so.2"
ln -sfn libfprint-2.so.2 "$LIBDIR/libfprint-2.so"
echo "Staged library at $LIBDIR"
