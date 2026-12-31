-- StylePreset #503: Wet streets at night (Dreamlike)
-- Adapted from cpp-3d-styles recipe #503 for Roblox Future lighting
return {
	id = 503,
	name = "Wet streets at night",
	mood = "Dreamlike",
	clockTime = 0.6,
	brightness = 1.4,
	ambient = Color3.fromRGB(28, 44, 68),
	outdoorAmbient = Color3.fromRGB(42, 68, 96),
	colorShiftTop = Color3.fromRGB(36, 92, 130),
	colorShiftBottom = Color3.fromRGB(18, 30, 48),
	exposureCompensation = 0.15,
	shadowSoftness = 0.2,
	atmosphere = {
		Density = 0.32,
		Offset = 0.12,
		Color = Color3.fromRGB(36, 70, 108),
		Decay = Color3.fromRGB(14, 28, 52),
		Glare = 0.42,
		Haze = 2.2,
	},
	bloom = {
		Intensity = 0.65,
		Size = 28,
		Threshold = 1.1,
	},
	dof = {
		Enabled = false,
		FocusDistance = 14,
		InFocusRadius = 6,
		FarIntensity = 0.32,
	},
	colorCorrection = {
		Brightness = -0.02,
		Contrast = 0.16,
		Saturation = 0.18,
		TintColor = Color3.fromRGB(210, 236, 255),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.05,
		Spread = 0.4,
	},
}
