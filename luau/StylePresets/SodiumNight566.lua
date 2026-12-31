-- StylePreset #566: Low-pressure sodium night (Quiet)
-- Adapted from cpp-3d-styles recipe #566 for Roblox Future lighting
return {
	id = 566,
	name = "Low-pressure sodium night",
	mood = "Quiet",
	clockTime = 22.8,
	brightness = 1.1,
	ambient = Color3.fromRGB(48, 30, 14),
	outdoorAmbient = Color3.fromRGB(42, 26, 12),
	colorShiftTop = Color3.fromRGB(255, 162, 64),
	colorShiftBottom = Color3.fromRGB(24, 14, 8),
	exposureCompensation = 0.04,
	shadowSoftness = 0.28,
	atmosphere = {
		Density = 0.42,
		Offset = 0.08,
		Color = Color3.fromRGB(98, 64, 28),
		Decay = Color3.fromRGB(42, 24, 10),
		Glare = 0.35,
		Haze = 2.0,
	},
	bloom = {
		Intensity = 0.5,
		Size = 26,
		Threshold = 1.1,
	},
	dof = {
		Enabled = false,
		FocusDistance = 12,
		InFocusRadius = 5,
		FarIntensity = 0.35,
	},
	colorCorrection = {
		Brightness = -0.04,
		Contrast = 0.16,
		Saturation = -0.22,
		TintColor = Color3.fromRGB(255, 204, 140),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.03,
		Spread = 0.3,
	},
}
