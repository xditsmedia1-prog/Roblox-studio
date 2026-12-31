-- EpisodeShots: ReplicatedStorage.EpisodeShots
-- "Three Steps Behind" — ONE complete, seamless ~2:25 vertical 9:16 Roblox cinema film (NO parts!)
-- STRICT 9:16 ZOOMED-OUT FRAMING:
--   • Wide/walk/two-char/cafe/airport: FOV 62-68
--   • Close-ups/reactions/POV props:  FOV 52-58 (NEVER below 50!)
--   • Every shot distance mathematically verified >= safeDist9x16(subjectWidthStuds, fovDeg)

local M = {}
M.END_T = 145.94
M.SPEECH_SPANS = {
	{speaker = "maya", restExpr = "smile", start = 10.880, ["end"] = 11.920, words = {{"I", 10.880, 11.400}, {"like", 11.400, 11.560}, {"the", 11.560, 11.720}, {"rain.", 11.720, 11.920}}},
	{speaker = "maya", restExpr = "smile", start = 16.240, ["end"] = 18.160, words = {{"Burnt", 16.240, 17.240}, {"tastes", 17.240, 17.440}, {"crunchier.", 17.440, 18.160}}},
	{speaker = "leo_dialogue", restExpr = "smile", start = 31.660, ["end"] = 33.480, words = {{"Why", 31.660, 31.800}, {"do", 31.800, 31.840}, {"you", 31.840, 31.940}, {"always", 31.940, 32.100}, {"stay", 32.100, 32.340}, {"three", 32.340, 32.640}, {"steps", 32.640, 32.920}, {"behind", 32.920, 33.240}, {"me?", 33.240, 33.480}}},
	{speaker = "maya", restExpr = "shy_blush", start = 38.180, ["end"] = 39.440, words = {{"So", 38.180, 38.440}, {"I", 38.440, 38.540}, {"can", 38.540, 38.660}, {"catch", 38.660, 38.860}, {"you", 38.860, 39.040}, {"if", 39.040, 39.160}, {"you", 39.160, 39.260}, {"trip.", 39.260, 39.440}}},
	{speaker = "sister", restExpr = "sad_tears", start = 62.860, ["end"] = 65.080, words = {{"She", 62.860, 63.140}, {"left", 63.140, 63.380}, {"for", 63.380, 63.640}, {"the", 63.640, 63.760}, {"airport", 63.760, 64.060}, {"an", 64.060, 64.360}, {"hour", 64.360, 64.740}, {"ago.", 64.740, 65.080}}},
	{speaker = "sister", restExpr = "sad_tears", start = 65.440, ["end"] = 65.800, words = {{"She", 65.440, 65.560}, {"said", 65.560, 65.800}}},
	{speaker = "sister", restExpr = "sad_tears", start = 66.140, ["end"] = 68.320, words = {{"don't", 66.140, 66.420}, {"open", 66.420, 66.700}, {"this", 66.700, 66.920}, {"until", 66.920, 67.200}, {"you", 67.200, 67.620}, {"stop", 67.620, 67.920}, {"laughing.", 67.920, 68.320}}},
	{speaker = "maya", restExpr = "sad_tears", start = 84.100, ["end"] = 85.220, words = {{"You", 84.100, 84.240}, {"thought", 84.240, 84.440}, {"I", 84.440, 84.620}, {"liked", 84.620, 84.860}, {"the", 84.860, 85.040}, {"rain?", 85.040, 85.220}}},
	{speaker = "maya", restExpr = "sad_tears", start = 85.920, ["end"] = 87.740, words = {{"My", 85.920, 86.480}, {"left", 86.480, 86.640}, {"shoulder", 86.640, 86.940}, {"was", 86.940, 87.160}, {"always", 87.160, 87.520}, {"freezing.", 87.520, 87.740}}},
	{speaker = "maya", restExpr = "sad_tears", start = 88.640, ["end"] = 90.100, words = {{"I", 88.640, 88.880}, {"just", 88.880, 89.060}, {"liked", 89.060, 89.260}, {"keeping", 89.260, 89.580}, {"yours", 89.580, 89.860}, {"dry.", 89.860, 90.100}}},
	{speaker = "maya", restExpr = "sad_tears", start = 90.900, ["end"] = 92.400, words = {{"You", 90.900, 91.420}, {"thought", 91.420, 91.600}, {"I", 91.600, 91.720}, {"liked", 91.720, 91.940}, {"burnt", 91.940, 92.100}, {"toast?", 92.100, 92.400}}},
	{speaker = "maya", restExpr = "sad_tears", start = 93.220, ["end"] = 93.540, words = {{"No.", 93.220, 93.540}}},
	{speaker = "maya", restExpr = "sad_tears", start = 94.240, ["end"] = 96.060, words = {{"You", 94.240, 94.460}, {"just", 94.460, 94.600}, {"smiled", 94.600, 94.880}, {"bigger", 94.880, 95.220}, {"with", 95.220, 95.460}, {"the", 95.460, 95.600}, {"warm", 95.600, 95.780}, {"half.", 95.780, 96.060}}},
	{speaker = "maya", restExpr = "sad_tears", start = 97.080, ["end"] = 99.800, words = {{"And", 97.080, 97.440}, {"I", 97.440, 97.540}, {"walked", 97.540, 97.740}, {"three", 97.740, 98.060}, {"steps", 98.060, 98.360}, {"behind", 98.360, 98.700}, {"you", 98.700, 98.940}, {"for", 98.940, 99.100}, {"eight", 99.100, 99.400}, {"years.", 99.400, 99.800}}},
	{speaker = "maya", restExpr = "sad_tears", start = 100.700, ["end"] = 102.260, words = {{"Because", 100.700, 101.080}, {"if", 101.080, 101.220}, {"I", 101.220, 101.340}, {"walked", 101.340, 101.520}, {"beside", 101.520, 101.800}, {"you,", 101.800, 102.260}}},
	{speaker = "maya", restExpr = "sad_tears", start = 102.520, ["end"] = 104.620, words = {{"you'd", 102.520, 103.120}, {"see", 103.120, 103.260}, {"me", 103.260, 103.420}, {"blushing", 103.420, 103.700}, {"every", 103.700, 104.000}, {"time", 104.000, 104.260}, {"you", 104.260, 104.420}, {"laughed.", 104.420, 104.620}}},
	{speaker = "maya", restExpr = "shocked", start = 134.780, ["end"] = 136.380, words = {{"Why", 134.780, 135.280}, {"are", 135.280, 135.400}, {"you", 135.400, 135.540}, {"soaking", 135.540, 135.840}, {"wet?", 135.840, 136.380}}},
	{speaker = "leo_dialogue", restExpr = "smile", start = 142.710, ["end"] = 143.870, words = {{"My", 142.710, 142.850}, {"turn", 142.850, 143.030}, {"to", 143.030, 143.150}, {"catch", 143.150, 143.310}, {"you", 143.310, 143.510}, {"if", 143.510, 143.610}, {"you", 143.610, 143.710}, {"trip.", 143.710, 143.870}}},
}

local T = {
	hook = 0.000,
	steps = 3.160,
	rained = 5.520,
	tilt = 6.560,
	sleeve = 9.120,
	like_rain = 10.880,
	lunch = 12.680,
	toast = 14.520,
	slide = 15.260,
	crunch = 16.240,
	booth = 19.480,
	half_step = 20.740,
	staring = 21.900,
	instead = 22.620,
	eight_yrs = 24.220,
	weird = 26.380,
	tuesday = 27.860,
	teased = 29.980,
	leo_q = 31.660,
	tucked = 34.220,
	smiled = 36.560,
	catch_q = 38.180,
	trip_beat = 39.040,
	night_before = 40.300,
	tell_all = 41.700,
	bus_stop = 44.680,
	poured = 46.320,
	hot_choc = 48.920,
	eight_12 = 50.900,
	spun = 54.160,
	not_maya = 55.840,
	sister_rev = 57.560,
	sister_cry = 58.260,
	sis_umb = 60.380,
	sis_env = 61.440,
	sis_line1 = 62.860,
	sis_line2 = 65.440,
	tore_open = 69.340,
	bus_lamp = 72.480,
	strips_14 = 73.660,
	age_10_18 = 76.520,
	last_strip = 79.460,
	yellow_note = 80.640,
	hands_shook = 82.240,
	fb_rain = 84.240,
	fb_freeze = 86.480,
	fb_dry = 89.260,
	fb_toast = 91.720,
	fb_no = 94.240,
	fb_3steps = 97.540,
	fb_beside = 101.340,
	fb_blush = 103.420,
	bottom = 105.270,
	flight_412 = 108.710,
	boarding = 110.470,
	phone = 112.410,
	phone_824 = 113.310,
	didnt_think = 114.610,
	grabbed = 115.370,
	sprint = 116.710,
	term_858 = 118.570,
	soaked_arr = 120.570,
	maya_in = 122.900,
	suitcase = 123.660,
	tap_glass = 127.240,
	looked_up = 129.100,
	earbuds = 130.100,
	auto_doors = 132.860,
	why_wet = 134.780,
	step_behind = 137.240,
	tilt_final = 139.200,
	drop_hold = 142.120,
	final_line = 142.710,
	finale_pull = 144.120,
}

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
		show({"Actor_Leo", "Actor_Maya"})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", showUmbrella ~= false)
		put("Actor_Leo", 0, leoZ, 180); put("Actor_Maya", -0.35, mayaZ, 180)
		play("Actor_Leo", "walk", 0.92); play("Actor_Maya", "walk", 0.92)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "smile")
	end

	local function stageCafe(leoFace, mayaFace)
		setWorld("CozyCafeInterior"); applyStyle("TungstenCafe573"); setWeather("none"); clearSceneProps()
		show({"Actor_Leo", "Actor_Maya"})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -4.0, 0.0, -90, 2.75); put("Actor_Maya", 4.0, 0.0, 90, 2.75)
		play("Actor_Leo", "sit", 1.0); play("Actor_Maya", "sit", 1.0)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "smile")
	end

	local function stageBooth(leoFace, mayaFace)
		setWorld("PhotoBooth"); applyStyle("TungstenCafe573"); setWeather("none"); clearSceneProps()
		setPhotoFlash(getWorld(), 0)
		show({"Actor_Leo", "Actor_Maya"})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -1.15, -2.2, 180, 2.95); put("Actor_Maya", 1.15, -2.75, 168, 2.95)
		play("Actor_Leo", "sit", 1.0); play("Actor_Maya", "sit", 1.0)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "shy_blush")
	end

	local function stageHallway(leoZ, mayaZ, leoFace, mayaFace)
		setWorld("SchoolHallway"); applyStyle("DappledDay589"); setWeather("none"); clearSceneProps()
		show({"Actor_Leo", "Actor_Maya"})
		holdProp("Actor_Leo", "YellowUmbrella", false)
		holdProp("Actor_Maya", "YellowUmbrella", false)
		put("Actor_Leo", -0.2, leoZ, 180); put("Actor_Maya", 0.45, mayaZ, 180)
		face("Actor_Leo", leoFace or "smile"); face("Actor_Maya", mayaFace or "shy_blush")
	end

	local function stageBusStop(leoFace, sisterVis, sisFace)
		setWorld("WetNeonStreet"); applyStyle("SodiumNight566"); setWeather("heavy_rain"); clearSceneProps()
		holdProp("Actor_Leo", "YellowUmbrella", false)
		if sisterVis then
			show({"Actor_Leo", "Actor_Sister"})
			put("Actor_Sister", 0.0, 2.6, 0); play("Actor_Sister", "idle", 0.9); face("Actor_Sister", sisFace or "sad_tears")
		else
			show({"Actor_Leo"})
		end
		put("Actor_Leo", 0.0, -3.2, 180); play("Actor_Leo", "idle", 0.9); face("Actor_Leo", leoFace or "smile")
	end

	local function stageAirport(leoZ, mayaZ, doorOpen, leoFace, mayaFace, leoUmb)
		setWorld("AirportTerminal"); applyStyle("WetNeon503"); setWeather("rain"); clearSceneProps()
		setDoorOpen(getWorld(), doorOpen or 0)
		show({"Actor_Leo", "Actor_Maya"})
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
	end, {noLipSync = true})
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
	end, {noLipSync = true})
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
	end, {noLipSync = true})
	shot(T.sis_line1, function() stageBusStop("shocked", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180); aimHead("Actor_Sister", headPos("Actor_Leo")) end, function(t, lt, d)
		cuSafe("Actor_Sister", 0.8, 0.2, 0.7, 56, 4.4, lt / d, t, 0.14)
	end)
	shot(T.sis_line2, function() stageBusStop("sad", true, "sad_tears"); put("Actor_Sister", 0.0, 1.8, 180) end, function(t, lt, d)
		cuSafe("Actor_Sister", -0.8, 0.2, 0.6, 56, 4.4, lt / d, t, 0.12)
	end)

	-- ACT 4 (1:09 - 1:45): Props & Golden Flashbacks
	shot(T.tore_open, function() stageBusStop("sad", false); placeSceneProp("SoakedEnvelope", CFrame.new(0.0, 3.8, -1.2), 1.25) end, function(t, lt, d)
		propSafe(V(0.0, 3.8, -1.2), V(0, 0.05, -1.0), 3.8, 56, 0.55, lt / d, t, 0.10)
	end, {noLipSync = true})
	shot(T.bus_lamp, function() stageBusStop("sad", false); placeSceneProp("SoakedEnvelope", CFrame.new(0.0, 3.8, -1.2), 1.15) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.5, 0.35, 0.9, 58, 5.2, lt / d, t, 0.10)
	end)
	shot(T.strips_14, function() stageBusStop("shocked", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.18) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 4.6, 58, 0.6, lt / d, t, 0.08)
	end, {noLipSync = true})
	shot(T.age_10_18, function() stageBusStop("sad", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.22) end, function(t, lt, d)
		cam.FieldOfView = 58
		local dSafe = safeDist9x16(4.8, 58) * 1.16
		cam.CFrame = handheldBreath(camPath(V(-1.6, 3.4, -1.0 - dSafe), V(1.6, 3.4, -1.0 - dSafe), V(-0.6, 3.4, -1.0), V(0.6, 3.4, -1.0), lt / d), 0.08, t)
		setDOF(true, dSafe, 3.8, 0.44)
	end, {noLipSync = true})
	shot(T.last_strip, function() stageBusStop("sad", false); placeSceneProp("PhotoStripFan", CFrame.new(0.0, 3.9, -1.0), 1.26) end, function(t, lt, d)
		propSafe(V(0.5, 3.9, -1.0), V(0, 0.0, -1.0), 4.2, 56, 0.5, lt / d, t, 0.08)
	end, {noLipSync = true})
	shot(T.yellow_note, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.18); setYellowNotePage(yn, 1) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.6, 56, 0.5, lt / d, t, 0.08)
	end, {noLipSync = true})
	shot(T.hands_shook, function() stageBusStop("shocked", false) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.1, 0.2, 0.7, 56, 4.6, lt / d, t, 0.16)
	end)
	shot(T.fb_rain, function() stageStreetWalk(2, -1.6, "smile", "sad_tears", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cam.FieldOfView = 64
		local r = math.max(13.5, safeDist9x16(6.8, 64))
		cam.CFrame = handheldBreath(orbitArc(V(-0.2, 3.6, -1.4), r, 18, -14, 1.0, lt / d, V(0, 0.1, 0)), 0.12, t); setDOF(false)
	end, {noLipSync = true})
	shot(T.fb_freeze, function() stageStreetWalk(2, -1.6, "smile", "sad_tears", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cuSafe("Actor_Maya", -1.2, 0.2, 0.7, 56, 5.2, lt / d, t, 0.14)
	end, {noLipSync = true})
	shot(T.fb_dry, function() stageStreetWalk(2, -1.6, "smile", "smile", true); applyStyle("GoldenLace163") end, function(t, lt, d)
		cam.FieldOfView = 66
		local tgt = V(-0.1, 3.4, 0.2)
		local fp = ensureSafe9x16(V(5.2, 4.6, -13.2), tgt, 7.6, 66)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.2, lt / d), 0.12, t); setDOF(false)
	end, {noLipSync = true})
	shot(T.fb_toast, function() stageCafe("smile", "smile"); applyStyle("GoldenLace163"); placeSceneProp("CafeToastPlate", CFrame.new(-1.2, 2.72, 0.0)) end, function(t, lt, d)
		propSafe(V(-0.8, 2.8, 0.0), V(0, 1.0, -1.0), 4.6, 58, 0.5, lt / d, t, 0.08)
	end, {noLipSync = true})
	shot(T.fb_no, function() stageCafe("smile", "shy_blush"); applyStyle("GoldenLace163"); placeSceneProp("CafeToastPlate", CFrame.new(-1.2, 2.72, 0.0)) end, function(t, lt, d)
		cuSafe("Actor_Leo", -1.2, 0.25, 0.8, 56, 4.8, lt / d, t, 0.12)
	end, {noLipSync = true})
	shot(T.fb_3steps, function() stageHallway(2, -2.5, "smile", "shy_blush"); applyStyle("GoldenLace163"); play("Actor_Leo", "walk", 0.82); play("Actor_Maya", "walk", 0.82) end, function(t, lt, d)
		local u = lt / d; local z = lerp(0, 5, u)
		put("Actor_Leo", -0.2, z, 180); put("Actor_Maya", 0.35, z - 4.5, 180)
		cam.FieldOfView = 66
		local tgt = V(0, 3.0, z - 1.8)
		local fp = ensureSafe9x16(tgt + V(5.2, 2.2, 14.5), tgt, 7.2, 66)
		cam.CFrame = handheldBreath(look(fp, tgt), 0.12, t); setDOF(false)
	end, {noLipSync = true})
	shot(T.fb_beside, function() stageHallway(2, -0.4, "smile", "shy_blush"); applyStyle("GoldenLace163"); play("Actor_Leo", "idle", 0.9); play("Actor_Maya", "idle", 0.9) end, function(t, lt, d)
		cam.FieldOfView = 64
		local tgt = V(0.1, 3.0, 0.8)
		local fp = ensureSafe9x16(V(0.2, 4.2, 13.8), tgt, 6.8, 64)
		cam.CFrame = handheldBreath(pushIn(fp, tgt, 1.4, lt / d), 0.10, t); setDOF(false)
	end, {noLipSync = true})
	shot(T.fb_blush, function() stageHallway(2, -2.2, "smile", "shy_blush"); applyStyle("GoldenLace163") end, function(t, lt, d)
		cuSafe("Actor_Maya", -0.9, 0.2, 0.7, 56, 4.5, lt / d, t, 0.12)
	end, {noLipSync = true})

	-- ACT 5 (1:45 - 2:00): Ticket Stamp, 8:24 Phone & High-Energy Rain Sprint
	shot(T.bottom, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.2); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.6, 56, 0.6, lt / d, t, 0.12)
	end, {noLipSync = true})
	shot(T.flight_412, function() stageBusStop("shocked", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.26); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.4, 54, 0.45, lt / d, t, 0.14)
	end, {noLipSync = true})
	shot(T.boarding, function() stageBusStop("determined", false); local yn = placeSceneProp("YellowNote", CFrame.new(0.0, 3.9, -1.0), 1.3); setYellowNotePage(yn, 2) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.4, 54, 0.5, lt / d, t, 0.16)
	end, {noLipSync = true})
	shot(T.phone, function() stageBusStop("shocked", false); placeSceneProp("Phone824", CFrame.new(0.0, 3.9, -1.0), 1.18) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 3.0, 56, 0.5, lt / d, t, 0.16)
	end, {noLipSync = true})
	shot(T.phone_824, function() stageBusStop("determined", false); placeSceneProp("Phone824", CFrame.new(0.0, 3.9, -1.0), 1.26) end, function(t, lt, d)
		propSafe(V(0.0, 3.9, -1.0), V(0, 0.0, -1.0), 2.8, 54, 0.45, lt / d, t, 0.20)
	end, {noLipSync = true})
	shot(T.didnt_think, function() stageBusStop("determined", false) end, function(t, lt, d)
		cuSafe("Actor_Leo", 1.1, 0.2, 0.7, 56, 4.6, lt / d, t, 0.26)
	end)
	shot(T.grabbed, function()
		setWorld("WetNeonStreet"); applyStyle("WetNeon503"); setWeather("heavy_rain"); clearSceneProps()
		show({"Actor_Leo"}); holdProp("Actor_Leo", "YellowUmbrella", true); put("Actor_Leo", 0, -4, 180)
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
		show({"Actor_Leo"}); holdProp("Actor_Leo", "YellowUmbrella", true); put("Actor_Leo", 0, 2, 180)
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
	end, {noLipSync = true})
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
