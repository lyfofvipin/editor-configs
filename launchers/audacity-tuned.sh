#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/Videos/audacity-tmp"
exec "$HOME/Documents/audacity-linux-3.7.7-x64-22.04.AppImage" "$@"
