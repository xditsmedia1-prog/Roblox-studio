"""Grade 1-2 readability & 240 -> 115 WPM pacing auditor for roblox-story-cinema scripts.

Usage:
    py -3.14 pipeline/script_pacing.py episodes/demo/script.md [--target-sec 50] [--json]
"""
import argparse, json, re, sys


def count_syllables(word: str) -> int:
    w = re.sub(r"[^a-z]", "", word.lower())
    if not w:
        return 0
    if len(w) <= 3:
        return 1
    w = re.sub(r"(?:[^laeiouy]es|ed|[^laeiouy]e)$", "", w)
    w = re.sub(r"^y", "", w)
    groups = re.findall(r"[aeiouy]{1,2}", w)
    return max(1, len(groups))


def parse_narration(path: str):
    text = open(path, encoding="utf-8").read()
    m = re.search(r"##\s*Narration(.*?)(\n##\s|\Z)", text, re.S | re.I)
    block = m.group(1) if m else text
    raw = [re.sub(r"^\s*\d+\.\s*", "", l).strip() for l in block.splitlines() if re.match(r"^\s*\d+\.\s+\S", l)]
    marked = []
    clean = []
    for l in raw:
        ws = l.split()
        marked.append({j for j, w in enumerate(ws) if w.strip(".,!?\"'").startswith("*")})
        clean.append(l.replace("*", ""))
    return clean, marked


def analyze(lines, target_sec: float = 50.0):
    words = [w for ln in lines for w in re.findall(r"[A-Za-z0-9']+", ln)]
    n_words = len(words)
    n_lines = max(1, len(lines))
    n_sent = max(1, sum(max(1, len(re.findall(r"[.!?]+", ln))) for ln in lines))
    sylls = sum(count_syllables(w) for w in words)

    avg_wps = n_words / n_sent
    avg_spw = sylls / max(1, n_words)
    fk_grade = 0.39 * avg_wps + 11.8 * avg_spw - 15.59

    # Recommended WPM ramp across line positions: 240 WPM hook -> 115 WPM climax
    line_stats = []
    total_est = 0.0
    for i, ln in enumerate(lines):
        lw = len(re.findall(r"[A-Za-z0-9']+", ln))
        u = i / max(1, n_lines - 1)
        # Smooth ease down into climax (final 20% slows sharpest, last echo breathes)
        rec_wpm = round(240.0 - 125.0 * (u ** 1.35), 1)
        est_dur = round((lw / max(1.0, rec_wpm)) * 60.0 + 0.30, 2)
        total_est += est_dur
        hard_words = [w for w in re.findall(r"[A-Za-z]+", ln) if count_syllables(w) >= 3]
        line_stats.append({
            "line": i + 1,
            "words": lw,
            "recommended_wpm": rec_wpm,
            "est_sec": est_dur,
            "hard_words": hard_words,
            "text": ln,
        })

    warnings = []
    if fk_grade > 2.9:
        warnings.append(f"FK Grade {fk_grade:.2f} is above Grade 1-2 target — shorten sentences or swap multi-syllable words.")
    for ls in line_stats:
        if ls["words"] > 14:
            warnings.append(f"Line {ls['line']} has {ls['words']} words (aim <= 12 for punchy Shorts pacing).")
    return {
        "lines": len(lines),
        "words": n_words,
        "sentences": n_sent,
        "syllables": sylls,
        "avg_words_per_sentence": round(avg_wps, 2),
        "fk_grade": round(fk_grade, 2),
        "target_sec": target_sec,
        "est_total_sec_ramped": round(total_est, 2),
        "wpm_arc": "240 -> 115 WPM",
        "warnings": warnings,
        "line_stats": line_stats,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("script", help="Path to script.md")
    ap.add_argument("--target-sec", type=float, default=50.0)
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()

    lines, _ = parse_narration(a.script)
    if not lines:
        sys.exit("No numbered narration lines found under ## Narration.")
    res = analyze(lines, a.target_sec)
    if a.json:
        print(json.dumps(res, indent=2))
        return

    print(f"Script: {a.script}")
    print(f"  Lines: {res['lines']} | Words: {res['words']} | Avg words/sent: {res['avg_words_per_sentence']}")
    print(f"  Flesch-Kincaid Grade: {res['fk_grade']:.2f} (target Grade 1-2)")
    print(f"  Ramped duration (240 -> 115 WPM): {res['est_total_sec_ramped']:.2f}s (target {res['target_sec']:.0f}s)")
    print("-" * 72)
    for ls in res["line_stats"]:
        hw = f"  [3+ syl: {', '.join(ls['hard_words'])}]" if ls["hard_words"] else ""
        print(f"  {ls['line']:2d} | {ls['words']:2d}w | {ls['recommended_wpm']:5.1f} WPM | {ls['est_sec']:4.2f}s | {ls['text']}{hw}")
    if res["warnings"]:
        print("\nWARNINGS:")
        for w in res["warnings"]:
            print(f"  - {w}")
    else:
        print("\nPASS: Grade 1-2 readability and punchy pacing OK.")


if __name__ == "__main__":
    main()
