"""Phase 1 builder for 'Three Steps Behind' (Single Seamless ~2:20 Vertical Cinema Film).

Builds inside episodes/three_steps_behind_full/:
  - audio/vo_full.wav + audio/vo_full.mp3
      (P1 mastered + 0.28s + Sister cameo + 0.65s breath pause + P2 mastered + 0.55s climax silence drop)
  - dialogue_speakers.json  (exact speaker attribution: narrator | leo_dialogue | maya | sister)
  - vo_timing.json          (Whisper-aligned lines + words + speaker + dodge_prop + speech_spans)
  - audio/sfx/bus_stop_rain_splash.wav
  - sfx_cues.json           (5 subtle foley cues locked to exact vo_timing.json timestamps)
  - audio/bgm_piano_rain.wav (slow intimate arpeggiated solo indie piano + warm pad + soft rain bed,
                              no drums, ducked -20 dB under voices, swells in pauses, hard drop before climax line)
  - captions.ass            (via pipeline/captions_yellow.py at y=66.6%, dodge_prop=y=28%)
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import wave
from pathlib import Path
from typing import Any

import numpy as np
from scipy.signal import butter, sosfilt

EP_DIR = Path(__file__).resolve().parent
VAULT_DIR = EP_DIR.parent.parent
AUDIO_DIR = EP_DIR / "audio"
SRC_DIR = AUDIO_DIR / "src"
SFX_DIR = AUDIO_DIR / "sfx"

SR = 48000

FULL_INITIAL_PROMPT = (
    "My best friend Maya never walked beside me. She always walked three steps behind. "
    "Whenever it rained, she tilted her yellow umbrella over my shoulder and let her own sleeve soak. "
    "I like the rain. At lunch, she always took the burnt toast and slid me the warm half. "
    "Burnt tastes crunchier. Even inside photo booths, she stood half a step back, staring at me "
    "instead of the camera. For eight years, I thought that was just Maya being weird. "
    "One Tuesday senior year, I finally teased her about it. Why do you always stay three steps behind me? "
    "She tucked a folded paper strip into her pocket and smiled. So I can catch you if you trip. "
    "The night before I left for college, I wanted to tell her everything. "
    "I asked her to meet me at our old bus stop at eight. It poured. "
    "I stood there holding two hot chocolates. At eight twelve, footsteps splashed up behind me. "
    "I spun around grinning. It wasn't Maya. It was her little sister, crying, holding Maya's "
    "yellow umbrella and a soaked envelope. "
    "She left for the airport an hour ago. She said... don't open this until you stop laughing. "
    "I tore open Maya's rain-soaked envelope right under the bus stop lamp. "
    "Inside were fourteen photo booth strips from age ten to eighteen. "
    "And taped to the very last strip was a folded yellow note. My hands shook as I read it. "
    "You thought I liked the rain? My left shoulder was always freezing. I just liked keeping yours dry. "
    "You thought I liked burnt toast? No. You just smiled bigger with the warm half. "
    "And I walked three steps behind you for eight years. Because if I walked beside you, "
    "you'd see me blushing every time you laughed. "
    "At the bottom, one stamped line stared back at me. Flight 412, Gate 6, boarding 9:05. "
    "I checked my phone. 8:24. I didn't think. I grabbed her yellow umbrella and sprinted through the rain. "
    "At 8:58, I reached the terminal glass, completely soaked. She was sitting right inside with her "
    "suitcase, staring at the floor. I tapped the glass twice. She looked up, dropped her earbuds, "
    "and pushed straight back through the automatic doors into the rain. "
    "Why are you soaking wet? I stepped three paces behind her and tilted the yellow umbrella over "
    "her shoulder. My turn to catch you if you trip."
)

# Canonical ordered segments for exact speaker attribution + POV caption dodge flags.
# (speaker, rest_expr, dodge_prop, text)
SCRIPT_SEGMENTS: list[tuple[str, str, bool, str]] = [
    ("narrator", "smile", False, "My best friend Maya never walked beside me. She always walked three steps behind. Whenever it rained, she tilted her yellow umbrella over my shoulder and let her own sleeve soak."),
    ("maya", "smile", False, "I like the rain."),
    ("narrator", "smile", False, "At lunch, she always took the burnt toast and slid me the warm half."),
    ("maya", "smile", False, "Burnt tastes crunchier."),
    ("narrator", "smile", False, "Even inside photo booths, she stood half a step back, staring at me instead of the camera. For eight years, I thought that was just Maya being weird. One Tuesday senior year, I finally teased her about it."),
    ("leo_dialogue", "smile", False, "Why do you always stay three steps behind me?"),
    ("narrator", "shy_blush", False, "She tucked a folded paper strip into her pocket and smiled."),
    ("maya", "shy_blush", False, "So I can catch you if you trip."),
    ("narrator", "smile", False, "The night before I left for college, I wanted to tell her everything. I asked her to meet me at our old bus stop at eight. It poured. I stood there holding two hot chocolates. At 8:12, footsteps splashed up behind me. I spun around grinning. It wasn't Maya. It was her little sister, crying, holding Maya's yellow umbrella and a soaked envelope."),
    ("sister", "sad_tears", False, "She left for the airport an hour ago. She said don't open this until you stop laughing."),
    ("narrator", "sad", True, "I tore open Maya's rain-soaked envelope right under the bus stop lamp. Inside were 14 photo booth strips from age 10 to 18. And taped to the very last strip was a folded yellow note."),
    ("narrator", "shocked", False, "My hands shook as I read it."),
    ("maya", "sad_tears", False, "You thought I liked the rain? My left shoulder was always freezing. I just liked keeping yours dry. You thought I liked burnt toast? No. You just smiled bigger with the warm half. And I walked three steps behind you for eight years. Because if I walked beside you, you'd see me blushing every time you laughed."),
    ("narrator", "shocked", True, "At the bottom, one stamped line stared back at me. Flight 412, Gate 6, boarding 9:05. I checked my phone. 8:24."),
    ("narrator", "determined", False, "I didn't think. I grabbed her yellow umbrella and sprinted through the rain. At 8:58, I reached the terminal glass, completely soaked. She was sitting right inside with her suitcase, staring at the floor. I tapped the glass twice. She looked up, dropped her earbuds, and pushed straight back through the automatic doors into the rain."),
    ("maya", "shocked", False, "Why are you soaking wet?"),
    ("narrator", "smile", False, "I stepped three paces behind her and tilted the yellow umbrella over her shoulder."),
    ("leo_dialogue", "smile", False, "My turn to catch you if you trip."),
]


def norm_tok(w: str) -> str:
    return re.sub(r"[^a-z0-9]", "", w.lower())


def decode_mono(path: Path, sr: int = SR) -> np.ndarray:
    raw = subprocess.check_output(
        ["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"]
    )
    return np.frombuffer(raw, dtype=np.float32).copy()


def trim_edges(x: np.ndarray, sr: int, thr: float = 0.008, pad_ms: float = 45.0) -> np.ndarray:
    idx = np.where(np.abs(x) > thr)[0]
    if len(idx) == 0:
        return x
    pad = int(sr * pad_ms / 1000.0)
    return x[max(0, int(idx[0]) - pad) : min(len(x), int(idx[-1]) + pad)]


def fade_edges(x: np.ndarray, sr: int, ms: float = 18.0) -> np.ndarray:
    n = min(int(sr * ms / 1000.0), len(x) // 4)
    if n <= 1:
        return x
    out = x.copy()
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, n, dtype=np.float32))
    out[:n] *= ramp
    out[-n:] *= ramp[::-1]
    return out


def match_rms(x: np.ndarray, target_rms: float) -> np.ndarray:
    cur = float(np.sqrt(np.mean(x * x) + 1e-12))
    if cur < 1e-5:
        return x
    gain = np.clip(target_rms / cur, 0.25, 3.0)
    return np.clip(x * gain, -0.96, 0.96)


def write_wav(path: Path, data: np.ndarray, sr: int = SR) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(data, -1.0, 1.0)
    i16 = (pcm * 32767.0).astype(np.int16)
    ch = 1 if i16.ndim == 1 else i16.shape[1]
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(ch)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(i16.tobytes())


def transcribe_words(audio_48k: np.ndarray) -> list[tuple[str, float, float]]:
    from faster_whisper import WhisperModel
    # Resample 48k -> 16k simply by averaging groups of 3 samples (exact integer ratio!)
    n = (len(audio_48k) // 3) * 3
    a16 = audio_48k[:n].reshape(-1, 3).mean(axis=1).astype(np.float32)
    wm = WhisperModel("base.en", device="cpu", compute_type="int8", local_files_only=True)
    segs, _ = wm.transcribe(
        a16,
        beam_size=5,
        word_timestamps=True,
        vad_filter=False,
        initial_prompt=FULL_INITIAL_PROMPT,
    )
    raw = []
    for seg in segs:
        for w in seg.words or []:
            tok = w.word.strip()
            if tok and (w.end - w.start) >= 0.005:
                raw.append((tok, float(w.start), float(w.end)))
    # Clean known Whisper homophones cleanly
    fixed: list[tuple[str, float, float]] = []
    i = 0
    while i < len(raw):
        w, s, e = raw[i]
        low = re.sub(r"[^a-z0-9':-]", "", w.lower())
        nxt = re.sub(r"[^a-z0-9':-]", "", raw[i + 1][0].lower()) if i + 1 < len(raw) else ""
        prv = re.sub(r"[^a-z0-9':-]", "", fixed[-1][0].lower()) if fixed else ""
        if low == "openness":
            mid = s + (e - s) * 0.55
            fixed.append(("open", s, mid))
            fixed.append(("this", mid, e))
            i += 1
            continue
        if low == "because" and prv == "eight":
            yr_s = fixed[-1][2]
            yr_e = yr_s + 0.32
            fixed.append(("years.", yr_s, yr_e))
            fixed.append((w, max(yr_e + 0.04, s), e))
            i += 1
            continue
        if low in ("k-6", "k6", "k-six"):
            mid = (s + e) / 2
            fixed.append(("Gate", s, mid))
            fixed.append(("6", mid, e))
            i += 1
            continue
        if low == "his" and nxt == "soaked":
            fixed.append(("a", s, e))
            i += 1
            continue
        if low == "left" and prv == "you":
            fixed.append(("laughed", s, e))
            i += 1
            continue
        if low == "troft":
            fixed.append(("dropped", s, e))
            i += 1
            continue
        if low == "stamp" and nxt == "line":
            fixed.append(("stamped", s, e))
            i += 1
            continue
        if low == "i" and prv == "finally" and nxt == "teased":
            i += 1
            continue
        if low == "8" and nxt in ("12", "24", "58"):
            fixed.append((f"8:{nxt}", s, raw[i + 1][2]))
            i += 2
            continue
        if low == "9" and nxt == "05":
            fixed.append(("9:05", s, raw[i + 1][2]))
            i += 2
            continue
        if low == "824":
            fixed.append(("8:24", s, e)); i += 1; continue
        if low == "858":
            fixed.append(("8:58", s, e)); i += 1; continue
        if low == "905":
            fixed.append(("9:05", s, e)); i += 1; continue
        if low == "rain" and nxt in ("-soaked", "soaked"):
            fixed.append(("rain-soaked", s, raw[i + 1][2])); i += 2; continue
        if low == "ten":
            fixed.append(("10", s, e)); i += 1; continue
        if low == "eighteen":
            fixed.append(("18", s, e)); i += 1; continue
        if low == "fourteen":
            fixed.append(("14", s, e)); i += 1; continue
        fixed.append((w, s, e))
        i += 1
    return fixed


def find_phrase_time(words: list[tuple[str, float, float]], phrase: str, after: float = 0.0) -> tuple[float, float] | None:
    needle = [norm_tok(t) for t in phrase.split() if norm_tok(t)]
    n = len(needle)
    for i in range(len(words) - n + 1):
        if words[i][1] < after:
            continue
        if [norm_tok(words[i + j][0]) for j in range(n)] == needle:
            return words[i][1], words[i + n - 1][2]
    return None


def align_segments(words: list[tuple[str, float, float]]) -> list[dict[str, Any]]:
    """Map every word strictly into SCRIPT_SEGMENTS using difflib alignment."""
    import difflib
    canon_words: list[tuple[int, str]] = []
    for si, (_spk, _expr, _dodge, txt) in enumerate(SCRIPT_SEGMENTS):
        for tok in txt.split():
            canon_words.append((si, tok))

    a = [norm_tok(t) for _, t in canon_words]
    b = [norm_tok(w[0]) for w in words]
    sm = difflib.SequenceMatcher(a=a, b=b, autojunk=False)
    mapped: list[tuple[float, float] | None] = [None] * len(canon_words)
    for blk in sm.get_matching_blocks():
        for k in range(blk.size):
            mapped[blk.a + k] = (words[blk.b + k][1], words[blk.b + k][2])

    # Interpolate any unmatched canonical word cleanly between neighbors
    n = len(canon_words)
    total_end = words[-1][2] if words else 1.0
    i = 0
    while i < n:
        if mapped[i] is not None:
            i += 1
            continue
        j = i
        while j < n and mapped[j] is None:
            j += 1
        t0 = mapped[i - 1][1] if i > 0 and mapped[i - 1] else 0.0
        t1 = mapped[j][0] if j < n and mapped[j] else total_end
        cnt = j - i
        dt = max(0.05, (t1 - t0) / cnt)
        for k in range(cnt):
            mapped[i + k] = (t0 + k * dt, t0 + (k + 1) * dt)
        i = j

    segments_out: list[dict[str, Any]] = []
    cur_idx = 0
    for si, (spk, expr, dodge, txt) in enumerate(SCRIPT_SEGMENTS):
        toks = txt.split()
        ws_out = []
        for tok in toks:
            s, e = mapped[cur_idx]  # type: ignore[misc]
            ws_out.append([tok, round(s, 3), round(e, 3)])
            cur_idx += 1
        segments_out.append({
            "speaker": spk,
            "restExpr": expr,
            "dodge_prop": dodge,
            "text": txt,
            "start": ws_out[0][1],
            "end": ws_out[-1][2],
            "words": ws_out,
        })
    return segments_out


def build_speech_spans(segments: list[dict[str, Any]], gap_split: float = 0.14) -> list[dict[str, Any]]:
    """Collapse words within each spoken dialogue line into natural active-speech spans (splitting on gaps > 0.14s)."""
    spans: list[dict[str, Any]] = []
    for seg in segments:
        spk = seg["speaker"]
        if spk == "narrator":
            continue
        ws = seg["words"]
        if not ws:
            continue
        cur_s, cur_e = ws[0][1], ws[0][2]
        cur_words = [[ws[0][0], ws[0][1], ws[0][2]]]
        for w, s, e in ws[1:]:
            if (s - cur_e) > gap_split:
                spans.append({
                    "speaker": spk,
                    "restExpr": seg["restExpr"],
                    "start": round(cur_s, 3),
                    "end": round(cur_e, 3),
                    "words": cur_words,
                })
                cur_s, cur_e = s, e
                cur_words = [[w, s, e]]
            else:
                cur_e = max(cur_e, e)
                cur_words.append([w, s, e])
        spans.append({
            "speaker": spk,
            "restExpr": seg["restExpr"],
            "start": round(cur_s, 3),
            "end": round(cur_e, 3),
            "words": cur_words,
        })
    return spans


def synth_rain_splash(out_wav: Path) -> None:
    """Crisp realistic wet-pavement footstep rain splash (~0.75s, stereo 48k)."""
    rng = np.random.default_rng(77)
    dur = 0.78
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    noise = rng.standard_normal(n).astype(np.float32)
    # Initial low thud + spray burst
    sos_bp = butter(4, [900, 5200], btype="bandpass", fs=SR, output="sos")
    spray = sosfilt(sos_bp, noise)
    sos_lo = butter(3, [80, 320], btype="bandpass", fs=SR, output="sos")
    thud = sosfilt(sos_lo, noise)
    env_main = np.exp(-t * 9.5) * (1.0 - np.exp(-t * 180.0))
    env_tail = 0.45 * np.exp(-np.maximum(0.0, t - 0.14) * 7.0) * (t >= 0.12)
    sig = 0.75 * spray * (env_main + env_tail) + 0.55 * thud * np.exp(-t * 22.0)
    # Tiny second footstep splash offset slightly
    shift = int(0.30 * SR)
    sig2 = np.zeros(n, dtype=np.float32)
    sig2[shift:] = sig[: n - shift] * 0.72
    mono = sig + sig2
    mono = mono / max(1e-6, np.abs(mono).max()) * 0.80
    # Slight stereo width
    st = np.stack([mono, np.roll(mono, 28)], axis=1)
    write_wav(out_wav, st, SR)


def synth_indie_piano_rain_bgm(
    out_wav: Path,
    dur_sec: float,
    segments: list[dict[str, Any]],
    drop_start: float,
    drop_end: float,
) -> None:
    """Slow, intimate arpeggiated solo indie piano + warm ambient pad + soft rain bed (no drums).

    • Key: F major / D minor bittersweet nostalgia (Fmaj7 -> C/E -> Dm7 -> Bbmaj7 -> Csus4 -> C)
    • Tempo: ~66 BPM (intimate, breathing, matches IMG_2706 vibe)
    • Dynamic ducking: -20 dB under active voices, swelling gently during emotional pauses
    • Full clean silence drop during [drop_start, drop_end] right before final climax line
    """
    n = int(np.ceil(dur_sec * SR))
    t_all = np.arange(n, dtype=np.float32) / SR
    left = np.zeros(n, dtype=np.float32)
    right = np.zeros(n, dtype=np.float32)

    def midi_hz(m: float) -> float:
        return 440.0 * (2.0 ** ((m - 69.0) / 12.0))

    def add_piano_note(start_s: float, midi: float, vel: float, ring_s: float = 4.6, pan: float = 0.0) -> None:
        i0 = int(start_s * SR)
        if i0 >= n:
            return
        ln = min(int(ring_s * SR), n - i0)
        tt = np.arange(ln, dtype=np.float32) / SR
        f0 = midi_hz(midi)
        # Felt-piano timbre: soft attack, warm fundamental + gentle 2nd/3rd/4th harmonics with faster upper decay
        att = 1.0 - np.exp(-tt * 95.0)
        body = (
            1.00 * np.sin(2.0 * np.pi * f0 * tt) * np.exp(-tt * 1.15)
            + 0.36 * np.sin(2.0 * np.pi * f0 * 2.002 * tt) * np.exp(-tt * 2.05)
            + 0.14 * np.sin(2.0 * np.pi * f0 * 3.005 * tt) * np.exp(-tt * 3.10)
            + 0.05 * np.sin(2.0 * np.pi * f0 * 4.010 * tt) * np.exp(-tt * 4.40)
        )
        # Tiny felt hammer warmth noise
        note = body * att * (vel * 0.22)
        gL = np.cos((pan + 1.0) * np.pi * 0.25)
        gR = np.sin((pan + 1.0) * np.pi * 0.25)
        left[i0 : i0 + ln] += note * gL
        right[i0 : i0 + ln] += note * gR

    def add_pad_chord(start_s: float, midis: list[float], dur: float, gain: float = 0.085) -> None:
        i0 = int(start_s * SR)
        ln = min(int((dur + 1.8) * SR), n - i0)
        if ln <= 0:
            return
        tt = np.arange(ln, dtype=np.float32) / SR
        env = np.clip(tt / 1.4, 0.0, 1.0) * np.clip((dur + 1.8 - tt) / 2.2, 0.0, 1.0)
        env = env * env * (3.0 - 2.0 * env)
        chL = np.zeros(ln, dtype=np.float32)
        chR = np.zeros(ln, dtype=np.float32)
        for idx, m in enumerate(midis):
            f = midi_hz(m)
            # Detuned warm analog-string pair for gentle stereo bloom
            chL += np.sin(2.0 * np.pi * (f * 0.9985) * tt + idx * 0.5)
            chR += np.sin(2.0 * np.pi * (f * 1.0015) * tt + idx * 0.7)
            chL += 0.22 * np.sin(2.0 * np.pi * (f * 2.0) * tt)
            chR += 0.22 * np.sin(2.0 * np.pi * (f * 2.0) * tt)
        s = gain / max(1, len(midis))
        left[i0 : i0 + ln] += chL * env * s
        right[i0 : i0 + ln] += chR * env * s

    # Nostalgic chord progression (each bar = 3.6s ≈ 66.7 BPM 4/4)
    chords = [
        # (bass, [arp notes], [pad notes])
        (41, [53, 57, 60, 64, 67, 64, 60, 57], [53, 57, 60, 64]),  # Fmaj7
        (40, [52, 55, 60, 64, 67, 64, 60, 55], [52, 55, 60]),      # C/E
        (38, [50, 53, 57, 60, 64, 60, 57, 53], [50, 53, 57, 60]),  # Dm7
        (46, [53, 58, 62, 65, 69, 65, 62, 58], [53, 58, 62]),      # Bbmaj7
        (41, [53, 57, 60, 65, 69, 65, 60, 57], [53, 57, 60]),      # Fadd9
        (45, [52, 57, 60, 64, 67, 64, 60, 57], [52, 57, 60]),      # Am7
        (46, [53, 58, 62, 65, 69, 65, 62, 58], [50, 58, 62]),      # Bbmaj7
        (48, [55, 60, 65, 64, 60, 55, 60, 64], [55, 60, 64]),      # Csus4 -> C
    ]
    bar_s = 3.6
    step_s = bar_s / 8.0
    rng = np.random.default_rng(42)

    cur_t = 0.25
    bar_idx = 0
    while cur_t < dur_sec - 1.5:
        bass, arp, pad = chords[bar_idx % len(chords)]
        # Skip adding new strikes directly inside climax silence drop
        add_pad_chord(cur_t, pad, bar_s, gain=0.075)
        add_piano_note(cur_t, bass, vel=0.58, ring_s=5.2, pan=-0.22)
        for k, m in enumerate(arp):
            nt = cur_t + k * step_s + float(rng.uniform(-0.012, 0.012))
            if drop_start - 0.08 <= nt <= drop_end + 0.02:
                continue
            vel = 0.42 + (0.14 if k in (0, 4) else 0.0) + float(rng.uniform(-0.04, 0.04))
            pan = -0.35 + 0.70 * (k / 7.0)
            add_piano_note(nt, m, vel=vel, ring_s=3.8, pan=pan)
        cur_t += bar_s
        bar_idx += 1

    # Soft warm bloom resolve chord right at finale
    resolve_t = max(drop_end + 0.05, dur_sec - 4.2)
    add_piano_note(resolve_t, 53, vel=0.62, ring_s=5.0, pan=-0.15)
    add_piano_note(resolve_t + 0.08, 60, vel=0.54, ring_s=5.0, pan=0.0)
    add_piano_note(resolve_t + 0.16, 64, vel=0.52, ring_s=5.0, pan=0.15)
    add_piano_note(resolve_t + 0.24, 69, vel=0.50, ring_s=5.0, pan=0.25)

    # Gentle low-pass + airy stereo reverb tail via tapped comb delays
    sos_lp = butter(2, 2600, btype="lowpass", fs=SR, output="sos")
    left = sosfilt(sos_lp, left)
    right = sosfilt(sos_lp, right)
    # Lush subtle hall reflections
    for delay_ms, fb in [(113, 0.28), (197, 0.22), (311, 0.16), (463, 0.10)]:
        d = int(SR * delay_ms / 1000.0)
        left_d = np.zeros(n, dtype=np.float32)
        right_d = np.zeros(n, dtype=np.float32)
        left_d[d:] = right[: n - d] * fb
        right_d[d:] = left[: n - d] * fb
        left += left_d
        right += right_d

    # Soft continuous rain bed (gentle pink-ish filtered hiss, NO harsh highs)
    rain_raw_l = rng.standard_normal(n).astype(np.float32)
    rain_raw_r = rng.standard_normal(n).astype(np.float32)
    sos_rain = butter(3, [260, 3200], btype="bandpass", fs=SR, output="sos")
    rain_l = sosfilt(sos_rain, rain_raw_l) * 0.045
    rain_r = sosfilt(sos_rain, rain_raw_r) * 0.045
    # Slight rain swell during heavy storm/airport sections (40-130s)
    rain_env = np.where((t_all >= 38.0) & (t_all <= dur_sec - 2.0), 1.35, 0.72).astype(np.float32)
    left += rain_l * rain_env
    right += rain_r * rain_env

    # Normalize music stem gently before applying dynamic VO ducking envelope
    peak = max(float(np.abs(left).max()), float(np.abs(right).max()), 1e-6)
    left = left / peak * 0.65
    right = right / peak * 0.65

    # Build smooth voice-activity ducking envelope:
    # • Speaking: 0.18 (-15 dB relative to bed, ~ -20 dB below VO)
    # • Emotional pause: swells smoothly up to 0.52
    # • Hard silence drop [drop_start, drop_end]: fades down cleanly to 0.0!
    env = np.full(n, 0.48, dtype=np.float32)
    for seg in segments:
        s0 = max(0, int((seg["start"] - 0.12) * SR))
        s1 = min(n, int((seg["end"] + 0.18) * SR))
        env[s0:s1] = 0.22
    # Gentle smoothstep filter over ~0.35s window
    win = int(0.35 * SR)
    kernel = np.hanning(win).astype(np.float32)
    kernel /= kernel.sum()
    # Downsample for fast convolution then upsample linearly
    ds = 240
    env_ds = env[::ds]
    k_ds = np.hanning(max(5, win // ds)).astype(np.float32)
    k_ds /= k_ds.sum()
    env_sm = np.convolve(env_ds, k_ds, mode="same")
    env_full = np.interp(np.arange(n), np.arange(len(env_sm)) * ds, env_sm).astype(np.float32)

    # Global fade-in (0.8s) and warm finale fade-out (2.2s)
    fi = int(0.8 * SR)
    env_full[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)
    fo = int(2.2 * SR)
    env_full[-fo:] *= np.linspace(1.0, 0.0, fo, dtype=np.float32)

    # Hard silence drop right before final climax line ("My turn to catch you if you trip.")
    ds0 = max(0, int((drop_start - 0.10) * SR))
    ds1 = max(ds0 + 1, int((drop_start + 0.04) * SR))
    de0 = min(n, int((drop_end - 0.04) * SR))
    de1 = min(n, int((drop_end + 0.12) * SR))
    env_full[ds0:ds1] *= np.linspace(1.0, 0.0, ds1 - ds0, dtype=np.float32)
    env_full[ds1:de0] = 0.0
    if de1 > de0:
        env_full[de0:de1] *= np.linspace(0.0, 1.0, de1 - de0, dtype=np.float32)

    stereo = np.stack([left * env_full, right * env_full], axis=1)
    write_wav(out_wav, stereo, SR)


def main() -> None:
    print("=== Phase 1: Three Steps Behind (Full Continuous Movie) ===")
    p1 = trim_edges(decode_mono(SRC_DIR / "p1_vo_master.wav"), SR, thr=0.008, pad_ms=60)
    p2 = trim_edges(decode_mono(SRC_DIR / "p2_vo_master.wav"), SR, thr=0.008, pad_ms=60)
    sis_raw = trim_edges(decode_mono(SRC_DIR / "p1_sister_raw.wav"), SR, thr=0.008, pad_ms=50)
    # Match Sister loudness cleanly to P1 RMS (slightly softer intimate whisper: 0.86x)
    p1_rms = float(np.sqrt(np.mean(p1 * p1) + 1e-12))
    sis = match_rms(sis_raw, p1_rms * 0.88)

    p1 = fade_edges(p1, SR, 18)
    sis = fade_edges(sis, SR, 18)
    p2 = fade_edges(p2, SR, 18)

    # Assemble pre-drop stitched VO:
    # lead(0.15s) + p1 + 0.28s + sister + 0.65s breath pause + p2 + 1.1s tail
    lead = np.zeros(int(0.15 * SR), dtype=np.float32)
    gap_sis = np.zeros(int(0.28 * SR), dtype=np.float32)
    gap_bridge = np.zeros(int(0.65 * SR), dtype=np.float32)
    tail = np.zeros(int(1.20 * SR), dtype=np.float32)

    pre_drop = np.concatenate([lead, p1, gap_sis, sis, gap_bridge, p2, tail])
    print(f"Pre-drop stitched: {len(pre_drop)/SR:.2f}s (p1={len(p1)/SR:.2f}s, sis={len(sis)/SR:.2f}s, bridge=0.65s, p2={len(p2)/SR:.2f}s)")

    # Transcribe pre-drop audio with Whisper to find exact climax line start
    print("Running faster-whisper alignment (pass 1)...")
    words = transcribe_words(pre_drop)
    climax_hit = find_phrase_time(words, "my turn to catch", after=len(pre_drop) / SR - 12.0)
    if climax_hit is None:
        climax_hit = find_phrase_time(words, "my turn", after=len(pre_drop) / SR - 15.0)
    if climax_hit is None:
        raise RuntimeError("Could not locate 'My turn to catch' for 0.55s climax silence drop!")
    drop_cut = max(0.0, climax_hit[0] - 0.04)
    drop_dur = 0.55
    print(f"Inserting 0.55s climax silence drop at t={drop_cut:.3f}s (before 'My turn to catch...')")

    cut_idx = int(drop_cut * SR)
    full_vo = np.concatenate([
        fade_edges(pre_drop[:cut_idx], SR, 12),
        np.zeros(int(drop_dur * SR), dtype=np.float32),
        fade_edges(pre_drop[cut_idx:], SR, 12),
    ])
    # Shift word timings past drop_cut by +0.55s
    shifted_words = [
        (w, s + drop_dur if s >= drop_cut - 0.01 else s, e + drop_dur if e >= drop_cut - 0.01 else e)
        for w, s, e in words
    ]

    # Save vo_full.wav and vo_full.mp3
    vo_wav = AUDIO_DIR / "vo_full.wav"
    vo_mp3 = AUDIO_DIR / "vo_full.mp3"
    write_wav(vo_wav, full_vo, SR)
    subprocess.check_call([
        "ffmpeg", "-loglevel", "error", "-y", "-i", str(vo_wav),
        "-codec:a", "libmp3lame", "-b:a", "192k", "-ar", "48000", str(vo_mp3)
    ])
    total_dur = len(full_vo) / SR
    print(f"VO FULL OK: {vo_mp3} ({total_dur:.2f}s, {len(shifted_words)} words)")

    # Align canonical segments + build speech spans
    segments = align_segments(shifted_words)
    speech_spans = build_speech_spans(segments, gap_split=0.14)

    # Save dialogue_speakers.json
    dialogue_speakers = {
        "title": "Three Steps Behind",
        "durationSec": round(total_dur, 3),
        "pauses": {
            "part1_to_part2_breath_sec": 0.65,
            "climax_silence_drop_start_sec": round(drop_cut, 3),
            "climax_silence_drop_end_sec": round(drop_cut + drop_dur, 3),
            "climax_silence_drop_sec": drop_dur,
        },
        "lines": [
            {
                "index": i,
                "speaker": s["speaker"],
                "restExpr": s["restExpr"],
                "dodge_prop": s["dodge_prop"],
                "start": s["start"],
                "end": s["end"],
                "text": s["text"],
            }
            for i, s in enumerate(segments)
        ],
        "speech_spans": speech_spans,
    }
    (EP_DIR / "dialogue_speakers.json").write_text(json.dumps(dialogue_speakers, indent=2), encoding="utf-8")

    # Save vo_timing.json (compatible with pipeline/captions_yellow.py AND StoryDirector exporter)
    vo_timing_path = EP_DIR / "vo_timing.json"
    vo_timing_path.write_text(json.dumps(segments, indent=2), encoding="utf-8")

    # Synthesize rain splash + export 5 subtle foley SFX cues synced to exact word timestamps
    splash_wav = SFX_DIR / "bus_stop_rain_splash.wav"
    synth_rain_splash(splash_wav)

    def cue_time(phrase: str, fallback: float, after: float = 0.0) -> float:
        hit = find_phrase_time(shifted_words, phrase, after=after)
        return round(hit[0], 3) if hit else round(fallback, 3)

    t_flash = cue_time("photo booths", 19.0) + 0.55
    t_splash = cue_time("footsteps splashed", 50.0)
    t_rustle = cue_time("tore open", 66.0)
    t_knock1 = cue_time("tapped the glass", 120.0) + 0.25
    t_knock2 = round(t_knock1 + 0.24, 3)
    t_door = cue_time("automatic doors", 128.0)

    sfx_cues = [
        {"id": "photo_booth_flash_click", "file": "audio/sfx/photo_flash_click.ogg", "time": t_flash, "volume": 0.24, "note": "Photo booth flash strobe click"},
        {"id": "bus_stop_rain_splash", "file": "audio/sfx/bus_stop_rain_splash.wav", "time": t_splash, "volume": 0.26, "note": "Sister footsteps splashing at bus stop"},
        {"id": "envelope_paper_rustle", "file": "audio/sfx/envelope_rustle.ogg", "time": t_rustle, "volume": 0.28, "note": "Tearing open Maya's soaked envelope"},
        {"id": "airport_glass_knock_1", "file": "audio/sfx/glass_knock.ogg", "time": t_knock1, "volume": 0.30, "note": "First knock on airport terminal glass"},
        {"id": "airport_glass_knock_2", "file": "audio/sfx/glass_knock.ogg", "time": t_knock2, "volume": 0.28, "note": "Second knock on airport terminal glass"},
        {"id": "airport_door_whoosh", "file": "audio/sfx/airport_door_whoosh.ogg", "time": t_door, "volume": 0.25, "note": "Airport automatic sliding glass doors opening"},
    ]
    (EP_DIR / "sfx_cues.json").write_text(json.dumps({"cues": sfx_cues}, indent=2), encoding="utf-8")

    # Synthesize slow intimate arpeggiated solo indie piano + warm ambient pad + soft rain bed
    bgm_wav = AUDIO_DIR / "bgm_piano_rain.wav"
    print("Synthesizing emotional solo indie piano + warm pad + rain bed...")
    synth_indie_piano_rain_bgm(bgm_wav, total_dur + 1.5, segments, drop_cut, drop_cut + drop_dur)

    # Generate captions.ass using pipeline/captions_yellow.py
    keywords = "Maya,yellow,umbrella,rain,burnt,toast,warm,photo,eight,trip,catch,crying,envelope,14,10,18,freezing,dry,blushing,laughed,412,6,9:05,8:24,8:58,soaked,glass,earbuds,turn"
    ass_path = EP_DIR / "captions.ass"
    subprocess.check_call([
        sys.executable,
        str(VAULT_DIR / "pipeline" / "captions_yellow.py"),
        str(vo_timing_path),
        str(ass_path),
        "--keywords", keywords,
    ])

    print(f"\n=== PHASE 1 COMPLETE ===")
    print(f"Duration: {total_dur:.2f}s | Segments: {len(segments)} | Speech spans: {len(speech_spans)}")
    for s in segments:
        print(f"  [{s['start']:6.2f} -> {s['end']:6.2f}] {s['speaker']:12s} dodge={str(s['dodge_prop']):5s} | {s['text'][:65]}")
    print("SFX cues:")
    for c in sfx_cues:
        print(f"  @{c['time']:6.2f}s {c['id']} (vol {c['volume']})")


if __name__ == "__main__":
    main()
