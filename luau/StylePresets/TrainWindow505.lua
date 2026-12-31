-- StylePreset #505: Reflections in a train window (Quiet)
-- Adapted from cpp-3d-styles recipe #505 for Roblox Future lighting
return {
	id = 505,
	name = "Reflections in a train window",
	mood = "Quiet",
	clockTime = 19.3,
	brightness = 1.3,
	ambient = Color3.fromRGB(30, 36, 52),
	outdoorAmbient = Color3.fromRGB(40, 56, 82),
	colorShiftTop = Color3.fromRGB(255, 178, 108),
	colorShiftBottom = Color3.fromRGB(22, 30, 52),
	exposureCompensation = 0.05,
	shadowSoftness = 0.3,
	atmosphere = {
		Density = 0.36,
		Offset = 0.08,
		Color = Color3.fromRGB(64, 74, 98),
		Decay = Color3.fromRGB(22, 28, 46),
		Glare = 0.35,
		Haze = 1.6,
	},
	bloom = {
		Intensity = 0.45,
		Size = 22,
		Threshold = 1.2,
	},
	dof = {
		Enabled = true,
		FocusDistance = 8,
		InFocusRadius = 3.5,
		FarIntensity = 0.48,
	},
	colorCorrection = {
		Brightness = -0.03,
		Contrast = 0.12,
		Saturation = -0.08,
		TintColor = Color3.fromRGB(228, 228, 244),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.05,
		Spread = 0.3,
	},
}
