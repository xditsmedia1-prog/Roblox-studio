-- StylePreset #567: Epic moonlit silhouette (Awe)
-- Adapted from cpp-3d-styles recipe #567 for Roblox Future lighting
return {
	id = 567,
	name = "Epic moonlit silhouette",
	mood = "Awe",
	clockTime = 2.0,
	brightness = 1.1,
	ambient = Color3.fromRGB(18, 28, 50),
	outdoorAmbient = Color3.fromRGB(34, 52, 86),
	colorShiftTop = Color3.fromRGB(138, 184, 255),
	colorShiftBottom = Color3.fromRGB(14, 22, 38),
	exposureCompensation = 0.08,
	shadowSoftness = 0.18,
	atmosphere = {
		Density = 0.44,
		Offset = 0.15,
		Color = Color3.fromRGB(52, 86, 136),
		Decay = Color3.fromRGB(20, 38, 72),
		Glare = 0.65,
		Haze = 2.2,
	},
	bloom = {
		Intensity = 0.48,
		Size = 30,
		Threshold = 1.2,
	},
	dof = {
		Enabled = false,
		FocusDistance = 20,
		InFocusRadius = 10,
		FarIntensity = 0.3,
	},
	colorCorrection = {
		Brightness = -0.04,
		Contrast = 0.22,
		Saturation = -0.1,
		TintColor = Color3.fromRGB(194, 218, 255),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.12,
		Spread = 0.7,
	},
}
