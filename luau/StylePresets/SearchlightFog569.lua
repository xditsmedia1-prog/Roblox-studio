-- StylePreset #569: Searchlight in sea fog (Tense)
-- Adapted from cpp-3d-styles recipe #569 for Roblox Future lighting
return {
	id = 569,
	name = "Searchlight in sea fog",
	mood = "Tense",
	clockTime = 1.5,
	brightness = 1.2,
	ambient = Color3.fromRGB(24, 38, 54),
	outdoorAmbient = Color3.fromRGB(36, 54, 74),
	colorShiftTop = Color3.fromRGB(162, 202, 232),
	colorShiftBottom = Color3.fromRGB(18, 28, 40),
	exposureCompensation = 0.06,
	shadowSoftness = 0.3,
	atmosphere = {
		Density = 0.52,
		Offset = 0.22,
		Color = Color3.fromRGB(76, 102, 126),
		Decay = Color3.fromRGB(32, 48, 66),
		Glare = 0.55,
		Haze = 2.6,
	},
	bloom = {
		Intensity = 0.55,
		Size = 28,
		Threshold = 1.15,
	},
	dof = {
		Enabled = true,
		FocusDistance = 14,
		InFocusRadius = 6,
		FarIntensity = 0.45,
	},
	colorCorrection = {
		Brightness = -0.04,
		Contrast = 0.18,
		Saturation = -0.28,
		TintColor = Color3.fromRGB(202, 226, 246),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.1,
		Spread = 0.6,
	},
}
