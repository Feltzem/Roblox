-- Temporal Sickness Client SFX
-- Applies color grading and blur when the player's Humanoid has the
-- attribute `TemporalSickness` set to true. Animates in/out for polish.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LOCAL_PLAYER = Players.LocalPlayer

-- Effect settings
local COLOR_NAME = "TemporalSicknessColor"
local BLUR_NAME = "TemporalSicknessBlur"

local TWEEN_IN = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_OUT = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local TARGET_COLOR = {
	Brightness = -0.05,
	Contrast = 0.15,
	Saturation = -0.25,
	TintColor = Color3.fromRGB(180, 220, 220), -- subtle cyan tint for a temporal feel
}

local NEUTRAL_COLOR = {
	Brightness = 0,
	Contrast = 0,
	Saturation = 0,
	TintColor = Color3.fromRGB(255, 255, 255),
}

local TARGET_BLUR = {
	Size = 12,
}

local NEUTRAL_BLUR = {
	Size = 0,
}

local activeTweens: {Tween} = {}

local function stopTweens()
	for _, t in ipairs(activeTweens) do
		pcall(function()
			t:Cancel()
		end)
	end
	table.clear(activeTweens)
end

local function getOrCreateEffects()
	local color = Lighting:FindFirstChild(COLOR_NAME) :: ColorCorrectionEffect?
	if not color then
		color = Instance.new("ColorCorrectionEffect")
		color.Name = COLOR_NAME
		color.Enabled = true -- keep enabled and drive with neutral values when off
		color.Parent = Lighting
	end

	local blur = Lighting:FindFirstChild(BLUR_NAME) :: BlurEffect?
	if not blur then
		blur = Instance.new("BlurEffect")
		blur.Name = BLUR_NAME
		blur.Enabled = true -- drive with size 0 when off
		blur.Parent = Lighting
	end

	return color :: ColorCorrectionEffect, blur :: BlurEffect
end

local function tweenProps(inst: Instance, info: TweenInfo, props: {[string]: any})
	local tween = TweenService:Create(inst, info, props)
	tween:Play()
	table.insert(activeTweens, tween)
	return tween
end

local function setSfxEnabled(enabled: boolean)
	local color, blur = getOrCreateEffects()
	stopTweens()

	if enabled then
		-- ensure enabled and animate to target
		color.Enabled = true
		blur.Enabled = true
		tweenProps(color, TWEEN_IN, TARGET_COLOR)
		tweenProps(blur, TWEEN_IN, TARGET_BLUR)
	else
		-- animate back to neutral, then keep enabled but at neutral
		local tc = tweenProps(color, TWEEN_OUT, NEUTRAL_COLOR)
		local tb = tweenProps(blur, TWEEN_OUT, NEUTRAL_BLUR)
		tc.Completed:Connect(function()
			-- keep enabled true so future tweens work instantly
			color.Brightness = NEUTRAL_COLOR.Brightness
			color.Contrast = NEUTRAL_COLOR.Contrast
			color.Saturation = NEUTRAL_COLOR.Saturation
			color.TintColor = NEUTRAL_COLOR.TintColor
		end)
		tb.Completed:Connect(function()
			blur.Size = NEUTRAL_BLUR.Size
		end)
	end
end

local function hookHumanoid(humanoid: Humanoid)
	-- seed from current state
	local current = humanoid:GetAttribute("TemporalSickness")
	setSfxEnabled(current == true)

	humanoid:GetAttributeChangedSignal("TemporalSickness"):Connect(function()
		local value = humanoid:GetAttribute("TemporalSickness")
		setSfxEnabled(value == true)
	end)
end

local function onCharacterAdded(character: Model)
	-- wait for humanoid
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid") :: Humanoid
	end
	hookHumanoid(humanoid)
end

-- bootstrap
if LOCAL_PLAYER.Character then
	onCharacterAdded(LOCAL_PLAYER.Character)
end
LOCAL_PLAYER.CharacterAdded:Connect(onCharacterAdded)
