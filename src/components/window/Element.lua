local Creator = require("../../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local TagModule = require("../ui/Tag")

local function Color3ToHSB(color)
	local r, g, b = color.R, color.G, color.B
	local max = math.max(r, g, b)
	local min = math.min(r, g, b)
	local delta = max - min

	local h = 0
	if delta ~= 0 then
		if max == r then
			h = (g - b) / delta % 6
		elseif max == g then
			h = (b - r) / delta + 2
		else
			h = (r - g) / delta + 4
		end
		h = h * 60
	end

	local s = (max == 0) and 0 or (delta / max)
	return {
		h = math.floor(h + 0.5),
		s = s,
		b = max,
	}
end

local function GetPerceivedBrightness(color)
	return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
end

local function GetTextColorForHSB(color)
	local hsb = Color3ToHSB(color)
	if GetPerceivedBrightness(color) > 0.5 then
		return Color3.fromHSV(hsb.h / 360, 0, 0.05)
	end
	return Color3.fromHSV(hsb.h / 360, 0, 0.96)
end

local function getOutlineShape(fillShape)
	if fillShape == "Squircle-TL-TR" then
		return "Squircle-TL-TR-Outline"
	elseif fillShape == "Squircle-BL-BR" then
		return "Squircle-BL-BR-Outline"
	elseif fillShape == "Square" then
		return "Square-Outline"
	elseif fillShape == "SquircleH-TL-TR" or fillShape == "SquircleH-BL-BR" then
		return "Square-Outline"
	end
	return "SquircleOutline"
end

return function(Config)
	local initPreset = nil
	if Config.Window and Config.Window.DensityPresets then
		local densityMode = Config.Window.Density or "Default"
		initPreset = Config.Window.DensityPresets[densityMode] or Config.Window.DensityPresets.Default
	end
	local initElementPadding = (initPreset and initPreset.ElementPadding) or Config.Window.ElementConfig.UIPadding
	local initElementInnerY = initPreset and initPreset.ElementInnerY or (Config.Window.NewElements and (initElementPadding / 2) or 0)
	local initMinRowHeight = initPreset
		and ((Config.Window.IsPC == false) and initPreset.MinRowHeightTouch or initPreset.MinRowHeightPC)
		or ((Config.Window.IsPC == false) and 44 or 42)

	local Element = {
		Title = Config.Title,
		Desc = Config.Desc or nil,
		Hover = Config.Hover,
		Thumbnail = Config.Thumbnail,
		ThumbnailSize = Config.ThumbnailSize or 80,
		Image = Config.Image,
		IconThemed = Config.IconThemed or false,
		ImageSize = Config.ImageSize or 30,
		Color = Config.Color,
		Scalable = Config.Scalable,
		Parent = Config.Parent,
		Justify = Config.Justify or "Between",
		UIPadding = initElementPadding,
		UICorner = Config.Window.ElementConfig.UICorner,
		Size = Config.Size or "Default",
		Tags = Config.Tags or {},
		UIElements = {},

		Index = Config.Index,
	}

	local function getLiveScale()
		if Config.Window and Config.Window.GetUIScale then
			local s = Config.Window:GetUIScale()
			if typeof(s) == "number" and s > 0 then
				return s
			end
		end
		if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
			return Creator.UIScale
		end
		return 1
	end

	local AddPaddingX = Element.Size == "Small" and -4 or Element.Size == "Large" and 4 or 0
	local AddPaddingY = Element.Size == "Small" and -4 or Element.Size == "Large" and 4 or 0

	local ImageSize = Element.ImageSize
	local ThumbnailSize = Element.ThumbnailSize
	local CanHover = true
	local IconOffset = 0

	local ThumbnailFrame
	local ImageFrame
	if Element.Thumbnail then
		ThumbnailFrame = Creator.Image(
			Element.Thumbnail,
			Element.Title or "Thumbnail",
			Config.Window.NewElements and (Element.UICorner - 11) or (Element.UICorner - 4),
			Config.Window.Folder,
			"Thumbnail",
			false,
			Element.IconThemed
		)
		ThumbnailFrame.Size = UDim2.new(1, 0, 0, ThumbnailSize)
	end
	if Element.Image then
		ImageFrame = Creator.Image(
			Element.Image,
			Element.Title or "Image",
			Config.Window.NewElements and (Element.UICorner - 11) or (Element.UICorner - 4),
			Config.Window.Folder,
			"Image",
			Element.IconThemed,
			not Element.Color and true or false,
			"ElementIcon"
		)
		if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and not string.find(Element.Image, "rbxthumb") then
			ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
		elseif typeof(Element.Color) == "Color3" and not string.find(Element.Image, "rbxthumb") then
			ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Element.Color)
		end
		ImageFrame.Size = UDim2.new(0, ImageSize, 0, ImageSize)
		IconOffset = ImageSize
	end

	local function CreateText(text, kind)
		local resolvedColor
		if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] then
			resolvedColor = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
		elseif typeof(Element.Color) == "Color3" then
			resolvedColor = GetTextColorForHSB(Element.Color)
		end

		return New("TextLabel", {
			BackgroundTransparency = 1,
			Text = text or "",
			TextSize = kind == "Desc" and 12.5 or 14,
			TextXAlignment = "Left",
			ThemeTag = {
				TextColor3 = not Element.Color and ("Element" .. kind) or nil,
			},
			TextColor3 = Element.Color and resolvedColor or nil,
			TextTransparency = kind == "Desc" and 0.25 or 0,
			TextWrapped = true,
			Size = UDim2.new(Element.Justify == "Between" and 1 or 0, 0, 0, 0),
			AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
			FontFace = Font.new(Creator.Font, kind == "Desc" and Enum.FontWeight.Medium or Enum.FontWeight.SemiBold),
		})
	end

	local Title = CreateText(Element.Title, "Title")
	local Desc = CreateText(Element.Desc, "Desc")
	if not Element.Title or Element.Title == "" then
		Title.Visible = false
	end
	if not Element.Desc or Element.Desc == "" then
		Desc.Visible = false
	end

	Element.UIElements.Title = Title
	Element.UIElements.Desc = Desc

	local TagsScrollListLayout = New("UIListLayout", {
		FillDirection = "Horizontal",
		VerticalAlignment = "Center",
		HorizontalAlignment = "Left",
		Padding = UDim.new(0, Config.Window.UIPadding / 2),
	})

	local TagsScroll = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		LayoutOrder = -99,
		BackgroundTransparency = 1,
		ScrollingDirection = "X",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 0,
		Visible = false,
	}, {
		TagsScrollListLayout,
	})

	local TagsSpace = New("Frame", {
		Name = "Space",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
	})

	local ContainerListLayout = New("UIListLayout", {
		Padding = UDim.new(0, Element.UIPadding),
		FillDirection = "Vertical",
		VerticalAlignment = "Center",
		HorizontalAlignment = Element.Justify == "Between" and "Left" or "Center",
	})
	local TitleRowListLayout = New("UIListLayout", {
		Padding = UDim.new(0, Element.UIPadding),
		FillDirection = "Horizontal",
		VerticalAlignment = Config.Window.NewElements and (Element.Justify == "Between" and "Top" or "Center")
			or "Center",
		HorizontalAlignment = Element.Justify ~= "Between" and Element.Justify or "Center",
	})
	local TitleInnerPadding = New("UIPadding", {
		PaddingTop = UDim.new(0, math.max(0, initElementInnerY + AddPaddingY)),
		PaddingLeft = UDim.new(0, math.max(0, (Config.Window.NewElements and Element.UIPadding / 2 or 0) + AddPaddingX)),
		PaddingRight = UDim.new(0, math.max(0, (Config.Window.NewElements and Element.UIPadding / 2 or 0) + AddPaddingX)),
		PaddingBottom = UDim.new(0, math.max(0, initElementInnerY + AddPaddingY)),
	})
	local TitleTextHolder = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
		Size = UDim2.new(
			Element.Justify == "Between" and 1 or 0,
			Element.Justify == "Between" and (ImageFrame and -IconOffset - Element.UIPadding or -IconOffset)
				or 0,
			1,
			0
		),
		Name = "TitleFrame",
	}, {
		TitleInnerPadding,
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Vertical",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Left",
		}),
		TagsScroll,
		TagsSpace,
		Title,
		Desc,
	})

	Element.UIElements.Container = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
	}, {
		ContainerListLayout,
		ThumbnailFrame,
		New("Frame", {
			Size = UDim2.new(
				Element.Justify == "Between" and 1 or 0,
				Element.Justify == "Between" and -Config.TextOffset or 0,
				0,
				0
			),
			AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
			BackgroundTransparency = 1,
			Name = "TitleFrame",
		}, {
			TitleRowListLayout,
			ImageFrame,
			TitleTextHolder,
		}),
	})

	for _, TagConfig in next, Config.Tags or {} do
		if not TagsScroll.Visible then
			TagsScroll.Visible = true
			TagsSpace.Visible = true
		end
		TagModule:New(TagConfig, TagsScroll)
	end

	Creator.AddSignal(
		TagsScroll.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
		function()
			TagsScroll.Size = UDim2.new(1, 0, 0, TagsScroll.UIListLayout.AbsoluteContentSize.Y / getLiveScale())
		end
	)

	local LockedIcon = Creator.Image("lock", "lock", 0, Config.Window.Folder, "Lock", true, false, "Text")
	LockedIcon.Size = UDim2.new(0, 18, 0, 18)
	if LockedIcon:FindFirstChild("ImageLabel") then
		LockedIcon.ImageLabel.ImageTransparency = 0.35
	end

	local LockedTitle = New("TextLabel", {
		Text = "Locked",
		TextSize = 15,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextTransparency = 0.1,
	})

	local ElementFullFrame = New("Frame", {
		Size = UDim2.new(1, Element.UIPadding * 2, 1, Element.UIPadding * 2),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ZIndex = 9999999,
	})

	local Locked, LockedTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 0.2,
		ThemeTag = {
			ImageColor3 = "WindowBackground",
		},
		Visible = false,
		Active = false,
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
		LockedIcon,
		LockedTitle,
	}, nil, true)

	local HighlightOutline, HighlightOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local Highlight, HighlightTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local HoverOutline, HoverOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Visible = true,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
		New("UIGradient", {
			Name = "HoverGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.75, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	}, nil, true)

	local Hover, HoverTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIGradient", {
			Name = "HoverGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.5),
				NumberSequenceKeypoint.new(0.75, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local CardOutline, CardOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, Element.UIPadding * 2, 1, Element.UIPadding * 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageTransparency = 0.15,
		Active = false,
		ZIndex = 2,
	}, nil, nil, true)

	local MainSizeConstraint = New("UISizeConstraint", {
		MinSize = Vector2.new(0, initMinRowHeight),
	})
	local MainPadding = New("UIPadding", {
		PaddingTop = UDim.new(0, Element.UIPadding),
		PaddingLeft = UDim.new(0, Element.UIPadding),
		PaddingRight = UDim.new(0, Element.UIPadding),
		PaddingBottom = UDim.new(0, Element.UIPadding),
	})
	local Main, MainTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		ImageTransparency = Element.Color and 0.05 or (not Config.Window.NewElements and 0.93 or nil),
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = not Element.Color and (Config.Window.NewElements and "ElementBackground" or "Text") or nil,
			ImageTransparency = not Element.Color
					and (Config.Window.NewElements and "ElementBackgroundTransparency" or nil)
				or nil,
		},
		ImageColor3 = Element.Color and (typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and Color3.fromHex(
			Creator.Colors[Element.Color]
		) or typeof(Element.Color) == "Color3" and Element.Color) or nil,
	}, {
		MainSizeConstraint,
		CardOutline,
		Element.UIElements.Container,
		ElementFullFrame,
		MainPadding,
	}, true, true)

	Element.UIElements.Main = Main
	Element.UIElements.Locked = Locked

	local densityDestroyed = false
	local function applyDensity(preset)
		if densityDestroyed or not preset then
			return
		end
		local ePad = preset.ElementPadding or Element.UIPadding
		local eInnerY = preset.ElementInnerY
		if eInnerY == nil then
			eInnerY = Config.Window.NewElements and (ePad / 2) or 0
		end
		local wPad = preset.UIPadding or Config.Window.UIPadding
		local minH = (Config.Window.IsPC == false)
			and (preset.MinRowHeightTouch or 44)
			or (preset.MinRowHeightPC or 42)

		Element.UIPadding = ePad
		TagsScrollListLayout.Padding = UDim.new(0, wPad / 2)
		ContainerListLayout.Padding = UDim.new(0, ePad)
		TitleRowListLayout.Padding = UDim.new(0, ePad)
		local innerX = Config.Window.NewElements and (ePad / 2) or 0
		TitleInnerPadding.PaddingTop = UDim.new(0, math.max(0, eInnerY + AddPaddingY))
		TitleInnerPadding.PaddingBottom = UDim.new(0, math.max(0, eInnerY + AddPaddingY))
		TitleInnerPadding.PaddingLeft = UDim.new(0, math.max(0, innerX + AddPaddingX))
		TitleInnerPadding.PaddingRight = UDim.new(0, math.max(0, innerX + AddPaddingX))
		MainSizeConstraint.MinSize = Vector2.new(0, minH)
		MainPadding.PaddingTop = UDim.new(0, ePad)
		MainPadding.PaddingLeft = UDim.new(0, ePad)
		MainPadding.PaddingRight = UDim.new(0, ePad)
		MainPadding.PaddingBottom = UDim.new(0, ePad)
		ElementFullFrame.Size = UDim2.new(1, ePad * 2, 1, ePad * 2)
		CardOutline.Size = UDim2.new(1, ePad * 2, 1, ePad * 2)
		if TitleTextHolder and Element.Justify == "Between" then
			TitleTextHolder.Size = UDim2.new(
				1,
				ImageFrame and (-ImageSize - ePad) or 0,
				1,
				0
			)
		end
	end

	local function cleanupDensityListener()
		if densityDestroyed then
			return
		end
		densityDestroyed = true
		if Config.Window and type(Config.Window._densityListeners) == "table" then
			Config.Window._densityListeners[applyDensity] = nil
		end
	end

	if Config.Window and type(Config.Window._densityListeners) == "table" then
		Config.Window._densityListeners[applyDensity] = applyDensity
	end
	local densityDestroyConn = Creator.AddSignal(Main.Destroying, cleanupDensityListener)

	local hoverMoveConn = nil
	local function disconnectHoverMove()
		if hoverMoveConn then
			pcall(function()
				hoverMoveConn:Disconnect()
			end)
			hoverMoveConn = nil
		end
	end

	if Element.Hover then
		Creator.AddSignal(Main.MouseEnter, function()
			if CanHover then
				Tween(Hover, 0.12, { ImageTransparency = 0.92 }):Play()
				Tween(HoverOutline, 0.12, { ImageTransparency = 0.82 }):Play()
				disconnectHoverMove()
				hoverMoveConn = Main.MouseMoved:Connect(function(x, y)
					if Main.AbsoluteSize.X > 0 then
						local offsetX = ((x - Main.AbsolutePosition.X) / Main.AbsoluteSize.X) - 0.5
						Hover.HoverGradient.Offset = Vector2.new(offsetX, 0)
						HoverOutline.HoverGradient.Offset = Vector2.new(offsetX, 0)
					end
				end)
			end
		end)
		local function endHover()
			disconnectHoverMove()
			if CanHover then
				Tween(Hover, 0.12, { ImageTransparency = 1 }):Play()
				Tween(HoverOutline, 0.12, { ImageTransparency = 1 }):Play()
			end
		end
		Creator.AddSignal(Main.MouseLeave, endHover)
		Creator.AddSignal(Main.InputEnded, function(input)
			if input and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				endHover()
			end
		end)
		Creator.AddSignal(Main.Destroying, disconnectHoverMove)
	end

	function Element:SetTitle(text)
		Element.Title = text
		Title.Text = text or ""
		Title.Visible = text ~= nil and text ~= ""
	end

	function Element:SetDesc(text)
		Element.Desc = text
		Desc.Text = text or ""
		Desc.Visible = text ~= nil and text ~= ""
	end

	function Element:Colorize(obj, prop)
		if Element.Color then
			if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] then
				obj[prop] = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
			elseif typeof(Element.Color) == "Color3" then
				obj[prop] = GetTextColorForHSB(Element.Color)
			end
		end
	end

	if Config.ElementTable then
		Creator.AddSignal(Title:GetPropertyChangedSignal("Text"), function()
			if Element.Title ~= Title.Text then
				Element:SetTitle(Title.Text)
				Config.ElementTable.Title = Title.Text
			end
		end)
		Creator.AddSignal(Desc:GetPropertyChangedSignal("Text"), function()
			if Element.Desc ~= Desc.Text then
				Element:SetDesc(Desc.Text)
				Config.ElementTable.Desc = Desc.Text
			end
		end)
	end

	function Element:SetThumbnail(newThumbnail, newSize)
		Element.Thumbnail = newThumbnail
		if newSize then
			Element.ThumbnailSize = newSize
			ThumbnailSize = newSize
		end
		if ThumbnailFrame then
			ThumbnailFrame:Destroy()
			ThumbnailFrame = nil
		end
		if newThumbnail then
			ThumbnailFrame = Creator.Image(
				newThumbnail,
				Element.Title or "Thumbnail",
				math.max(0, Element.UICorner - 3),
				Config.Window.Folder,
				"Thumbnail",
				false,
				Element.IconThemed
			)
			if ThumbnailFrame then
				ThumbnailFrame.Size = UDim2.new(1, 0, 0, ThumbnailSize)
				ThumbnailFrame.Parent = Element.UIElements.Container
				ThumbnailFrame.LayoutOrder = -1
			end
		end
	end

	function Element:SetImage(newImage, newSize)
		Element.Image = newImage
		if newSize then
			Element.ImageSize = newSize
			ImageSize = newSize
		end
		local OldImageParent = ImageFrame and ImageFrame.Parent or Element.UIElements.Container.TitleFrame
		if ImageFrame then
			ImageFrame:Destroy()
			ImageFrame = nil
		end
		if newImage then
			ImageFrame = Creator.Image(
				newImage,
				newImage,
				math.max(0, Element.UICorner - 3),
				Config.Window.Folder,
				"Image",
				not Element.Color and true or false
			)
			if ImageFrame then
				if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and not string.find(Element.Image, "rbxthumb") then
					ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
				elseif typeof(Element.Color) == "Color3" and not string.find(Element.Image, "rbxthumb") then
					ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Element.Color)
				end
				ImageFrame.Visible = true
				ImageFrame.Parent = OldImageParent
				ImageFrame.LayoutOrder = -99
				ImageFrame.Size = UDim2.new(0, ImageSize, 0, ImageSize)
				IconOffset = ImageSize + Element.UIPadding
			end
		else
			IconOffset = 0
		end
		Element.UIElements.Container.TitleFrame.TitleFrame.Size = UDim2.new(1, -IconOffset, 1, 0)
	end

	function Element:Destroy()
		cleanupDensityListener()
		if densityDestroyConn then
			if Creator.RemoveSignal then
				Creator.RemoveSignal(densityDestroyConn)
			else
				pcall(function()
					densityDestroyConn:Disconnect()
				end)
			end
			densityDestroyConn = nil
		end
		disconnectHoverMove()
		Main:Destroy()
	end

	function Element:Lock(newtitle)
		CanHover = false
		disconnectHoverMove()
		Locked.Active = true
		Locked.Visible = true
		LockedTitle.Text = newtitle or "Locked"
	end

	function Element:Unlock()
		CanHover = true
		Locked.Active = false
		Locked.Visible = false
	end

	function Element:Highlight()
		local OutlineGradient = New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.1, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.3),
				NumberSequenceKeypoint.new(0.9, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
			Offset = Vector2.new(-1, 0),
			Parent = HighlightOutline,
		})

		local HighlightGradient = New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.15, 0.8),
				NumberSequenceKeypoint.new(0.5, 0.15),
				NumberSequenceKeypoint.new(0.85, 0.8),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
			Offset = Vector2.new(-1, 0),
			Parent = Highlight,
		})

		HighlightOutline.ImageTransparency = 0.65
		Highlight.ImageTransparency = 0.9

		Tween(OutlineGradient, 0.65, { Offset = Vector2.new(1, 0) }):Play()
		Tween(HighlightGradient, 0.65, { Offset = Vector2.new(1, 0) }):Play()

		task.delay(0.7, function()
			if HighlightOutline then
				HighlightOutline.ImageTransparency = 1
			end
			if Highlight then
				Highlight.ImageTransparency = 1
			end
			if OutlineGradient then
				OutlineGradient:Destroy()
			end
			if HighlightGradient then
				HighlightGradient:Destroy()
			end
		end)
	end

	function Element.UpdateShape(Tab)
		if Config.Window.NewElements then
			local newShape = Creator:GetElementPosition(
				Tab.Elements,
				Element.Index,
				Config.ParentConfig.ParentTable.__type == "HStack" or Config.ParentConfig.ParentTable.__type == "Group"
			)

			if newShape and Main then
				local outlineShape = getOutlineShape(newShape)
				if MainTable and MainTable.SetType then
					MainTable:SetType(newShape)
				end
				if LockedTable and LockedTable.SetType then
					LockedTable:SetType(newShape)
				end
				if HighlightTable and HighlightTable.SetType then
					HighlightTable:SetType(newShape)
				end
				if HoverTable and HoverTable.SetType then
					HoverTable:SetType(newShape)
				end
				if CardOutlineTable and CardOutlineTable.SetType then
					CardOutlineTable:SetType(outlineShape)
				end
				if HighlightOutlineTable and HighlightOutlineTable.SetType then
					HighlightOutlineTable:SetType(outlineShape)
				end
				if HoverOutlineTable and HoverOutlineTable.SetType then
					HoverOutlineTable:SetType(outlineShape)
				end
			end
		end
	end

	return Element
end
