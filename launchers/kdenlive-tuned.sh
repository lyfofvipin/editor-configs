#!/usr/bin/env bash
# Launch Kdenlive AppImage with cache folder preferred for temp work.
set -euo pipefail
export TMPDIR="${TMPDIR:-$HOME/Videos/kdenlive-cache}"
mkdir -p "$TMPDIR" "$HOME/Videos/kdenlive-proxies"
exec "$HOME/Documents/kdenlive-25.08.3-x86_64.AppImage" "$@"
