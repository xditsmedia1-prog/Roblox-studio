-- StoryDirector: LocalScript for StarterPlayer.StarterPlayerScripts.StoryDirector
-- Upgraded deterministic cinema engine (roblox-story-cinema v2):
--   • Silky 60 fps smootherstep + Catmull-Rom camera splines + organic dual-sine handheld breathing
--   • 8 cinematic 9:16 camera primitives (locked inside centre 9:16 safe strip):
--       pushIn, pullBack, orbitArc, otsShot, povInsert, trackFollow, dutchAngle, rackFocus
--   • 3-voice syllable-synced lip-sync driven by exported SPEECH_SPANS (vo_timing.json + dialogue_speakers.json)
--   • Expressive acting helpers: aimHead, holdProp, breatheBob, setDoorOpen, setPhotoFlash, setYellowNotePage
--   • Pre-roll frame initialization before t = 0, CoreGui disabled, ShowVerticalGuides auto-hidden when Countdown > 0
--   • Self-contained enter() per shot for exact CineStartAt jumping
--
-- Workspace attributes:
--   CineStartAt (0), Countdown (5), ShowCaptions (false when burning ASS in post),
--   CineSpeed (1), WeatherMode ("none"|"rain"|"snow"), ShowVerticalGuides (auto-false when Countdown > 0)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local SHOW_CAPS = workspace:GetAttribute("ShowCaptions")
if SHOW_CAPS == nil then SHOW_CAPS = false end
local COUNTDOWN = workspace:GetAttribute("Countdown")
if COUNTDOWN == nil then COUNTDOWN = 5 end
local WEATHER_MODE = workspace:GetAttribute("WeatherMode") or "none"

local sm = ReplicatedStorage:FindFirstChild("StoryModules")
local Kit = require((sm and sm:FindFirstChild("CastKit")) or ReplicatedStorage:WaitForChild("CastKit"))
local DrawFacePlusMod = (sm and sm:FindFirstChild("DrawFacePlus")) or ReplicatedStorage:FindFirstChild("DrawFacePlus")
local DrawFacePlus = DrawFacePlusMod and require(DrawFacePlusMod)
local PresetsFolder = (sm and sm:FindFirstChild("StylePresets")) or ReplicatedStorage:FindFirstChild("StylePresets")
local castF = workspace:WaitForChild("Cast")
local worldsBank = ReplicatedStorage:FindFirstChild("Worlds")
local propsBank = ReplicatedStorage:FindFirstChild("Props")

-- Load episode module (optional ReplicatedStorage.EpisodeShots + ReplicatedStorage.SpeechSpans)
local epMod = ReplicatedStorage:FindFirstChild("EpisodeShots")
local EP = epMod and require(epMod) or nil
local END_T = (EP and EP.END_T) or 145.6
local SPEECH_SPANS = (EP and EP.SPEECH_SPANS) or {}

-- Ensure cast actors (Actor_Leo, Actor_Maya, Actor_Sister, etc.)
local C = {}
for _, name in ipairs({"Actor_Leo", "Actor_Maya", "Actor_Sister"}) do
	local m = castF:FindFirstChild(name)
	if not m and ReplicatedStorage:FindFirstChild("Actors") then
		local tpl = ReplicatedStorage.Actors:FindFirstChild(name)
		if tpl then
			m = tpl:Clone()
			m.Parent = castF
		end
	end
	if m then
		m:WaitForChild("Humanoid", 8)
		m:WaitForChild("HumanoidRootPart", 8)
		m:WaitForChild("FaceHead", 8)
		C[m.Name] = m
	end
end
for _, m in ipairs(castF:GetChildren()) do
	if m:IsA("Model") and not C[m.Name] then
		m:WaitForChild("Humanoid", 5)
		m:WaitForChild("HumanoidRootPart", 5)
		C[m.Name] = m
	end
end

local SHOW_GUIDES = workspace:GetAttribute("ShowVerticalGuides")
if SHOW_GUIDES == nil then SHOW_GUIDES = true end
if COUNTDOWN > 0 then SHOW_GUIDES = false end

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
task.delay(0.25, function() pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- Smooth Spline & Easing Helpers
local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x); return x * x * (3 - 2 * x) end
local function smootherstep(x) x = clamp01(x); return x * x * x * (x * (x * 6 - 15) + 10) end
local function easeOut(x) x = clamp01(x); return 1 - (1 - x) ^ 3 end
local function easeIn(x) x = clamp01(x); return x * x * x end
local function backOut(x) x = clamp01(x); local c = 1.70158; return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2 end
local function lerp(a, b, u) return a + (b - a) * u end
local function V(x, y, z) return Vector3.new(x, y, z) end
local function look(from, at) return CFrame.lookAt(from, at) end
local function nz(s) return math.noise(s, 0.37, 0.91) end

-- Optional Catmull-Rom 3D spline evaluation over array of Vector3 points
local function catmullRom(pts, u)
	u = clamp01(u)
	local n = #pts
	if n == 0 then return Vector3.zero end
	if n == 1 then return pts[1] end
	if n == 2 then return pts[1]:Lerp(pts[2], u) end
	local scaled = u * (n - 1)
	local i = math.clamp(math.floor(scaled) + 1, 1, n - 1)
	local t = scaled - (i - 1)
	local p0 = pts[math.max(1, i - 1)]
	local p1 = pts[i]
	local p2 = pts[math.min(n, i + 1)]
	local p3 = pts[math.min(n, i + 2)]
	local t2, t3 = t * t, t * t * t
	return 0.5 * (
		(2 * p1)
		+ (-p0 + p2) * t
		+ (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2
		+ (-p0 + 3 * p1 - 3 * p2 + p3) * t3
	)
end

-- Frame-rate-independent organic dual-sine handheld breathing
-- amp: 0.0 locked climax, 0.15 intimate dialogue, 0.55 urgent rain sprint
local function handheldBreath(cf, amp, t)
	if not amp or amp <= 0.001 then return cf end
	local tx = (math.sin(t * 1.17) * 0.65 + math.sin(t * 2.63 + 1.1) * 0.35) * amp * 0.16
	local ty = (math.sin(t * 0.93 + 0.7) * 0.70 + math.sin(t * 2.11 + 2.4) * 0.30) * amp * 0.12
	local rz = (math.sin(t * 0.71 + 2.0) * 0.60 + math.sin(t * 1.89) * 0.40) * amp * 0.016
	return cf * CFrame.new(tx, ty, 0) * CFrame.Angles(0, 0, rz)
end

local function shake(cf, amp, t, f)
	f = f or 22
	return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) * CFrame.Angles(0, 0, nz(t * f + 80) * amp * 0.06)
end

----------------------------------------------------------------- 8 Cinematic 9:16 Camera Primitives
-- Strict 9:16 safe-width helper (aspect = 9/16 = 0.5625, inner 80% frame width)
local function safeDist9x16(subjectWidthStuds, fovDeg)
	local fov = math.max(50, fovDeg or 62)
	return (subjectWidthStuds / 0.80) / (2 * math.tan(math.rad(fov / 2)) * 0.5625)
end

-- Pulls camera smoothly back along view ray if closer than safeDist9x16(subjectWidthStuds, fovDeg)
local function ensureSafe9x16(fromPos, lookPos, subjectWidthStuds, fovDeg)
	local need = safeDist9x16(subjectWidthStuds, fovDeg)
	local delta = fromPos - lookPos
	local dist = delta.Magnitude
	if dist < need then
		local dir = (dist > 0.001) and delta.Unit or V(0, 0, 1)
		return lookPos + dir * need
	end
	return fromPos
end

-- 1) pushIn — gentle smootherstep dolly toward lookPos
local function pushIn(fromPos, lookPos, pushStuds, u, swayX)
	local e = smootherstep(u)
	local delta = lookPos - fromPos
	local dir = (delta.Magnitude > 0.001) and delta.Unit or V(0, 0, -1)
	local right = dir:Cross(V(0, 1, 0))
	right = (right.Magnitude > 0.001) and right.Unit or V(1, 0, 0)
	local p = fromPos + dir * (pushStuds * e) + right * ((swayX or 0) * e)
	return look(p, lookPos)
end

-- 2) pullBack — gentle smootherstep dolly back from lookPos
local function pullBack(fromPos, lookPos, pullStuds, u, swayX)
	local e = smootherstep(u)
	local delta = lookPos - fromPos
	local dir = (delta.Magnitude > 0.001) and delta.Unit or V(0, 0, -1)
	local right = dir:Cross(V(0, 1, 0))
	right = (right.Magnitude > 0.001) and right.Unit or V(1, 0, 0)
	local p = fromPos - dir * (pullStuds * e) + right * ((swayX or 0) * e)
	return look(p, lookPos)
end

-- 3) orbitArc — silky circular arc around centerPos
local function orbitArc(centerPos, radius, startDeg, endDeg, heightOffset, u, lookOffset)
	local e = smootherstep(u)
	local ang = math.rad(lerp(startDeg, endDeg, e))
	local pos = centerPos + V(math.sin(ang) * radius, heightOffset or 1.4, math.cos(ang) * radius)
	return look(pos, centerPos + (lookOffset or V(0, 0.8, 0)))
end

-- 4) otsShot — clean centre-9:16 over-the-shoulder framing (3-4 studs behind shoulder!)
local function otsShot(shoulderPos, lookAtPos, backStuds, sideStuds, upStuds, pushStuds, u)
	local delta = lookAtPos - shoulderPos
	local fwd = Vector3.new(delta.X, 0, delta.Z)
	fwd = (fwd.Magnitude > 0.001) and fwd.Unit or V(0, 0, -1)
	local right = fwd:Cross(V(0, 1, 0)).Unit
	local baseCam = shoulderPos - fwd * (backStuds or 3.6) + right * (sideStuds or 1.35) + V(0, upStuds or 0.9, 0)
	return pushIn(baseCam, lookAtPos, pushStuds or 1.4, u, 0)
end

-- 5) povInsert — readable prop close-up locked straight onto front normal of propCF
local function povInsert(propPos, propNormal, distStuds, liftStuds, pushStuds, u)
	local n = (propNormal.Magnitude > 0.001) and propNormal.Unit or V(0, 0, 1)
	local from = propPos + n * (distStuds or 2.8) + V(0, liftStuds or 0.25, 0)
	return pushIn(from, propPos, pushStuds or 0.55, u, 0)
end

-- 6) trackFollow — smooth lateral/trailing track synced to moving target position
local function trackFollow(targetPos, offset, u, lookLead)
	local e = smootherstep(u)
	local p = targetPos + offset
	local tgt = targetPos + (lookLead or V(0, 1.2, 0)) + V(0, 0.05 * math.sin(e * math.pi), 0)
	return look(p, tgt)
end

-- 7) dutchAngle — roll tilt for urgency/tension (e.g. rain sprint)
local function dutchAngle(cf, deg)
	return cf * CFrame.Angles(0, 0, math.rad(deg or 0))
end

local function camPath(p0, p1, a0, a1, u)
	local e = smootherstep(u)
	return look(p0:Lerp(p1, e), a0:Lerp(a1, e))
end

----------------------------------------------------------------- world switching + raycasts
local activeWorld = workspace:FindFirstChild("World")
local rpG = RaycastParams.new()
rpG.FilterType = Enum.RaycastFilterType.Include

local function refreshWalkables()
	local list = {workspace.Terrain}
	if activeWorld then
		for _, d in ipairs(activeWorld:GetDescendants()) do
			if d:GetAttribute("Walkable") then table.insert(list, d) end
		end
	end
	rpG.FilterDescendantsInstances = list
end

local currentWorldName = ""
local function setWorld(worldName)
	if activeWorld and currentWorldName == worldName then return end
	if not worldsBank then
		activeWorld = workspace:FindFirstChild("World")
		refreshWalkables()
		return
	end
	local template = worldsBank:FindFirstChild(worldName)
	if not template then warn("StoryDirector: World not found:", worldName); return end
	if activeWorld then activeWorld:Destroy() end
	activeWorld = template:Clone()
	activeWorld.Name = "World"
	activeWorld.Parent = workspace
	currentWorldName = worldName
	refreshWalkables()
end
refreshWalkables()

local function groundAt(x, z)
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do
	local h = m:FindFirstChildOfClass("Humanoid")
	local r = m:FindFirstChild("HumanoidRootPart")
	HIP[n] = (h and h.HipHeight or 2) + (r and r.Size.Y / 2 or 1)
end

local function yawTo(x, z, tx, tz) return math.deg(math.atan2(-(tx - x), -(tz - z))) end
local function put(n, x, z, yaw, y, extra)
	if not C[n] then return end
	y = y or (groundAt(x, z) + (HIP[n] or 3))
	C[n]:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0) * (extra or CFrame.new()))
end
local function headPos(n)
	local m = C[n]
	if not m then return V(0, 4, 0) end
	local fh = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head")
	return fh and fh.Position or m:GetPivot().Position + V(0, 2, 0)
end

----------------------------------------------------------------- Expressive Acting Helpers
local function aimHead(actorName, targetPos, leanDeg)
	local m = C[actorName]
	if not m then return end
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local p = root.Position
	local yaw = yawTo(p.X, p.Z, targetPos.X, targetPos.Z)
	local pitch = math.clamp(math.deg(math.atan2(targetPos.Y - (p.Y + 1.4), math.max(0.5, Vector2.new(targetPos.X - p.X, targetPos.Z - p.Z).Magnitude))) * 0.25, -10, 10)
	local roll = leanDeg or 0
	m:PivotTo(CFrame.new(p) * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, math.rad(roll)))
end

local function holdProp(actorName, propName, visible)
	local m = C[actorName]
	if not m then return end
	local prop = m:FindFirstChild(propName)
	if not prop then return end
	for _, d in ipairs(prop:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("OrigTransparency") == nil then
				d:SetAttribute("OrigTransparency", d.Transparency)
			end
			d.Transparency = visible and (d:GetAttribute("OrigTransparency") or 0) or 1
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") or d:IsA("Decal") then
			if d:IsA("Decal") then
				d.Transparency = visible and 0 or 1
			else
				d.Enabled = visible
			end
		end
	end
	if prop:IsA("BasePart") then
		if prop:GetAttribute("OrigTransparency") == nil then
			prop:SetAttribute("OrigTransparency", prop.Transparency)
		end
		prop.Transparency = visible and (prop:GetAttribute("OrigTransparency") or 0) or 1
	end
end
local setPropVisible = holdProp

-- Standalone scene prop helper (spawned/placed inside CineFX folder for POV inserts)
local fx = workspace:FindFirstChild("CineFX") or Instance.new("Folder")
fx.Name = "CineFX"; fx.Parent = workspace
local sceneProps = {}
local function clearSceneProps()
	for _, p in pairs(sceneProps) do if p then p:Destroy() end end
	sceneProps = {}
end
local function placeSceneProp(propName, cf, scaleMul)
	if not propsBank then return nil end
	local existing = sceneProps[propName]
	if not existing then
		local tpl = propsBank:FindFirstChild(propName)
		if not tpl then warn("StoryDirector: Prop not found:", propName); return nil end
		existing = tpl:Clone()
		existing.Parent = fx
		sceneProps[propName] = existing
		if scaleMul and math.abs(scaleMul - 1) > 0.01 then
			existing:ScaleTo(existing:GetScale() * scaleMul)
		end
	end
	existing:PivotTo(cf)
	return existing
end

-- Switch YellowNote SurfaceGui between Page 1 (rain confession) and Page 2 (Flight 412 · Gate 6)
local function setYellowNotePage(propModel, pageNum)
	if not propModel then return end
	local p1 = propModel:FindFirstChild("Page1Gui", true)
	local p2 = propModel:FindFirstChild("Page2Gui", true)
	if p1 and p1:IsA("SurfaceGui") then p1.Enabled = (pageNum == 1) end
	if p2 and p2:IsA("SurfaceGui") then p2.Enabled = (pageNum == 2) end
end

-- Smooth sliding automatic airport glass doors (LeftDoor / RightDoor inside AirportTerminal)
local doorOrig = setmetatable({}, {__mode = "k"})
local function setDoorOpen(world, amount01)
	local w = world or activeWorld
	if not w then return end
	local u = smootherstep(amount01)
	local left = w:FindFirstChild("LeftDoor", true)
	local right = w:FindFirstChild("RightDoor", true)
	if left and left:IsA("BasePart") then
		if not doorOrig[left] then doorOrig[left] = left.CFrame end
		left.CFrame = doorOrig[left] * CFrame.new(-4.4 * u, 0, 0)
	end
	if right and right:IsA("BasePart") then
		if not doorOrig[right] then doorOrig[right] = right.CFrame end
		right.CFrame = doorOrig[right] * CFrame.new(4.4 * u, 0, 0)
	end
end

-- Timed PhotoBooth white flash pulse + red camera LED
local function setPhotoFlash(world, intensity01)
	local w = world or activeWorld
	if not w then return end
	local flashPart = w:FindFirstChild("FlashPanel", true)
	if flashPart then
		local pl = flashPart:FindFirstChildOfClass("PointLight")
		if pl then pl.Brightness = intensity01 * 18.0 end
		flashPart.Transparency = lerp(0.95, 0.0, intensity01)
	end
end

----------------------------------------------------------------- faces + auto-blink + 3-voice syllable lip-sync
local blinkStates = {}
local seedCounter = 1
for n in pairs(C) do
	blinkStates[n] = {seed = seedCounter}
	seedCounter += 1
end

local function face(n, expr)
	if not C[n] then return end
	Kit.setFace(C[n], expr, false)
end

local SPEAKER_TO_ACTOR = {
	leo_dialogue = "Actor_Leo",
	maya = "Actor_Maya",
	sister = "Actor_Sister",
}
local lastLipActor = nil
local function syncMouth(t, allowLipSync)
	if not allowLipSync then
		if lastLipActor and C[lastLipActor] then
			Kit.setFace(C[lastLipActor], C[lastLipActor]:GetAttribute("BaseFace") or "smile", true)
			lastLipActor = nil
		end
		return
	end
	local activeSpan = nil
	for _, sp in ipairs(SPEECH_SPANS) do
		if t >= sp.start and t <= sp.end then
			activeSpan = sp
			break
		end
	end
	local targetActor = activeSpan and SPEAKER_TO_ACTOR[activeSpan.speaker] or nil
	if lastLipActor and lastLipActor ~= targetActor and C[lastLipActor] then
		Kit.setFace(C[lastLipActor], C[lastLipActor]:GetAttribute("BaseFace") or "smile", true)
	end
	if targetActor and C[targetActor] then
		-- Sync mouth open/close cadence (~7 Hz) tightly to active word intervals (pause in >0.14s gaps!)
		local inWord = false
		local wordPhase = 0
		if activeSpan.words then
			for _, w in ipairs(activeSpan.words) do
				if t >= w[2] and t <= w[3] then
					inWord = true
					local wd = math.max(0.08, w[3] - w[2])
					wordPhase = (t - w[2]) / wd
					break
				end
			end
		else
			inWord = true
			wordPhase = (t * 6.5) % 1
		end
		local open = inWord and (math.sin(t * 21.0) > -0.15) and (wordPhase < 0.88)
		local rest = C[targetActor]:GetAttribute("BaseFace") or activeSpan.restExpr or "smile"
		Kit.setFace(C[targetActor], open and "talk_open" or rest, true)
		lastLipActor = targetActor
	else
		lastLipActor = nil
	end
end

----------------------------------------------------------------- lighting & 14 cpp-3d-styles presets
local function ensureEffect(className, name)
	local existing = name and Lighting:FindFirstChild(name) or Lighting:FindFirstChildOfClass(className)
	if existing then return existing end
	local e = Instance.new(className)
	if name then e.Name = name end
	e.Parent = Lighting
	return e
end

local atmo  = ensureEffect("Atmosphere", "StoryAtmo")
local bloom = ensureEffect("BloomEffect", "StoryBloom")
local dof   = ensureEffect("DepthOfFieldEffect", "StoryDOF")
local grade = ensureEffect("ColorCorrectionEffect", "Grade")
local rays  = ensureEffect("SunRaysEffect", "StorySunRays")

local loadedPresets = {}
local currentStyle = ""
local function applyStyle(presetName)
	if currentStyle == presetName then return end
	if not PresetsFolder then return end
	local mod = loadedPresets[presetName]
	if not mod then
		local inst = PresetsFolder:FindFirstChild(presetName)
		if not inst then warn("StoryDirector: Preset not found:", presetName); return end
		mod = require(inst)
		loadedPresets[presetName] = mod
	end
	currentStyle = presetName
	Lighting.ClockTime = mod.clockTime or 16.5
	Lighting.Brightness = mod.brightness or 2
	Lighting.Ambient = mod.ambient or Color3.fromRGB(60, 65, 80)
	Lighting.OutdoorAmbient = mod.outdoorAmbient or Color3.fromRGB(90, 95, 110)
	Lighting.ColorShift_Top = mod.colorShiftTop or Color3.new(0, 0, 0)
	Lighting.ColorShift_Bottom = mod.colorShiftBottom or Color3.new(0, 0, 0)
	Lighting.ExposureCompensation = mod.exposureCompensation or 0
	Lighting.ShadowSoftness = mod.shadowSoftness or 0.25

	if mod.atmosphere then
		for k, v in pairs(mod.atmosphere) do atmo[k] = v end
	end
	if mod.bloom then
		bloom.Enabled = true
		for k, v in pairs(mod.bloom) do bloom[k] = v end
	end
	if mod.dof then
		for k, v in pairs(mod.dof) do dof[k] = v end
	end
	if mod.colorCorrection then
		grade.Enabled = true
		for k, v in pairs(mod.colorCorrection) do grade[k] = v end
	end
	if mod.sunRays then
		for k, v in pairs(mod.sunRays) do rays[k] = v end
	end
end

local function setDOF(on, focus, radius, farIntensity)
	dof.Enabled = on
	if on then
		dof.FocusDistance = focus or 10
		dof.InFocusRadius = radius or 6
		dof.FarIntensity = farIntensity or 0.45
	end
end

-- 8) rackFocus — animated DepthOfField pull between two distances
local function rackFocus(dStart, dEnd, farIntensity, u, radius)
	local e = smootherstep(u)
	setDOF(true, lerp(dStart, dEnd, e), radius or 4.5, farIntensity or 0.55)
end

local function focusOnActor(actorName, radius, farIntensity)
	if not C[actorName] or not C[actorName]:FindFirstChild("FaceHead") then return end
	local dist = (cam.CFrame.Position - headPos(actorName)).Magnitude
	setDOF(true, dist, radius or 5.5, farIntensity or 0.42)
end

----------------------------------------------------------------- animation cache (R15 defaults)
local ANIM = {
	idle = "rbxassetid://507766388", run = "rbxassetid://913376220", walk = "rbxassetid://913402848",
	jump = "rbxassetid://507765000", fall = "rbxassetid://507767968", sit = "rbxassetid://2506281703",
	cheer = "rbxassetid://507770677", point = "rbxassetid://507770453", wave = "rbxassetid://507770239",
	laugh = "rbxassetid://507770818", swim = "rbxassetid://913384386",
}
local NOLOOP = {jump = true}
local cache, tracks = {}, {}
local function animatorOf(m)
	local h = m:FindFirstChildOfClass("Humanoid")
	local a = h:FindFirstChildOfClass("Animator")
	if not a then a = Instance.new("Animator"); a.Parent = h end
	return a
end
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key]
		local tr = animatorOf(C[n]):LoadAnimation(a); tr.Looped = not NOLOOP[key]; cache[n][key] = tr
	end
	return cache[n][key]
end
local function play(n, key, speed, fade)
	if not C[n] then return nil end
	local cur = tracks[n]
	if cur and cur.key == key then
		cur.tr:AdjustSpeed((speed or 1) * SPEED)
		return cur.tr
	end
	if cur then cur.tr:Stop(fade or 0.15) end
	local tr = track(n, key)
	tr:Play(fade or 0.15); tr:AdjustSpeed((speed or 1) * SPEED)
	tracks[n] = {key = key, tr = tr}
	return tr
end
do
	local list = {}
	for _, id in pairs(ANIM) do local a = Instance.new("Animation"); a.AnimationId = id; table.insert(list, a) end
	pcall(function() ContentProvider:PreloadAsync(list) end)
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

local function show(list)
	local keep = {}; for _, n in ipairs(list) do keep[n] = true end
	for n, m in pairs(C) do
		if not keep[n] then m:PivotTo(CFrame.new(0, -300, #n * 8)) end
	end
end

----------------------------------------------------------------- weather + particles
local wPart = Instance.new("Part"); wPart.Anchored = true; wPart.CanCollide = false; wPart.CanQuery = false; wPart.Transparency = 1
wPart.Size = V(70, 1, 70); wPart.Parent = fx
local wEmit = Instance.new("ParticleEmitter")
wEmit.Shape = Enum.ParticleEmitterShape.Box; wEmit.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
wEmit.EmissionDirection = Enum.NormalId.Bottom; wEmit.TimeScale = SPEED; wEmit.Parent = wPart

local function setWeather(mode)
	WEATHER_MODE = mode or "none"
	if WEATHER_MODE == "rain" then
		wEmit.Enabled = true; wEmit.Rate = 520; wEmit.Lifetime = NumberRange.new(0.95, 1.35)
		wEmit.Speed = NumberRange.new(44, 58); wEmit.Size = NumberSequence.new(0.08)
		wEmit.Squash = NumberSequence.new(2.35); wEmit.LightEmission = 0.28; wEmit.LightInfluence = 0.4
		wEmit.Color = ColorSequence.new(Color3.fromRGB(185, 222, 255))
		wEmit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	elseif WEATHER_MODE == "heavy_rain" then
		wEmit.Enabled = true; wEmit.Rate = 820; wEmit.Lifetime = NumberRange.new(0.85, 1.2)
		wEmit.Speed = NumberRange.new(54, 68); wEmit.Size = NumberSequence.new(0.10)
		wEmit.Squash = NumberSequence.new(2.8); wEmit.LightEmission = 0.30; wEmit.LightInfluence = 0.35
		wEmit.Color = ColorSequence.new(Color3.fromRGB(175, 215, 255))
		wEmit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	elseif WEATHER_MODE == "snow" then
		wEmit.Enabled = true; wEmit.Rate = 160; wEmit.Lifetime = NumberRange.new(7, 9)
		wEmit.Speed = NumberRange.new(2, 4); wEmit.Size = NumberSequence.new(0.16)
		wEmit.Squash = NumberSequence.new(0); wEmit.LightEmission = 0.4; wEmit.LightInfluence = 0.5
		wEmit.Color = ColorSequence.new(Color3.new(1, 1, 1))
		wEmit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	else
		wEmit.Enabled = false
	end
end
setWeather(WEATHER_MODE)

----------------------------------------------------------------- captions + countdown slate + 9:16 guides
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10; gui.Parent = player.PlayerGui
local cap = Instance.new("TextLabel"); cap.AnchorPoint = Vector2.new(0.5, 0.5); cap.Position = UDim2.fromScale(0.5, 0.666); cap.Size = UDim2.fromScale(0.32, 0.08)
cap.BackgroundTransparency = 1; cap.Font = Enum.Font.GothamBlack; cap.TextScaled = true; cap.RichText = true; cap.TextColor3 = Color3.new(1, 1, 1); cap.Text = ""; cap.Parent = gui
local cst = Instance.new("UIStroke"); cst.Thickness = 3.5; cst.Parent = cap
local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

local flashUI = Instance.new("Frame"); flashUI.Name = "PhotoFlashUI"; flashUI.Size = UDim2.fromScale(1, 1)
flashUI.BackgroundColor3 = Color3.new(1, 1, 1); flashUI.BackgroundTransparency = 1; flashUI.BorderSizePixel = 0; flashUI.ZIndex = 20; flashUI.Parent = gui

local guideGui = Instance.new("ScreenGui"); guideGui.Name = "VerticalGuides9x16"; guideGui.IgnoreGuiInset = true; guideGui.ResetOnSpawn = false; guideGui.DisplayOrder = 50; guideGui.Enabled = SHOW_GUIDES; guideGui.Parent = player.PlayerGui
local barL = Instance.new("Frame"); barL.Name = "LeftBar"; barL.BackgroundColor3 = Color3.new(0, 0, 0); barL.BackgroundTransparency = 0.42; barL.BorderSizePixel = 0; barL.AnchorPoint = Vector2.new(0, 0); barL.Position = UDim2.fromScale(0, 0); barL.Parent = guideGui
local barR = Instance.new("Frame"); barR.Name = "RightBar"; barR.BackgroundColor3 = Color3.new(0, 0, 0); barR.BackgroundTransparency = 0.42; barR.BorderSizePixel = 0; barR.AnchorPoint = Vector2.new(1, 0); barR.Position = UDim2.fromScale(1, 0); barR.Parent = guideGui
local lineL = Instance.new("Frame"); lineL.Size = UDim2.new(0, 1, 1, 0); lineL.AnchorPoint = Vector2.new(1, 0); lineL.Position = UDim2.fromScale(1, 0); lineL.BackgroundColor3 = Color3.new(1, 1, 1); lineL.BackgroundTransparency = 0.55; lineL.BorderSizePixel = 0; lineL.Parent = barL
local lineR = Instance.new("Frame"); lineR.Size = UDim2.new(0, 1, 1, 0); lineR.AnchorPoint = Vector2.new(0, 0); lineR.Position = UDim2.fromScale(0, 0); lineR.BackgroundColor3 = Color3.new(1, 1, 1); lineR.BackgroundTransparency = 0.55; lineR.BorderSizePixel = 0; lineR.Parent = barR
local function updateGuides()
	local sz = guideGui.AbsoluteSize
	if sz.X <= 0 or sz.Y <= 0 then return end
	local cropW = math.floor(sz.Y * (9 / 16))
	local sideW = math.max(0, math.floor((sz.X - cropW) / 2))
	barL.Size = UDim2.fromOffset(sideW, sz.Y)
	barR.Size = UDim2.fromOffset(sideW, sz.Y)
end
guideGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGuides)
updateGuides()

local capsMod = ReplicatedStorage:FindFirstChild("CineCaps")
local CAPS = capsMod and require(capsMod) or {}
local function capAt(t)
	if not SHOW_CAPS or t < 0 or t > END_T - 0.5 then return "", 0 end
	local idx = 0
	for i, c in ipairs(CAPS) do if c[1] <= t then idx = i else break end end
	if idx == 0 then return "", 0 end
	return (CAPS[idx][2]:gsub("(%u[%u%-']+)", '<font color="#FFD838">%1</font>')), t - CAPS[idx][1]
end

----------------------------------------------------------------- API context passed to EpisodeShots
local api = {
	cam = cam, C = C, V = V, look = look, lerp = lerp, clamp01 = clamp01,
	smooth = smooth, smootherstep = smootherstep, easeOut = easeOut, easeIn = easeIn, backOut = backOut,
	catmullRom = catmullRom, handheldBreath = handheldBreath, shake = shake,
	safeDist9x16 = safeDist9x16, ensureSafe9x16 = ensureSafe9x16,
	pushIn = pushIn, pullBack = pullBack, orbitArc = orbitArc, otsShot = otsShot,
	povInsert = povInsert, trackFollow = trackFollow, dutchAngle = dutchAngle, camPath = camPath,
	setWorld = setWorld, getWorld = function() return activeWorld end, groundAt = groundAt,
	HIP = HIP, yawTo = yawTo, put = put, headPos = headPos, aimHead = aimHead,
	face = face, applyStyle = applyStyle, setDOF = setDOF, rackFocus = rackFocus, focusOnActor = focusOnActor,
	holdProp = holdProp, setPropVisible = setPropVisible, clearSceneProps = clearSceneProps, placeSceneProp = placeSceneProp,
	setYellowNotePage = setYellowNotePage, setDoorOpen = setDoorOpen, setPhotoFlash = setPhotoFlash,
	setScreenFlash = function(a01) flashUI.BackgroundTransparency = 1 - clamp01(a01) end,
	play = play, show = show, setWeather = setWeather,
}

local shots = {}
local function shot(t0, enter, update, opts)
	table.insert(shots, {t0 = t0, enter = enter, update = update, opts = opts or {}})
end
api.shot = shot

if EP and EP.build then
	EP.build(api)
else
	shot(0.0, function()
		setWorld("WetNeonStreet")
		applyStyle("WetNeon503")
		setWeather("rain")
		setDOF(false)
	end, function(t, lt, d)
		cam.FieldOfView = 52
		cam.CFrame = handheldBreath(pushIn(V(0, 4.5, 22), V(0, 3.0, 0), 6.0, lt / d), 0.15, t)
	end)
end

table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable

-- Pre-roll initialization before t = 0 so the VERY first visible frame after countdown is already settled!
local function initShotAt(targetT)
	local i = 1
	for k, s in ipairs(shots) do if s.t0 <= targetT then i = k end end
	if shots[i] and shots[i].enter then
		shots[i].enter()
	end
	local s = shots[i]
	local d = math.max(0.01, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	if s and s.update then s.update(targetT, math.max(0, targetT - s.t0), d) end
	return i
end

local cur = initShotAt(START_AT)
local t0 = os.clock()
local startT = START_AT - (COUNTDOWN + 0.35)
local doneFlag = false
print(string.format("CINE_INIT startAt=%.2f shots=%d speechSpans=%d endT=%.2f", START_AT, #shots, #SPEECH_SPANS, END_T))

RunService.RenderStepped:Connect(function()
	local t = startT + (os.clock() - t0) * SPEED
	if t < START_AT then
		black.Visible = (COUNTDOWN > 0)
		cd.Text = (t < START_AT - 0.35) and tostring(math.ceil(START_AT - t - 0.35)) or ""
		wPart.Position = cam.CFrame.Position + V(0, 22, 0)
		return
	end
	black.Visible = false
	if t > END_T then
		if not doneFlag then doneFlag = true; print("CINE_DONE") end
		return
	end

	local i = 1
	for k, s in ipairs(shots) do if s.t0 <= t then i = k end end
	if i ~= cur then
		cur = i
		flashUI.BackgroundTransparency = 1
		if shots[i].enter then shots[i].enter() end
		print(string.format("CINE_SHOT %d at %.2f", i, t))
	end
	local s = shots[i]
	local d = math.max(0.01, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	s.update(t, t - s.t0, d)

	-- 3-voice syllable-synced mouth animation (skipped only on narrator lines or explicit opts.noLipSync)
	syncMouth(t, not s.opts.noLipSync)

	-- Auto-blink every 2.8 - 4.5 s across all cast actors
	if DrawFacePlus then
		for n, m in pairs(C) do
			DrawFacePlus.autoBlinkUpdate(m, t, blinkStates[n], Kit.setFace)
		end
	end

	local txt, age = capAt(t)
	cap.Text = txt
	local p = backOut(age / 0.16)
	cap.Size = UDim2.fromScale(0.32 * (1.15 - 0.15 * p), 0.08 * (1.15 - 0.15 * p))
	wPart.Position = cam.CFrame.Position + V(0, 22, 0)
end)
