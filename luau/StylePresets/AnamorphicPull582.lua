-- StylePreset #582: Anamorphic focus pull (Dreamlike)
-- Adapted from cpp-3d-styles recipe #582 for Roblox Future lighting
return {
	id = 582,
	name = "Anamorphic focus pull",
	mood = "Dreamlike",
	clockTime = 21.8,
	brightness = 1.3,
	ambient = Color3.fromRGB(26, 34, 54),
	outdoorAmbient = Color3.fromRGB(36, 52, 78),
	colorShiftTop = Color3.fromRGB(255, 172, 96),
	colorShiftBottom = Color3.fromRGB(26, 64, 98),
	exposureCompensation = 0.15,
	shadowSoftness = 0.22,
	atmosphere = {
		Density = 0.38,
		Offset = 0.08,
		Color = Color3.fromRGB(46, 66, 96),
		Decay = Color3.fromRGB(20, 32, 56),
		Glare = 0.55,
		Haze = 1.8,
	},
	bloom = {
		Intensity = 0.72,
		Size = 32,
		Threshold = 1.0,
	},
	dof = {
		Enabled = true,
		FocusDistance = 12,
		InFocusRadius = 3.0,
		FarIntensity = 0.62,
	},
	colorCorrection = {
		Brightness = 0.0,
		Contrast = 0.16,
		Saturation = 0.16,
		TintColor = Color3.fromRGB(224, 234, 255),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.04,
		Spread = 0.4,
	},
}
