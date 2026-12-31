-- DrawFacePlus: ModuleScript for ReplicatedStorage.DrawFacePlus (0-credit Route B)
-- Extends roblox-story-shorts DrawFace.lua with:
--   smile, laugh, sad, scared, determined, shocked, blink, shy_blush, aged, talk_open
-- Plus reusable deterministic auto-blink helper (2.8 - 4.5 s interval, 0.12 s closed duration).
-- Draws crisp classic expressions on a welded transparent FacePlate SurfaceGui (no uploads needed).
local F = {}

local INK   = Color3.fromRGB(20, 20, 24)
local WHITE = Color3.new(1, 1, 1)
local BLUSH = Color3.fromRGB(242, 128, 138)
local GREY  = Color3.fromRGB(168, 172, 182)
local CREASE = Color3.fromRGB(130, 95, 78)

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = INK
	for k, v in pairs(props) do f[k] = v end
	f.Parent = parent
	return f
end

local function round(f, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(1, 0)
	c.Parent = f
	return f
end

local function canvas(m)
	local head = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head")
	local plate = m:FindFirstChild("FacePlate")
	if not plate then
		plate = Instance.new("Part")
		plate.Name = "FacePlate"
		plate.Size = Vector3.new(1.05, 1.0, 0.05)
		plate.Transparency = 1
		plate.CanCollide = false
		plate.CanQuery = false
		plate.Massless = true
		plate.CastShadow = false
		-- sits just outside classic head mesh (FaceHead is 1.2 studs with 1.25x SpecialMesh Head)
		plate.CFrame = head.CFrame * CFrame.new(0, -0.03, -(head.Size.Z * 0.5 + 0.13))
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = plate
		w.Parent = plate
		plate.Parent = m

		local sg = Instance.new("SurfaceGui")
		sg.Name = "Face"
		sg.Face = Enum.NormalId.Front
		sg.CanvasSize = Vector2.new(200, 190)
		sg.LightInfluence = 0.85
		sg.Parent = plate
	end
	local d = head:FindFirstChild("face")
	if d then d.Transparency = 1 end
	local sg = plate.Face
	sg:ClearAllChildren()
	return sg
end

-- Table format: { eyeH, browTilt, browY, mouthKind, options }
-- Note: browRotation = -browTilt * side (+tilt = angry/determined, -tilt = sad/scared)
local EXPR = {
	smile      = {28,   0,  -1, "smile",      {shine = true}},
	laugh      = {10,   0,  -4, "laugh",      {}},
	sad        = {26, -18,   2, "frown",      {shine = true}},
	scared     = {34, -16,  -8, "open",       {}},
	determined = {22,  20,   4, "flat",       {shine = true}},
	shocked    = {36,   0, -10, "o",          {}},
	blink      = { 5,   0,   1, "smile_soft", {closedEyes = true}},
	shy_blush  = {24, -10,   2, "smile_soft", {shine = true, blush = true}},
	aged       = {24,  -4,   1, "smile_soft", {browColor = GREY, wrinkles = true}},
	talk_open  = {28,   0,  -2, "talk",       {shine = true}},
}

-- Expressions that should NOT trigger auto-blink (eyes already closed or wide shock)
local NO_AUTO_BLINK = {
	blink = true,
	laugh = true,
	shocked = true,
	scared = true,
}

function F.expressions()
	local list = {}
	for k in pairs(EXPR) do table.insert(list, k) end
	table.sort(list)
	return list
end

function F.draw(m, name)
	local e = EXPR[name] or EXPR.smile
	local opt = e[5] or {}
	local sg = canvas(m)
	local browColor = opt.browColor or INK

	for side = -1, 1, 2 do
		local x = 100 + side * 34
		if opt.closedEyes then
			-- Crisp curved closed blink lid
			round(frame(sg, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x, 75),
				Size = UDim2.fromOffset(24, 6),
				Rotation = side * 4,
			}), UDim.new(1, 0))
		else
			local eye = round(frame(sg, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x, 72),
				Size = UDim2.fromOffset(17, e[1]),
			}))
			if opt.shine and e[1] >= 18 then
				round(frame(eye, {
					BackgroundColor3 = WHITE,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.64, 0.28),
					Size = UDim2.fromOffset(5, 5),
				}))
			end
		end

		-- Eyebrows
		frame(sg, {
			BackgroundColor3 = browColor,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, 40 + e[3]),
			Size = UDim2.fromOffset(30, opt.wrinkles and 8 or 7),
			Rotation = -e[2] * side,
		})

		-- Optional rosy cheeks (shy_blush)
		if opt.blush then
			local ch = round(frame(sg, {
				BackgroundColor3 = BLUSH,
				BackgroundTransparency = 0.28,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x + side * 12, 103),
				Size = UDim2.fromOffset(28, 15),
			}))
			-- Tiny classic anime blush ticks
			for t = -1, 1 do
				frame(ch, {
					BackgroundColor3 = Color3.fromRGB(224, 92, 108),
					BackgroundTransparency = 0.35,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(14 + t * 6, 7),
					Size = UDim2.fromOffset(2, 7),
					Rotation = 16,
				})
			end
		end

		-- Optional subtle aged creases (under-eye + gentle crow's feet)
		if opt.wrinkles then
			round(frame(sg, {
				BackgroundColor3 = CREASE,
				BackgroundTransparency = 0.45,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x, 94),
				Size = UDim2.fromOffset(20, 3),
			}))
			round(frame(sg, {
				BackgroundColor3 = CREASE,
				BackgroundTransparency = 0.50,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x + side * 18, 72),
				Size = UDim2.fromOffset(8, 2),
				Rotation = side * 18,
			}))
			round(frame(sg, {
				BackgroundColor3 = CREASE,
				BackgroundTransparency = 0.55,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x + side * 17, 79),
				Size = UDim2.fromOffset(7, 2),
				Rotation = side * -12,
			}))
		end
	end

	-- Optional subtle forehead laugh lines for aged expression
	if opt.wrinkles then
		for k = 0, 1 do
			round(frame(sg, {
				BackgroundColor3 = CREASE,
				BackgroundTransparency = 0.62,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(100, 18 + k * 7),
				Size = UDim2.fromOffset(44 - k * 10, 2),
			}))
		end
	end

	-- Mouths
	local kind = e[4]
	if kind == "smile" or kind == "frown" or kind == "smile_soft" then
		local isSoft = (kind == "smile_soft")
		local w = isSoft and 54 or 78
		local h = isSoft and 18 or 26
		local y = (kind == "frown") and 136 or (isSoft and 126 or 128)
		local clip = frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromOffset(100, y),
			Size = UDim2.fromOffset(w, h),
		})
		local ring = round(frame(clip, {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(w - 8, h * 2),
			Position = UDim2.fromOffset(4, (kind == "frown") and 0 or -h),
		}))
		local s = Instance.new("UIStroke")
		s.Thickness = isSoft and 5 or 7
		s.Color = INK
		s.Parent = ring
	elseif kind == "laugh" then
		local clip = frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromOffset(100, 112),
			Size = UDim2.fromOffset(84, 42),
		})
		round(frame(clip, {Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(0, -42)}))
		frame(clip, {BackgroundColor3 = WHITE, Size = UDim2.fromOffset(60, 9), Position = UDim2.fromOffset(12, 0)})
	elseif kind == "open" then
		round(frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(100, 138),
			Size = UDim2.fromOffset(46, 34),
		}), UDim.new(0.5, 0))
	elseif kind == "talk" then
		local mFrame = round(frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(100, 134),
			Size = UDim2.fromOffset(38, 24),
		}), UDim.new(0.45, 0))
		frame(mFrame, {
			BackgroundColor3 = WHITE,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.08),
			Size = UDim2.fromOffset(24, 5),
		})
	elseif kind == "o" then
		round(frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(100, 140),
			Size = UDim2.fromOffset(24, 30),
		}))
	else
		round(frame(sg, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(100, 136),
			Size = UDim2.fromOffset(52, 8),
		}), UDim.new(0, 4))
	end
end

-- Reusable deterministic auto-blink state updater (2.8 - 4.5 s interval, 0.12 s blink)
-- Pass per-actor blinkState table ({nextAt=..., endAt=..., seed=...}) and global voiceover time t.
function F.autoBlinkUpdate(model, t, state, kitSetFace)
	if not model or not state then return end
	local base = model:GetAttribute("BaseFace") or model:GetAttribute("Face") or "smile"
	if NO_AUTO_BLINK[base] then
		if state.blinking then
			state.blinking = false
			kitSetFace(model, base, true)
		end
		return
	end
	if not state.nextAt then
		local offset = ((state.seed or 1) * 1.37) % 1.7
		state.nextAt = t + 2.8 + offset
		state.endAt = 0
		state.blinking = false
	end
	if (not state.blinking) and t >= state.nextAt then
		state.blinking = true
		state.endAt = t + 0.12
		-- Temporarily swap to blink while preserving BaseFace!
		kitSetFace(model, "blink", true)
	elseif state.blinking and t >= state.endAt then
		state.blinking = false
		local r = math.abs(math.sin((state.seed or 1) * 12.9898 + t * 7.13))
		state.nextAt = t + 2.8 + r * 1.7 -- strictly 2.8 - 4.5 s!
		kitSetFace(model, base, true)
	end
end

return F
