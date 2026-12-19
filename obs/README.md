# OBS Studio configs (Intel Arc / Ultra 7 165H)

Tuned for Fedora OBS **32.x** on this machine.

## What was wrong

| Issue | Old | Fixed |
|---|---|---|
| Record encoder | `ffmpeg_vaapi_tex` (H.264 VAAPI) | **Quick Sync H.264** (`obs_qsv11_v2`) |
| Why | Log: *FFmpeg VAAPI H264 encoding not supported* on Arc | QSV H.264 + VAAPI AV1 work; H.264 edits easier in Kdenlive |
| Canvas named 4K but live was 1080p @ 6 Mbps | Confusing / soft | Separate **4K** and **1080** profiles |
| Record path | `/home/your_username` | `~/Videos/OBS/4K` or `…/1080` |
| Scene backup `hr_scene.json` | Old (missing overlay, V4L2 cam) | Synced from live `hr.json` (DroidCam) |

## Profiles

| Profile | Canvas | FPS | Record bitrate | Use when |
|---|---|---|---|---|
| **1080 Recording** | 1920×1080 | 60 | 15 Mbps QSV H.264 | Daily streams / screen + cam |
| **4K Recording** | 3840×2160 | 30 | 45 Mbps QSV H.264 | True 4K masters |

Optional Arc path: VAAPI **AV1** (`av1_ffmpeg_vaapi_tex`) works here but is harder for some editors; keep QSV H.264 as default.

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
