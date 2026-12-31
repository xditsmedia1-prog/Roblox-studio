# Roblox Story Vault (`roblox-story-cinema`)

Standalone vertical **9:16 Roblox Studio story Shorts** workspace (`1080×1920`, `60 fps` OBS final capture) combining:
- **0-credit Route B first** Roblox Studio MCP workflow (`CastKit.lua`, `DrawFacePlus.lua`, free Creator Store/catalog assets with script-stripping, `generate_animation`)
- **14 `cpp-3d-styles` lighting presets** translated to Roblox `Future` lighting (`luau/StylePresets/`)
- **Deterministic Luau timeline director** (`luau/StoryDirector.luau`) with `CineStartAt` partial re-records, `65–70%` gentle push-ins, auto-blink (`2.8–4.5 s`), and modular `ActiveWorld` / `StylePreset` switching
- **Windows-native Python post pipeline** (`pipeline/`): Grade 1–2 `240 -> 115 WPM` pacing check, `edge_tts`/`kokoro` + `faster-whisper` word timings + climax silence drops, `story_phrase_yellow` ASS captions (`y = 66.6%`, dodging to `y = 28%`), and 2-pass FFmpeg `loudnorm` (`-14.0 LUFS / <= -1.5 dBTP`).

## Layout

```text
SKILL.md                    Unified roblox-story-cinema skill
references/                 Studio/MCP gotchas & camera shot recipes
luau/CastKit.lua            R15 classic FaceHead rig builder + script stripper
luau/DrawFacePlus.lua       10 code-drawn expressions + 2.8-4.5s auto-blink
luau/StoryDirector.luau     Deterministic 9:16 timeline & camera engine
luau/StylePresets/          14 Future lighting presets (#503, #573, #505, ...)
pipeline/script_pacing.py   Grade 1-2 & WPM ramp check
pipeline/vo_whisper.py      0-credit TTS + faster-whisper + silence drops
pipeline/captions_yellow.py story_phrase_yellow ASS generator
pipeline/finish_master.py   blackdetect trim, 9:16 crop, -14 LUFS master + sheet
episodes/                   Per-episode scripts, timings & final outputs (media ignored)
vault/                      Local MasterStoryTemplate.rbxl (ignored if large)
```

*(Completely isolated from `blender-cinema-studio` and `cpp-3d-styles`.)*
