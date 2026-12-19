#!/usr/bin/env bash
# Merge recommended Kdenlive + Audacity settings into live configs.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$ROOT/backups"
mkdir -p "$BACKUP_DIR" \
  "$HOME/Videos/kdenlive-cache" \
  "$HOME/Videos/kdenlive-proxies" \
  "$HOME/Videos/audacity-tmp"

KDENLIVE_LIVE="$HOME/.config/kdenlive-appimagerc"
AUDACITY_LIVE="$HOME/.config/audacity/audacity.cfg"
KDENLIVE_OVR="$ROOT/kdenlive/recommended-overrides.ini"
AUDACITY_OVR="$ROOT/audacity/recommended-overrides.cfg"

if pgrep -x kdenlive >/dev/null 2>&1 || pgrep -f 'kdenlive-.*AppImage' >/dev/null 2>&1; then
  echo "Warning: Kdenlive appears to be running. Quit it first so settings are not overwritten on exit."
fi
if pgrep -x audacity >/dev/null 2>&1 || pgrep -f 'audacity-.*AppImage' >/dev/null 2>&1; then
  echo "Warning: Audacity appears to be running. Quit it first so settings are not overwritten on exit."
fi

[[ -f "$KDENLIVE_LIVE" ]] && cp -a "$KDENLIVE_LIVE" "$BACKUP_DIR/kdenlive-appimagerc.$STAMP.bak"
[[ -f "$AUDACITY_LIVE" ]] && cp -a "$AUDACITY_LIVE" "$BACKUP_DIR/audacity.cfg.$STAMP.bak"
mkdir -p "$(dirname "$KDENLIVE_LIVE")" "$(dirname "$AUDACITY_LIVE")"

python3 - "$KDENLIVE_LIVE" "$KDENLIVE_OVR" "$AUDACITY_LIVE" "$AUDACITY_OVR" <<'PY'
import re
import sys
from pathlib import Path

def parse_ini(text: str):
    """Parse simple INI (KConfig / Audacity style). Preserves key order per section."""
    sections = {None: []}  # list of (key, value) ; None = top-level
    order = [None]
    current = None
    for raw in text.splitlines():
        line = raw.rstrip("\n")
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or stripped.startswith(";"):
            continue
        if stripped.startswith("[") and stripped.endswith("]"):
            current = stripped[1:-1]
            if current not in sections:
                sections[current] = []
                order.append(current)
            continue
        if "=" in stripped:
            key, val = stripped.split("=", 1)
            sections.setdefault(current, [])
            # replace existing key in section
            pairs = sections[current]
            found = False
            for i, (k, _) in enumerate(pairs):
                if k == key:
                    pairs[i] = (key, val)
                    found = True
                    break
            if not found:
                pairs.append((key, val))
    return sections, order

def merge(base_text: str, override_text: str) -> str:
    base_sec, base_order = parse_ini(base_text)
    ovr_sec, ovr_order = parse_ini(override_text)
    for sec in ovr_order:
        if sec not in base_sec:
            base_sec[sec] = []
            base_order.append(sec)
        ovr_map = dict(ovr_sec.get(sec, []))
        base_map = dict(base_sec[sec])
        base_map.update(ovr_map)
        # keep base key order, append new keys
        keys = [k for k, _ in base_sec[sec]]
        for k in ovr_map:
            if k not in keys:
                keys.append(k)
        base_sec[sec] = [(k, base_map[k]) for k in keys]
    lines = []
    for sec in base_order:
        if sec is not None:
            if lines and lines[-1] != "":
                lines.append("")
            lines.append(f"[{sec}]")
        for k, v in base_sec[sec]:
            lines.append(f"{k}={v}")
    return "\n".join(lines) + "\n"

k_live, k_ovr, a_live, a_ovr = map(Path, sys.argv[1:5])
k_text = k_live.read_text() if k_live.exists() else ""
a_text = a_live.read_text() if a_live.exists() else ""
k_live.write_text(merge(k_text, k_ovr.read_text()))
a_live.write_text(merge(a_text, a_ovr.read_text()))
print(f"Updated: {k_live}")
print(f"Updated: {a_live}")
PY

# Desktop launchers into user applications (optional convenience)
APP_DIR="$HOME/.local/share/applications"
mkdir -p "$APP_DIR"
cp -f "$ROOT/launchers/kdenlive-tuned.desktop" "$APP_DIR/"
cp -f "$ROOT/launchers/audacity-tuned.desktop" "$APP_DIR/"
update-desktop-database "$APP_DIR" 2>/dev/null || true

echo
echo "Done. Backups in: $BACKUP_DIR"
echo "Restart Kdenlive and Audacity to load the new settings."
echo "See: $ROOT/README.md"
