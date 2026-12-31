-- StylePreset #501: Expressive feature animation (Tender)
-- Adapted from cpp-3d-styles recipe #501 for Roblox Future lighting
return {
	id = 501,
	name = "Expressive feature animation",
	mood = "Tender",
	clockTime = 14.2,
	brightness = 2.3,
	ambient = Color3.fromRGB(88, 92, 102),
	outdoorAmbient = Color3.fromRGB(118, 124, 136),
	colorShiftTop = Color3.fromRGB(255, 244, 232),
	colorShiftBottom = Color3.fromRGB(168, 186, 214),
	exposureCompensation = 0.12,
	shadowSoftness = 0.25,
	atmosphere = {
		Density = 0.22,
		Offset = 0.0,
		Color = Color3.fromRGB(196, 214, 232),
		Decay = Color3.fromRGB(138, 162, 196),
		Glare = 0.2,
		Haze = 0.8,
	},
	bloom = {
		Intensity = 0.26,
		Size = 18,
		Threshold = 1.6,
	},
	dof = {
		Enabled = true,
		FocusDistance = 9,
		InFocusRadius = 4.5,
		FarIntensity = 0.35,
	},
	colorCorrection = {
		Brightness = 0.03,
		Contrast = 0.1,
		Saturation = 0.12,
		TintColor = Color3.fromRGB(255, 248, 240),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.08,
		Spread = 0.5,
	},
}
