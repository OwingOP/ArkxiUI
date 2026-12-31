local Tag = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local function ComputeAverageColor(colorData)
	if typeof(colorData) == "Instance" then
		return Creator.GetAverageColor(colorData)
	end
	if typeof(colorData) == "table" and colorData.Color and colorData.Color.Keypoints then
		local keypoints = colorData.Color.Keypoints
		if #keypoints > 0 then
			local r, g, b = 0, 0, 0
			for _, k in ipairs(keypoints) do
				r = r + k.Value.R
				g = g + k.Value.G
				b = b + k.Value.B
			end
			local n = #keypoints
			return Color3.new(r / n, g / n, b / n)
		end
	end
	return Color3.fromHex("#F5F5F7")
end

function Tag:New(TagConfig, Parent)
	TagConfig = TagConfig or {}
	local TagModule = {
		Title = TagConfig.Title or "Tag",
		Icon = TagConfig.Icon,
		Color = TagConfig.Color or "Accent",
		Radius = TagConfig.Radius or 999,
		Border = TagConfig.Border or false,

		TagFrame = nil,
		Height = 26,
		Padding = 10,
		TextSize = 13,
		IconSize = 15,
	}

	local BackgroundGradient
	local TagIcon
	local destroyed = false

	local function ResolveTextColor(colorSpec)
		if typeof(colorSpec) == "Color3" then
			return Creator.GetTextColorForHSB(colorSpec)
		elseif typeof(colorSpec) == "string" then
			local resolved = Creator.GetThemeProperty and Creator.GetThemeProperty(colorSpec, Creator.Theme)
			if typeof(resolved) == "Color3" then
				return Creator.GetTextColorForHSB(resolved)
			end
			return Color3.fromHex("#F5F5F7")
		elseif typeof(colorSpec) == "table" then
			return Creator.GetTextColorForHSB(ComputeAverageColor(BackgroundGradient or colorSpec))
		end
		return Color3.fromHex("#F5F5F7")
	end

	if typeof(TagModule.Color) == "table" then
		BackgroundGradient = New("UIGradient")
		for key, value in next, TagModule.Color do
			BackgroundGradient[key] = value
		end
	end

	local initialTextColor = ResolveTextColor(TagModule.Color)

	if TagModule.Icon then
		TagIcon = Creator.Image(TagModule.Icon, TagModule.Icon, 0, TagConfig.Window, "Tag", false)
		TagIcon.Size = UDim2.new(0, TagModule.IconSize, 0, TagModule.IconSize)
		if TagIcon:FindFirstChild("ImageLabel") then
			TagIcon.ImageLabel.ImageColor3 = initialTextColor
		end
	end

	local TagTitle = New("TextLabel", {
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		TextSize = TagModule.TextSize,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		Text = TagModule.Title,
		TextColor3 = initialTextColor,
		LayoutOrder = 9999,
	})

	local TagFrame = Creator.NewRoundFrame(TagModule.Radius, "Squircle", {
		AutomaticSize = "X",
		Size = UDim2.new(0, 0, 0, TagModule.Height),
		Parent = Parent,
		ImageColor3 = typeof(TagModule.Color) == "Color3" and TagModule.Color
			or typeof(TagModule.Color) == "table" and Color3.new(1, 1, 1)
			or nil,
		ThemeTag = typeof(TagModule.Color) == "string" and {
			ImageColor3 = TagModule.Color,
		} or nil,
	}, {
		BackgroundGradient,
		Creator.NewRoundFrame(TagModule.Radius + 1, "SquircleGlass", {
			Size = UDim2.new(1, 1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ThemeTag = {
				ImageColor3 = "White",
			},
			ImageTransparency = 0.8,
		}),
		New("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			Name = "Content",
			BackgroundTransparency = 1,
		}, {
			TagIcon,
			TagTitle,
			New("UIPadding", {
				PaddingLeft = UDim.new(0, TagModule.Padding),
				PaddingRight = UDim2.new(0, TagModule.Padding),
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, TagModule.Padding / 1.5),
			}),
		}),
	})

	TagModule.TagFrame = TagFrame

	local themeConn

	local function Cleanup()
		if destroyed then
			return
		end
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end

	function TagModule:SetTitle(text)
		TagModule.Title = text
		TagTitle.Text = text
		return TagModule
	end

	function TagModule:SetColor(color)
		TagModule.Color = color
		if typeof(color) == "table" then
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, {})
			end
			local gradient = TagFrame:FindFirstChildOfClass("UIGradient")
			if not gradient then
				gradient = New("UIGradient", { Parent = TagFrame })
			end
			BackgroundGradient = gradient
			for k, v in next, color do
				gradient[k] = v
			end
			local txtColor = Creator.GetTextColorForHSB(ComputeAverageColor(gradient))
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
			Tween(TagFrame, 0.08, { ImageColor3 = Color3.new(1, 1, 1) }):Play()
		elseif typeof(color) == "string" then
			if BackgroundGradient then
				BackgroundGradient:Destroy()
				BackgroundGradient = nil
			end
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, { ImageColor3 = color }, 0.08)
			end
			local txtColor = ResolveTextColor(color)
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
		elseif typeof(color) == "Color3" then
			if BackgroundGradient then
				BackgroundGradient:Destroy()
				BackgroundGradient = nil
			end
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, {})
			end
			local txtColor = Creator.GetTextColorForHSB(color)
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
			Tween(TagFrame, 0.08, { ImageColor3 = color }):Play()
		end

		return TagModule
	end

	function TagModule:SetIcon(icon)
		TagModule.Icon = icon

		if TagIcon then
			TagIcon:Destroy()
			TagIcon = nil
		end

		if icon then
			TagIcon = Creator.Image(icon, icon, 0, TagConfig.Window, "Tag", false)
			TagIcon.Size = UDim2.new(0, TagModule.IconSize, 0, TagModule.IconSize)
			TagIcon.Parent = TagFrame:FindFirstChild("Content")
			if TagIcon:FindFirstChild("ImageLabel") then
				TagIcon.ImageLabel.ImageColor3 = ResolveTextColor(TagModule.Color)
			end
		end
		return TagModule
	end

	function TagModule:Destroy()
		Cleanup()
		if TagFrame then
			TagFrame:Destroy()
		end
		return TagModule
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not TagFrame or not TagFrame.Parent then
			Cleanup()
			return
		end
		local txtColor = ResolveTextColor(TagModule.Color)
		TagTitle.TextColor3 = txtColor
		if TagIcon and TagIcon.Parent and TagIcon:FindFirstChild("ImageLabel") then
			TagIcon.ImageLabel.ImageColor3 = txtColor
		end
	end)

	Creator.AddSignal(TagFrame.Destroying, Cleanup)

	return TagModule
end

return Tag
