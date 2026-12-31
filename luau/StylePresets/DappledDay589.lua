-- StylePreset #589: Dappled daylight (Quiet)
-- Adapted from cpp-3d-styles recipe #589 for Roblox Future lighting
return {
	id = 589,
	name = "Dappled daylight",
	mood = "Quiet",
	clockTime = 10.6,
	brightness = 2.4,
	ambient = Color3.fromRGB(96, 98, 104),
	outdoorAmbient = Color3.fromRGB(128, 132, 140),
	colorShiftTop = Color3.fromRGB(255, 246, 226),
	colorShiftBottom = Color3.fromRGB(144, 162, 188),
	exposureCompensation = 0.08,
	shadowSoftness = 0.22,
	atmosphere = {
		Density = 0.24,
		Offset = 0.02,
		Color = Color3.fromRGB(210, 222, 232),
		Decay = Color3.fromRGB(148, 172, 202),
		Glare = 0.22,
		Haze = 0.9,
	},
	bloom = {
		Intensity = 0.22,
		Size = 18,
		Threshold = 1.65,
	},
	dof = {
		Enabled = false,
		FocusDistance = 14,
		InFocusRadius = 7,
		FarIntensity = 0.28,
	},
	colorCorrection = {
		Brightness = 0.02,
		Contrast = 0.09,
		Saturation = 0.08,
		TintColor = Color3.fromRGB(255, 249, 240),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.12,
		Spread = 0.55,
	},
}
