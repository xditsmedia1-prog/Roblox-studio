-- StylePreset #250: Film noir (Tense)
-- Adapted from cpp-3d-styles recipe #250 for Roblox Future lighting
return {
	id = 250,
	name = "Film noir",
	mood = "Tense",
	clockTime = 23.2,
	brightness = 1.6,
	ambient = Color3.fromRGB(20, 20, 22),
	outdoorAmbient = Color3.fromRGB(28, 28, 32),
	colorShiftTop = Color3.fromRGB(210, 210, 216),
	colorShiftBottom = Color3.fromRGB(16, 16, 18),
	exposureCompensation = 0.0,
	shadowSoftness = 0.08,
	atmosphere = {
		Density = 0.3,
		Offset = 0.04,
		Color = Color3.fromRGB(64, 64, 70),
		Decay = Color3.fromRGB(24, 24, 28),
		Glare = 0.15,
		Haze = 1.4,
	},
	bloom = {
		Intensity = 0.34,
		Size = 20,
		Threshold = 1.4,
	},
	dof = {
		Enabled = true,
		FocusDistance = 10,
		InFocusRadius = 5,
		FarIntensity = 0.38,
	},
	colorCorrection = {
		Brightness = -0.04,
		Contrast = 0.32,
		Saturation = -0.88,
		TintColor = Color3.fromRGB(242, 242, 248),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.04,
		Spread = 0.25,
	},
}
