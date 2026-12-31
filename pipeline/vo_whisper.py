"""0-Credit Voiceover + faster-whisper Word Timing + Climax Silence Drop Generator.

Supports:
  --engine edge     (default, 0-credit edge_tts, works out-of-the-box on Windows)
  --engine kokoro   (local CPU Kokoro-82M when kokoro-onnx + soundfile are installed)
  --audio FILE      (skip TTS; align an existing WAV/MP3 voiceover file)

Outputs into --out:
  vo.wav / vo.mp3
  vo_timing.json    [{text, start, end, words: [[word, start, end], ...]}, ...]
  CineCaps.lua      2-3 word caption chunks ModuleScript for Roblox Studio

Usage:
  py -3.14 pipeline/vo_whisper.py episodes/demo/script.md --out episodes/demo --names Leo,Maya --silence "rain:0.6"
"""
import argparse, asyncio, difflib, json, os, re, subprocess, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from script_pacing import parse_narration

STOP = {
    "the", "a", "an", "and", "of", "to", "in", "on", "at", "is", "was", "his", "her", "their", "they", "he", "she",
    "it", "for", "with", "but", "then", "every", "this", "that", "into", "onto", "had", "has", "be", "can't", "them",
    "everyone", "everybody", "above", "below", "shows", "about", "there", "where", "would", "could", "should", "before",
    "after", "never", "always", "other", "while", "because", "through", "people", "until"
}


def norm_word(w: str) -> str:
    return re.sub(r"[^a-z0-9']", "", w.lower())


def load_audio_ffmpeg(path: str, sr: int = 24000) -> np.ndarray:
    cmd = ["ffmpeg", "-loglevel", "error", "-i", path, "-f", "f32le", "-acodec", "pcm_f32le", "-ac", "1", "-ar", str(sr), "pipe:1"]
    raw = subprocess.check_output(cmd)
    return np.frombuffer(raw, dtype=np.float32).copy()


def write_wav_pcm16(path: str, audio: np.ndarray, sr: int = 24000):
    import wave
    pcm = np.clip(audio * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def trim_silence(x: np.ndarray, sr: int, thr: float = 0.012, pad: float = 0.04) -> np.ndarray:
    idx = np.where(np.abs(x) > thr)[0]
    if len(idx) == 0:
        return x
    a = max(0, int(idx[0] - pad * sr))
    b = min(len(x), int(idx[-1] + pad * sr))
    return x[a:b]


def align_line(words, start: float, end: float, heard):
    n = len(words)
    lens = [max(1, len(norm_word(w))) for w in words]
    tot = sum(lens)
    t = start
    prop = []
    for L in lens:
        d = (end - start) * L / tot
        prop.append([t, t + d])
        t += d
    if not heard:
        return prop
    sm = difflib.SequenceMatcher(a=[norm_word(w) for w in words], b=[norm_word(h[0]) for h in heard], autojunk=False)
    times = [None] * n
    for blk in sm.get_matching_blocks():
        for k in range(blk.size):
            h = heard[blk.b + k]
            times[blk.a + k] = [h[1], h[2]]
    i = 0
    while i < n:
        if times[i] is not None:
            i += 1
            continue
        j = i
        while j < n and times[j] is None:
            j += 1
        a = times[i - 1][1] if i > 0 else start
        b = times[j][0] if j < n else end
        seg = lens[i:j]
        s = sum(seg)
        tt = a
        for k, L in enumerate(seg):
            d = max(0.0, b - a) * L / s
            times[i + k] = [tt, tt + d]
            tt += d
        i = j
    return times


async def synth_edge_line(text: str, voice: str, rate_str: str, out_mp3: str):
    import edge_tts
    comm = edge_tts.Communicate(text, voice, rate=rate_str)
    await comm.save(out_mp3)


def apply_silence_drops(audio: np.ndarray, sr: int, timing, drops):
    """Insert silence right BEFORE each matching word/phrase timestamp and shift downstream times."""
    if not drops:
        return audio, timing
    events = []
    for key, dur in drops:
        kl = key.lower().strip()
        for ln in timing:
            for w, ws, _ in ln["words"]:
                if norm_word(w) == norm_word(kl):
                    events.append((ws, float(dur)))
                    break
            else:
                continue
            break
    if not events:
        return audio, timing
    events.sort(key=lambda x: x[0])

    # Splice audio & build shift function
    parts = []
    cursor = 0
    shift_acc = 0.0
    shifts = []
    for t_cut, dur in events:
        idx = max(cursor, min(len(audio), int(t_cut * sr)))
        parts.append(audio[cursor:idx])
        parts.append(np.zeros(int(dur * sr), dtype=np.float32))
        cursor = idx
        shifts.append((t_cut, dur))
        shift_acc += dur
    parts.append(audio[cursor:])
    new_audio = np.concatenate(parts)

    def map_t(val: float) -> float:
        off = 0.0
        for tc, d in shifts:
            if val >= tc - 1e-4:
                off += d
        return round(val + off, 2)

    new_timing = []
    for ln in timing:
        new_timing.append({
            "text": ln["text"],
            "start": map_t(ln["start"]),
            "end": map_t(ln["end"]),
            "words": [[w, map_t(ws), map_t(we)] for w, ws, we in ln["words"]],
        })
    return new_audio, new_timing


def caption_chunks(timing, names=(), marked=None):
    names_l = {n.lower() for n in names}
    use_marks = bool(marked) and any(marked)
    caps = []
    for li, ln in enumerate(timing):
        ws, i = ln["words"], 0
        while i < len(ws):
            n = min(3, len(ws) - i)
            if len(ws) - i == 4:
                n = 2
            chunk = ws[i:i + n]
            for k, w in enumerate(chunk[:-1]):
                if re.search(r"[.,!?]$", w[0]):
                    chunk = chunk[:k + 1]
                    break
            out = []
            for k, (w, _, _) in enumerate(chunk):
                bare = re.sub(r"[^\w'\-]", "", w)
                if use_marks and li < len(marked):
                    key = (i + k) in marked[li] or bare.lower() in names_l
                else:
                    key = bare.lower() not in STOP and (len(bare) >= 6 or bare.lower() in names_l or bare.isdigit())
                out.append(bare.upper() if key else bare.lower())
            caps.append((round(chunk[0][1], 2), " ".join(out)))
            i += len(chunk)
    return caps


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("script", nargs="?", help="Path to script.md")
    ap.add_argument("--out", default=".")
    ap.add_argument("--engine", choices=["edge", "kokoro"], default="edge")
    ap.add_argument("--voice", default="en-US-AndrewNeural", help="edge voice or kokoro voice")
    ap.add_argument("--rate", default="+4%", help="edge TTS rate adjustment")
    ap.add_argument("--speed", type=float, default=1.12, help="kokoro speed")
    ap.add_argument("--gap", type=float, default=0.30, help="pause between lines (s)")
    ap.add_argument("--audio", default="", help="Use existing WAV/MP3 instead of TTS")
    ap.add_argument("--names", default="")
    ap.add_argument("--silence", action="append", default=[], help="Climax silence drop 'word:seconds'")
    ap.add_argument("--whisper", default="base.en")
    a = ap.parse_args()

    os.makedirs(a.out, exist_ok=True)
    sr = 24000
    lines, marked = parse_narration(a.script) if a.script else ([], [])

    if a.audio:
        audio = load_audio_ffmpeg(a.audio, sr)
        spans = [(0.0, len(audio) / sr)]
    else:
        if not lines:
            sys.exit("No numbered narration lines found under ## Narration.")
        chunks, spans, t = [], [], 0.0
        if a.engine == "edge":
            tmp_mp3 = os.path.join(a.out, "_tmp_line.mp3")
            for i, ln in enumerate(lines):
                asyncio.run(synth_edge_line(ln, a.voice, a.rate, tmp_mp3))
                x = trim_silence(load_audio_ffmpeg(tmp_mp3, sr), sr)
                spans.append((t, t + len(x) / sr))
                chunks.append(x)
                t += len(x) / sr
                gap = a.gap + (0.12 if ln.rstrip().endswith((".", "!", "?")) else 0.0)
                if i < len(lines) - 1:
                    chunks.append(np.zeros(int(gap * sr), dtype=np.float32))
                    t += gap
            if os.path.exists(tmp_mp3):
                os.remove(tmp_mp3)
        else:
            from kokoro_onnx import Kokoro
            kdir = os.path.expanduser("~/.cache/kokoro")
            k = Kokoro(os.path.join(kdir, "kokoro-v1.0.onnx"), os.path.join(kdir, "voices-v1.0.bin"))
            for i, ln in enumerate(lines):
                x, sr = k.create(ln, voice=a.voice, speed=a.speed, lang="en-us")
                x = trim_silence(np.asarray(x, dtype=np.float32), sr)
                spans.append((t, t + len(x) / sr))
                chunks.append(x)
                t += len(x) / sr
                gap = a.gap + (0.12 if ln.rstrip().endswith((".", "!", "?")) else 0.0)
                if i < len(lines) - 1:
                    chunks.append(np.zeros(int(gap * sr), dtype=np.float32))
                    t += gap
        audio = np.concatenate(chunks)
        audio = audio / max(1e-6, float(np.abs(audio).max())) * 0.89

    # Align with faster-whisper using a 16 kHz numpy float32 array (avoids PyAV decode crash!)
    heard = []
    try:
        from faster_whisper import WhisperModel
        wm = WhisperModel(a.whisper, device="cpu", compute_type="int8")
        n16 = int(len(audio) * 16000 / sr)
        a16 = np.interp(np.linspace(0, len(audio) - 1, n16), np.arange(len(audio)), audio).astype(np.float32)
        segs, _ = wm.transcribe(a16, word_timestamps=True, language="en")
        heard = [(w.word.strip(), float(w.start), float(w.end)) for s in segs for w in (s.words or [])]
    except Exception as e:
        print(f"Whisper alignment fallback ({e.__class__.__name__}: {e})")

    if a.audio and not lines:
        # Build single-line timing directly from Whisper words
        timing = [{
            "text": " ".join(h[0] for h in heard),
            "start": round(heard[0][1], 2) if heard else 0.0,
            "end": round(heard[-1][2], 2) if heard else round(len(audio) / sr, 2),
            "words": [[h[0], round(h[1], 2), round(h[2], 2)] for h in heard],
        }]
    else:
        timing = []
        for ln, (s, e) in zip(lines, spans):
            inline = [h for h in heard if s - 0.06 <= (h[1] + h[2]) / 2 <= e + 0.06]
            ws = ln.split()
            tw = align_line(ws, s, e, inline)
            timing.append({
                "text": ln,
                "start": round(s, 2),
                "end": round(e, 2),
                "words": [[w, round(x[0], 2), round(x[1], 2)] for w, x in zip(ws, tw)],
            })

    # Apply climax silence drops
    drops = []
    for spec in a.silence:
        if ":" in spec:
            w, sec = spec.split(":", 1)
            drops.append((w, float(sec)))
    audio, timing = apply_silence_drops(audio, sr, timing, drops)

    wav = os.path.join(a.out, "vo.wav")
    write_wav_pcm16(wav, audio, sr)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-b:a", "192k", os.path.join(a.out, "vo.mp3")], check=True)

    json.dump(timing, open(os.path.join(a.out, "vo_timing.json"), "w", encoding="utf-8"), indent=2)
    names = [n.strip() for n in a.names.split(",") if n.strip()]
    caps = caption_chunks(timing, names, marked)
    lua = "return {\n" + ",\n".join(f'\t{{{t}, "{s}"}}' for t, s in caps) + ",\n}\n"
    open(os.path.join(a.out, "CineCaps.lua"), "w", encoding="utf-8").write(lua)
    print(f"VO OK: {wav} ({len(audio)/sr:.2f}s), {len(caps)} caption chunks, {len(drops)} silence drop(s)")


if __name__ == "__main__":
    main()
