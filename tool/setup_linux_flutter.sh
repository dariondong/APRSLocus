#!/usr/bin/env bash
set -euo pipefail

flutter_version=3.47.9
flutter_revision=c197ca5199e9ee5661e865596c9c07294dfab51c
destination="${1:?Usage: bash tool/setup_linux_flutter.sh /path/to/flutter}"

if [[ ! -d "$destination/.git" ]]; then
  git clone --depth 1 --branch "$flutter_version" https://github.com/flutter/flutter.git "$destination"
fi
actual_revision=$(git -C "$destination" rev-parse HEAD)
if [[ "$actual_revision" != "$flutter_revision" ]]; then
  echo "Unexpected Flutter revision: $actual_revision (expected $flutter_revision)" >&2
  exit 1
fi
"$destination/bin/flutter" config --no-analytics --enable-linux-desktop
"$destination/bin/flutter" precache --linux
"$destination/bin/flutter" --version
