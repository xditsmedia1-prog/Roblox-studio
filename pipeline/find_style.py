"""Lightweight CLI lookup for the 630-style catalog (catalog/styles_catalog.json).

Flags whether each matched recipe already has a ready Luau module in luau/StylePresets/
or should be translated fresh for a specific episode.

Usage:
  py -3.14 pipeline/find_style.py --mood Eerie --light Night
  py -3.14 pipeline/find_style.py --query "rain neon" --limit 5
  py -3.14 pipeline/find_style.py --id 503
  py -3.14 pipeline/find_style.py --camera "Push in" --color Orange --json
"""
import argparse, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CATALOG_PATH = os.path.join(ROOT, "catalog", "styles_catalog.json")
PRESETS_DIR = os.path.join(ROOT, "luau", "StylePresets")


def load_ready_presets():
    """Map recipe numeric id -> module name (without .lua) for ready presets."""
    ready = {}
    if not os.path.isdir(PRESETS_DIR):
        return ready
    for fn in sorted(os.listdir(PRESETS_DIR)):
        if not fn.endswith(".lua"):
            continue
        m = re.search(r"(\d+)\.lua$", fn)
        if m:
            ready[int(m.group(1))] = fn[:-4]
    return ready


def match_str(value: str, needle: str) -> bool:
    return needle.lower() in (value or "").lower()


def main():
    ap = argparse.ArgumentParser(description="Search catalog/styles_catalog.json (630 recipes)")
    ap.add_argument("--id", type=int, help="Exact recipe id (1..630)")
    ap.add_argument("--mood", default="", help="Filter by mood (e.g. Tender, Eerie, Tense)")
    ap.add_argument("--light", default="", help="Filter by light (e.g. Night, Sunset, Backlit)")
    ap.add_argument("--camera", default="", help="Filter by camera (e.g. Push in, Track, Orbit)")
    ap.add_argument("--color", default="", help="Filter by dominant color (e.g. Blue, Orange)")
    ap.add_argument("--family", default="", help="Filter by family (e.g. Cinematography, Atmosphere)")
    ap.add_argument("--query", default="", help="Free-text keywords matched across name/summary/tags")
    ap.add_argument("--ready-only", action="store_true", help="Show only recipes already in luau/StylePresets/")
    ap.add_argument("--limit", type=int, default=12)
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()

    if not os.path.isfile(CATALOG_PATH):
        sys.exit(f"Catalog not found: {CATALOG_PATH}")

    catalog = json.load(open(CATALOG_PATH, encoding="utf-8"))
    ready = load_ready_presets()
    q_terms = [t.lower() for t in a.query.split() if t.strip()]

    results = []
    for r in catalog:
        rid = int(r["id"])
        if a.id is not None and rid != a.id:
            continue
        if a.mood and not match_str(r.get("mood"), a.mood):
            continue
        if a.light and not match_str(r.get("light"), a.light):
            continue
        if a.camera and not match_str(r.get("camera"), a.camera):
            continue
        if a.color and not match_str(r.get("color"), a.color):
            continue
        if a.family and not match_str(r.get("family"), a.family):
            continue
        if q_terms:
            hay = " ".join(str(r.get(k, "")) for k in ("name", "family", "mood", "camera", "light", "color", "summary")).lower()
            if not all(t in hay for t in q_terms):
                continue
        preset_mod = ready.get(rid)
        if a.ready_only and not preset_mod:
            continue
        entry = dict(r)
        entry["status"] = "READY" if preset_mod else "TRANSLATE"
        entry["preset_module"] = preset_mod
        results.append(entry)

    shown = results[: max(1, a.limit)]
    if a.json:
        print(json.dumps({"total": len(results), "shown": len(shown), "results": shown}, indent=2, ensure_ascii=False))
        return

    print(f"Found {len(results)} match(es) in 630-style catalog (showing {len(shown)}):")
    for r in shown:
        tag = f"READY ({r['preset_module']}.lua)" if r["preset_module"] else "TRANSLATE ON DEMAND"
        print(f"  #{r['id']:3d}  {r['name']}  [{r['mood']} | {r['camera']} | {r['light']} | {r['color']}]  -> {tag}")
        if r.get("summary"):
            print(f"        {r['summary']}")


if __name__ == "__main__":
    main()
