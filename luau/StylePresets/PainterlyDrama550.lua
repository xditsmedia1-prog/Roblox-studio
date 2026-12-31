-- StylePreset #550: Painterly dramatic animation (Tense)
-- Adapted from cpp-3d-styles recipe #550 for Roblox Future lighting
return {
	id = 550,
	name = "Painterly dramatic animation",
	mood = "Tense",
	clockTime = 20.5,
	brightness = 1.8,
	ambient = Color3.fromRGB(22, 22, 30),
	outdoorAmbient = Color3.fromRGB(34, 42, 58),
	colorShiftTop = Color3.fromRGB(255, 148, 72),
	colorShiftBottom = Color3.fromRGB(32, 62, 92),
	exposureCompensation = 0.06,
	shadowSoftness = 0.12,
	atmosphere = {
		Density = 0.3,
		Offset = 0.04,
		Color = Color3.fromRGB(54, 48, 62),
		Decay = Color3.fromRGB(20, 26, 42),
		Glare = 0.25,
		Haze = 1.4,
	},
	bloom = {
		Intensity = 0.42,
		Size = 22,
		Threshold = 1.3,
	},
	dof = {
		Enabled = true,
		FocusDistance = 9,
		InFocusRadius = 4,
		FarIntensity = 0.4,
	},
	colorCorrection = {
		Brightness = -0.03,
		Contrast = 0.24,
		Saturation = 0.1,
		TintColor = Color3.fromRGB(255, 226, 204),
	},
	sunRays = {
		Enabled = false,
		Intensity = 0.05,
		Spread = 0.3,
	},
}
