-- StylePreset #568: Single practical lighting (Tender)
-- Adapted from cpp-3d-styles recipe #568 for Roblox Future lighting
return {
	id = 568,
	name = "Single practical lighting",
	mood = "Tender",
	clockTime = 23.0,
	brightness = 0.8,
	ambient = Color3.fromRGB(14, 12, 14),
	outdoorAmbient = Color3.fromRGB(18, 22, 32),
	colorShiftTop = Color3.fromRGB(255, 168, 84),
	colorShiftBottom = Color3.fromRGB(10, 12, 20),
	exposureCompensation = 0.0,
	shadowSoftness = 0.45,
	atmosphere = {
		Density = 0.32,
		Offset = 0.02,
		Color = Color3.fromRGB(26, 22, 28),
		Decay = Color3.fromRGB(10, 10, 16),
		Glare = 0.15,
		Haze = 1.3,
	},
	bloom = {
		Intensity = 0.58,
		Size = 26,
		Threshold = 0.95,
	},
	dof = {
		Enabled = true,
		FocusDistance = 8,
		InFocusRadius = 4,
		FarIntensity = 0.5,
	},
	colorCorrection = {
		Brightness = -0.05,
		Contrast = 0.2,
		Saturation = 0.05,
		TintColor = Color3.fromRGB(255, 222, 188),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.02,
		Spread = 0.2,
	},
}
