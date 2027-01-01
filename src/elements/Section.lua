local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

function Element:New(Config)
	local function GetUIScale()
		local s = (Config.Window and Config.Window.GetUIScale and Config.Window:GetUIScale())
			or (Config.ArkxiUI and Config.ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local Section = {
		__type = "Section",
		Title = Config.Title or "Section",
		Desc = Config.Desc,
		Icon = Config.Icon,
		IconThemed = Config.IconThemed,
		TextXAlignment = Config.TextXAlignment or "Left",
		TextSize = Config.TextSize or 17,
		DescTextSize = Config.DescTextSize or 13,
		Box = Config.Box or false,
		BoxBorder = Config.BoxBorder or false,
		FontWeight = Config.FontWeight or Enum.FontWeight.SemiBold,
		DescFontWeight = Config.DescFontWeight or Enum.FontWeight.Regular,
		TextTransparency = Config.TextTransparency or 0.04,
		DescTextTransparency = Config.DescTextTransparency or 0.35,
		Opened = Config.Opened or false,
		UIElements = {},

		HeaderSize = math.max(Config.HeaderSize or 48, 44),
		IconSize = 20,
		Padding = 10,

		Elements = {},
		Expandable = false,
	}

	local Icon
	local destroyed = false

	function Section:SetIcon(i)
		Section.Icon = i or nil
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if i then
			Icon = Creator.Image(
				i,
				i .. ":" .. Section.Title,
				0,
				Config.Window.Folder,
				Section.__type,
				true,
				Section.IconThemed,
				"SectionIcon"
			)
			Icon.Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize)
		end
	end

	local ChevronIconData = Creator.Icon("alt-arrow-down-linear")
	local ChevronRotateTarget
	local ChevronIconFrame
	if ChevronIconData and ChevronIconData[1] and ChevronIconData[1] ~= "" then
		local img = New("ImageLabel", {
			Name = "ImageLabel",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = ChevronIconData[1],
			ImageRectSize = (ChevronIconData[2] and ChevronIconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (ChevronIconData[2] and ChevronIconData[2].ImageRectPosition) or Vector2.new(0, 0),
			ThemeTag = {
				ImageTransparency = "SectionExpandIconTransparency",
				ImageColor3 = "SectionExpandIcon",
			},
		})
		ChevronRotateTarget = img
		ChevronIconFrame = New("Frame", {
			Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize),
			BackgroundTransparency = 1,
			Visible = false,
		}, { img })
	else
		ChevronIconFrame = New("Frame", {
			Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize),
			BackgroundTransparency = 1,
			Visible = false,
		}, {
			New("Frame", {
				Size = UDim2.new(0, 6, 0, 1.5),
				Position = UDim2.new(0.5, -2, 0.5, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = 45,
				BorderSizePixel = 0,
				ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			}),
			New("Frame", {
				Size = UDim2.new(0, 6, 0, 1.5),
				Position = UDim2.new(0.5, 2, 0.5, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = -45,
				BorderSizePixel = 0,
				ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			}),
		})
		ChevronRotateTarget = ChevronIconFrame
	end

	if Section.Icon then
		Section:SetIcon(Section.Icon)
	end

	local TitleContainer = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			HorizontalAlignment = Section.TextXAlignment,
			VerticalAlignment = "Center",
			Padding = UDim.new(0, 3),
		}),
	})

	local TitleFrame, DescFrame

	local function createTitle(Text, Type)
		return New("TextLabel", {
			BackgroundTransparency = 1,
			TextXAlignment = Section.TextXAlignment,
			AutomaticSize = "Y",
			TextSize = Type == "Title" and Section.TextSize or Section.DescTextSize,
			TextTransparency = Type == "Title" and Section.TextTransparency or Section.DescTextTransparency,
			ThemeTag = {
				TextColor3 = Type == "Title" and "Text" or "Placeholder",
			},
			FontFace = Font.new(Creator.Font, Type == "Title" and Section.FontWeight or Section.DescFontWeight),
			Text = Text,
			Size = UDim2.new(1, 0, 0, 0),
			TextWrapped = true,
			Parent = TitleContainer,
		})
	end

	TitleFrame = createTitle(Section.Title, "Title")
	if Section.Desc then
		DescFrame = createTitle(Section.Desc, "Desc")
	end

	local function UpdateTitleSize()
		local offset = 0
		if Icon then
			offset = offset - (Section.IconSize + 8)
		end
		if ChevronIconFrame.Visible then
			offset = offset - (Section.IconSize + 8)
		end
		TitleContainer.Size = UDim2.new(1, offset, 0, 0)
	end

	local Main = Creator.NewRoundFrame(Config.Window.ElementConfig.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = Config.Parent,
		AutomaticSize = "Y",
		ThemeTag = {
			ImageTransparency = Section.Box and "SectionBoxBackgroundTransparency" or nil,
			ImageColor3 = "SectionBoxBackground",
		},
		ImageTransparency = not Section.Box and 1 or nil,
	}, {
		Creator.NewRoundFrame(math.max(Config.Window.ElementConfig.UICorner - 1, 6), "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "SectionBoxBorder",
			},
			ImageTransparency = Section.Box and Section.BoxBorder and 0.45 or 1,
			Name = "Outline",
			ClipsDescendants = true,
		}, {
			New("TextButton", {
				Size = UDim2.new(1, 0, 0, Section.Expandable and 0 or (not DescFrame and Section.HeaderSize or 0)),
				BackgroundTransparency = 1,
				AutomaticSize = (not Section.Expandable or DescFrame) and "Y" or nil,
				Text = "",
				Name = "Top",
				AutoButtonColor = false,
			}, {
				Section.Box and New("UIPadding", {
					PaddingTop = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingLeft = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingRight = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingBottom = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
				}) or nil,
				Icon,
				TitleContainer,
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Left",
				}),
				ChevronIconFrame,
			}),
			New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				Name = "Content",
				Visible = false,
				Position = UDim2.new(0, 0, 0, Section.HeaderSize + 10),
			}, {
				Section.Box and New("UIPadding", {
					PaddingLeft = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
					PaddingRight = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
					PaddingBottom = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
				}) or nil,
				New("UIListLayout", {
					FillDirection = "Vertical",
					Padding = UDim.new(0, Config.Tab.Gap),
					VerticalAlignment = "Top",
				}),
			}),
		}),
	})

	Section.ElementFrame = Main

	Creator.AddSignal(Main.Outline.Top:GetPropertyChangedSignal("AbsoluteSize"), function()
		if destroyed or not Main or not Main.Parent then
			return
		end
		Main.Outline.Content.Position = UDim2.new(0, 0, 0, (Main.Outline.Top.AbsoluteSize.Y / GetUIScale()) + 10)

		if Section.Opened then
			Section:Open(true)
		else
			Section:Close(true)
		end
	end)

	local ElementsModule = Config.ElementsModule

	ElementsModule.Load(Section, Main.Outline.Content, ElementsModule.Elements, Config.Window, Config.ArkxiUI, function()
		if not Section.Expandable then
			Section.Expandable = true
			ChevronIconFrame.Visible = true
			UpdateTitleSize()
		end
	end, ElementsModule, Config.UIScale, Config.Tab)

	UpdateTitleSize()

	function Section:SetTitle(Title)
		Section.Title = Title
		TitleFrame.Text = Title
	end

	function Section:SetDesc(Desc)
		Section.Desc = Desc
		if not DescFrame then
			DescFrame = createTitle(Desc, "Desc")
		end
		DescFrame.Text = Desc
	end

	function Section:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		local snapshot = {}
		for _, element in next, Section.Elements do
			table.insert(snapshot, element)
		end
		for _, element in ipairs(snapshot) do
			if element and element.Destroy then
				element:Destroy()
			end
		end
		if Main then
			Main:Destroy()
		end
	end

	function Section:Open(IsNotAnim)
		if destroyed or not Section.Expandable then
			return
		end
		Section.Opened = true
		local scale = GetUIScale()
		local targetH = (Main.Outline.Top.AbsoluteSize.Y / scale)
			+ (Main.Outline.Content.AbsoluteSize.Y / scale)
			+ 10
		if IsNotAnim or (Config.ArkxiUI and Config.ArkxiUI.ReducedMotion) then
			Main.Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
			ChevronRotateTarget.Rotation = 180
		else
			Tween(Main, 0.28, {
				Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	function Section:Close(IsNotAnim)
		if destroyed or not Section.Expandable then
			return
		end
		Section.Opened = false
		local targetH = Main.Outline.Top.AbsoluteSize.Y / GetUIScale()
		if IsNotAnim or (Config.ArkxiUI and Config.ArkxiUI.ReducedMotion) then
			Main.Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
			ChevronRotateTarget.Rotation = 0
		else
			Tween(Main, 0.22, {
				Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	Creator.AddSignal(Main.Outline.Top.MouseButton1Click, function()
		if Section.Expandable then
			if Section.Opened then
				Section:Close()
			else
				Section:Open()
			end
		end
	end)

	Creator.AddSignal(Main.Outline.Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if destroyed then
			return
		end
		if Section.Opened then
			Section:Open(true)
		else
			Section:Close(true)
		end
	end)

	Creator.AddSignal(Main.Destroying, function()
		destroyed = true
	end)

	task.defer(function()
		if destroyed or not Main or not Main.Parent then
			return
		end
		if Section.Expandable then
			Main.Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, Main.Outline.Top.AbsoluteSize.Y / GetUIScale())
			Main.AutomaticSize = "None"
			Main.Outline.Top.Size = UDim2.new(1, 0, 0, (not DescFrame and Section.HeaderSize or 0))
			Main.Outline.Top.AutomaticSize = (not Section.Expandable or DescFrame) and "Y" or "None"
			Main.Outline.Content.Visible = true
		end
		if Section.Opened then
			Section:Open()
		else
			Section:Close(true)
		end
	end)

	return Section.__type, Section
end

return Element
