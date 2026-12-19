#!/usr/bin/env bash
# Install tuned OBS profiles + scene copies into ~/.config/obs-studio and Documents/YT/obs
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PACK="$(cd "$ROOT/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
LIVE="$HOME/.config/obs-studio"
YT="$HOME/Documents/YT/obs"

if pgrep -x obs >/dev/null 2>&1; then
  echo "OBS is running. Quit OBS first, then re-run this script."
  exit 1
fi

mkdir -p "$PACK/backups" "$LIVE/basic/profiles" "$LIVE/basic/scenes" \
  "$YT" "$HOME/Videos/OBS/4K" "$HOME/Videos/OBS/1080"

cp -a "$LIVE/basic/profiles" "$PACK/backups/obs-profiles.$STAMP" 2>/dev/null || true
cp -a "$LIVE/basic/scenes" "$PACK/backups/obs-scenes.$STAMP" 2>/dev/null || true

install_profile() {
  local name="$1"
  local dest_live="$LIVE/basic/profiles/$name"
  local dest_yt="$YT/$name"
  mkdir -p "$dest_live" "$dest_yt"
  cp -f "$ROOT/profiles/$name/"* "$dest_live/"
  cp -f "$ROOT/profiles/$name/"* "$dest_yt/"
}

install_profile "4K_Recording"
install_profile "1080_Recording"

# Scenes: keep live hr as source of truth if present, else pack
if [[ -f "$LIVE/basic/scenes/hr.json" ]]; then
  cp -f "$LIVE/basic/scenes/hr.json" "$ROOT/scenes/hr.json"
  cp -f "$LIVE/basic/scenes/hr.json" "$YT/hr_scene.json"
else
  cp -f "$ROOT/scenes/hr.json" "$LIVE/basic/scenes/hr.json"
  cp -f "$ROOT/scenes/hr.json" "$YT/hr_scene.json"
fi

cp -f "$ROOT/scenes/vr.json" "$LIVE/basic/scenes/vr.json"
cp -f "$ROOT/scenes/vr.json" "$YT/vr_scenes.json"

# Prefer 1080 profile for daily use (matches recent successful sessions)
python3 - <<'PY'
from pathlib import Path
p = Path.home() / ".config/obs-studio/user.ini"
text = p.read_text() if p.exists() else ""
def set_key(section, key, value, text):
    import re
    pat = re.compile(rf"(?ms)^(\[{re.escape(section)}\].*?)(?=^\[|\Z)")
    m = pat.search(text)
    if not m:
        if text and not text.endswith("\n"):
            text += "\n"
        text += f"\n[{section}]\n{key}={value}\n"
        return text
    block = m.group(1)
    if re.search(rf"(?m)^{re.escape(key)}=", block):
        block = re.sub(rf"(?m)^{re.escape(key)}=.*$", f"{key}={value}", block)
    else:
        block = block.rstrip("\n") + f"\n{key}={value}\n"
    return text[:m.start(1)] + block + text[m.end(1):]
text = set_key("Basic", "Profile", "1080 Recording", text)
text = set_key("Basic", "ProfileDir", "1080_Recording", text)
text = set_key("Basic", "SceneCollection", "hr", text)
text = set_key("Basic", "SceneCollectionFile", "hr.json", text)
p.write_text(text)
print(f"Updated {p} → Profile=1080 Recording, SceneCollection=hr")
PY

echo
echo "Done. Recordings go to ~/Videos/OBS/{{4K,1080}}"
echo "Open OBS → confirm Profile '1080 Recording' (or switch to '4K Recording')."
echo "Backups: $PACK/backups/*.$STAMP*"
