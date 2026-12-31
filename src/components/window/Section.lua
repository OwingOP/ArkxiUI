local Section = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local TabModule = require("./Tab")

function Section.New(SectionConfig, Parent, Folder, UIScale, Window)
	local SectionModule = {
		Title = SectionConfig.Title or "Section",
		Icon = SectionConfig.Icon,
		IconThemed = SectionConfig.IconThemed,
		Opened = SectionConfig.Opened or false,

		HeaderSize = 44,
		IconSize = 18,

		Expandable = false,
	}

	local function getLiveScale()
		if Window and Window.GetUIScale then
			local s = Window:GetUIScale()
			if typeof(s) == "number" and s > 0 then
				return s
			end
		end
		if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
			return Creator.UIScale
		end
		if typeof(UIScale) == "number" and UIScale > 0 then
			return UIScale
		end
		return 1
	end

	local IconFrame
	if SectionModule.Icon then
		IconFrame = Creator.Image(
			SectionModule.Icon,
			SectionModule.Icon,
			0,
			Folder,
			"Section",
			true,
			SectionModule.IconThemed,
			"TabSectionIcon"
		)

		IconFrame.Size = UDim2.new(0, SectionModule.IconSize, 0, SectionModule.IconSize)
		if IconFrame:FindFirstChild("ImageLabel") then
			IconFrame.ImageLabel.ImageTransparency = 0.28
		end
	end

	local ChevronIconData = Creator.Icon("chevron-down")
	local ChevronIconFrame = New("Frame", {
		Size = UDim2.new(0, SectionModule.IconSize, 0, SectionModule.IconSize),
		BackgroundTransparency = 1,
		Visible = false,
	}, {
		New("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = ChevronIconData and ChevronIconData[1] or "",
			ImageRectSize = ChevronIconData and ChevronIconData[2] and ChevronIconData[2].ImageRectSize,
			ImageRectOffset = ChevronIconData and ChevronIconData[2] and ChevronIconData[2].ImageRectPosition,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageTransparency = 0.55,
		}),
	})

	local SectionFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
		BackgroundTransparency = 1,
		Parent = Parent,
		ClipsDescendants = true,
	}, {
		New("TextButton", {
			Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
			BackgroundTransparency = 1,
			Text = "",
		}, {
			IconFrame,
			New("TextLabel", {
				Text = SectionModule.Title,
				TextXAlignment = "Left",
				Size = UDim2.new(
					1,
					IconFrame and (-SectionModule.IconSize - 10) * 2
						or (-SectionModule.IconSize - 10),
					1,
					0
				),
				ThemeTag = {
					TextColor3 = "Text",
				},
				FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
				TextSize = 13,
				BackgroundTransparency = 1,
				TextTransparency = 0.55,
				TextWrapped = true,
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, 10),
			}),
			ChevronIconFrame,
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11),
			}),
		}),
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			Name = "Content",
			Visible = true,
			Position = UDim2.new(0, 0, 0, SectionModule.HeaderSize),
		}, {
			New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, (Window and Window.Gap) or 5),
				VerticalAlignment = "Bottom",
			}),
		}),
	})

	function SectionModule:Tab(TabConfig)
		if not SectionModule.Expandable then
			SectionModule.Expandable = true
			ChevronIconFrame.Visible = true
		end
		TabConfig.Parent = SectionFrame.Content
		if Window and Window.TabModule and Window.TabModule.New then
			return Window.TabModule.New(TabConfig, getLiveScale())
		end
		return TabModule.New(TabConfig, getLiveScale())
	end

	function SectionModule:Open()
		if SectionModule.Expandable then
			SectionModule.Opened = true
			local liveScale = getLiveScale()
			Tween(SectionFrame, 0.28, {
				Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize + (SectionFrame.Content.AbsoluteSize.Y / liveScale)),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			Tween(ChevronIconFrame.ImageLabel, 0.14, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	function SectionModule:Close()
		if SectionModule.Expandable then
			SectionModule.Opened = false
			Tween(SectionFrame, 0.22, {
				Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronIconFrame.ImageLabel, 0.14, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	Creator.AddSignal(SectionFrame.TextButton.MouseButton1Click, function()
		if SectionModule.Expandable then
			if SectionModule.Opened then
				SectionModule:Close()
			else
				SectionModule:Open()
			end
		end
	end)

	Creator.AddSignal(SectionFrame.Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if SectionModule.Opened then
			SectionModule:Open()
		end
	end)

	if SectionModule.Opened then
		task.defer(function()
			SectionModule:Open()
		end)
	end

	return SectionModule
end

return Section
