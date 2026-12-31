local Checkbox = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Checkbox.New(Value, Icon, IconSize, Parent, Callback, Config)
	local CheckboxObj = {}
	local ArkxiUI = Config and Config.ArkxiUI
	local CurrentValue = Value == true
	local destroyed = false

	Icon = Icon or "sfsymbols:checkmark"

	local Radius = 8
	local BoxSize = 26

	local IconCheckboxFrame = Creator.Image(
		Icon,
		Icon,
		0,
		(Config and Config.Window and Config.Window.Folder or "Temp"),
		"Checkbox",
		false,
		false,
		"CheckboxIcon"
	)
	local iconPx = math.clamp(tonumber(IconSize) and math.min(IconSize, BoxSize - 8) or 16, 12, 18)
	IconCheckboxFrame.Size = UDim2.new(0, iconPx, 0, iconPx)
	IconCheckboxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	IconCheckboxFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

	local function GetColors()
		local onFill = GetThemeColor("Checkbox", "#F5F5F7")
		local offFill = GetThemeColor("ToggleOff", "#26262A")
		local iconColor = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(onFill) or Color3.fromHex("#0A0A0B")
		return onFill, offFill, iconColor
	end

	local initOn, initOff, initIcon = GetColors()
	if IconCheckboxFrame:FindFirstChild("ImageLabel") then
		IconCheckboxFrame.ImageLabel.ImageColor3 = initIcon
		IconCheckboxFrame.ImageLabel.ImageTransparency = CurrentValue and 0 or 1
	end

	local VisualBox = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 0,
		ImageColor3 = initOff,
		Size = UDim2.new(0, BoxSize, 0, BoxSize),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -(BoxSize / 2), 0.5, 0),
		Name = "Box",
	}, {
		Creator.NewRoundFrame(Radius, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Layer",
			ImageColor3 = initOn,
			ImageTransparency = CurrentValue and 0 or 1,
		}),
		Creator.NewRoundFrame(Radius, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Stroke",
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = CurrentValue and 0.85 or 0.15,
		}),
		IconCheckboxFrame,
	})

	local CheckboxHitbox = New("TextButton", {
		Size = UDim2.new(0, 44, 0, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = Parent,
		Name = "CheckboxHitbox",
	}, {
		VisualBox,
	})

	local function ApplyState(toggled, instant)
		local onFill, offFill, iconColor = GetColors()
		VisualBox.ImageColor3 = offFill
		VisualBox.Layer.ImageColor3 = onFill
		local iconImg = IconCheckboxFrame:FindFirstChild("ImageLabel")
		if iconImg then
			iconImg.ImageColor3 = iconColor
		end
		local noAnim = instant or (ArkxiUI and ArkxiUI.ReducedMotion)
		if noAnim then
			VisualBox.Layer.ImageTransparency = toggled and 0 or 1
			VisualBox.Stroke.ImageTransparency = toggled and 0.85 or 0.15
			if iconImg then
				iconImg.ImageTransparency = toggled and 0 or 1
			end
		else
			Tween(VisualBox.Layer, 0.1, {
				ImageTransparency = toggled and 0 or 1,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(VisualBox.Stroke, 0.1, {
				ImageTransparency = toggled and 0.85 or 0.15,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if iconImg then
				Tween(iconImg, 0.1, {
					ImageTransparency = toggled and 0 or 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
	end

	function CheckboxObj:Set(Toggled, isCallback, isAnim)
		if destroyed then
			return
		end
		local nextVal = Toggled == true
		CurrentValue = nextVal
		ApplyState(nextVal, isAnim == true)

		isCallback = isCallback ~= false
		if Callback and isCallback then
			task.spawn(function()
				if not destroyed then
					Creator.SafeCallback(Callback, nextVal)
				end
			end)
		end
	end

	local themeConn = Creator:OnThemeChange(function()
		if destroyed or not CheckboxHitbox.Parent then
			return
		end
		ApplyState(CurrentValue, true)
	end)

	Creator.AddSignal(CheckboxHitbox.Destroying, function()
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end)

	return CheckboxHitbox, CheckboxObj
end

return Checkbox
