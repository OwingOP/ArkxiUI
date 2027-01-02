local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local okGuiService, GuiService = pcall(function()
	return cloneref(game:GetService("GuiService"))
end)
if not okGuiService then
	GuiService = nil
end

local Element = {}

local POPOUT_BTN_SIZE = 32
local FLOATING_HEADER_H = 40
local FLOATING_ZINDEX = 200
local FLOATING_MIN_W = 240
local FLOATING_MAX_W = 440
local FLOATING_MIN_BODY_H = 64
local FLOATING_MARGIN = 8

local function clampNum(val, minVal, maxVal)
	if val < minVal then
		return minVal
	end
	if val > maxVal then
		return maxVal
	end
	return val
end

local function roundInt(val)
	return math.floor(val + 0.5)
end

local function getTopInset()
	if not GuiService then
		return 0
	end
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	if ok and typeof(inset) == "Vector2" then
		return math.max(inset.Y, 0)
	end
	return 0
end

local function getViewportSize()
	local ok, vp = pcall(function()
		local cam = workspace and workspace.CurrentCamera
		return cam and cam.ViewportSize
	end)
	if ok and typeof(vp) == "Vector2" and vp.X > 0 and vp.Y > 0 then
		return vp
	end
	return Vector2.new(1280, 720)
end

local function supportsGroupTransparency(obj)
	if not obj then
		return false
	end
	local okIs, isCg = pcall(function()
		return obj:IsA("CanvasGroup")
	end)
	if not okIs or not isCg then
		return false
	end
	local okProp, val = pcall(function()
		return obj.GroupTransparency
	end)
	return okProp and type(val) == "number"
end

local function setGroupTransparency(obj, val)
	if not supportsGroupTransparency(obj) then
		return
	end
	pcall(function()
		obj.GroupTransparency = val
	end)
end

local function createContentContainer(props, children)
	local cgProps = {}
	for k, v in pairs(props) do
		cgProps[k] = v
	end
	cgProps.GroupTransparency = 1
	local ok, obj = pcall(New, "CanvasGroup", cgProps, children)
	if ok and obj then
		return obj
	end
	return New("Frame", props, children)
end

local function buildPopOutGlyph()
	local function bar(w, h, ox, oy, rot)
		return New("Frame", {
			Size = UDim2.new(0, w, 0, h),
			Position = UDim2.new(0.5, ox, 0.5, oy),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = rot or 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
		})
	end
	return New("Frame", {
		Name = "PopOutGlyph",
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		bar(10, 1.5, -1, 5), -- bottom
		bar(1.5, 10, -5.5, 0.5), -- left
		bar(5, 1.5, -3.5, -4), -- top-left stub
		bar(1.5, 5, 3.5, 3), -- right-bottom stub
		bar(7, 1.5, 2.5, -2.5, -45), -- diagonal arrow shaft
		bar(4.5, 1.5, 3.5, -5), -- arrow head top
		bar(1.5, 4.5, 5, -3.5), -- arrow head right
	})
end

local function buildGripDots(zIndex)
	local dots = {}
	for row = 0, 2 do
		for col = 0, 1 do
			table.insert(dots, New("Frame", {
				Size = UDim2.new(0, 2.5, 0, 2.5),
				Position = UDim2.new(0.5, col == 0 and -3 or 3, 0.5, (row - 1) * 4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
				BackgroundTransparency = 0.25,
				ZIndex = zIndex,
				ThemeTag = { BackgroundColor3 = "TextSecondary" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}))
		end
	end
	return New("Frame", {
		Name = "GripDots",
		Size = UDim2.new(0, 12, 0, 16),
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, dots)
end

local function safeDisconnectList(list)
	for i = #list, 1, -1 do
		local c = list[i]
		list[i] = nil
		if c then
			Creator.RemoveSignal(c)
		end
	end
end

local function purgeCreatorRefs(root)
	if not root then
		return
	end
	local objects = Creator.Objects
	local fontObjects = Creator.FontObjects
	if not objects and not fontObjects then
		return
	end
	local function purgeOne(obj)
		if not obj then
			return
		end
		if objects then
			objects[obj] = nil
		end
		if fontObjects then
			fontObjects[obj] = nil
		end
	end
	local function walkChildren(node)
		purgeOne(node)
		local okCh, children = pcall(function()
			return node:GetChildren()
		end)
		if okCh and type(children) == "table" then
			for _, ch in ipairs(children) do
				walkChildren(ch)
			end
		end
	end
	local okDesc, desc = pcall(function()
		return root:GetDescendants()
	end)
	if okDesc and type(desc) == "table" then
		purgeOne(root)
		for _, d in ipairs(desc) do
			purgeOne(d)
		end
	else
		walkChildren(root)
	end
end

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

	local function isReducedMotion()
		return (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) == true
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
		PopOutEnabled = (Config.PopOut == true),
		UIElements = {},

		HeaderSize = math.max(Config.HeaderSize or 48, 44),
		IconSize = 20,
		Padding = 10,

		Elements = {},
		Expandable = false,
	}

	local Icon
	local Main
	local TitleContainer
	local PopOutBtn
	local destroyed = false
	local deferredDone = false
	local collapseGen = 0
	local poppedOut = false
	local popOutState = nil
	local conns = {}
	local popOutConns = {}

	local function trackConn(sig, fn)
		if not sig then
			return nil
		end
		local c = Creator.AddSignal(sig, fn)
		conns[#conns + 1] = c
		return c
	end

	local function trackPopOutConn(sig, fn)
		if not sig then
			return nil
		end
		local c = Creator.AddSignal(sig, fn)
		popOutConns[#popOutConns + 1] = c
		return c
	end

	local function clearPopOutConns()
		safeDisconnectList(popOutConns)
	end

	local function clearAllConns()
		clearPopOutConns()
		safeDisconnectList(conns)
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
			LayoutOrder = 4,
		}, { img })
	else
		ChevronIconFrame = New("Frame", {
			Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize),
			BackgroundTransparency = 1,
			Visible = false,
			LayoutOrder = 4,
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

	local function UpdateTitleSize()
		if not TitleContainer then
			return
		end
		local offset = 0
		if Icon then
			offset = offset - (Section.IconSize + 8)
		end
		if PopOutBtn and PopOutBtn.Visible then
			offset = offset - (POPOUT_BTN_SIZE + 8)
		end
		if ChevronIconFrame.Visible then
			offset = offset - (Section.IconSize + 8)
		end
		TitleContainer.Size = UDim2.new(1, offset, 0, 0)
	end

	function Section:SetIcon(i)
		Section.Icon = i or nil
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if i then
			local folder = (Config.Window and Config.Window.Folder) or "ArkxiUI"
			Icon = Creator.Image(
				i,
				i .. ":" .. Section.Title,
				0,
				folder,
				Section.__type,
				true,
				Section.IconThemed,
				"SectionIcon"
			)
			Icon.Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize)
			Icon.LayoutOrder = 1
			if Main and Main.Outline and Main.Outline.Top then
				Icon.Parent = Main.Outline.Top
			end
		end
		UpdateTitleSize()
	end

	if Section.Icon then
		Section:SetIcon(Section.Icon)
	end

	TitleContainer = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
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

	local ContentContainer = createContentContainer({
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		Name = "Content",
		Visible = false,
		ClipsDescendants = true,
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
	})

	Main = Creator.NewRoundFrame(Config.Window.ElementConfig.UICorner, "Squircle", {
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
			ContentContainer,
		}),
	})

	Section.ElementFrame = Main

	local function getHeaderHeight(scale)
		local absY = (Main.Outline.Top.AbsoluteSize and Main.Outline.Top.AbsoluteSize.Y) or 0
		if absY > 0 then
			return absY / scale
		end
		return DescFrame and (Section.HeaderSize + 18) or Section.HeaderSize
	end

	local function getContentHeight(scale)
		local content = Main.Outline.Content
		local absY = (content.AbsoluteSize and content.AbsoluteSize.Y) or 0
		local layout = content:FindFirstChildOfClass("UIListLayout")
		local layoutY = (layout and layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
		local padBottom = 0
		if Section.Box and Config.Window and Config.Window.ElementConfig and Config.Window.ElementConfig.UIPadding then
			padBottom = Config.Window.ElementConfig.UIPadding / 1.5
		end
		if absY > 0 and absY >= layoutY then
			return absY / scale
		end
		if layoutY > 0 then
			return (layoutY / scale) + padBottom
		end
		return 0
	end

	local function computeClampedPanelPos(x, y, panelW, panelH, scale)
		local vp = getViewportSize()
		local topInset = getTopInset()
		local renderedW = panelW * scale
		local renderedH = panelH * scale
		local minX = FLOATING_MARGIN
		local minY = math.max(topInset + FLOATING_MARGIN, FLOATING_MARGIN)
		local maxX = math.max(minX, vp.X - renderedW - FLOATING_MARGIN)
		local maxY = math.max(minY, vp.Y - renderedH - FLOATING_MARGIN)
		return clampNum(roundInt(x), minX, maxX), clampNum(roundInt(y), minY, maxY)
	end

	local function computePanelSize(scale)
		local vp = getViewportSize()
		local topInset = getTopInset()
		local maxUnscaledW = math.max(180, (vp.X - (FLOATING_MARGIN * 2)) / scale)
		local maxUnscaledH = math.max(FLOATING_HEADER_H + FLOATING_MIN_BODY_H + 1, (vp.Y - topInset - (FLOATING_MARGIN * 2)) / scale)
		local rawW = (Main.AbsoluteSize and Main.AbsoluteSize.X > 40) and (Main.AbsoluteSize.X / scale) or 320
		local panelW = math.min(clampNum(roundInt(rawW), FLOATING_MIN_W, FLOATING_MAX_W), roundInt(maxUnscaledW))
		local bodyPad = 16
		local contentH = Section.Opened and getContentHeight(scale) or 0
		local desiredBodyH = math.max(FLOATING_MIN_BODY_H, roundInt(contentH + bodyPad))
		local panelH = math.min(FLOATING_HEADER_H + 1 + desiredBodyH, roundInt(maxUnscaledH))
		return panelW, panelH, contentH + bodyPad
	end

	local function syncFloatingLayout(recomputeScale)
		if not poppedOut or not popOutState or not popOutState.panel then
			return
		end
		local state = popOutState
		local scale = GetUIScale()
		if recomputeScale and state.panelScale then
			state.panelScale.Scale = scale
		end
		local panelW, panelH, canvasH = computePanelSize(scale)
		state.panel.Size = UDim2.new(0, panelW, 0, panelH)
		if state.body then
			state.body.CanvasSize = UDim2.new(0, 0, 0, math.max(0, roundInt(canvasH)))
		end
		local curPos = state.panel.Position
		local curX = curPos and curPos.X.Offset or FLOATING_MARGIN
		local curY = curPos and curPos.Y.Offset or (getTopInset() + FLOATING_MARGIN)
		local cx, cy = computeClampedPanelPos(curX, curY, panelW, panelH, scale)
		state.panel.Position = UDim2.new(0, cx, 0, cy)
	end

	local function destroyPopOutResources(reparentBack)
		local state = popOutState
		if not state then
			poppedOut = false
			return
		end
		poppedOut = false
		popOutState = nil
		clearPopOutConns()

		if state.dragModule and state.dragModule.Destroy then
			pcall(function()
				state.dragModule:Destroy()
			end)
		end

		if reparentBack and not destroyed and Main then
			pcall(function()
				if state.origParent then
					Main.Parent = state.origParent
				end
				Main.LayoutOrder = state.origLayoutOrder
				Main.AnchorPoint = state.origAnchorPoint
				Main.Position = state.origPosition
				Main.Size = state.origSize
				Main.AutomaticSize = state.origAutomaticSize
				if Main.Outline and Main.Outline.Top then
					Main.Outline.Top.Visible = state.origTopVisible
				end
				if Main.Outline and Main.Outline.Content then
					Main.Outline.Content.Position = state.origContentPos
					Main.Outline.Content.Visible = state.origContentVisible
				end
			end)
		end

		if state.panel then
			purgeCreatorRefs(state.panel)
			pcall(function()
				state.panel:Destroy()
			end)
		end

		return state
	end

	local function ensurePopOutButton()
		if destroyed or PopOutBtn then
			return PopOutBtn
		end
		if not Main or not Main.Outline or not Main.Outline.Top then
			return nil
		end
		PopOutBtn = New("TextButton", {
			Name = "PopOutButton",
			Size = UDim2.new(0, POPOUT_BTN_SIZE, 0, POPOUT_BTN_SIZE),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 3,
			Visible = true,
			Parent = Main.Outline.Top,
			ThemeTag = { BackgroundColor3 = "Control" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			buildPopOutGlyph(),
		})
		trackConn(PopOutBtn.MouseEnter, function()
			if destroyed or not PopOutBtn then
				return
			end
			if isReducedMotion() then
				PopOutBtn.BackgroundTransparency = 0.15
			else
				Tween(PopOutBtn, 0.14, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)
		trackConn(PopOutBtn.MouseLeave, function()
			if destroyed or not PopOutBtn then
				return
			end
			if isReducedMotion() then
				PopOutBtn.BackgroundTransparency = 1
			else
				Tween(PopOutBtn, 0.16, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)
		trackConn(PopOutBtn.MouseButton1Click, function()
			if destroyed then
				return
			end
			Section:PopOut()
		end)
		UpdateTitleSize()
		return PopOutBtn
	end

	if Section.PopOutEnabled then
		ensurePopOutButton()
	end

	trackConn(Main.Outline.Top:GetPropertyChangedSignal("AbsoluteSize"), function()
		if destroyed or poppedOut or not Main or not Main.Parent then
			return
		end
		Main.Outline.Content.Position = UDim2.new(0, 0, 0, getHeaderHeight(GetUIScale()) + 10)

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
			if deferredDone and not poppedOut and not destroyed then
				Main.AutomaticSize = "None"
				Main.Outline.Top.Size = UDim2.new(1, 0, 0, (not DescFrame and Section.HeaderSize or 0))
				Main.Outline.Top.AutomaticSize = DescFrame and "Y" or "None"
				if Section.Opened then
					Section:Open(true)
				else
					Section:Close(true)
				end
			end
		end
	end, ElementsModule, Config.UIScale, Config.Tab)

	UpdateTitleSize()

	function Section:SetTitle(Title)
		Section.Title = Title
		TitleFrame.Text = Title
		if popOutState and popOutState.titleLabel then
			popOutState.titleLabel.Text = Title
		end
	end

	function Section:SetDesc(Desc)
		Section.Desc = Desc
		if not DescFrame then
			DescFrame = createTitle(Desc, "Desc")
		end
		DescFrame.Text = Desc
	end

	function Section:Open(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		collapseGen = collapseGen + 1
		local myGen = collapseGen
		Section.Opened = true
		local content = Main.Outline.Content
		if poppedOut then
			content.Visible = true
			setGroupTransparency(content, 0)
			ChevronRotateTarget.Rotation = 180
			syncFloatingLayout(false)
			return Section
		end
		local scale = GetUIScale()
		local instant = (IsNotAnim == true) or isReducedMotion()
		if not content.Visible then
			if not instant then
				setGroupTransparency(content, 1)
			end
			content.Visible = true
		end
		local headerH = getHeaderHeight(scale)
		local contentH = getContentHeight(scale)
		content.Position = UDim2.new(0, 0, 0, headerH + 10)
		local targetH = headerH + contentH + 10
		local targetSize = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
		if instant then
			Creator.CancelTweens(Main)
			Creator.CancelTweens(ChevronRotateTarget)
			if supportsGroupTransparency(content) then
				Creator.CancelTweens(content)
			end
			Main.Size = targetSize
			ChevronRotateTarget.Rotation = 180
			setGroupTransparency(content, 0)
		else
			Tween(Main, 0.28, { Size = targetSize }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if supportsGroupTransparency(content) then
				Tween(content, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			if collapseGen == myGen then
				content.Visible = true
			end
		end
		return Section
	end

	function Section:Close(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		collapseGen = collapseGen + 1
		local myGen = collapseGen
		Section.Opened = false
		local content = Main.Outline.Content
		if poppedOut then
			setGroupTransparency(content, 1)
			content.Visible = false
			ChevronRotateTarget.Rotation = 0
			syncFloatingLayout(false)
			return Section
		end
		local scale = GetUIScale()
		local instant = (IsNotAnim == true) or isReducedMotion()
		local targetH = getHeaderHeight(scale)
		local targetSize = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
		if instant then
			Creator.CancelTweens(Main)
			Creator.CancelTweens(ChevronRotateTarget)
			if supportsGroupTransparency(content) then
				Creator.CancelTweens(content)
			end
			Main.Size = targetSize
			ChevronRotateTarget.Rotation = 0
			setGroupTransparency(content, 1)
			content.Visible = false
		else
			Tween(Main, 0.22, { Size = targetSize }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if supportsGroupTransparency(content) then
				Tween(content, 0.14, { GroupTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			task.delay(0.22, function()
				if destroyed or poppedOut or collapseGen ~= myGen or Section.Opened then
					return
				end
				content.Visible = false
			end)
		end
		return Section
	end

	function Section:ToggleCollapse(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		if Section.Opened then
			return Section:Close(IsNotAnim)
		end
		return Section:Open(IsNotAnim)
	end

	function Section:IsCollapsed()
		return not Section.Opened
	end

	function Section:IsPoppedOut()
		return poppedOut
	end

	function Section:Dock()
		if not poppedOut then
			return Section
		end
		local state = destroyPopOutResources(true)
		if not state or destroyed then
			return Section
		end
		collapseGen = collapseGen + 1
		Section.Opened = state.wasOpened
		if Section.Expandable and Main and Main.Outline and Main.Outline.Content then
			if state.wasOpened then
				Main.Outline.Content.Visible = true
				setGroupTransparency(Main.Outline.Content, 0)
				ChevronRotateTarget.Rotation = 180
			else
				Main.Outline.Content.Visible = false
				setGroupTransparency(Main.Outline.Content, 1)
				ChevronRotateTarget.Rotation = 0
			end
		end
		return Section
	end

	function Section:PopOut()
		if destroyed or poppedOut or not Main then
			return Section
		end
		local overlayParent = (Config.ArkxiUI and Config.ArkxiUI.ScreenGui)
			or (Config.Window and Config.Window.UIElements and Config.Window.UIElements.Main and Config.Window.UIElements.Main.Parent)
			or Main.Parent
		if not overlayParent then
			return Section
		end

		Section.PopOutEnabled = true
		ensurePopOutButton()

		local origParent = Main.Parent
		local origLayoutOrder = Main.LayoutOrder
		local origSize = Main.Size
		local origPosition = Main.Position
		local origAnchorPoint = Main.AnchorPoint
		local origAutomaticSize = Main.AutomaticSize
		local origTopVisible = Main.Outline.Top.Visible
		local origContentPos = Main.Outline.Content.Position
		local origContentVisible = Main.Outline.Content.Visible
		local wasOpened = Section.Opened

		local scale = GetUIScale()
		local panelW, panelH, canvasH = computePanelSize(scale)
		if Section.Expandable and not wasOpened then
			-- Auto-open measurement before computing initial height
			local prevGen = collapseGen
			collapseGen = prevGen + 1
			Section.Opened = true
			panelW, panelH, canvasH = computePanelSize(scale)
		end

		local absPos = Main.AbsolutePosition
		local vp = getViewportSize()
		local startX = (absPos and absPos.X > 0 and absPos.X < vp.X - 40) and absPos.X or ((vp.X - panelW * scale) * 0.5)
		local startY = (absPos and absPos.Y > 0 and absPos.Y < vp.Y - 40) and absPos.Y or ((vp.Y - panelH * scale) * 0.5)
		startX, startY = computeClampedPanelPos(startX, startY, panelW, panelH, scale)

		local panelScale = New("UIScale", { Scale = scale })

		local titleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -30, 1, 0),
			Position = UDim2.new(0, 28, 0, 0),
			BackgroundTransparency = 1,
			Text = Section.Title,
			TextColor3 = Color3.fromHex("#F5F5F7"),
			TextSize = 14,
			TextXAlignment = "Left",
			TextTruncate = Enum.TextTruncate and Enum.TextTruncate.AtEnd or nil,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			ZIndex = FLOATING_ZINDEX + 3,
			ThemeTag = { TextColor3 = "Text" },
		})

		local dragHandle = New("Frame", {
			Name = "DragHandle",
			Size = UDim2.new(1, -76, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = FLOATING_ZINDEX + 2,
		}, {
			buildGripDots(FLOATING_ZINDEX + 3),
			titleLabel,
		})

		local dockButton = New("TextButton", {
			Name = "DockButton",
			Size = UDim2.new(0, 60, 0, 30),
			Position = UDim2.new(1, -8, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "Dock",
			TextColor3 = Color3.fromHex("#F5F5F7"),
			TextSize = 12,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			ZIndex = FLOATING_ZINDEX + 3,
			ThemeTag = {
				BackgroundColor3 = "Control",
				TextColor3 = "Text",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", {
				Color = Color3.fromHex("#2E2E33"),
				Thickness = 1,
				Transparency = 0.25,
				ThemeTag = { Color = "Border" },
			}),
		})

		local headerBar = New("Frame", {
			Name = "Header",
			Size = UDim2.new(1, 0, 0, FLOATING_HEADER_H),
			BackgroundColor3 = Color3.fromHex("#141417"),
			BorderSizePixel = 0,
			ZIndex = FLOATING_ZINDEX + 1,
			ThemeTag = { BackgroundColor3 = "Card" },
		}, {
			dragHandle,
			dockButton,
		})

		local headerDivider = New("Frame", {
			Name = "Divider",
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 0, FLOATING_HEADER_H),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BorderSizePixel = 0,
			ZIndex = FLOATING_ZINDEX + 2,
			ThemeTag = { BackgroundColor3 = "Outline" },
		})

		local body = New("ScrollingFrame", {
			Name = "Body",
			Position = UDim2.new(0, 0, 0, FLOATING_HEADER_H + 1),
			Size = UDim2.new(1, 0, 1, -(FLOATING_HEADER_H + 1)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageTransparency = 0.5,
			ScrollBarImageColor3 = Color3.fromHex("#A1A1AA"),
			CanvasSize = UDim2.new(0, 0, 0, math.max(0, roundInt(canvasH))),
			ClipsDescendants = true,
			ZIndex = FLOATING_ZINDEX + 1,
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
			}),
		})

		local floatingPanel = New("Frame", {
			Name = "ArkxiFloatingSection_" .. tostring(Section.Title),
			Parent = overlayParent,
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, startX, 0, startY),
			Size = UDim2.new(0, panelW, 0, panelH),
			BackgroundColor3 = Color3.fromHex("#0C0C0E"),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			ZIndex = FLOATING_ZINDEX,
			ThemeTag = { BackgroundColor3 = "Background" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 12) }),
			New("UIStroke", {
				Color = Color3.fromHex("#2E2E33"),
				Thickness = 1,
				Transparency = 0.15,
				ThemeTag = { Color = "Border" },
			}),
			panelScale,
			headerBar,
			headerDivider,
			body,
		})

		local dragModule = Creator.Drag(floatingPanel, { dragHandle }, nil, {
			Enabled = true,
			BackgroundAlpha = 0.65,
			ContentAlpha = 0.45,
		})

		poppedOut = true
		popOutState = {
			panel = floatingPanel,
			panelScale = panelScale,
			body = body,
			titleLabel = titleLabel,
			dragModule = dragModule,
			origParent = origParent,
			origLayoutOrder = origLayoutOrder,
			origSize = origSize,
			origPosition = origPosition,
			origAnchorPoint = origAnchorPoint,
			origAutomaticSize = origAutomaticSize,
			origTopVisible = origTopVisible,
			origContentPos = origContentPos,
			origContentVisible = origContentVisible,
			wasOpened = wasOpened,
		}

		Creator.CancelTweens(Main)
		Creator.CancelTweens(ChevronRotateTarget)
		if supportsGroupTransparency(Main.Outline.Content) then
			Creator.CancelTweens(Main.Outline.Content)
		end

		Main.Parent = body
		Main.LayoutOrder = 0
		Main.AnchorPoint = Vector2.new(0, 0)
		Main.Position = UDim2.new(0, 0, 0, 0)
		Main.Size = UDim2.new(1, 0, 0, 0)
		Main.AutomaticSize = "Y"
		Main.Outline.Top.Visible = false
		Main.Outline.Content.Position = UDim2.new(0, 0, 0, 0)
		Main.Outline.Content.Visible = true
		setGroupTransparency(Main.Outline.Content, 0)
		if Section.Expandable then
			ChevronRotateTarget.Rotation = 180
		end
		syncFloatingLayout(true)

		trackPopOutConn(dockButton.MouseButton1Click, function()
			if not destroyed and poppedOut then
				Section:Dock()
			end
		end)

		local function onHostDestroying()
			if destroyed or not poppedOut then
				return
			end
			Section:Destroy()
		end

		trackPopOutConn(floatingPanel.Destroying, onHostDestroying)

		local screenGui = Config.ArkxiUI and Config.ArkxiUI.ScreenGui
		if screenGui and screenGui.Destroying and screenGui ~= floatingPanel then
			trackPopOutConn(screenGui.Destroying, onHostDestroying)
		end

		local winMain = Config.Window and Config.Window.UIElements and Config.Window.UIElements.Main
		if winMain and winMain.Destroying and winMain ~= screenGui and winMain ~= origParent then
			trackPopOutConn(winMain.Destroying, onHostDestroying)
		end

		if origParent and origParent.Destroying and origParent ~= screenGui and origParent ~= overlayParent then
			trackPopOutConn(origParent.Destroying, onHostDestroying)
		end

		local scaleObj = Config.ArkxiUI and Config.ArkxiUI.UIScaleObj
		if scaleObj and scaleObj.GetPropertyChangedSignal then
			local okSig, sig = pcall(function()
				return scaleObj:GetPropertyChangedSignal("Scale")
			end)
			if okSig and sig then
				trackPopOutConn(sig, function()
					if not destroyed and poppedOut then
						syncFloatingLayout(true)
					end
				end)
			end
		end

		local okCam, cam = pcall(function()
			return workspace and workspace.CurrentCamera
		end)
		if okCam and cam and cam.GetPropertyChangedSignal then
			local okVpSig, vpSig = pcall(function()
				return cam:GetPropertyChangedSignal("ViewportSize")
			end)
			if okVpSig and vpSig then
				trackPopOutConn(vpSig, function()
					if not destroyed and poppedOut then
						syncFloatingLayout(true)
					end
				end)
			end
		end

		return Section
	end

	function Section:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		collapseGen = collapseGen + 1
		destroyPopOutResources(false)
		clearAllConns()
		local snapshot = {}
		for _, element in next, Section.Elements do
			table.insert(snapshot, element)
		end
		for _, element in ipairs(snapshot) do
			if element and element.Destroy then
				element:Destroy()
			end
		end
		if Icon then
			pcall(function()
				Icon:Destroy()
			end)
			Icon = nil
		end
		if Main then
			pcall(function()
				Main:Destroy()
			end)
		end
	end

	trackConn(Main.Outline.Top.MouseButton1Click, function()
		if Section.Expandable and not poppedOut then
			Section:ToggleCollapse()
		end
	end)

	trackConn(Main.Outline.Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if destroyed then
			return
		end
		if poppedOut then
			syncFloatingLayout(false)
			return
		end
		if Section.Opened then
			Section:Open(true)
		else
			Section:Close(true)
		end
	end)

	trackConn(Main.Destroying, function()
		if not destroyed then
			destroyed = true
			collapseGen = collapseGen + 1
			destroyPopOutResources(false)
			clearAllConns()
		end
	end)

	task.defer(function()
		deferredDone = true
		if destroyed or poppedOut or not Main or not Main.Parent then
			return
		end
		if Section.Expandable then
			Main.Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, getHeaderHeight(GetUIScale()))
			Main.AutomaticSize = "None"
			Main.Outline.Top.Size = UDim2.new(1, 0, 0, (not DescFrame and Section.HeaderSize or 0))
			Main.Outline.Top.AutomaticSize = (not Section.Expandable or DescFrame) and "Y" or "None"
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
