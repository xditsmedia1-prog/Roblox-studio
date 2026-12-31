"""Generates episodes/three_steps_behind_full/episode_shots.luau directly from
dialogue_speakers.json + vo_timing.json (exact millisecond word-locked lip-sync & shots).

STRICT 9:16 ZOOMED-OUT FRAMING (ZERO CUT-OFFS):
  • Walk / establishing / two-char / cafe / airport: FOV 62-68
  • Close-ups / reactions / POV prop inserts: FOV 52-58 (NEVER below 50)
  • Every camera distance mathematically >= safeDist9x16(subjectWidthStuds, fovDeg)
    using inner 80% width of 9:16 strip (aspect = 0.5625).
  • Cafe & prop inserts lift prop cleanly above y = 62% so captions at y = 66.6% never overlap.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

EP_DIR = Path(__file__).resolve().parent


def norm(w: str) -> str:
    return re.sub(r"[^a-z0-9]", "", w.lower())


def find_word_t(timing: list[dict], phrase: str, after: float = 0.0) -> float:
    all_w = []
    for seg in timing:
        for w, s, e in seg["words"]:
            all_w.append((norm(w), s, e))
    needle = [norm(t) for t in phrase.split() if norm(t)]
    n = len(needle)
    for i in range(len(all_w) - n + 1):
        if all_w[i][1] < after:
            continue
        if [all_w[i + j][0] for j in range(n)] == needle:
            return round(all_w[i][1], 3)
    return round(after, 3)


def lua_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def build_speech_spans_lua(spans: list[dict]) -> str:
    rows = []
    for sp in spans:
        words_lua = ", ".join(f'{{"{lua_escape(w)}", {s:.3f}, {e:.3f}}}' for w, s, e in sp["words"])
        rows.append(
            f'\t{{speaker = "{sp["speaker"]}", restExpr = "{sp["restExpr"]}", '
            f'start = {sp["start"]:.3f}, ["end"] = {sp["end"]:.3f}, words = {{{words_lua}}}}},'
        )
    return "{\n" + "\n".join(rows) + "\n}"


def main() -> None:
    ds = json.loads((EP_DIR / "dialogue_speakers.json").read_text(encoding="utf-8"))
    timing = json.loads((EP_DIR / "vo_timing.json").read_text(encoding="utf-8"))
    end_t = round(ds["durationSec"] + 0.6, 2)
    drop_start = ds["pauses"]["climax_silence_drop_start_sec"]
    drop_end = ds["pauses"]["climax_silence_drop_end_sec"]

    t = {}
    t["hook"] = 0.0
    t["steps"] = find_word_t(timing, "always walked three", 1.5)
    t["rained"] = find_word_t(timing, "whenever it rained", 3.5)
    t["tilt"] = find_word_t(timing, "tilted her yellow", 5.0)
    t["sleeve"] = find_word_t(timing, "own sleeve soak", 7.0)
    t["like_rain"] = find_word_t(timing, "i like the rain", 9.5)

    t["lunch"] = find_word_t(timing, "at lunch", 11.8)
    t["toast"] = find_word_t(timing, "burnt toast", 13.0)
    t["slide"] = find_word_t(timing, "slid me the warm", 14.5)
    t["crunch"] = find_word_t(timing, "burnt tastes", 15.8)

    t["booth"] = find_word_t(timing, "photo booths", 18.0)
    t["half_step"] = find_word_t(timing, "half a step", 19.5)
    t["staring"] = find_word_t(timing, "staring at me", 21.0)
    t["instead"] = find_word_t(timing, "instead of the", 22.0)
    t["eight_yrs"] = find_word_t(timing, "for 8 years", 23.0)
    if t["eight_yrs"] == 23.0:
        t["eight_yrs"] = find_word_t(timing, "for eight years", 23.0)
    t["weird"] = find_word_t(timing, "being weird", 25.0)

    t["tuesday"] = find_word_t(timing, "one tuesday", 26.5)
    t["teased"] = find_word_t(timing, "finally teased", 28.0)
    t["leo_q"] = find_word_t(timing, "why do you always", 30.0)
    t["tucked"] = find_word_t(timing, "she tucked a", 33.0)
    t["smiled"] = find_word_t(timing, "and smiled", 35.5)
    t["catch_q"] = find_word_t(timing, "so i can catch", 36.8)
    t["trip_beat"] = find_word_t(timing, "if you trip", 38.0)

    t["night_before"] = find_word_t(timing, "night before", 39.2)
    t["tell_all"] = find_word_t(timing, "wanted to tell", 41.0)
    t["bus_stop"] = find_word_t(timing, "old bus stop", 43.0)
    t["poured"] = find_word_t(timing, "it poured", 45.0)
    t["hot_choc"] = find_word_t(timing, "two hot chocolates", 47.0)
    t["eight_12"] = find_word_t(timing, "at 8:12", 49.0)
    if t["eight_12"] == 49.0:
        t["eight_12"] = find_word_t(timing, "footsteps splashed", 49.0)
    t["spun"] = find_word_t(timing, "spun around", 52.0)
    t["not_maya"] = find_word_t(timing, "wasn't maya", 54.0)
    t["sister_rev"] = find_word_t(timing, "little sister", 56.0)
    t["sister_cry"] = find_word_t(timing, "crying", 58.0)
    t["sis_umb"] = find_word_t(timing, "yellow umbrella", 59.0)
    t["sis_env"] = find_word_t(timing, "soaked envelope", 60.5)
    t["sis_line1"] = find_word_t(timing, "she left for the airport", 62.0)
    t["sis_line2"] = find_word_t(timing, "she said don't open", 64.5)

    t["tore_open"] = find_word_t(timing, "i tore open", 68.5)
    t["bus_lamp"] = find_word_t(timing, "bus stop lamp", 71.0)
    t["strips_14"] = find_word_t(timing, "inside were 14", 73.0)
    t["age_10_18"] = find_word_t(timing, "from age 10", 75.5)
    t["last_strip"] = find_word_t(timing, "very last strip", 77.5)
    t["yellow_note"] = find_word_t(timing, "folded yellow note", 79.5)
    t["hands_shook"] = find_word_t(timing, "hands shook", 81.5)

    t["fb_rain"] = find_word_t(timing, "thought i liked the rain", 83.5)
    t["fb_freeze"] = find_word_t(timing, "left shoulder was", 85.5)
    t["fb_dry"] = find_word_t(timing, "keeping yours dry", 88.0)
    t["fb_toast"] = find_word_t(timing, "liked burnt toast", 90.0)
    t["fb_no"] = find_word_t(timing, "you just smiled", 93.0)
    t["fb_3steps"] = find_word_t(timing, "walked three steps", 95.5)
    t["fb_beside"] = find_word_t(timing, "walked beside you", 98.5)
    t["fb_blush"] = find_word_t(timing, "blushing every", 101.0)

    t["bottom"] = find_word_t(timing, "at the bottom", 104.0)
    t["flight_412"] = find_word_t(timing, "flight 412", 107.0)
    t["boarding"] = find_word_t(timing, "boarding 9:05", 110.0)
    t["phone"] = find_word_t(timing, "checked my phone", 111.5)
    t["phone_824"] = find_word_t(timing, "8:24", 112.8)
    t["didnt_think"] = find_word_t(timing, "i didn't think", 114.0)
    t["grabbed"] = find_word_t(timing, "grabbed her yellow", 114.8)
    t["sprint"] = find_word_t(timing, "sprinted through", 116.0)

    t["term_858"] = find_word_t(timing, "at 8:58", 118.0)
    t["soaked_arr"] = find_word_t(timing, "completely soaked", 120.0)
    t["maya_in"] = find_word_t(timing, "sitting right inside", 122.0)
    t["suitcase"] = find_word_t(timing, "with her suitcase", 123.5)
    t["tap_glass"] = find_word_t(timing, "tapped the glass", 126.5)
    t["looked_up"] = find_word_t(timing, "she looked up", 129.0)
    t["earbuds"] = find_word_t(timing, "dropped her earbuds", 130.0)
    t["auto_doors"] = find_word_t(timing, "automatic doors", 132.5)
    t["why_wet"] = find_word_t(timing, "why are you soaking", 134.2)
    t["step_behind"] = find_word_t(timing, "i stepped three", 136.8)
    t["tilt_final"] = find_word_t(timing, "tilted the yellow", 138.8)
    t["drop_hold"] = round(drop_start, 3)
    t["final_line"] = round(drop_end + 0.04, 3)
    t["finale_pull"] = round(ds["lines"][-1]["end"] + 0.25, 3)

    ordered = [
        ("hook", t["hook"]), ("steps", t["steps"]), ("rained", t["rained"]), ("tilt", t["tilt"]),
        ("sleeve", t["sleeve"]), ("like_rain", t["like_rain"]),
        ("lunch", t["lunch"]), ("toast", t["toast"]), ("slide", t["slide"]), ("crunch", t["crunch"]),
        ("booth", t["booth"]), ("half_step", t["half_step"]), ("staring", t["staring"]),
        ("instead", t["instead"]), ("eight_yrs", t["eight_yrs"]), ("weird", t["weird"]),
        ("tuesday", t["tuesday"]), ("teased", t["teased"]), ("leo_q", t["leo_q"]),
        ("tucked", t["tucked"]), ("smiled", t["smiled"]), ("catch_q", t["catch_q"]), ("trip_beat", t["trip_beat"]),
        ("night_before", t["night_before"]), ("tell_all", t["tell_all"]), ("bus_stop", t["bus_stop"]),
        ("poured", t["poured"]), ("hot_choc", t["hot_choc"]), ("eight_12", t["eight_12"]),
        ("spun", t["spun"]), ("not_maya", t["not_maya"]), ("sister_rev", t["sister_rev"]),
        ("sister_cry", t["sister_cry"]), ("sis_umb", t["sis_umb"]), ("sis_env", t["sis_env"]),
        ("sis_line1", t["sis_line1"]), ("sis_line2", t["sis_line2"]),
        ("tore_open", t["tore_open"]), ("bus_lamp", t["bus_lamp"]), ("strips_14", t["strips_14"]),
        ("age_10_18", t["age_10_18"]), ("last_strip", t["last_strip"]), ("yellow_note", t["yellow_note"]),
        ("hands_shook", t["hands_shook"]),
        ("fb_rain", t["fb_rain"]), ("fb_freeze", t["fb_freeze"]), ("fb_dry", t["fb_dry"]),
        ("fb_toast", t["fb_toast"]), ("fb_no", t["fb_no"]), ("fb_3steps", t["fb_3steps"]),
        ("fb_beside", t["fb_beside"]), ("fb_blush", t["fb_blush"]),
        ("bottom", t["bottom"]), ("flight_412", t["flight_412"]), ("boarding", t["boarding"]),
        ("phone", t["phone"]), ("phone_824", t["phone_824"]),
        ("didnt_think", t["didnt_think"]), ("grabbed", t["grabbed"]), ("sprint", t["sprint"]),
        ("term_858", t["term_858"]), ("soaked_arr", t["soaked_arr"]), ("maya_in", t["maya_in"]),
        ("suitcase", t["suitcase"]), ("tap_glass", t["tap_glass"]), ("looked_up", t["looked_up"]),
        ("earbuds", t["earbuds"]), ("auto_doors", t["auto_doors"]), ("why_wet", t["why_wet"]),
        ("step_behind", t["step_behind"]), ("tilt_final", t["tilt_final"]),
        ("drop_hold", t["drop_hold"]), ("final_line", t["final_line"]), ("finale_pull", t["finale_pull"]),
    ]

    clean_t = {}
    prev_val = -1.0
    for k, val in ordered:
        min_gap = 0.45 if k in ("drop_hold", "final_line") else 0.70
        if k != "hook" and val < prev_val + min_gap:
            val = round(prev_val + min_gap, 3)
        clean_t[k] = round(val, 3)
        prev_val = clean_t[k]

    t_lua = "{\n" + "\n".join(f"\t{k} = {v:.3f}," for k, v in clean_t.items()) + "\n}"
    spans_lua = build_speech_spans_lua(ds["speech_spans"])

    luau = f"""-- EpisodeShots: ReplicatedStorage.EpisodeShots
-- "Three Steps Behind" — ONE complete, seamless ~2:25 vertical 9:16 Roblox cinema film (NO parts!)
-- STRICT 9:16 ZOOMED-OUT FRAMING:
--   • Wide/walk/two-char/cafe/airport: FOV 62-68
--   • Close-ups/reactions/POV props:  FOV 52-58 (NEVER below 50!)
--   • Every shot distance mathematically verified >= safeDist9x16(subjectWidthStuds, fovDeg)

local M = {{}}
M.END_T = {end_t:.2f}
M.SPEECH_SPANS = {spans_lua}

local T = {t_lua}

function M.build(api)
	local cam = api.cam
	local V, look, lerp = api.V, api.look, api.lerp
	local safeDist9x16, ensureSafe9x16 = api.safeDist9x16, api.ensureSafe9x16
	local pushIn, pullBack, orbitArc = api.pushIn, api.pullBack, api.orbitArc
	local otsShot, povInsert, trackFollow, dutchAngle = api.otsShot, api.povInsert, api.trackFollow, api.dutchAngle
	local handheldBreath, rackFocus, focusOnActor = api.handheldBreath, api.rackFocus, api.focusOnActor
	local setWorld, getWorld, put, headPos = api.setWorld, api.getWorld, api.put, api.headPos
	local aimHead, face, applyStyle, setDOF = api.aimHead, api.face, api.applyStyle, api.setDOF
	local holdProp, clearSceneProps, placeSceneProp = api.holdProp, api.clearSceneProps, api.placeSceneProp
	local setYellowNotePage, setDoorOpen, setPhotoFlash, setScreenFlash = api.setYellowNotePage, api.setDoorOpen, api.setPhotoFlash, api.setScreenFlash
	local play, show, setWeather, shot = api.play, api.show, api.setWeather, api.shot
	local smootherstep, camPath = api.smootherstep, api.camPath

	-- Safe 9:16 close-up helper: head + full shoulders & upper torso inside inner 80% width!
	local function cuSafe(actorName, sideOffset, heightOffset, pushStuds, fovDeg, subjWidth, u, t, hhAmp)
		local fov = math.max(54, fovDeg or 56)
		cam.FieldOfView = fov
		local hp = headPos(actorName)
		local m = api.C[actorName]
		local lookVec = (m and m:FindFirstChild("HumanoidRootPart")) and m.HumanoidRootPart.CFrame.LookVector or V(0, 0, 1)
		local rightVec = lookVec:Cross(V(0, 1, 0))
		rightVec = (rightVec.Magnitude > 0.001) and rightVec.Unit or V(1, 0, 0)
		local target = hp - V(0, 0.72, 0) -- shifts head slightly higher so shoulders + torso sit cleanly above y=62%!
		local need = safeDist9x16(subjWidth or 4.5, fov)
		local dist = math.max(need + (pushStuds or 1.0), need * 1.18)
		local fromPos = target + lookVec * dist + rightVec * (sideOffset or 0.9) + V(0, heightOffset or 0.35, 0)
		local safeFrom = ensureSafe9x16(fromPos, target, subjWidth or 4.5, fov)
		cam.CFrame = handheldBreath(pushIn(safeFrom, target, math.min(pushStuds or 0.9, math.max(0.2, (safeFrom - target).Magnitude - need)), u), hhAmp or 0.12, t)
		focusOnActor(actorName, 7.5, 0.38)
	end

	-- Safe 9:16 POV prop insert helper: keeps full prop + hands/margin cleanly above y=62%!
	local function propSafe(propPos, propNormal, propWidth, fovDeg, pushStuds, u, t, hhAmp)
		local fov = math.max(54, fovDeg or 56)
		cam.FieldOfView = fov
		local need = safeDist9x16(propWidth or 3.2, fov)
		local dist = need * 1.18 + (pushStuds or 0.6)
		local target = propPos - V(0, 0.55, 0) -- pushes prop upward in frame above y=66.6% captions!
		local n = (propNormal.Magnitude > 0.001) and propNormal.Unit or V(0, 0, -1)
		local fromPos = target + n * dist + V(0, 0.25, 0)
		local safeFrom = ensureSafe9x16(fromPos, target, propWidth or 3.2, fov)
		cam.CFrame = handheldBreath(pushIn(safeFrom, target, math.min(pushStuds or 0.5, math.max(0.15, (safeFrom - target).Magnitude - need)), u), hhAmp or 0.08, t)
		setDOF(true, (safeFrom - propPos).Magnitude, 3.8, 0.45)
	end

	local function stageStreetWalk(leoZ, mayaZ, leoFace, mayaFace, showUmbrella)
		setWorld("WetNeonStreet"); applyStyle("WetNeon503"); setWeather("rain"); clearSceneProps()
		show({{"Actor_Leo", "Actor_Maya"}})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", showUmbrella ~= false)
		put("Actor_Leo", 0, leoZ, 180); put("Actor_Maya", -0.35, mayaZ, 180)
		play("Actor_Leo", "walk", 0.92); play("Actor_Maya", "walk", 0.92)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "smile")
	end

	local function stageCafe(leoFace, mayaFace)
		setWorld("CozyCafeInterior"); applyStyle("TungstenCafe573"); setWeather("none"); clearSceneProps()
		show({{"Actor_Leo", "Actor_Maya"}})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -4.0, 0.0, -90, 2.75); put("Actor_Maya", 4.0, 0.0, 90, 2.75)
		play("Actor_Leo", "sit", 1.0); play("Actor_Maya", "sit", 1.0)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "smile")
	end

	local function stageBooth(leoFace, mayaFace)
		setWorld("PhotoBooth"); applyStyle("TungstenCafe573"); setWeather("none"); clearSceneProps()
		setPhotoFlash(getWorld(), 0)
		show({{"Actor_Leo", "Actor_Maya"}})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -1.15, -2.2, 180, 2.95); put("Actor_Maya", 1.15, -2.75, 168, 2.95)
		play("Actor_Leo", "sit", 1.0); play("Actor_Maya", "sit", 1.0)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "shy_blush")
	end

	local function stageHallway(leoZ, mayaZ, leoFace, mayaFace)
		setWorld("SchoolHallway"); applyStyle("DappledDay589"); setWeather("none"); clearSceneProps()
		show({{"Actor_Leo", "Actor_Maya"}})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -0.2, leoZ, 180); put("Actor_Maya", 0.45, mayaZ, 180)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "shy_blush")
	end

	local function stageBusStop(leoFace, sisterVis, sisFace)
		setWorld("WetNeonStreet"); applyStyle("SodiumNight566"); setWeather("heavy_rain"); clearSceneProps()
		holdProp("Actor_Leo", "YellowUmbrella", false)
		if sisterVis then
			show({{"Actor_Leo", "Actor_Sister"}})
			put("Actor_Sister", 0.0, 2.6, 0); play("Actor_Sister", "idle", 0.9); face("Actor_Sister", sisFace or "sad_tears")
		else
			show({{"Actor_Leo"}})
		end
		put("Actor_Leo", 0.0, -3.2, 180); play("Actor_Leo", "idle", 0.9); face("Actor_Leo", leoFace or "smile")
	end

	local function stageAirport(leoZ, mayaZ, doorOpen, leoFace, mayaFace, leoUmb)
		setWorld("AirportTerminal"); applyStyle("WetNeon503"); setWeather("rain"); clearSceneProps()
		setDoorOpen(getWorld(), doorOpen or 0)
		show({{"Actor_Leo", "Actor_Maya"}})
		holdProp("Actor_Leo", "YellowUmbrella", leoUmb == true)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", 0.0, leoZ, 0); put("Actor_Maya", 0.0, mayaZ, 180)
		face("Actor_Leo", leoFace or "determined"); face("Actor_Maya", mayaFace or "sad_tears")
	end

	-- ACT 1 (0:00 - 0:27): Full boots-to-umbrella 9:16 framing!
	shot(T.hook, function() stageStreetWalk(6, 1.5, "smile", "smile", true) end, function(t, lt, d)
		local u = lt / d; local z = lerp(4, 14, u)
		put("Actor_Leo", 0, z, 180); put("Actor_Maya", -0.35, z - 4.4, 180)
		cam.FieldOfView = 66
		local tgt = V(0, 3.2, z - 1.8)
		local fp = ensureSafe9x16(tgt + V(9.2, 3.6, 16.5), tgt, 7.6, 66)
		cam.CFrame = handheldBreath(look(fp, tgt), 0.14, t)
		setDOF(false)
	end)
	shot(T.steps, function() stageStreetWalk(14, 9.6, "smile", "shy_blush", true) end, function(t, lt, d)
		local u = lt / d; local z = lerp(14, 21, u)
		put("Actor_Leo", 0, z, 180); put("Actor_Maya", -0.3, z - 4.5, 180)
		cam.FieldOfView = 64
		local tgt = V(-0.1, 2.5, z - 2.2)
		local fp = ensureSafe9x16(V(5.2, 3.2, z + 13.8), tgt, 6.8, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.8, u), 0.14, t)
		setDOF(false)
	end)
	shot(T.rained, function() stageStreetWalk(-2, -6.2, "smile", "smile", true) end, function(t, lt, d)
		local u = lt / d; local z = lerp(-2, 4, u)
		put("Actor_Leo", 0, z, 180); put("Actor_Maya", -0.25, z - 4.2, 180)
		cam.FieldOfView = 66
		local r = math.max(17.5, safeDist9x16(7.8, 66))
		cam.CFrame = handheldBreath(orbitArc(V(0, 3.6, z - 1.8), r, 24, -18, 2.4, u, V(0, 0.2, 0)), 0.14, t)
		setDOF(false)
	end)
	shot(T.tilt, function() stageStreetWalk(2, -1.8, "smile", "shy_blush", true) end, function(t, lt, d)
		cam.FieldOfView = 62
		local tgt = V(-0.2, 4.2, -0.5)
		local fp = ensureSafe9x16(V(6.8, 5.4, 12.2), tgt, 6.2, 62)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.5, lt / d), 0.12, t)
		focusOnActor("Actor_Maya", 10, 0.30)
	end)
	shot(T.sleeve, function() stageStreetWalk(2, -1.4, "smile", "smile", true) end, function(t, lt, d)
		cuSafe("Actor_Maya", -1.4, 0.25, 0.8, 56, 5.2, lt / d, t, 0.14) -- includes full umbrella canopy margin!
	end)
	shot(T.like_rain, function() stageStreetWalk(2, -1.4, "smile", "smile", true); aimHead("Actor_Maya", V(0, 4.2, 4.0)) end, function(t, lt, d)
		cuSafe("Actor_Maya", 1.1, 0.25, 0.9, 56, 5.4, lt / d, t, 0.15)
	end)

	-- Cafe (zoomed out so table + both mugs/toast + faces/hands ALL fit above y=62%!)
	shot(T.lunch, function()
		stageCafe("smile", "smile"); placeSceneProp("CafeToastPlate", CFrame.new(-1.2, 2.7, 0.0)); placeSceneProp("CoffeeMug", CFrame.new(1.2, 2.68, -0.9))
	end, function(t, lt, d)
		cam.FieldOfView = 68
		local tgt = V(0, 2.5, 0)
		local fp = ensureSafe9x16(V(0, 5.8, -15.5), tgt, 9.5, 68)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.8, lt / d), 0.10, t); setDOF(false)
	end)
	shot(T.toast, function()
		stageCafe("smile", "smile"); placeSceneProp("CafeToastPlate", CFrame.new(-0.2, 2.72, 0.0) * CFrame.Angles(0, math.rad(14), 0), 1.35); placeSceneProp("CoffeeMug", CFrame.new(1.5, 2.68, -0.7))
	end, function(t, lt, d)
		propSafe(V(0.2, 2.8, 0.0), V(0, 1.1, -1.0), 4.8, 58, 0.6, lt / d, t, 0.08)
	end, {{noLipSync = true}})
	shot(T.slide, function() stageCafe("smile", "shy_blush"); placeSceneProp("CafeToastPlate", CFrame.new(-0.6, 2.72, 0.0)) end, function(t, lt, d)
		local u = lt / d; placeSceneProp("CafeToastPlate", CFrame.new(lerp(0.9, -1.35, smootherstep(u)), 2.72, 0.0))
		cam.FieldOfView = 64
		local tgt = V(0.5, 2.8, 0.0)
		local fp = ensureSafe9x16(V(-10.8, 5.2, -9.8), tgt, 8.2, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.4, u), 0.12, t); focusOnActor("Actor_Maya", 12, 0.28)
	end)
	shot(T.crunch, function() stageCafe("smile", "smile"); placeSceneProp("CafeToastPlate", CFrame.new(-1.35, 2.72, 0.0)) end, function(t, lt, d)
		cuSafe("Actor_Maya", 1.2, 0.35, 0.9, 56, 4.8, lt / d, t, 0.14)
	end)

	-- PhotoBooth (front wall opened via StoryDirector setup / camera pulled back cleanly!)
	shot(T.booth, function() stageBooth("smile", "shy_blush") end, function(t, lt, d)
		local flash = math.max(0, 1 - math.abs(lt - 0.55) / 0.14); setPhotoFlash(getWorld(), flash); setScreenFlash(flash * 0.65)
		cam.FieldOfView = 66
		local tgt = V(0, 3.2, -2.4)
		local fp = ensureSafe9x16(V(0, 4.4, 9.8), tgt, 6.8, 66)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.0, lt / d), 0.10, t); setDOF(false)
	end)
	shot(T.half_step, function() stageBooth("smile", "shy_blush") end, function(t, lt, d)
		cam.FieldOfView = 64
		local r = math.max(11.8, safeDist9x16(6.6, 64))
		cam.CFrame = handheldBreath(orbitArc(V(0, 3.2, -2.5), r, -16, 16, 0.9, lt / d, V(0, 0.1, 0)), 0.12, t); setDOF(false)
	end)
	shot(T.staring, function() stageBooth("smile", "shy_blush") end, function(t, lt, d)
		cuSafe("Actor_Maya", -1.2, 0.2, 0.7, 56, 4.6, lt / d, t, 0.12)
	end)
	shot(T.instead, function() stageBooth("smile", "shy_blush") end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.1, 0.2, 0.7, 56, 4.6, lt / d, t, 0.12)
	end)
	shot(T.eight_yrs, function() stageHallway(0, -4.4, "smile", "smile"); play("Actor_Leo", "walk", 0.95); play("Actor_Maya", "walk", 0.95) end, function(t, lt, d)
		local u = lt / d; local z = lerp(-8, 0, u)
		put("Actor_Leo", -0.2, z, 180); put("Actor_Maya", 0.45, z - 4.4, 180)
		cam.FieldOfView = 66
		local tgt = V(0.1, 3.0, z - 2.0)
		local fp = ensureSafe9x16(tgt + V(5.2, 2.2, 14.5), tgt, 7.2, 66)
		cam.CFrame = handheldBreath(look(fp, tgt), 0.12, t); setDOF(false)
	end)
	shot(T.weird, function() stageHallway(4, -0.4, "smile", "shy_blush"); play("Actor_Leo", "idle", 1.0); play("Actor_Maya", "idle", 1.0) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.2, 0.2, 0.8, 56, 4.6, lt / d, t, 0.14)
	end)

	-- ACT 2 (0:27 - 0:40): Sunlit School Hallway
	shot(T.tuesday, function() stageHallway(-4, -8.5, "smile", "shy_blush"); play("Actor_Leo", "walk", 0.9); play("Actor_Maya", "walk", 0.9) end, function(t, lt, d)
		local u = lt / d; local z = lerp(-4, 2, u)
		put("Actor_Leo", -0.2, z, 180); put("Actor_Maya", 0.45, z - 4.5, 180)
		cam.FieldOfView = 66
		local tgt = V(0, 3.0, z - 1.8)
		local fp = ensureSafe9x16(tgt + V(-4.4, 2.4, 14.2), tgt, 7.2, 66)
		cam.CFrame = handheldBreath(look(fp, tgt), 0.14, t); setDOF(false)
	end)
	shot(T.teased, function() stageHallway(2, -2.5, "smile", "shy_blush"); play("Actor_Leo", "idle", 1.0); play("Actor_Maya", "idle", 1.0); aimHead("Actor_Leo", headPos("Actor_Maya")) end, function(t, lt, d)
		cam.FieldOfView = 64
		local tgt = V(0.1, 3.0, -0.2)
		local fp = ensureSafe9x16(V(-3.4, 4.2, -13.5), tgt, 7.4, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.4, lt / d), 0.14, t); focusOnActor("Actor_Leo", 12, 0.28)
	end)
	shot(T.leo_q, function() stageHallway(2, -2.5, "smile", "shy_blush"); play("Actor_Leo", "idle", 1.0); play("Actor_Maya", "idle", 1.0); aimHead("Actor_Leo", headPos("Actor_Maya")) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.2, 0.25, 0.9, 56, 4.8, lt / d, t, 0.15)
	end)
	shot(T.tucked, function()
		stageHallway(2, -2.2, "smile", "shy_blush"); play("Actor_Maya", "idle", 0.9)
		placeSceneProp("PhotoStripFan", CFrame.new(1.1, 2.9, -1.3) * CFrame.Angles(0, math.rad(-18), 0), 0.55)
	end, function(t, lt, d)
		cam.FieldOfView = 60
		local tgt = V(0.45, 2.9, -1.8)
		local fp = ensureSafe9x16(V(2.8, 3.9, 8.8), tgt, 5.2, 60)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.0, lt / d), 0.12, t); focusOnActor("Actor_Maya", 8.5, 0.35)
	end)
	shot(T.smiled, function() stageHallway(2, -2.2, "smile", "shy_blush"); play("Actor_Maya", "idle", 0.9); aimHead("Actor_Maya", headPos("Actor_Leo")) end, function(t, lt, d)
		cuSafe("Actor_Maya", -1.1, 0.2, 0.8, 56, 4.6, lt / d, t, 0.14)
	end)
	shot(T.catch_q, function() stageHallway(2, -2.2, "smile", "shy_blush"); aimHead("Actor_Maya", headPos("Actor_Leo")) end, function(t, lt, d)
		cuSafe("Actor_Maya", 0.9, 0.2, 0.7, 56, 4.5, lt / d, t, 0.15)
	end)
	shot(T.trip_beat, function() stageHallway(2, -2.2, "smile", "shy_blush") end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.1, 0.2, 0.7, 56, 4.5, lt / d, t, 0.10)
	end)

	-- ACT 3 (0:40 - 1:09): Bus Stop & Sister Reveal
	shot(T.night_before, function() stageBusStop("smile", false) end, function(t, lt, d)
		cam.FieldOfView = 68
		local tgt = V(0, 3.0, -3.2)
		local fp = ensureSafe9x16(V(7.2, 6.4, 15.5), tgt, 8.5, 68)
		cam.CFrame = handheldBreath(pullBack(fp, tgt, 4.5, lt / d), 0.10, t); setDOF(false)
	end)
	shot(T.tell_all, function() stageBusStop("shy_blush", false); placeSceneProp("TwoHotChocolates", CFrame.new(0.0, 2.85, -1.7)) end, function(t, lt, d)
		cam.FieldOfView = 60
		local tgt = V(0, 2.9, -2.6)
		local fp = ensureSafe9x16(V(3.2, 4.2, 9.2), tgt, 5.2, 60)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.0, lt / d), 0.12, t); focusOnActor("Actor_Leo", 9.0, 0.34)
	end)
	shot(T.bus_stop, function() stageBusStop("smile", false); placeSceneProp("TwoHotChocolates", CFrame.new(0.0, 2.85, -1.7)) end, function(t, lt, d)
		cam.FieldOfView = 66
		local tgt = V(0, 2.8, -3.2)
		local fp = ensureSafe9x16(V(-6.2, 4.8, 12.2), tgt, 7.6, 66)
		cam.CFrame = handheldBreath(pullBack(fp, tgt, 3.8, lt / d), 0.12, t); setDOF(false)
	end)
	shot(T.poured, function() stageBusStop("determined", false) end, function(t, lt, d)
		cam.FieldOfView = 64
		local tgt = V(0, 2.5, -3.2)
		local fp = ensureSafe9x16(V(4.6, 3.2, 10.6), tgt, 6.6, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.6, lt / d), 0.20, t); setDOF(false)
	end)
	shot(T.hot_choc, function() stageBusStop("smile", false); placeSceneProp("TwoHotChocolates", CFrame.new(0.0, 2.85, -1.7), 1.15) end, function(t, lt, d)
		propSafe(V(0.0, 3.2, -1.7), V(0, 0.35, 1.0), 3.6, 56, 0.5, lt / d, t, 0.10)
	end, {{noLipSync = true}})
	shot(T.eight_12, function() stageBusStop("smile", true, "sad_tears"); put("Actor_Sister", 0.2, 6.2, 180); play("Actor_Sister", "walk", 1.15) end, function(t, lt, d)
		local u = lt / d; put("Actor_Sister", 0.2, lerp(6.2, 2.8, u), 180)
		cam.FieldOfView = 64
		local tgt = V(0.2, 2.2, 3.6)
		local fp = ensureSafe9x16(V(5.8, 3.4, 15.2), tgt, 6.4, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.5, u), 0.20, t); setDOF(false)
	end)
	shot(T.spun, function() stageBusStop("smile", true, "sad_tears"); put("Actor_Leo", 0.0, -3.2, 0); aimHead("Actor_Leo", headPos("Actor_Sister")) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.2, 0.25, 0.9, 56, 4.8, lt / d, t, 0.18)
	end)
	shot(T.not_maya, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Leo", 0.0, -3.2, 0) end, function(t, lt, d)
		cuSafe("Actor_Leo", 0.9, 0.2, 0.6, 56, 4.6, lt / d, t, 0.08)
	end)
	shot(T.sister_rev, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Leo", -0.8, -2.6, 0); put("Actor_Sister", 0.4, 2.4, 180) end, function(t, lt, d)
		local u = lt / d; cam.FieldOfView = 64
		local tgt = V(-0.1, 2.6, 0.2)
		local fp = ensureSafe9x16(V(4.2, 4.4, -12.8), tgt, 7.6, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.2, u), 0.14, t); rackFocus(9.5, 14.5, 0.42, u, 5.2)
	end)
	shot(T.sister_cry, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180) end, function(t, lt, d)
		cuSafe("Actor_Sister", -0.8, 0.2, 0.7, 56, 4.4, lt / d, t, 0.12)
	end)
	shot(T.sis_umb, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180); placeSceneProp("YellowUmbrella", CFrame.new(0.85, 3.6, 0.8) * CFrame.Angles(math.rad(-18), 0, math.rad(14)), 0.72) end, function(t, lt, d)
		cam.FieldOfView = 64
		local tgt = V(0.2, 3.2, 1.4)
		local fp = ensureSafe9x16(V(3.8, 4.6, -9.8), tgt, 6.2, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.0, lt / d), 0.12, t); setDOF(false)
	end)
	shot(T.sis_env, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180); placeSceneProp("SoakedEnvelope", CFrame.new(0.0, 3.1, 0.3) * CFrame.Angles(0, 0, math.rad(-5)), 0.95) end, function(t, lt, d)
		propSafe(V(0.0, 3.1, 0.3), V(0, 0.15, -1.0), 3.4, 56, 0.45, lt / d, t, 0.10)
	end, {{noLipSync = true}})
	shot(T.sis_line1, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180); aimHead("Actor_Sister", headPos("Actor_Leo")) end, function(t, lt, d)
		cuSafe("Actor_Sister", 0.8, 0.2, 0.7, 56, 4.4, lt / d, t, 0.14)
	end)
	shot(T.sis_line2, function() stageBusStop("sad", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180) end, function(t, lt, d)
		cuSafe("Actor_Sister", -0.8, 0.2, 0.6, 56, 4.4, lt / d, t, 0.12)
	end)

	-- ACT 4 (1:09 - 1:45): Props & Golden Flashbacks
	shot(T.tore_open, function() stageBusStop("sad", false); placeSceneProp("SoakedEnvelope", CFrame.new(0.0, 3.8, -1.2), 1.25) end, function(t, lt, d)
		propSafe(V(0.0, 3.8, -1.2), V(0, 0.05, -1.0), 3.8, 56, 0.55, lt / d, t, 0.10)
	end, {{noLipSync = true}})
	shot(T.bus_lamp, function() stageBusStop("sad", false); placeSceneProp("SoakedEnvelope", CFrame.new(0.0, 3.8, -1.2), 1.15) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.5, 0.35, 0.9, 58, 5.2, lt / d, t, 0.10)
	end)
	shot(T.strips_14, function() stageBusStop("shocked", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.18) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 4.6, 58, 0.6, lt / d, t, 0.08)
	end, {{noLipSync = true}})
	shot(T.age_10_18, function() stageBusStop("sad", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.22) end, function(t, lt, d)
		cam.FieldOfView = 58
		local dSafe = safeDist9x16(4.8, 58) * 1.16
		cam.CFrame = handheldBreath(camPath(V(-1.6, 3.4, -1.0 - dSafe), V(1.6, 3.4, -1.0 - dSafe), V(-0.6, 3.4, -1.0), V(0.6, 3.4, -1.0), lt / d), 0.08, t)
		setDOF(true, dSafe, 3.8, 0.44)
	end, {{noLipSync = true}})
	shot(T.last_strip, function() stageBusStop("sad", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.26) end, function(t, lt, d)
		propSafe(V(0.5, 3.9, -1.0), V(0, 0.0, -1.0), 4.2, 56, 0.5, lt / d, t, 0.08)
	end, {{noLipSync = true}})
	shot(T.yellow_note, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.18); setYellowNotePage(yn, 1) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.6, 56, 0.5, lt / d, t, 0.08)
	end, {{noLipSync = true}})
	shot(T.hands_shook, function() stageBusStop("shocked", false) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.1, 0.2, 0.7, 56, 4.6, lt / d, t, 0.16)
	end)
	shot(T.fb_rain, function() stageStreetWalk(2, -1.6, "smile", "sad_tears", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cam.FieldOfView = 64
		local r = math.max(13.5, safeDist9x16(6.8, 64))
		cam.CFrame = handheldBreath(orbitArc(V(-0.2, 3.6, -1.4), r, 18, -14, 1.0, lt / d, V(0, 0.1, 0)), 0.12, t); setDOF(false)
	end, {{noLipSync = true}})
	shot(T.fb_freeze, function() stageStreetWalk(2, -1.6, "smile", "sad_tears", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cuSafe("Actor_Maya", -1.2, 0.2, 0.7, 56, 5.2, lt / d, t, 0.14)
	end, {{noLipSync = true}})
	shot(T.fb_dry, function() stageStreetWalk(2, -1.6, "smile", "smile", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cam.FieldOfView = 66
		local tgt = V(-0.1, 3.4, 0.2)
		local fp = ensureSafe9x16(V(5.2, 4.6, -13.2), tgt, 7.6, 66)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.2, lt / d), 0.12, t); setDOF(false)
	end, {{noLipSync = true}})
	shot(T.fb_toast, function() stageCafe("smile", "smile"); applyStyle("GoldenLace163"); placeSceneProp("CafeToastPlate", CFrame.new(-1.2, 2.72, 0.0)) end, function(t, lt, d)
		propSafe(V(-0.8, 2.8, 0.0), V(0, 1.0, -1.0), 4.6, 58, 0.5, lt / d, t, 0.08)
	end, {{noLipSync = true}})
	shot(T.fb_no, function() stageCafe("smile", "shy_blush"); applyStyle("GoldenLace163"); placeSceneProp("CafeToastPlate", CFrame.new(-1.2, 2.72, 0.0)) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.2, 0.25, 0.8, 56, 4.8, lt / d, t, 0.12)
	end, {{noLipSync = true}})
	shot(T.fb_3steps, function() stageHallway(2, -2.5, "smile", "shy_blush"); applyStyle("GoldenLace163"); play("Actor_Leo", "walk", 0.82); play("Actor_Maya", "walk", 0.82) end, function(t, lt, d)
		local u = lt / d; local z = lerp(0, 5, u)
		put("Actor_Leo", -0.2, z, 180); put("Actor_Maya", 0.35, z - 4.5, 180)
		cam.FieldOfView = 66
		local tgt = V(0, 3.0, z - 1.8)
		local fp = ensureSafe9x16(tgt + V(5.2, 2.2, 14.5), tgt, 7.2, 66)
		cam.CFrame = handheldBreath(look(fp, tgt), 0.12, t); setDOF(false)
	end, {{noLipSync = true}})
	shot(T.fb_beside, function() stageHallway(2, -0.4, "smile", "shy_blush"); applyStyle("GoldenLace163"); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "idle", 0.9) end, function(t, lt, d)
		cam.FieldOfView = 64
		local tgt = V(0.1, 3.0, 0.8)
		local fp = ensureSafe9x16(V(0.2, 4.2, 13.8), tgt, 6.8, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.4, lt / d), 0.10, t); setDOF(false)
	end, {{noLipSync = true}})
	shot(T.fb_blush, function() stageHallway(2, -2.2, "smile", "shy_blush"); applyStyle("GoldenLace163") end, function(t, lt, d)
		cuSafe("Actor_Maya", -0.9, 0.2, 0.7, 56, 4.5, lt / d, t, 0.12)
	end, {{noLipSync = true}})

	-- ACT 5 (1:45 - 2:00): Ticket Stamp, 8:24 Phone & High-Energy Rain Sprint
	shot(T.bottom, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.2); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.6, 56, 0.6, lt / d, t, 0.12)
	end, {{noLipSync = true}})
	shot(T.flight_412, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.26); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.4, 54, 0.45, lt / d, t, 0.14)
	end, {{noLipSync = true}})
	shot(T.boarding, function() stageBusStop("determined", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.3); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.4, 54, 0.5, lt / d, t, 0.16)
	end, {{noLipSync = true}})
	shot(T.phone, function() stageBusStop("shocked", false); placeSceneProp("Phone824", CFrame.new(0.0, 3.9, -1.0), 1.18) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.0, 56, 0.5, lt / d, t, 0.16)
	end, {{noLipSync = true}})
	shot(T.phone_824, function() stageBusStop("determined", false); placeSceneProp("Phone824", CFrame.new(0.0, 3.9, -1.0), 1.26) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 2.8, 54, 0.45, lt / d, t, 0.20)
	end, {{noLipSync = true}})
	shot(T.didnt_think, function() stageBusStop("determined", false) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.1, 0.2, 0.7, 56, 4.6, lt / d, t, 0.26)
	end)
	shot(T.grabbed, function()
		setWorld("WetNeonStreet"); applyStyle("WetNeon503"); setWeather("heavy_rain"); clearSceneProps()
		show({{"Actor_Leo"}}); holdProp("Actor_Leo", "YellowUmbrella", true); put("Actor_Leo", 0, -4, 180)
		play("Actor_Leo", "run", 1.25); face("Actor_Leo", "determined")
	end, function(t, lt, d)
		local u = lt / d; local z = lerp(-4, 4, u); put("Actor_Leo", 0, z, 180)
		cam.FieldOfView = 66
		local tgt = V(0, 3.2, z)
		local fp = ensureSafe9x16(tgt + V(5.8, 2.4, 13.8), tgt, 6.8, 66)
		cam.CFrame = dutchAngle(handheldBreath(look(fp, tgt), 0.45, t), -5.0); setDOF(false)
	end)
	shot(T.sprint, function()
		setWorld("WetNeonStreet"); applyStyle("WetNeon503"); setWeather("heavy_rain"); clearSceneProps()
		show({{"Actor_Leo"}}); holdProp("Actor_Leo", "YellowUmbrella", true); put("Actor_Leo", 0, 2, 180)
		play("Actor_Leo", "run", 1.4); face("Actor_Leo", "determined")
	end, function(t, lt, d)
		local u = lt / d; local z = lerp(2, 22, u); put("Actor_Leo", 0, z, 180)
		cam.FieldOfView = 68
		local tgt = V(0, 3.2, z)
		local fp = ensureSafe9x16(tgt + V(-6.4, 2.4, 14.5), tgt, 7.2, 68)
		cam.CFrame = dutchAngle(handheldBreath(look(fp, tgt), 0.55, t), 5.8); setDOF(false)
	end)

	-- ACT 6 (1:58 - End): Airport Terminal Reunion & Silence Drop
	shot(T.term_858, function() stageAirport(8.5, -8.1, 0, "determined", "sad_tears", true); play("Actor_Leo", "walk", 0.9); play("Actor_Maya", "sit", 1.0) end, function(t, lt, d)
		local u = lt / d; put("Actor_Leo", 0, lerp(8.5, 2.5, u), 0)
		cam.FieldOfView = 68
		local tgt = V(0, 3.8, -3.0)
		local fp = ensureSafe9x16(V(6.2, 5.2, 19.5), tgt, 10.5, 68)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 2.8, u), 0.14, t); setDOF(false)
	end)
	shot(T.soaked_arr, function() stageAirport(2.2, -8.1, 0, "determined", "sad_tears", true); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "sit", 1.0) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.4, 0.25, 0.7, 58, 5.6, lt / d, t, 0.14)
	end)
	shot(T.maya_in, function() stageAirport(2.2, -8.1, 0, "determined", "sad_tears", false); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "sit", 1.0); put("Actor_Maya", 0.0, -8.1, 180, 2.85) end, function(t, lt, d)
		local u = lt / d; cam.FieldOfView = 64
		local tgt = V(0.5, 3.8, -8.1)
		local fp = ensureSafe9x16(V(2.8, 4.8, 9.8), tgt, 8.2, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.8, u), 0.10, t); rackFocus(7.0, 18.0, 0.44, u, 5.5)
	end)
	shot(T.suitcase, function() stageAirport(2.2, -8.1, 0, "determined", "sad_tears", false); put("Actor_Maya", 0.0, -8.1, 180, 2.85); play("Actor_Maya", "sit", 1.0) end, function(t, lt, d)
		cam.FieldOfView = 62
		local tgt = V(1.4, 2.2, -7.8)
		local fp = ensureSafe9x16(V(4.6, 4.2, 3.2), tgt, 6.2, 62)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.2, lt / d), 0.08, t); setDOF(false)
	end)
	shot(T.tap_glass, function() stageAirport(1.3, -8.1, 0, "determined", "sad_tears", false); put("Actor_Maya", 0.0, -8.1, 180, 2.85); play("Actor_Leo", "point", 1.0) end, function(t, lt, d)
		local knock = (lt > 0.18 and lt < 0.28) or (lt > 0.42 and lt < 0.52)
		cam.FieldOfView = 62
		local tgt = V(0.0, 3.6, 0.4)
		local fp = ensureSafe9x16(V(-4.2, 4.6, 11.2), tgt, 6.8, 62)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.0, lt / d), knock and 0.18 or 0.08, t); setDOF(false)
	end)
	shot(T.looked_up, function() stageAirport(1.3, -8.1, 0, "smile", "shocked", false); put("Actor_Maya", 0.0, -8.1, 180, 2.85); play("Actor_Maya", "sit", 1.0) end, function(t, lt, d)
		cuSafe("Actor_Maya", -0.8, 0.2, 0.7, 56, 4.6, lt / d, t, 0.14)
	end)
	shot(T.earbuds, function() stageAirport(1.3, -6.2, 0.25, "smile", "shocked", false); play("Actor_Maya", "run", 1.15) end, function(t, lt, d)
		propSafe(V(0.75, 0.25, -5.0), V(0, 1.0, 1.1), 2.8, 56, 0.4, lt / d, t, 0.10)
	end, {{noLipSync = true}})
	shot(T.auto_doors, function() stageAirport(3.2, -3.5, 0.0, "smile", "shocked", false); play("Actor_Maya", "run", 1.15); play("Actor_Leo", "idle", 1.0) end, function(t, lt, d)
		local u = lt / d; setDoorOpen(getWorld(), u); put("Actor_Maya", 0.0, lerp(-3.5, 0.8, u), 180)
		cam.FieldOfView = 66
		local tgt = V(0.0, 3.6, 0.5)
		local fp = ensureSafe9x16(V(6.2, 4.8, 16.5), tgt, 9.2, 66)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.8, u), 0.18, t); setDOF(false)
	end)
	shot(T.why_wet, function() stageAirport(5.2, 2.2, 1.0, "smile", "shocked", false); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "idle", 0.9); aimHead("Actor_Maya", headPos("Actor_Leo")) end, function(t, lt, d)
		cuSafe("Actor_Maya", 1.1, 0.2, 0.7, 56, 4.8, lt / d, t, 0.14)
	end)
	shot(T.step_behind, function() stageAirport(6.2, 2.2, 1.0, "smile", "shy_blush", true); play("Actor_Leo", "walk", 0.85); play("Actor_Maya", "idle", 0.9) end, function(t, lt, d)
		local u = lt / d; put("Actor_Leo", 0.0, lerp(6.2, 4.6, u), 0)
		cam.FieldOfView = 66
		local r = math.max(14.5, safeDist9x16(7.8, 66))
		cam.CFrame = handheldBreath(orbitArc(V(0, 3.4, 3.4), r, 32, -10, 1.6, u, V(0, 0.2, 0)), 0.08, t); setDOF(false)
	end)
	shot(T.tilt_final, function() stageAirport(4.6, 2.2, 1.0, "smile", "shy_blush", true); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "idle", 0.9) end, function(t, lt, d)
		cam.FieldOfView = 64
		local r = math.max(13.2, safeDist9x16(7.2, 64))
		cam.CFrame = handheldBreath(orbitArc(V(0, 3.6, 3.2), r, -12, -32, 1.2, lt / d, V(0, 0.2, 0)), 0.04, t); setDOF(false)
	end)
	shot(T.drop_hold, function() stageAirport(4.6, 2.2, 1.0, "smile", "shy_blush", true); play("Actor_Leo", "idle", 0.8); play("Actor_Maya", "idle", 0.8) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.2, 0.15, 0.0, 56, 5.2, 0.0, t, 0.0) -- locked climax stillness!
	end)
	shot(T.final_line, function() stageAirport(4.6, 2.2, 1.0, "smile", "shy_blush", true); play("Actor_Leo", "idle", 0.8); play("Actor_Maya", "idle", 0.8) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.0, 0.15, 0.45, 56, 5.2, lt / d, t, 0.0)
	end)
	shot(T.finale_pull, function() stageAirport(4.6, 2.2, 1.0, "smile", "smile", true); applyStyle("GoldenLace163"); setWeather("rain"); play("Actor_Leo", "idle", 0.8); play("Actor_Maya", "idle", 0.8) end, function(t, lt, d)
		cam.FieldOfView = 68
		local tgt = V(0, 3.6, 2.0)
		local fp = ensureSafe9x16(V(4.6, 5.2, 18.2), tgt, 10.2, 68)
		cam.CFrame = pullBack(fp, tgt, 5.5, lt / d); setDOF(false)
	end)
end

return M
"""
    # Fix Python f-string double braces on Lua table literal {noLipSync = true}
    luau = luau.replace("{{noLipSync = true}}", "{noLipSync = true}")
    out_path = EP_DIR / "episode_shots.luau"
    out_path.write_text(luau, encoding="utf-8")
    print(f"EPISODE SHOTS (ZOOMED-OUT 9:16 SAFE) OK: {out_path} ({len(clean_t)} shots)")


if __name__ == "__main__":
    main()
