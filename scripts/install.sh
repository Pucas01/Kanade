#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
prefix="${1:-$HOME/.local}"
cmake -S "$root" -B "$root/build" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "$root/build"
cmake --install "$root/build" --prefix "$prefix"
rm -f -- "$prefix/share/icons/hicolor/scalable/apps/kanade.svg"
if command -v gtk-update-icon-cache >/dev/null; then gtk-update-icon-cache -f -t "$prefix/share/icons/hicolor"; fi
python3 -m venv "$prefix/lib/kanade/runtime"
"$prefix/lib/kanade/runtime/bin/python" -m pip install --disable-pip-version-check -r "$prefix/lib/kanade/requirements.txt"
if command -v update-desktop-database >/dev/null; then update-desktop-database "$prefix/share/applications"; fi
printf 'Installed Kanade to %s/bin/kanade\n' "$prefix"
