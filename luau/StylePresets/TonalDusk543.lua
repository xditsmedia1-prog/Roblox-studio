-- StylePreset #543: American Tonalism (Quiet)
-- Adapted from cpp-3d-styles recipe #543 for Roblox Future lighting
return {
	id = 543,
	name = "American Tonalism",
	mood = "Quiet",
	clockTime = 18.5,
	brightness = 1.7,
	ambient = Color3.fromRGB(68, 58, 76),
	outdoorAmbient = Color3.fromRGB(82, 72, 96),
	colorShiftTop = Color3.fromRGB(222, 162, 138),
	colorShiftBottom = Color3.fromRGB(52, 44, 68),
	exposureCompensation = 0.05,
	shadowSoftness = 0.36,
	atmosphere = {
		Density = 0.4,
		Offset = 0.14,
		Color = Color3.fromRGB(156, 132, 148),
		Decay = Color3.fromRGB(88, 72, 102),
		Glare = 0.42,
		Haze = 2.1,
	},
	bloom = {
		Intensity = 0.32,
		Size = 24,
		Threshold = 1.35,
	},
	dof = {
		Enabled = false,
		FocusDistance = 16,
		InFocusRadius = 8,
		FarIntensity = 0.32,
	},
	colorCorrection = {
		Brightness = -0.01,
		Contrast = 0.06,
		Saturation = -0.18,
		TintColor = Color3.fromRGB(238, 218, 226),
	},
	sunRays = {
		Enabled = true,
		Intensity = 0.1,
		Spread = 0.65,
	},
}
