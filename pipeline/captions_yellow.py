"""story_phrase_yellow ASS caption generator for vertical 9:16 Roblox story Shorts.

Locks captions at y = 66.6% of frame height (clear of Reels/Shorts bottom UI).
When --dodge-prop is passed (or a cue has "dodge_prop": true), moves caption UP to y = 28%.

Usage:
  py -3.14 pipeline/captions_yellow.py episodes/demo/vo_timing.json episodes/demo/captions.ass
     [--width 1080] [--height 1920] [--keywords "yellow umbrella,burnt toast"] [--dodge-prop]
"""
import argparse, json, re


def fmt_ts(t: float) -> str:
    t = max(0.0, t)
    h = int(t // 3600)
    m = int((t % 3600) // 60)
    s = t % 60.0
    return f"{h}:{m:02d}:{s:05.2f}"


def highlight_phrase(text: str, keywords) -> str:
    out = text
    for kw in sorted([k.strip() for k in keywords if k.strip()], key=len, reverse=True):
        pat = re.compile(re.escape(kw), re.I)
        out = pat.sub(lambda m: f"{{\\c&H0038D8FF&}}{m.group(0)}{{\\c&H00F2F0EC&}}", out)
    return out


def build_ass(timing, width: int = 1080, height: int = 1920, keywords=(), default_dodge: bool = False) -> str:
    k = min(width, height) / 1080.0
    font_size = int(60 * k)
    margin_lr = int(84 * k)
    # Exact vertical anchors: y=66.6% (Alignment=2 bottom-center baseline) or dodge UP to y=28% (Alignment=8 top-center)
    y_main = int(round(height * 0.666))
    y_dodge = int(round(height * 0.280))
    margin_v_main = max(0, height - y_main)
    margin_v_dodge = max(0, y_dodge)

    header = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {width}
PlayResY: {height}
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: StoryMain,Segoe UI,{font_size},&H00F2F0EC,&H0038D8FF,&H000E0C10,&H80000000,-1,0,0,0,100,100,0.6,0,1,4.8,2.0,2,{margin_lr},{margin_lr},{margin_v_main},1
Style: StoryDodge,Segoe UI,{font_size},&H00F2F0EC,&H0038D8FF,&H000E0C10,&H80000000,-1,0,0,0,100,100,0.6,0,1,4.8,2.0,8,{margin_lr},{margin_lr},{margin_v_dodge},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    events = []
    for ln in timing:
        ws = ln.get("words") or []
        dodge = bool(ln.get("dodge_prop", default_dodge))
        style = "StoryDodge" if dodge else "StoryMain"
        if not ws:
            txt = highlight_phrase(ln["text"], keywords)
            events.append(f"Dialogue: 0,{fmt_ts(ln['start'])},{fmt_ts(ln['end'])},{style},,0,0,0,,{{\\fad(70,110)}}{txt}")
            continue
        # Group into crisp 3-5 word reading phrases
        i = 0
        while i < len(ws):
            n = min(4, len(ws) - i)
            if len(ws) - i == 5:
                n = 3
            chunk = ws[i:i + n]
            for j, (w, _, _) in enumerate(chunk[:-1]):
                if re.search(r"[.,!?]$", w):
                    chunk = chunk[:j + 1]
                    break
            t0 = chunk[0][1]
            t1 = max(t0 + 0.35, chunk[-1][2] + 0.08)
            phrase = " ".join(w for w, _, _ in chunk)
            phrase = highlight_phrase(phrase, keywords)
            events.append(f"Dialogue: 0,{fmt_ts(t0)},{fmt_ts(t1)},{style},,0,0,0,,{{\\fad(60,90)}}{phrase}")
            i += len(chunk)

    return header + "\n".join(events) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("timing_json")
    ap.add_argument("out_ass")
    ap.add_argument("--width", type=int, default=1080)
    ap.add_argument("--height", type=int, default=1920)
    ap.add_argument("--keywords", default="", help="Comma-separated yellow highlight phrases")
    ap.add_argument("--dodge-prop", action="store_true", help="Shift captions UP to y=28%%")
    a = ap.parse_args()

    timing = json.load(open(a.timing_json, encoding="utf-8"))
    kws = [k.strip() for k in a.keywords.split(",") if k.strip()]
    ass = build_ass(timing, a.width, a.height, kws, a.dodge_prop)
    open(a.out_ass, "w", encoding="utf-8").write(ass)
    print(f"ASS OK: {a.out_ass} ({a.width}x{a.height}, y={'28.0%' if a.dodge_prop else '66.6%'}, {len(ass.splitlines())-12} cues)")


if __name__ == "__main__":
    main()
