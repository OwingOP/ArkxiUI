local Input = {}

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

function Input.New(Placeholder, Icon, Parent, Type, Callback, OnChange, Radius, ClearTextOnFocus, RemoveGlass)
	Type = Type or "Input"
	local CornerRadius = Radius or 10
	local IconInputFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData and IconData[1] and IconData[1] ~= "" then
		IconInputFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageColor3 = GetThemeColor("Icon", "#A1A1AA"),
			ZIndex = 3,
		})
	end

	local isMulti = Type == "Textarea"

	local TextBox = New("TextBox", {
		BackgroundTransparency = 1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Size = UDim2.new(1, IconInputFrame and -24 or 0, 1, 0),
		PlaceholderText = Placeholder or "",
		Text = "",
		ClearTextOnFocus = ClearTextOnFocus or false,
		ClipsDescendants = true,
		TextWrapped = isMulti,
		MultiLine = isMulti,
		TextXAlignment = "Left",
		TextYAlignment = isMulti and "Top" or "Center",
		ThemeTag = {
			PlaceholderColor3 = "Placeholder",
			TextColor3 = "Text",
		},
		PlaceholderColor3 = GetThemeColor("Placeholder", "#8A8A93"),
		TextColor3 = GetThemeColor("Text", "#F5F5F7"),
		ZIndex = 3,
	})

	local FocusStroke = New("UIStroke", {
		Thickness = 1.5,
		Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		ThemeTag = {
			Color = "Accent",
		},
		Color = GetThemeColor("Accent", "#F5F5F7"),
	})

	local Surface = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = "Control",
		},
		ImageColor3 = GetThemeColor("Control", "#222226"),
		ImageTransparency = 0,
		ZIndex = 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, CornerRadius),
		}),
		FocusStroke,
		New("UIPadding", {
			PaddingTop = UDim.new(0, isMulti and 12 or 0),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, isMulti and 12 or 0),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 8),
			VerticalAlignment = isMulti and "Top" or "Center",
			HorizontalAlignment = "Left",
		}),
		IconInputFrame,
		TextBox,
	})

	local InputFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Parent,
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Frame",
		}, {
			Surface,
			not RemoveGlass and Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
				ThemeTag = {
					ImageColor3 = "InputOutline",
				},
				ImageColor3 = GetThemeColor("InputOutline", "#36363D"),
				Size = UDim2.new(1, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageTransparency = 0.08,
				Name = "Outline",
				ZIndex = 2,
			}) or nil,
		}),
	})

	Creator.AddSignal(TextBox.Focused, function()
		Tween(FocusStroke, 0.12, { Transparency = 0 }):Play()
	end)
	Creator.AddSignal(TextBox.FocusLost, function()
		Tween(FocusStroke, 0.14, { Transparency = 1 }):Play()
		if not OnChange and Callback then
			Creator.SafeCallback(Callback, TextBox.Text)
		end
	end)

	if OnChange then
		Creator.AddSignal(TextBox:GetPropertyChangedSignal("Text"), function()
			if Callback then
				Creator.SafeCallback(Callback, TextBox.Text)
			end
		end)
	end

	return InputFrame
end

return Input
