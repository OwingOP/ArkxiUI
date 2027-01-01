local Button = {}

local Creator = require("../../modules/Creator")
local Motion = require("../../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Button.New(Title, Icon, Callback, Variant, Parent, Dialog, FullRounded, Radius)
	Variant = Variant or "Primary"
	local CornerRadius = Radius or (not FullRounded and 10 or 999)
	local destroyed = false

	local function ResolveColors()
		if Variant == "White" then
			return Color3.fromHex("#F5F5F7"), Color3.fromHex("#0A0A0B"), 0, Color3.fromHex("#FFFFFF"), 0.85
		elseif Variant == "Primary" then
			local bg = GetThemeColor("Primary", "#F5F5F7")
			local fg = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(bg) or Color3.fromHex("#0A0A0B")
			return bg, fg, 0, Color3.fromHex("#FFFFFF"), 0.82
		elseif Variant == "Secondary" then
			local bg = GetThemeColor("Control", "#222226")
			local fg = GetThemeColor("Text", "#F5F5F7")
			local border = GetThemeColor("InputOutline", "#36363D")
			return bg, fg, 0, border, 0.08
		else
			local bg = GetThemeColor("Button", "#26262A")
			local fg = GetThemeColor("Text", "#F5F5F7")
			local border = GetThemeColor("Outline", "#2C2C30")
			return bg, fg, 0.82, border, 0.45
		end
	end

	local initBg, initFg, initBgTrans, initBorder, initBorderTrans = ResolveColors()

	local IconButtonFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData then
		IconButtonFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			ImageColor3 = initFg,
			ImageTransparency = 0,
		})
	end

	local LabelObj = New("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		Text = Title or "Button",
		TextColor3 = initFg,
		AutomaticSize = "XY",
		TextSize = 13.5,
	})

	local BgRound = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		ImageColor3 = initBg,
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Squircle",
		ImageTransparency = initBgTrans,
	})

	local OutlineRound = Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
		ImageColor3 = initBorder,
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = initBorderTrans,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Outline",
	})

	local OverlayRound = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = (Variant ~= "White" and Variant ~= "Primary") and "Text" or nil,
		},
		ImageColor3 = (Variant == "White" or Variant == "Primary") and Color3.fromHex("#0A0A0B") or nil,
		ImageTransparency = 1,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 8),
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
		IconButtonFrame,
		LabelObj,
	})

	local ButtonScale = New("UIScale", {
		Scale = 1,
	})

	local ButtonFrame = New("TextButton", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = "X",
		Parent = Parent,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, {
		New("UISizeConstraint", {
			MinSize = Vector2.new(44, 44),
		}),
		ButtonScale,
		BgRound,
		OutlineRound,
		OverlayRound,
	})

	local themeConn = Creator:OnThemeChange(function()
		if destroyed or not ButtonFrame.Parent then
			return
		end
		local bg, fg, bgTrans, border, borderTrans = ResolveColors()
		BgRound.ImageColor3 = bg
		BgRound.ImageTransparency = bgTrans
		OutlineRound.ImageColor3 = border
		OutlineRound.ImageTransparency = borderTrans
		LabelObj.TextColor3 = fg
		if IconButtonFrame then
			IconButtonFrame.ImageColor3 = fg
		end
	end)

	Creator.AddSignal(ButtonFrame.MouseEnter, function()
		Tween(OverlayRound, 0.08, { ImageTransparency = 0.92 }):Play()
	end)
	Creator.AddSignal(ButtonFrame.MouseLeave, function()
		Tween(OverlayRound, 0.1, { ImageTransparency = 1 }):Play()
		Motion.Spring(ButtonScale, "Scale", 1, "Pop")
	end)
	Creator.AddSignal(ButtonFrame.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			Motion.Spring(ButtonScale, "Scale", 0.968, { response = 0.14, damping = 0.9 })
			Tween(OverlayRound, 0.08, { ImageTransparency = 0.88 }):Play()
		end
	end)
	Creator.AddSignal(ButtonFrame.InputEnded, function()
		Motion.Spring(ButtonScale, "Scale", 1, "Pop")
		Tween(OverlayRound, 0.1, { ImageTransparency = 1 }):Play()
	end)
	Creator.AddSignal(ButtonFrame.MouseButton1Click, function()
		if Variant == "Primary" or Variant == "White" then
			Motion.Sheen(OverlayRound)
		end
		if Dialog then
			local closeRes = Dialog:Close()
			if type(closeRes) == "function" then
				closeRes()
			end
		end
		if Callback then
			Creator.SafeCallback(Callback)
		end
	end)
	Creator.AddSignal(ButtonFrame.Destroying, function()
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end)

	return ButtonFrame
end

return Button
