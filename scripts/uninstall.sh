#!/usr/bin/env bash
set -euo pipefail
prefix="${1:-$HOME/.local}"
rm -f -- "$prefix/bin/kanade" "$prefix/share/applications/kanade.desktop" "$prefix/share/icons/hicolor/scalable/apps/kanade.svg" "$prefix/share/icons/hicolor/512x512/apps/kanade.png"
if command -v gtk-update-icon-cache >/dev/null; then gtk-update-icon-cache -f -t "$prefix/share/icons/hicolor"; fi
rm -rf -- "$prefix/lib/kanade" "$prefix/share/licenses/kanade"
if command -v update-desktop-database >/dev/null; then update-desktop-database "$prefix/share/applications"; fi
printf 'Kanade removed. Your library and settings were kept.\n'
