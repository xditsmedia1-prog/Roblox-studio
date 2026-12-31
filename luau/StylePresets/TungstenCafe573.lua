-- StylePreset #573: Tungsten-balanced colour negative (Tender)
-- Adapted from cpp-3d-styles recipe #573 for Roblox Future lighting
return {
	id = 573,
	name = "Tungsten-balanced colour negative",
	mood = "Tender",
	clockTime = 21.4,
	brightness = 1.5,
	ambient = Color3.fromRGB(42, 32, 26),
	outdoorAmbient = Color3.fromRGB(38, 52, 78),
	colorShiftTop = Color3.fromRGB(255, 190, 120),
	colorShiftBottom = Color3.fromRGB(32, 48, 80),
	exposureCompensation = 0.05,
	shadowSoftness = 0.35,
	atmosphere = {
		Density = 0.28,
		Offset = 0.05,
		Color = Color3.fromRGB(72, 62, 70),
		Decay = Color3.fromRGB(24, 34, 62),
		Glare = 0.25,
		Haze = 1.1,
	},
	bloom = {
		Intensity = 0.52,
		Size = 24,
		Threshold = 1.0,
	},
	dof = {
		Enabled = true,
		FocusDistance = 10,
		InFocusRadius = 5,
		FarIntensity = 0.42,
	},
	colorCorrection = {
		Brightness = 0.02,
		Contrast = 0.14,
		Saturation = 0.14,
		TintColor = Color3.fromRGB(255, 232, 200),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.04,
		Spread = 0.35,
	},
}
