---
name: roblox-story-cinema
description: Build and direct vertical 9:16 Roblox Studio story Shorts (1080x1920, 60 fps OBS final capture) inside a standalone reusable .rbxl Actor/World vault — 0-credit Route B native assets first, extended DrawFacePlus emotions + auto-blink, 14 cpp-3d-styles Future lighting presets, Grade 1-2 pacing (240 -> 115 WPM), Whisper word timings, story_phrase_yellow captions at y=66.6%, and -14.0 LUFS / -1.5 dBTP mastering.
---

# Roblox Story Cinema (Unified Skill)

Standalone workspace: `D:\blender\roblox-story-vault\`
**Strictly isolated** from `D:\Github repo audits\blender-cinema-studio\` and `D:\blender\cpp-3d-styles\`.

## Core Rules (Non-Negotiable)

1. **0-Credit Route B First (ForgeGUI Override):**
   - Never call ForgeGUI credit-spending tools by default.
   - Use **free native Roblox Studio MCP tools** (`search_asset` / `insert_asset` with **ALL `Script`/`LocalScript`/`ModuleScript` descendants stripped**, `generate_procedural_model`, `generate_material`, `generate_animation`, `upload_image`) + free Roblox catalog shirts/pants/hair + **`DrawFacePlus.lua`** (code-drawn expressions + auto-blink).
   - **Never call ForgeGUI `generation_model_3d` on the free plan (`paid_generation_required`)** — always use **0-credit Roblox Studio native `generate_mesh`** for 3D props and reserve ForgeGUI strictly for `generation_image` (face sheets / key decals / thumbnails) after explicit user approval + a written credit quote.
   - **Token / Capture Budget:** Cap `screen_capture` to **0 calls during routine tweaks** and max **1–2 final checks** when building a brand-new set; verify animation and framing directly in Studio Play Mode.
   - **Strict Roblox Image Moderation Rule:** **NEVER upload (`upload_image`) any image showing Roblox avatars close together, hugging, blushing together, or any romantic hearts.** Build `PhotoStripFan`, `YellowNote`, and any character-adjacent props/notes cleanly using **100% native Roblox `SurfaceGui` vector frames + `TextLabel`s** (zero cloud upload). Only upload non-avatar environment textures (e.g., café menu boards, signage) after confirming zero avatars, zero hearts, and zero personal info/links.
2. **Deterministic Timeline Architecture:**
   - Everything is a pure function of voiceover time `t` inside `StarterPlayer.StarterPlayerScripts.StoryDirector`.
   - Every shot's `enter()` sets **all** of its own state (`ActiveWorld`, `StylePreset`, visible actors, poses, face emotions, prop states, DOF) so `CineStartAt` partial re-records always match.
   - Frame subjects strictly inside the **centre 9:16 strip** of the 16:9 Studio viewport.
   - Never run Client `execute_luau` during a capture take (resets `CameraType` to `Custom`).
3. **One-Time Reusable `.rbxl` Vault (`MasterStoryTemplate.rbxl`):**
   - `ReplicatedStorage.Actors/` — 5–8 reusable dressed R15 rigs (`CastKit` classic `FaceHead`, `DrawFacePlus`, cached `AnimRegistry`).
   - `ReplicatedStorage.Worlds/` — 3–5 modular toggleable sets (`WetNeonStreet`, `CozyCafeInterior`, `SchoolHallway`, `ParkBenchAndWindow`, tagged `Walkable = true`).
   - `ReplicatedStorage.StylePresets/` — 14 Luau lighting modules mapped from `cpp-3d-styles` (`Future` lighting + `Atmosphere` + `Bloom` + `DepthOfField` + `ColorCorrection` + `SunRays`).
4. **Storytelling, Pacing & Post Standard:**
   - Hook-driven structure: `"In this world, [everyone has X]"` → rule/cost → quick ironic beats → mocked outsider → danger/choice → sacrifice/twist → echo moral.
   - **Grade 1–2 reading level**, spoken pacing tapering **`240 -> 115 WPM`** into the climax, verified by `pipeline/script_pacing.py`.
   - **Climax silence drops:** insert `0.4–1.0 s` breathing pauses before the turn/reveal via `pipeline/vo_whisper.py --silence`.
   - **Camera grammar (from `cpp-3d-styles`):** **65–70% gentle ease push-ins**, ~20% lateral/follow tracks, ~10–15% locked or rack-DOF holds. Shake **only** on physical impacts.
   - **Direction tests (from `cpp-3d-styles`):** *"What earns the ending?"*, *"Can the audience tell who chose?"*, quiet ambience bed under close SFX cues, check 4 diagnostic angles on contact beats before full capture.
   - **Captions:** `story_phrase_yellow` ASS style locked at **`y = 66.6%`** (`MarginV` tuned for 1080×1920), dodging UP to **`y = 28%`** when `dodge_prop=True`.
   - **Audio master:** 2-pass FFmpeg `loudnorm` targeting **`-14.0 LUFS / <= -1.5 dBTP`**.

## Pipeline

1. **Write `episodes/<name>/script.md`** — numbered narration under `## Narration` with `*asterisk*` highlight words. Run:
   ```powershell
   py -3.14 pipeline/script_pacing.py episodes/<name>/script.md
   ```
2. **Generate 0-credit voiceover + Whisper word timings + silence drops:**
   ```powershell
   py -3.14 pipeline/vo_whisper.py episodes/<name>/script.md --out episodes/<name> --engine edge --names Leo,Maya --silence "climax_word:0.65"
   ```
   *(Supports `--engine kokoro` when `kokoro-onnx` venv is installed, or `--engine edge` using installed `edge_tts`, or `--audio existing.wav` to align an existing VO with `faster-whisper` 16 kHz numpy fix.)*
3. **Generate `story_phrase_yellow` captions:**
   ```powershell
   py -3.14 pipeline/captions_yellow.py episodes/<name>/vo_timing.json episodes/<name>/captions.ass --keywords "yellow umbrella,three steps behind,burnt toast,warm half"
   ```
4. **Stage inside Roblox Studio (`MasterStoryTemplate.rbxl`):**
   - Set **Lighting → Technology → `Future`** manually in Properties (MCP cannot toggle it).
   - Install `luau/CastKit.lua`, `luau/DrawFacePlus.lua`, `luau/StylePresets/*` into `ReplicatedStorage`.
   - Install `episodes/<name>/CineCaps.lua` into `ReplicatedStorage.CineCaps`.
   - Install `luau/StoryDirector.luau` (with episode shot list) into `StarterPlayer.StarterPlayerScripts.StoryDirector`.
   - Read [references/gotchas.md](references/gotchas.md) and [references/shot-recipes.md](references/shot-recipes.md) before shooting.
5. **Preview in halves (≤30 s each via MCP `video_capture`):**
   - Start play → record `CineStartAt=0`, wait via **Server** `execute_luau` (`task.wait(29)`), stop. Repeat for second half.
   - Build synced choppy preview + contact sheet via `pipeline/finish_master.py`.
6. **Final 60 fps clean take (OBS Studio):**
   - Confirm `CineStartAt=0`, `Countdown=5`, `ShowCaptions=false` (recommended: burn crisp `captions.ass` in post via `finish_master.py`).
   - Press Play in Studio, start OBS during the 5 s black countdown slate, stop after `CINE_DONE`.
   - Master final vertical 9:16 MP4:
     ```powershell
     py -3.14 pipeline/finish_master.py --out episodes/<name>/final.mp4 --vo episodes/<name>/vo.mp3 --captions episodes/<name>/captions.ass --takes "obs_raw.mkv:0" --music music.mp3 --sheet
     ```

## 14 `cpp-3d-styles` Lighting Presets (`luau/StylePresets/`)

> **Style Selection Rule:** Check the 14 ready-made `luau/StylePresets/` modules first. If a new episode needs a different look, query `catalog/styles_catalog.json` via `py -3.14 pipeline/find_style.py` (`--mood`, `--light`, `--camera`, `--color`, `--query`). Only translate and test the single tailored Luau preset needed for that episode — never bulk-convert all 630 recipes.

| Module | ID | Mood / Beat |
|---|---|---|
| `WetNeon503.lua` | #503 | Dreamlike rainy neon street, cyan/red/gold wet glow |
| `TungstenCafe573.lua` | #573 | Deep blue outside + warm 2700K amber café interior |
| `TrainWindow505.lua` | #505 | Quiet lamp reflection in glass, dusk memory |
| `FeatureDay501.lua` | #501 | Clean warm key + window rim, expressive close-up |
| `PracticalDark568.lua` | #568 | Pitch-low ambient, single lamp/candle chiaroscuro |
| `AnamorphicPull582.lua` | #582 | Night bokeh focus pull, soft bloom |
| `MoonSilhouette567.lua` | #567 | Backlit giant moon disc, dark foreground silhouette |
| `PainterlyDrama550.lua` | #550 | Hard angled key + cool rim, high contrast tension |
| `SodiumNight566.lua` | #566 | Monochromatic amber empty street/bus stop |
| `SearchlightFog569.lua` | #569 | Dense sea fog / slate haze mystery |
| `GoldenLace163.lua` | #163 | Golden-hour `ClockTime 17.6` + `SunRays` nostalgia |
| `TonalDusk543.lua` | #543 | Low-contrast umber/violet bittersweet dusk |
| `FilmNoir250.lua` | #250 | Desaturated crisp shadow bars, detective twist |
| `DappledDay589.lua` | #589 | Bright clean daylight school hallway / park opener |

## Verification Gate (Before Calling Any Video Done)
- Read contact sheet (`_sheet.jpg`) — subjects centred in 9:16 strip, faces visible & blinking naturally, zero prop clipping, captions legible above Reels/Shorts UI (`y=66.6%` or dodged `28%`).
- `ffprobe` confirms `1080×1920`, `bt709`, AAC `48 kHz` stereo.
- Loudness measured from final encoded MP4: **`-14.0 ± 0.6 LUFS`**, **`<= -1.5 dBTP`**.
