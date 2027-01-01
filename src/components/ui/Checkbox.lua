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

	local Radius = 8
	local BoxSize = 26

	local IconCheckboxFrame
	local vectorCheckA, vectorCheckB
	local customIconData = (Icon and Icon ~= "" and Icon ~= "sfsymbols:checkmark" and Icon ~= "check")
		and Creator.Icon(Icon) or nil

	if customIconData and customIconData[1] and customIconData[1] ~= "" then
		local iconPx = math.clamp(tonumber(IconSize) and math.min(IconSize, BoxSize - 8) or 16, 12, 18)
		IconCheckboxFrame = Creator.Image(
			Icon,
			Icon,
			0,
			(Config and Config.Window and Config.Window.Folder or "Temp"),
			"Checkbox",
			false,
			false,
			"CheckboxIcon"
		)
		IconCheckboxFrame.Size = UDim2.new(0, iconPx, 0, iconPx)
		IconCheckboxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		IconCheckboxFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		IconCheckboxFrame.ZIndex = 3
	else
		-- Crisp native 2-bar vector checkmark (zero external icon pack dependency)
		vectorCheckA = New("Frame", {
			Size = UDim2.new(0, 6, 0, 2),
			Position = UDim2.new(0.5, -3, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#0A0A0B"),
			BackgroundTransparency = CurrentValue and 0 or 1,
			ZIndex = 3,
		})
		vectorCheckB = New("Frame", {
			Size = UDim2.new(0, 11, 0, 2),
			Position = UDim2.new(0.5, 2, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#0A0A0B"),
			BackgroundTransparency = CurrentValue and 0 or 1,
			ZIndex = 3,
		})
		IconCheckboxFrame = New("Frame", {
			Name = "VectorCheck",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			vectorCheckA,
			vectorCheckB,
		})
	end

	local function GetColors()
		local onFill = GetThemeColor("Checkbox", "#F5F5F7")
		local offFill = GetThemeColor("ToggleOff", "#2E2E33")
		local iconColor = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(onFill) or Color3.fromHex("#0A0A0B")
		return onFill, offFill, iconColor
	end

	local initOn, initOff, initIcon = GetColors()
	if IconCheckboxFrame:FindFirstChild("ImageLabel") then
		IconCheckboxFrame.ImageLabel.ImageColor3 = initIcon
		IconCheckboxFrame.ImageLabel.ImageTransparency = CurrentValue and 0 or 1
		IconCheckboxFrame.ImageLabel.ZIndex = 3
	elseif vectorCheckA and vectorCheckB then
		vectorCheckA.BackgroundColor3 = initIcon
		vectorCheckB.BackgroundColor3 = initIcon
	end

	local VisualBox = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 0,
		ImageColor3 = initOff,
		Size = UDim2.new(0, BoxSize, 0, BoxSize),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -(BoxSize / 2), 0.5, 0),
		Name = "Box",
		ZIndex = 1,
	}, {
		Creator.NewRoundFrame(Radius, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Layer",
			ImageColor3 = initOn,
			ImageTransparency = CurrentValue and 0 or 1,
			ZIndex = 2,
		}),
		Creator.NewRoundFrame(Radius, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Stroke",
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageColor3 = GetThemeColor("Outline", "#36363D"),
			ImageTransparency = CurrentValue and 0.85 or 0.08,
			ZIndex = 3,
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
		ZIndex = 4,
	}, {
		VisualBox,
	})

	local function ApplyState(toggled, instant)
		local onFill, offFill, iconColor = GetColors()
		VisualBox.ImageColor3 = offFill
		VisualBox.Layer.ImageColor3 = onFill
		local targetIconTrans = toggled and 0 or 1
		local iconImg = IconCheckboxFrame:FindFirstChild("ImageLabel")
		if iconImg then
			iconImg.ImageColor3 = iconColor
		elseif vectorCheckA and vectorCheckB then
			vectorCheckA.BackgroundColor3 = iconColor
			vectorCheckB.BackgroundColor3 = iconColor
		end
		local noAnim = instant or (ArkxiUI and ArkxiUI.ReducedMotion)
		if noAnim then
			VisualBox.Layer.ImageTransparency = targetIconTrans
			VisualBox.Stroke.ImageTransparency = toggled and 0.85 or 0.08
			if iconImg then
				iconImg.ImageTransparency = targetIconTrans
			elseif vectorCheckA and vectorCheckB then
				vectorCheckA.BackgroundTransparency = targetIconTrans
				vectorCheckB.BackgroundTransparency = targetIconTrans
			end
		else
			Tween(VisualBox.Layer, 0.1, {
				ImageTransparency = targetIconTrans,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(VisualBox.Stroke, 0.1, {
				ImageTransparency = toggled and 0.85 or 0.08,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if iconImg then
				Tween(iconImg, 0.1, {
					ImageTransparency = targetIconTrans,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			elseif vectorCheckA and vectorCheckB then
				Tween(vectorCheckA, 0.1, { BackgroundTransparency = targetIconTrans }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				Tween(vectorCheckB, 0.1, { BackgroundTransparency = targetIconTrans }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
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
