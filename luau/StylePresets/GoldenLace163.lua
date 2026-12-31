-- StylePreset #163: Sunlight through moving lace (Awe)
-- Adapted from cpp-3d-styles recipe #163 for Roblox Future lighting
return {
	id = 163,
	name = "Sunlight through moving lace",
	mood = "Awe",
	clockTime = 17.6,
	brightness = 2.6,
	ambient = Color3.fromRGB(96, 74, 56),
	outdoorAmbient = Color3.fromRGB(124, 96, 72),
	colorShiftTop = Color3.fromRGB(255, 196, 120),
	colorShiftBottom = Color3.fromRGB(84, 66, 58),
	exposureCompensation = 0.14,
	shadowSoftness = 0.24,
	atmosphere = {
		Density = 0.3,
		Offset = 0.12,
		Color = Color3.fromRGB(242, 188, 136),
		Decay = Color3.fromRGB(168, 112, 78),
		Glare = 0.55,
		Haze = 1.4,
	},
	bloom = {
		Intensity = 0.38,
		Size = 26,
		Threshold = 1.35,
	},
	dof = {
		Enabled = true,
		FocusDistance = 12,
		InFocusRadius = 6,
		FarIntensity = 0.3,
	},
	colorCorrection = {
		Brightness = 0.04,
		Contrast = 0.12,
		Saturation = 0.16,
		TintColor = Color3.fromRGB(255, 236, 208),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.18,
		Spread = 0.8,
	},
}
