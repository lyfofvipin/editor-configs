# Media editor configs (Kdenlive + Audacity)

License: [MIT](LICENSE)

Also includes **OBS Studio** profiles/scenes — see [`obs/README.md`](obs/README.md).

Tuned for this machine:

| Resource | Value |
|---|---|
| OS | Fedora 44 Workstation |
| CPU | Intel Core Ultra 7 165H (22 threads) |
| RAM | 62 GB |
| GPU | Intel Arc (Meteor Lake) `/dev/dri/renderD128` |
| Editors | Kdenlive 25.08.3 AppImage, Audacity 3.7.7 AppImage |

## What was applied

Performance settings were merged into your live configs (UI layout / recent files kept):

- `~/.config/kdenlive-appimagerc`
- `~/.config/audacity/audacity.cfg`

Backups are in `backups/`.

## How to use / re-apply

### Option A — one-shot script (recommended)

```bash
~/Documents/media-editor-configs/scripts/apply-configs.sh   # Kdenlive + Audacity
~/Documents/media-editor-configs/obs/scripts/apply-obs.sh   # OBS (quit OBS first)
```

Close the apps first, then re-open them.

### Option B — manual copy

```bash
# Kdenlive: merge keys from recommended file, or replace carefully
cp ~/.config/kdenlive-appimagerc ~/Documents/media-editor-configs/backups/
# then run apply script, or edit Settings inside the apps using the checklist below

# Audacity
cp ~/.config/audacity/audacity.cfg ~/Documents/media-editor-configs/backups/
```

### Option C — set inside the apps (no file editing)

**Kdenlive → Settings → Configure Kdenlive**

1. **Environment**
   - Concurrent threads (proxy/transcode): `8`
   - Processing threads: `12`
   - FFmpeg encoding threads: `12`
   - Warn if cached data exceeds: `20480` MB
   - Use lower CPU priority for proxy jobs: on
   - Default audio editing app: Audacity AppImage path
2. **Proxy Clips**
   - Enable proxy clips: on
   - Generate for video clips ≥ ~1000 px: on
   - Proxy width: `720` (or `960` if you prefer sharper preview)
   - Profile: **x264** (software) — VAAPI encode is unreliable on this Arc GPU right now
3. **Playback**
   - Preview scaling: `1/2`
   - Timeline preview: enable when scrubbing gets heavy
4. **Project Defaults**
   - Prefer `1080p` + match your footage FPS (25/30/60)
5. **Render**
   - Draft/fast: `MP4-H264/AAC`
   - Final quality: `MP4-H265 (HEVC)` (your previous default)
   - Skip hardware VAAPI/QSV presets until encode works on this GPU

**Audacity → Edit → Preferences**

1. **Devices**: Host `ALSA` or `PulseAudio` (PipeWire); keep your mic
2. **Quality**: Default Sample Rate `48000` Hz (video-friendly), Sample Format `32-bit float`
3. **Recording**: Channels `2`
4. **Libraries**: enable **FFmpeg** (for more import/export formats)
5. **Directories**: Temp → `~/Videos/audacity-tmp`

## Launchers

Desktop entries in `launchers/` — copy to apps menu:

```bash
cp ~/Documents/media-editor-configs/launchers/*.desktop ~/.local/share/applications/
update-desktop-database ~/.local/share/applications/ 2>/dev/null || true
```

Or run:

```bash
~/Documents/media-editor-configs/launchers/kdenlive-tuned.sh
~/Documents/media-editor-configs/launchers/audacity-tuned.sh
```

## Cache / proxy folders

| Path | Purpose |
|---|---|
| `~/Videos/kdenlive-cache` | Kdenlive temp / cache |
| `~/Videos/kdenlive-proxies` | Suggested place for project proxy folders |
| `~/Videos/audacity-tmp` | Audacity temp |

For a 300-clip project: keep proxies on, import in batches, and use timeline preview on busy sections.

## Restore previous settings

```bash
cp ~/Documents/media-editor-configs/backups/kdenlive-appimagerc.*.bak ~/.config/kdenlive-appimagerc
cp ~/Documents/media-editor-configs/backups/audacity.cfg.*.bak ~/.config/audacity/audacity.cfg
```

(Use the newest timestamped backup you want.)

## Notes on Intel Arc

VAAPI/QSV **encode** failed on this system during setup (`No usable encoding profile`). CPU encode with 22 threads is still fast. Re-test hardware encode later after driver updates:

```bash
ffmpeg -init_hw_device vaapi=va:/dev/dri/renderD128 \
  -f lavfi -i color=c=black:s=1280x720:d=1 \
  -vf 'format=nv12,hwupload' -c:v h264_vaapi -f null -
```
