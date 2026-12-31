-- StylePreset #573: Tungsten-balanced colour negative (Tender)
-- Adapted from cpp-3d-styles recipe #573 for Roblox Future lighting
return {
	id = 573,
	name = "Tungsten-balanced colour negative",
	mood = "Tender",
	clockTime = 21.4,
	brightness = 1.0,
	ambient = Color3.fromRGB(58, 48, 46),
	outdoorAmbient = Color3.fromRGB(40, 56, 86),
	colorShiftTop = Color3.fromRGB(235, 190, 148),
	colorShiftBottom = Color3.fromRGB(36, 48, 72),
	exposureCompensation = -0.26,
	shadowSoftness = 0.35,
	atmosphere = {
		Density = 0.24,
		Offset = 0.05,
		Color = Color3.fromRGB(58, 56, 68),
		Decay = Color3.fromRGB(24, 34, 62),
		Glare = 0.15,
		Haze = 1.0,
	},
	bloom = {
		Intensity = 0.16,
		Size = 18,
		Threshold = 1.45,
	},
	dof = {
		Enabled = true,
		FocusDistance = 6.5,
		InFocusRadius = 6,
		FarIntensity = 0.45,
	},
	colorCorrection = {
		Brightness = 0.0,
		Contrast = 0.12,
		Saturation = 0.08,
		TintColor = Color3.fromRGB(255, 240, 224),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.04,
		Spread = 0.35,
	},
}
