-- StoryDirector: LocalScript for StarterPlayer.StarterPlayerScripts.StoryDirector
-- Upgraded deterministic timeline engine (roblox-story-cinema):
--   • Reusable Actors/ + Worlds/ + 14 cpp-3d-styles StylePresets/
--   • Whisper JSON timing support + self-contained enter(state) for CineStartAt partial re-records
--   • 65-70% gentle ease push-ins via pushIn(), plus tracks/locked/rack-DOF
--   • Automatic 2.8 - 4.5 s blinking + expression cues via DrawFacePlus
--   • Built-in WeatherMode ("none" | "rain" | "snow"), black countdown slate & OBS 60 fps sync
--
-- Workspace attributes:
--   CineStartAt (0), Countdown (5), ShowCaptions (false when burning ASS in post),
--   CineSpeed (1), WeatherMode ("none"|"rain"|"snow")
-- Required ReplicatedStorage modules:
--   CastKit, DrawFacePlus, StylePresets (Folder of 14 presets), CineCaps (optional)
-- Required Workspace folders:
--   Cast (or ReplicatedStorage.Actors cloned into Workspace.Cast), Worlds (or ActiveWorld)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local SHOW_CAPS = workspace:GetAttribute("ShowCaptions")
if SHOW_CAPS == nil then SHOW_CAPS = false end -- Default false: crisp ASS burned in post via finish_master.py
local COUNTDOWN = workspace:GetAttribute("Countdown") or 5
local WEATHER_MODE = workspace:GetAttribute("WeatherMode") or "none"
local END_T = 20.0 -- EDIT: set to voiceover length + ~0.8s

local sm = ReplicatedStorage:FindFirstChild("StoryModules")
local Kit = require((sm and sm:FindFirstChild("CastKit")) or ReplicatedStorage:WaitForChild("CastKit"))
local DrawFacePlusMod = (sm and sm:FindFirstChild("DrawFacePlus")) or ReplicatedStorage:FindFirstChild("DrawFacePlus")
local DrawFacePlus = DrawFacePlusMod and require(DrawFacePlusMod)
local PresetsFolder = (sm and sm:FindFirstChild("StylePresets")) or ReplicatedStorage:FindFirstChild("StylePresets")
local castF = workspace:WaitForChild("Cast")
local worldsBank = ReplicatedStorage:FindFirstChild("Worlds")

local C = {}
for _, name in ipairs({"Actor_Leo", "Actor_Maya"}) do
	local m = castF:WaitForChild(name, 10)
	if m then
		m:WaitForChild("Humanoid", 10)
		m:WaitForChild("HumanoidRootPart", 10)
		m:WaitForChild("FaceHead", 10)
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
if COUNTDOWN > 0 then SHOW_GUIDES = false end -- Auto-hide guides on real recording takes

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
task.delay(0.25, function() pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- helpers
local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x); return x * x * (3 - 2 * x) end
local function easeOut(x) x = clamp01(x); return 1 - (1 - x) ^ 3 end
local function backOut(x) x = clamp01(x); local c = 1.70158; return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2 end
local function lerp(a, b, u) return a + (b - a) * u end
local function V(x, y, z) return Vector3.new(x, y, z) end
local function look(from, at) return CFrame.lookAt(from, at) end
local function nz(s) return math.noise(s, 0.37, 0.91) end
local function shake(cf, amp, t, f)
	f = f or 22
	return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) * CFrame.Angles(0, 0, nz(t * f + 80) * amp * 0.06)
end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

-- Signature 65-70% storytelling grammar: gentle ease push-in toward lookAt point
local function pushIn(fromPos, lookPos, pushStuds, u, swayX)
	local dir = (lookPos - fromPos).Unit
	local right = dir:Cross(Vector3.new(0, 1, 0)).Unit
	local p = fromPos + dir * (pushStuds * smooth(u)) + right * ((swayX or 0) * smooth(u))
	return look(p, lookPos)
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

local function setWorld(worldName)
	if activeWorld and activeWorld.Name == worldName then return end
	if workspace:FindFirstChild("World") and not worldsBank then
		activeWorld = workspace.World
		refreshWalkables()
		return
	end
	if not worldsBank then return end
	local template = worldsBank:FindFirstChild(worldName)
	if not template then warn("StoryDirector: World not found:", worldName); return end
	if activeWorld then activeWorld:Destroy() end
	activeWorld = template:Clone()
	activeWorld.Name = "World"
	activeWorld.Parent = workspace
	refreshWalkables()
end
refreshWalkables()

local function groundAt(x, z)
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do
	local h = m:WaitForChild("Humanoid", 5)
	local r = m:WaitForChild("HumanoidRootPart", 5)
	HIP[n] = (h and h.HipHeight or 2) + (r and r.Size.Y / 2 or 1)
end
local function yawTo(x, z, tx, tz) return math.deg(math.atan2(-(tx - x), -(tz - z))) end
local function put(n, x, z, yaw, y, extra)
	y = y or (groundAt(x, z) + HIP[n])
	C[n]:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0) * (extra or CFrame.new()))
end
local function headPos(n) return C[n].FaceHead.Position end

----------------------------------------------------------------- faces + auto-blink + optional talk lip-sync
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

local function setTalking(n, isTalking, t, fallbackExpr)
	if not C[n] then return end
	if isTalking then
		local open = (math.floor(t * 9) % 2) == 0
		Kit.setFace(C[n], open and "talk_open" or (fallbackExpr or "smile"), true)
	else
		Kit.setFace(C[n], fallbackExpr or (C[n]:GetAttribute("BaseFace") or "smile"), true)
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
local function applyStyle(presetName)
	if not PresetsFolder then return end
	local mod = loadedPresets[presetName]
	if not mod then
		local inst = PresetsFolder:FindFirstChild(presetName)
		if not inst then warn("StoryDirector: Preset not found:", presetName); return end
		mod = require(inst)
		loadedPresets[presetName] = mod
	end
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

-- Optical close-up DoF locked continuously onto an actor's FaceHead distance
local function focusOnActor(actorName, radius, farIntensity)
	if not C[actorName] or not C[actorName]:FindFirstChild("FaceHead") then return end
	local dist = (cam.CFrame.Position - headPos(actorName)).Magnitude
	setDOF(true, dist, radius or 6, farIntensity or 0.45)
end

-- Toggle handheld/shoulder prop visibility (e.g. hide YellowUmbrella inside cafe scenes)
local function setPropVisible(actorName, propName, visible)
	local m = C[actorName]
	if not m then return end
	local prop = m:FindFirstChild(propName)
	if not prop then return end
	for _, d in ipairs(prop:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = visible and (d:GetAttribute("OrigTransparency") or 0) or 1
		end
	end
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
	local cur = tracks[n]
	if cur and cur.key == key then return cur.tr end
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

----------------------------------------------------------------- BillboardGui device tags (UIScale 100px cap fix)
local TAGS, TAGSCALE, popT = {}, {}, {}
local BASE = 1.9
for n, m in pairs(C) do
	local tg = m:FindFirstChild("LifeTag")
	if tg then
		TAGS[n] = tg
		local num = tg.Num
		num.TextScaled = false; num.TextSize = 100
		num.AnchorPoint = Vector2.new(0.5, 0.5); num.Position = UDim2.fromScale(0.5, 0.5); num.Size = UDim2.fromOffset(110, 110)
		local us = num:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		us.Parent = num; TAGSCALE[n] = us
	end
end
local function show(list)
	local keep = {}; for _, n in ipairs(list) do keep[n] = true end
	for n, m in pairs(C) do
		if TAGS[n] and not keep[n] then TAGS[n].Enabled = false end
		if not keep[n] then m:PivotTo(CFrame.new(0, -300, #n * 8)) end
	end
end

----------------------------------------------------------------- weather + particles
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local wPart = Instance.new("Part"); wPart.Anchored = true; wPart.CanCollide = false; wPart.CanQuery = false; wPart.Transparency = 1
wPart.Size = V(70, 1, 70); wPart.Parent = fx
local wEmit = Instance.new("ParticleEmitter")
wEmit.Shape = Enum.ParticleEmitterShape.Box; wEmit.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
wEmit.EmissionDirection = Enum.NormalId.Bottom; wEmit.TimeScale = SPEED; wEmit.Parent = wPart

local function setWeather(mode)
	WEATHER_MODE = mode or "none"
	if WEATHER_MODE == "rain" then
		wEmit.Enabled = true; wEmit.Rate = 480; wEmit.Lifetime = NumberRange.new(1.0, 1.4)
		wEmit.Speed = NumberRange.new(42, 56); wEmit.Size = NumberSequence.new(0.08)
		wEmit.Squash = NumberSequence.new(2.2); wEmit.LightEmission = 0.25; wEmit.LightInfluence = 0.4
		wEmit.Color = ColorSequence.new(Color3.fromRGB(185, 220, 255))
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

local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- captions + countdown slate
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10; gui.Parent = player.PlayerGui
local cap = Instance.new("TextLabel"); cap.AnchorPoint = Vector2.new(0.5, 0.5); cap.Position = UDim2.fromScale(0.5, 0.666); cap.Size = UDim2.fromScale(0.32, 0.08)
cap.BackgroundTransparency = 1; cap.Font = Enum.Font.GothamBlack; cap.TextScaled = true; cap.RichText = true; cap.TextColor3 = Color3.new(1, 1, 1); cap.Text = ""; cap.Parent = gui
local cst = Instance.new("UIStroke"); cst.Thickness = 3.5; cst.Parent = cap
local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

-- Toggleable centre 9:16 crop guide bars (visible in preview when ShowVerticalGuides=true & Countdown==0)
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

----------------------------------------------------------------- SHOTS (override per episode!)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Example template shot (replace with episode Whisper timestamps!)
shot(0.0, function()
	setWorld("WetNeonStreet")
	applyStyle("WetNeon503")
	setWeather("rain")
	setDOF(false)
end, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = pushIn(V(0, 4.5, 22), V(0, 3.0, 0), 6.0, lt / d)
end)

----------------------------------------------------------------- main loop
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
local cur = nil
local t0 = os.clock()
local startT = START_AT - (COUNTDOWN + 0.35)
local doneFlag = false

RunService.RenderStepped:Connect(function()
	local t = startT + (os.clock() - t0) * SPEED
	if t < START_AT then
		black.Visible = true
		cd.Text = (t < START_AT - 0.35) and tostring(math.ceil(START_AT - t - 0.35)) or ""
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
		if shots[i].enter then shots[i].enter() end
		print(string.format("CINE_SHOT %d at %.2f", i, t))
	end
	local s = shots[i]
	local d = math.max(0.01, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	s.update(t, t - s.t0, d)

	-- Auto-blink every 2.8 - 4.5 s across all cast actors
	if DrawFacePlus then
		for n, m in pairs(C) do
			DrawFacePlus.autoBlinkUpdate(m, t, blinkStates[n], Kit.setFace)
		end
	end

	for n, tg in pairs(TAGS) do
		if tg.Enabled and TAGSCALE[n] then TAGSCALE[n].Scale = tg.AbsoluteSize.Y / 110 end
	end
	for n, pt in pairs(popT) do
		local k = (t - pt) / 0.4
		local sc = (k >= 0 and k < 1) and (1 + 0.7 * (1 - backOut(k))) or 1
		if TAGS[n] then TAGS[n].Size = UDim2.fromScale(BASE * sc, BASE * sc) end
		if k >= 1 then popT[n] = nil end
	end

	local txt, age = capAt(t)
	cap.Text = txt
	local p = backOut(age / 0.16)
	cap.Size = UDim2.fromScale(0.32 * (1.15 - 0.15 * p), 0.08 * (1.15 - 0.15 * p))
	wPart.Position = cam.CFrame.Position + V(0, 22, 0)
end)
