"""Windows-native finalizer for Roblox Studio OBS / preview takes (replaces bash make_preview.sh).

Performs:
  1) blackdetect countdown slate trimming per take ("path.mkv:startAt")
  2) Centre 9:16 crop -> 1080x1920 (default 60 fps)
  3) Concatenates takes cleanly
  4) Mixes VO + optional music (auto fade-out) + optional SFX ("file@seconds@vol")
  5) Runs 2-pass FFmpeg loudnorm targeting -14.0 LUFS / <= -1.5 dBTP
  6) Burns in relative ASS captions (avoids Windows drive-colon libass bug!)
  7) Optionally builds a timestamped contact sheet (_sheet.jpg)

Usage:
  py -3.14 pipeline/finish_master.py --out episodes/demo/final.mp4 --vo episodes/demo/vo.mp3
     --takes "obs_take.mkv:0" [--captions episodes/demo/captions.ass] [--music bg.mp3]
     [--sfx "slide.wav@15.0@0.8"] [--fps 60] [--sheet]
"""
import argparse, json, os, re, shutil, subprocess, tempfile


def ffprobe_dur(path: str) -> float:
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path], text=True
    ).strip()
    return float(out)


def detect_black_end(path: str) -> float:
    p = subprocess.run(
        ["ffmpeg", "-i", path, "-vf", "blackdetect=d=0.2:pix_th=0.05", "-an", "-f", "null", "-"],
        capture_output=True, text=True
    )
    m = re.search(r"black_end:([0-9.]+)", p.stderr)
    return float(m.group(1)) if m else 0.0


def measure_loudnorm(path: str, target_i: float = -14.0, target_tp: float = -1.8, target_lra: float = 9.0):
    p = subprocess.run(
        ["ffmpeg", "-y", "-i", path, "-af",
         f"loudnorm=I={target_i}:TP={target_tp}:LRA={target_lra}:print_format=json",
         "-f", "null", "-"],
        capture_output=True, text=True, check=True
    )
    m = re.search(r'\{[\s\S]*?"input_i"[\s\S]*?\}', p.stderr)
    return json.loads(m.group(0))


def build_contact_sheet(video_path: str, out_jpg: str, tiles: int = 10):
    from PIL import Image, ImageDraw
    dur = ffprobe_dur(video_path)
    tw, th = 270, 480
    cols = 5
    rows = (tiles + cols - 1) // cols
    sheet = Image.new("RGB", (tw * cols, th * rows), (10, 12, 18))
    for i in range(tiles):
        ts = max(0.05, (dur - 0.15) * (i + 0.5) / tiles)
        raw = subprocess.check_output([
            "ffmpeg", "-loglevel", "error", "-ss", f"{ts:.2f}", "-i", video_path,
            "-frames:v", "1", "-vf", f"scale={tw}:{th}", "-f", "rawvideo", "-pix_fmt", "rgb24", "pipe:1"
        ])
        im = Image.frombytes("RGB", (tw, th), raw)
        dr = ImageDraw.Draw(im)
        dr.rectangle([6, 6, 74, 28], fill=(0, 0, 0))
        dr.text((12, 11), f"{ts:4.1f}s", fill=(255, 216, 56))
        sheet.paste(im, ((i % cols) * tw, (i // cols) * th))
    sheet.save(out_jpg, quality=92)
    print(f"SHEET OK: {out_jpg}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--vo", required=True)
    ap.add_argument("--takes", nargs="+", required=True, help="Pairs 'video_path:startAtSec'")
    ap.add_argument("--music", default="")
    ap.add_argument("--music-vol", type=float, default=0.20)
    ap.add_argument("--sfx", action="append", default=[], help="file@seconds@volume")
    ap.add_argument("--captions", default="")
    ap.add_argument("--fps", type=int, default=60)
    ap.add_argument("--crf", type=int, default=17)
    ap.add_argument("--sheet", action="store_true")
    a = ap.parse_args()

    out_abs = os.path.abspath(a.out)
    vo_abs = os.path.abspath(a.vo)
    vo_len = ffprobe_dur(vo_abs)
    tmp = tempfile.mkdtemp(prefix="rblx_finish_")
    try:
        # 1) Trim & crop each take to centre 9:16 1080x1920
        parsed_takes = []
        for t in a.takes:
            path, s = t.rsplit(":", 1)
            parsed_takes.append((os.path.abspath(path), float(s)))
        list_txt = os.path.join(tmp, "concat.txt")
        with open(list_txt, "w", encoding="utf-8") as fh:
            for idx, (path, start_at) in enumerate(parsed_takes):
                nxt = parsed_takes[idx + 1][1] if idx + 1 < len(parsed_takes) else vo_len
                dur = max(0.1, nxt - start_at)
                black_end = detect_black_end(path)
                part = os.path.join(tmp, f"part_{idx:02d}.mp4")
                print(f"take {os.path.basename(path)}: black_end={black_end:.2f}s, using {dur:.2f}s from t={start_at:.2f}s")
                subprocess.check_call([
                    "ffmpeg", "-loglevel", "error", "-y",
                    "-ss", f"{black_end:.3f}", "-t", f"{dur:.3f}", "-i", path,
                    "-vf", f"crop=ih*9/16:ih,scale=1080:1920,fps={a.fps},setsar=1",
                    "-an", "-c:v", "libx264", "-preset", "fast", "-crf", "16", "-pix_fmt", "yuv420p",
                    part
                ])
                fh.write(f"file '{os.path.basename(part)}'\n")
        silent = os.path.join(tmp, "silent.mp4")
        subprocess.check_call(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", list_txt, "-c", "copy", silent])

        # 2) Premix audio -> WAV -> 2-pass loudnorm (-14.0 LUFS / <= -1.5 dBTP)
        premix = os.path.join(tmp, "premix.wav")
        inputs = ["-i", vo_abs]
        mix_labels = ["[0:a]"]
        fc = []
        n_in = 1
        if a.music:
            inputs += ["-i", os.path.abspath(a.music)]
            fade_st = max(0.0, vo_len - 1.5)
            fc.append(f"[{n_in}:a]volume={a.music_vol},afade=t=out:st={fade_st:.2f}:d=1.5[m]")
            mix_labels.append("[m]")
            n_in += 1
        for i, spec in enumerate(a.sfx):
            sf, st, sv = spec.split("@")
            inputs += ["-i", os.path.abspath(sf)]
            ms = int(float(st) * 1000)
            fc.append(f"[{n_in}:a]adelay={ms}|{ms},volume={sv}[s{i}]")
            mix_labels.append(f"[s{i}]")
            n_in += 1
        fc.append(f"{''.join(mix_labels)}amix=inputs={len(mix_labels)}:duration=first:normalize=0[outa]")
        subprocess.check_call([
            "ffmpeg", "-loglevel", "error", "-y", *inputs,
            "-filter_complex", ";".join(fc), "-map", "[outa]", "-ar", "48000", "-ac", "2", premix
        ])

        stats = measure_loudnorm(premix, -14.0, -1.8, 9.0)
        af = (f"loudnorm=I=-14.0:TP=-1.8:LRA=9.0:"
              f"measured_I={stats['input_i']}:measured_TP={stats['input_tp']}:"
              f"measured_LRA={stats['input_lra']}:measured_thresh={stats['input_thresh']}:"
              f"offset={stats['target_offset']}:linear=true")

        # 3) Final mux with relative ASS path (avoids Windows drive-colon libass bug!)
        vf_args = []
        cwd = os.getcwd()
        if a.captions:
            cap_tmp = os.path.join(tmp, "caps.ass")
            shutil.copy2(os.path.abspath(a.captions), cap_tmp)
            vf_args = ["-vf", "ass=caps.ass"]
            cwd = tmp

        os.makedirs(os.path.dirname(out_abs) or ".", exist_ok=True)
        subprocess.check_call([
            "ffmpeg", "-loglevel", "error", "-y",
            "-i", silent, "-i", premix,
            *vf_args,
            "-af", af,
            "-c:v", "libx264", "-preset", "medium", "-crf", str(a.crf),
            "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
            "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
            "-shortest", "-movflags", "+faststart",
            out_abs
        ], cwd=cwd)

        vs = measure_loudnorm(out_abs, -14.0, -1.5, 9.0)
        print(f"FINAL OK: {out_abs} ({os.path.getsize(out_abs)/(1024*1024):.2f} MB) | {vs['input_i']} LUFS / TP {vs['input_tp']} dBTP")
        if a.sheet:
            build_contact_sheet(out_abs, os.path.splitext(out_abs)[0] + "_sheet.jpg", 10)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
