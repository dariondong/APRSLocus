#!/usr/bin/env bash
set -euo pipefail

package="${1:?Usage: bash tool/smoke_linux_deb.sh /path/to/package.deb}"
package=$(realpath "$package")
test "$(dpkg-deb -f "$package" Architecture)" = "$(dpkg --print-architecture)"
apt-get install -y "$package"
desktop-file-validate /usr/share/applications/com.aprslocus.aprslocus.desktop
while IFS= read -r -d '' binary; do
  dependencies=$(ldd "$binary")
  if [[ "$dependencies" == *"not found"* ]]; then
    printf '%s\n%s\n' "$binary" "$dependencies" >&2
    exit 1
  fi
done < <(find /usr/lib/aprslocus -type f \( -name aprslocus -o -name '*.so*' \) -print0)

if ! id aprslocus-smoke >/dev/null 2>&1; then
  useradd --create-home --shell /bin/sh aprslocus-smoke
fi
log=$(mktemp)
set +e
timeout --kill-after=5s 25s runuser -u aprslocus-smoke -- \
  env LIBGL_ALWAYS_SOFTWARE=1 GDK_BACKEND=x11 \
  xvfb-run -a dbus-run-session -- /usr/bin/aprslocus > "$log" 2>&1
status=$?
set -e
cat "$log"
if [[ "$status" != 124 ]]; then
  echo "App exited before the smoke-test timeout (status $status)" >&2
  exit 1
fi
if grep -Eq 'Unhandled [Ee]xception|Failed to load dynamic library|error while loading shared libraries|Unable to create a GL context|Failed to start Flutter engine|Segmentation fault' "$log"; then
  echo "Desktop startup failed" >&2
  exit 1
fi
echo "Installed desktop stayed running for 25 seconds as an unprivileged user."
