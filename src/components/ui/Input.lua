local Input = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function Input.New(Placeholder, Icon, Parent, Type, Callback, OnChange, Radius, ClearTextOnFocus, RemoveGlass)
	Type = Type or "Input"
	local CornerRadius = Radius or 10
	local IconInputFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData then
		IconInputFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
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
	})

	local FocusStroke = New("UIStroke", {
		Thickness = 1.5,
		Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		ThemeTag = {
			Color = "Accent",
		},
	})

	local Surface = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = "InputBackground",
			ImageTransparency = "LabelBackgroundTransparency",
		},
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
			Creator.NewRoundFrame(CornerRadius, "Squircle", {
				ThemeTag = {
					ImageColor3 = "Button",
				},
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0.25,
			}),
			not RemoveGlass and Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
				ThemeTag = {
					ImageColor3 = "InputOutline",
				},
				Size = UDim2.new(1, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageTransparency = 0.15,
				Name = "Outline",
			}) or nil,
			Surface,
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
