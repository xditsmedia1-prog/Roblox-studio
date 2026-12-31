-- CastKit: ModuleScript for ReplicatedStorage.CastKit (roblox-story-cinema)
-- Builds blocky R15 characters with classic heads (so 2D face decals & DrawFacePlus work),
-- classic catalog clothing (0-credit Route B default), optional ForgeGUI template overrides,
-- safe script-stripping for free Creator Store models, and a floating BillboardGui device (LifeTag).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Kit = {}

-- Illustrated 512x512 face decals (FaceLibrary) take priority; DrawFacePlus is automatic fallback.
Kit.Faces = {}
do
	local sm = RS:FindFirstChild("StoryModules")
	local fl = (sm and sm:FindFirstChild("FaceLibrary")) or RS:FindFirstChild("FaceLibrary")
	if fl and fl:IsA("ModuleScript") then
		local ok, tbl = pcall(require, fl)
		if ok and type(tbl) == "table" then
			for k, v in pairs(tbl) do Kit.Faces[k] = v end
		end
	end
end

local function getFaceDrawer()
	local sm = RS:FindFirstChild("StoryModules")
	local m = (sm and (sm:FindFirstChild("DrawFacePlus") or sm:FindFirstChild("DrawFace")))
		or RS:FindFirstChild("DrawFacePlus") or RS:FindFirstChild("DrawFace")
	return m and require(m) or nil
end

-- SECURITY: strip every Script/LocalScript/ModuleScript inside inserted free Creator Store models.
function Kit.stripScripts(instance)
	local removed = 0
	for _, d in ipairs(instance:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("ModuleScript") then
			d:Destroy()
			removed += 1
		end
	end
	return removed
end

-- Anchor all BaseParts and optionally mark Walkable for StoryDirector raycasts.
function Kit.prepProp(model, targetHeight, walkable)
	Kit.stripScripts(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			if walkable then
				d:SetAttribute("Walkable", true)
			end
		end
	end
	if targetHeight then
		local _, sz = model:GetBoundingBox()
		if sz.Y > 0.001 then
			model:ScaleTo(model:GetScale() * (targetHeight / sz.Y))
		end
	end
	return model
end

-- Replace default dynamic head (which ignores decals) with classic head part carrying a front Decal.
function Kit.classicHead(m, skin)
	local head = m:FindFirstChild("Head")
	if not head then return nil end
	if m:FindFirstChild("FaceHead") then return m.FaceHead end
	head.Transparency = 1
	local fc = head:FindFirstChildOfClass("FaceControls")
	if fc then fc:Destroy() end
	local p = Instance.new("Part")
	p.Name = "FaceHead"
	p.Size = Vector3.new(1.2, 1.2, 1.2)
	p.Color = skin
	p.CanCollide = false
	p.Massless = true
	p.CFrame = head.CFrame
	local sm = Instance.new("SpecialMesh")
	sm.MeshType = Enum.MeshType.Head
	sm.Scale = Vector3.new(1.25, 1.25, 1.25)
	sm.Parent = p
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Face = Enum.NormalId.Front
	face.Texture = Kit.Faces.smile or ""
	face.Parent = p
	local w = Instance.new("WeldConstraint")
	w.Part0 = head
	w.Part1 = p
	w.Parent = p
	p.Parent = m
	return p
end

-- Set character expression. Image decal if Kit.Faces[name] exists, otherwise DrawFacePlus SurfaceGui.
-- isBlinkOverlay=true lets StoryDirector blink without overwriting the actor's BaseFace attribute.
function Kit.setFace(m, name, isBlinkOverlay)
	local fh = m:FindFirstChild("FaceHead")
	if not fh then return end
	if not isBlinkOverlay then
		m:SetAttribute("BaseFace", name)
	end
	if m:GetAttribute("Face") == name then return end
	m:SetAttribute("Face", name)
	local id = Kit.Faces[name] or (tostring(name):find("rbxassetid") and name)
	local drawer = getFaceDrawer()
	if id then
		fh.face.Transparency = 0
		fh.face.Texture = id
		local plate = m:FindFirstChild("FacePlate")
		if plate and plate:FindFirstChild("Face") then
			plate.Face.Enabled = false
		end
	elseif drawer then
		drawer.draw(m, name)
		local plate = m:FindFirstChild("FacePlate")
		if plate and plate:FindFirstChild("Face") then
			plate.Face.Enabled = true
		end
	end
end

-- cfg: hair, hat, neck (catalog asset ids as strings),
--      shirtId, pantsId (numeric Roblox catalog Classic Shirt / Classic Pants ids, 0-credit Route B),
--      shirt, pants (rbxassetid strings of uploaded 585x559 templates, optional),
--      skin (Color3), height/width/headScale, lives (optional device value), numColor, showTag (default false)
function Kit.make(name, cfg)
	cfg = cfg or {}
	local hd = Instance.new("HumanoidDescription")
	local skin = cfg.skin or Color3.fromRGB(234, 184, 146)
	hd.HeadColor = skin
	hd.LeftArmColor = skin
	hd.RightArmColor = skin
	hd.TorsoColor = cfg.torsoColor or skin
	hd.LeftLegColor = cfg.legColor or skin
	hd.RightLegColor = cfg.legColor or skin
	hd.HairAccessory = cfg.hair or ""
	hd.HatAccessory = cfg.hat or ""
	hd.NeckAccessory = cfg.neck or ""
	hd.BodyTypeScale = 0
	hd.ProportionScale = 0
	hd.HeightScale = cfg.height or 1
	hd.WidthScale = cfg.width or 1
	hd.HeadScale = cfg.headScale or 1
	hd.DepthScale = 1
	if cfg.shirtId then hd.Shirt = cfg.shirtId end
	if cfg.pantsId then hd.Pants = cfg.pantsId end

	local m = Players:CreateHumanoidModelFromDescription(hd, Enum.HumanoidRigType.R15)
	m.Name = name
	if cfg.shirt then
		local s = Instance.new("Shirt"); s.ShirtTemplate = cfg.shirt; s.Parent = m
	end
	if cfg.pants then
		local p = Instance.new("Pants"); p.PantsTemplate = cfg.pants; p.Parent = m
	end
	local anim = m:FindFirstChild("Animate")
	if anim then anim:Destroy() end
	Kit.classicHead(m, skin)
	Kit.setFace(m, cfg.face or "smile")
	m.HumanoidRootPart.Anchored = true

	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	-- Optional floating "device" BillboardGui (LifeTag) — always created so StoryDirector can toggle it
	local bb = Instance.new("BillboardGui")
	bb.Name = "LifeTag"
	bb.Size = UDim2.fromScale(1.9, 1.9)
	bb.StudsOffset = Vector3.new(0, 1.9, 0)
	bb.LightInfluence = 0
	bb.AlwaysOnTop = false
	bb.Adornee = m.FaceHead
	bb.MaxDistance = 400
	bb.Enabled = (cfg.showTag == true) or (cfg.lives ~= nil)
	local t = Instance.new("TextLabel")
	t.Name = "Num"
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.Text = tostring(cfg.lives or "")
	t.TextColor3 = cfg.numColor or Color3.new(1, 1, 1)
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Color = Color3.fromRGB(40, 60, 120)
	st.Transparency = 0.2
	st.Parent = t
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 230, 255))
	g.Rotation = 90
	g.Parent = t
	t.Parent = bb
	bb.Parent = m
	return m
end

function Kit.ground(pos, extraWalkables)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	local list = {workspace.Terrain}
	if extraWalkables then
		for _, w in ipairs(extraWalkables) do table.insert(list, w) end
	end
	rp.FilterDescendantsInstances = list
	local r = workspace:Raycast(pos + Vector3.new(0, 80, 0), Vector3.new(0, -200, 0), rp)
	return r and r.Position.Y or 0
end

-- Stand a character on the ground at pos, facing yawDeg (0 = facing -Z, 180 = facing +Z)
function Kit.place(m, pos, yawDeg, extraWalkables)
	local hum = m:FindFirstChildOfClass("Humanoid")
	local y = Kit.ground(pos, extraWalkables) + hum.HipHeight + m.HumanoidRootPart.Size.Y / 2
	m:PivotTo(CFrame.new(pos.X, y, pos.Z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0))
end

return Kit
