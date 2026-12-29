#!/bin/bash
# Compiles the shaders that Screensaver.qml loads.
#   ./build-shaders.sh          rebuild the .qsb files from their sources
#   ./build-shaders.sh --check  rebuild in a temporary folder and compare; writes nothing here
set -euo pipefail
cd "$(dirname "$0")"

qsb=${QSB:-/usr/lib/qt6/bin/qsb}
shaders=(particulas.vert particulas.frag)

"$qsb" --version

if [[ ${1:-} == --check ]]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  status=0
  for f in "${shaders[@]}"; do
    "$qsb" --qt6 -o "$tmp/$f.qsb" "$f"
    if cmp -s "$tmp/$f.qsb" "$f.qsb"; then
      echo "identical: $f.qsb"
    else
      echo "DIFFERENT: $f.qsb"
      status=1
    fi
  done
  exit $status
fi

for f in "${shaders[@]}"; do
  "$qsb" --qt6 -o "$f.qsb" "$f"
done
sha256sum "${shaders[@]/%/.qsb}"
