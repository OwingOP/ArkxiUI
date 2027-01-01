local Label = {}

local Creator = require("../../modules/Creator")
local New = Creator.New

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Label.New(Text, Icon, Parent, IsPlaceholder, Radius, RemoveGlass)
	local CornerRadius = Radius or 10
	local IconLabelFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData and IconData[1] and IconData[1] ~= "" then
		IconLabelFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 15, 0, 15),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageColor3 = GetThemeColor("Icon", "#A1A1AA"),
			ZIndex = 3,
		})
	end

	local TextLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Size = UDim2.new(1, IconLabelFrame and -23 or 0, 1, 0),
		TextXAlignment = "Left",
		ThemeTag = {
			TextColor3 = IsPlaceholder and "Placeholder" or "Text",
		},
		TextColor3 = GetThemeColor(IsPlaceholder and "Placeholder" or "Text", IsPlaceholder and "#8A8A93" or "#F5F5F7"),
		Text = Text or "",
		ZIndex = 3,
	})

	local LabelFrame = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Parent,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Frame",
		}, {
			Creator.NewRoundFrame(CornerRadius, "Squircle", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Frame",
				ThemeTag = {
					ImageColor3 = "Control",
				},
				ImageColor3 = GetThemeColor("Control", "#222226"),
				ImageTransparency = 0,
				ZIndex = 1,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 7),
					VerticalAlignment = "Center",
					HorizontalAlignment = "Left",
				}),
				IconLabelFrame,
				TextLabel,
			}),
			not RemoveGlass and Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
				ThemeTag = {
					ImageColor3 = "InputOutline",
				},
				ImageColor3 = GetThemeColor("InputOutline", "#36363D"),
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0.08,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Name = "Outline",
				ZIndex = 2,
			}) or nil,
		}),
	})

	return LabelFrame
end

return Label
