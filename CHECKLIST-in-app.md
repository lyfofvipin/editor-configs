# In-app checklist (verify after first launch)

## Kdenlive

- [ ] Settings → Environment → threads show ~12 / 8 / 12
- [ ] Settings → Proxy Clips → enabled, width 720, x264
- [ ] Settings → Environment → Default audio app points to Audacity AppImage
- [ ] New project → 1080p @ footage FPS
- [ ] Project Bin → for 300 clips: select all → Proxy Clip → Generate
- [ ] Render draft with **MP4-H264/AAC**; final with **MP4-H265 (HEVC)** if you need smaller files

## Audacity

- [ ] Preferences → Quality → 48000 Hz, 32-bit float
- [ ] Preferences → Libraries → FFmpeg enabled
- [ ] Preferences → Directories → Temp = `~/Videos/audacity-tmp`
- [ ] Export WAV/FLAC for Kdenlive voiceovers (avoid re-encoding MP3 when possible)
