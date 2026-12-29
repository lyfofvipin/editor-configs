# OBS Studio configs (Intel Arc / Ultra 7 165H)

Tuned for Fedora OBS **32.x** on this machine.

## What was wrong

| Issue | Bad setting | Fixed |
|---|---|---|
| Record/stream encoder | `obs_qsv11_v2` (QuickSync H.264) | **FFmpeg VAAPI AV1** (`av1_ffmpeg_vaapi_tex`) |
| Why | Log: `qsv failed to load` / `MFX_ERR_UNSUPPORTED` (CBR + normal latency / lookahead) | VAAPI AV1 has recorded multi-hour sessions successfully here |
| Also unavailable | FFmpeg VAAPI H.264 / HEVC, NVENC, x264 | Arc on this stack: AV1 VAAPI + QSV listed, but QSV H.264 fails at start |
| Canvas named 4K but live was 1080p @ 6 Mbps | Confusing / soft | Separate **4K** and **1080** profiles |
| Record path | `/home/user_name` | `~/Videos/OBS/4K` or `…/1080` |
| Scene backup `hr_scene.json` | Old (missing overlay, V4L2 cam) | Synced from live `hr.json` (DroidCam) |

## Profiles

| Profile | Canvas | FPS | Record bitrate | Use when |
|---|---|---|---|---|
| **1080 Recording** | 1920×1080 | 60 | 15 Mbps VAAPI AV1 | Daily streams / screen + cam |
| **4K Recording** | 3840×2160 | 30 | 45 Mbps VAAPI AV1 | True 4K masters |

### If you need H.264 instead of AV1

1. **Immediate software fallback (CPU):** Settings → Output → Encoder → **OpenH264**
2. **Optional HW H.264 via GStreamer:** `sudo dnf install obs-studio-plugin-vaapi`, then pick the VAAPI (GStreamer) H.264 encoder in OBS
3. **Do not rely on QuickSync H.264** on this machine until a driver/OBS combo stops returning `MFX_ERR_UNSUPPORTED`

## Scenes

- `scenes/hr.json` — **horizontal / PC** layout (DroidCam + Stream media)
- `scenes/vr.json` — **vertical** (phone/Reels-style) layout

Media still expected under `~/Documents/YT/Stream/` and overlays.

## Apply

Close OBS first, then:

```bash
~/Documents/media-editor-configs/obs/scripts/apply-obs.sh
```

Or from OBS: **Profile → Import** / **Scene Collection → Import** the folders/files under this tree.

Also mirrored under `~/Documents/YT/obs/` for your YT project folder.
