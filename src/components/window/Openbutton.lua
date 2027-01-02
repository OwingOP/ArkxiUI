-- ArkxiUI Adaptive Floating OpenPill (Monochrome AMOLED)
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local GuiService = cloneref(game:GetService("GuiService"))

local OpenButton = {}

local Creator = require("../../modules/Creator")
local Motion = require("../../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local function GetSafeTopY()
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	local topInset = (ok and typeof(inset) == "Vector2" and inset.Y) or 0
	return math.max(topInset + 28, 36)
end

function OpenButton.New(Window)
	local OpenButtonMain = {
		Button = nil,
		Compact = false,
		OnlyIcon = false,
		IslandMode = true,
		Destroyed = false,
	}

	local islandGen = 0
	local userScale = 1
	local restingPos = nil

	local function getRestScale()
		return OpenButtonMain.Compact and (userScale * 0.94) or userScale
	end

	local function isReducedMotion()
		if Motion.IsReduced then
			return Motion.IsReduced()
		end
		return false
	end

	local Conns = {}
	local function track(sig, fn)
		local c = Creator.AddSignal(sig, fn)
		table.insert(Conns, c)
		return c
	end

	local Icon
	local Title = New("TextLabel", {
		Text = Window.Title or "ArkxiUI",
		TextSize = 14,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		LayoutOrder = 2,
		ThemeTag = {
			TextColor3 = "WindowTopbarTitle",
		},
	})

	local dotChildren = {}
	local dotFrames = {}
	for row = 0, 2 do
		for col = 0, 1 do
			local dot = New("Frame", {
				Size = UDim2.fromOffset(3, 3),
				Position = UDim2.new(0.5, col == 0 and -4 or 1, 0.5, (row - 1) * 5 - 1),
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ThemeTag = {
					BackgroundColor3 = "Icon",
				},
			}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			table.insert(dotChildren, dot)
			table.insert(dotFrames, dot)
		end
	end
	local Drag = New("Frame", {
		Size = UDim2.new(0, 24, 0, 44),
		BackgroundTransparency = 1,
		Name = "Drag",
		LayoutOrder = 0,
	}, dotChildren)

	local Divider = New("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		BackgroundTransparency = 0.84,
		LayoutOrder = 1,
		ThemeTag = {
			BackgroundColor3 = "Outline",
		},
	})

	local Container = New("Frame", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(0.5, 0, 0, GetSafeTopY()),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = Window.Parent,
		BackgroundTransparency = 1,
		Active = true,
		Visible = false,
	})

	local UIScale = New("UIScale", { Scale = 1 })

	local PillButton = New("TextButton", {
		AutomaticSize = "X",
		Active = true,
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 44, 0, 44),
		LayoutOrder = 2,
		ThemeTag = {
			BackgroundColor3 = "Text",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
		Title,
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 14),
		}),
	})

	local ButtonStroke = New("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = "Border",
		Transparency = 0,
		ThemeTag = {
			Color = "Outline",
		},
	})

	local Button = New("Frame", {
		Size = UDim2.new(0, 0, 0, 44),
		AutomaticSize = "X",
		Parent = Container,
		Active = false,
		BackgroundTransparency = 0,
		ZIndex = 99,
		ThemeTag = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		UIScale,
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		ButtonStroke,
		Drag,
		Divider,
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		PillButton,
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 6),
		}),
	})

	OpenButtonMain.Button = Button
	OpenButtonMain.Container = Container
	restingPos = Container.Position

	local function cancelIslandTweens()
		if Motion.Cancel then
			Motion.Cancel(UIScale, "Scale")
			Motion.Cancel(Container, "Position")
		end
		if Creator.CancelTweens then
			Creator.CancelTweens(UIScale)
			Creator.CancelTweens(Container)
			Creator.CancelTweens(Button)
			Creator.CancelTweens(ButtonStroke)
			Creator.CancelTweens(Title)
			Creator.CancelTweens(Divider)
			for _, dot in ipairs(dotFrames) do
				Creator.CancelTweens(dot)
			end
			if Icon then
				Creator.CancelTweens(Icon)
				local img = Icon:FindFirstChild("ImageLabel")
				if img then
					Creator.CancelTweens(img)
				end
			end
		end
	end

	local function setIslandAlpha(alpha)
		Button.BackgroundTransparency = alpha
		if ButtonStroke then
			ButtonStroke.Transparency = alpha
		end
		Title.TextTransparency = alpha
		Divider.BackgroundTransparency = 0.84 + (1 - 0.84) * alpha
		for _, dot in ipairs(dotFrames) do
			dot.BackgroundTransparency = 0.55 + (1 - 0.55) * alpha
		end
		if Icon then
			local img = Icon:FindFirstChild("ImageLabel")
			if img then
				img.ImageTransparency = alpha
			end
		end
	end

	local function tweenIslandAlpha(dur, targetAlpha)
		Tween(Button, dur, { BackgroundTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		if ButtonStroke then
			Tween(ButtonStroke, dur, { Transparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		Tween(Title, dur, { TextTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(Divider, dur, { BackgroundTransparency = 0.84 + (1 - 0.84) * targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		for _, dot in ipairs(dotFrames) do
			Tween(dot, dur, { BackgroundTransparency = 0.55 + (1 - 0.55) * targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		if Icon then
			local img = Icon:FindFirstChild("ImageLabel")
			if img then
				Tween(img, dur, { ImageTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
	end

	local function applyCompactVisuals()
		local hideTitle = OpenButtonMain.OnlyIcon or OpenButtonMain.Compact
		Title.Visible = not hideTitle
		local pad = PillButton:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingLeft = UDim.new(0, hideTitle and 10 or 10)
			pad.PaddingRight = UDim.new(0, hideTitle and 10 or 14)
		end
	end

	function OpenButtonMain:SetCompact(compact)
		OpenButtonMain.Compact = (compact == true)
		Tween(UIScale, 0.16, { Scale = getRestScale() }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		applyCompactVisuals()
	end

	function OpenButtonMain:SetIcon(newIcon)
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if newIcon then
			Icon = Creator.Image(newIcon, Window.Title or "ArkxiUI", 0, Window.Folder, "OpenButton", true, false, "WindowTopbarIcon")
			Icon.Size = UDim2.new(0, 20, 0, 20)
			Icon.LayoutOrder = 0
			if Icon:FindFirstChild("ImageLabel") then
				Icon.ImageLabel.ScaleType = Enum.ScaleType.Fit
			end
			Icon.Parent = PillButton
		end
	end

	if Window.Icon then
		OpenButtonMain:SetIcon(Window.Icon)
	end

	local function getViewportSize()
		local parent = Container.Parent
		if parent and parent:IsA("GuiBase2d") and parent.AbsoluteSize and parent.AbsoluteSize.X > 0 and parent.AbsoluteSize.Y > 0 then
			return parent.AbsoluteSize
		end
		local cam = workspace and workspace.CurrentCamera
		local vp = cam and cam.ViewportSize
		if vp and vp.X > 0 and vp.Y > 0 then
			return vp
		end
		return nil
	end

	local function getClampedPosition(pos)
		local vp = getViewportSize()
		if not vp then
			return pos
		end
		local halfW = math.max(Container.AbsoluteSize.X, 44) * 0.5
		local halfH = math.max(Container.AbsoluteSize.Y, 44) * 0.5
		local topMin = GetSafeTopY() - 28 + halfH
		local absX = pos.X.Scale * vp.X + pos.X.Offset
		local absY = pos.Y.Scale * vp.Y + pos.Y.Offset
		local clampedX = math.clamp(absX, halfW + 8, math.max(halfW + 8, vp.X - halfW - 8))
		local clampedY = math.clamp(absY, topMin + 8, math.max(topMin + 8, vp.Y - halfH - 8))
		if clampedX ~= absX or clampedY ~= absY then
			return UDim2.new(0, clampedX, 0, clampedY)
		end
		return pos
	end

	local function clampToViewport()
		local clamped = getClampedPosition(Container.Position)
		if clamped ~= Container.Position then
			Container.Position = clamped
			restingPos = clamped
		end
	end

	track(Button:GetPropertyChangedSignal("AbsoluteSize"), function()
		Container.Size = UDim2.new(0, math.max(Button.AbsoluteSize.X, 44), 0, math.max(Button.AbsoluteSize.Y, 44))
	end)

	track(PillButton.MouseEnter, function()
		Tween(PillButton, 0.12, { BackgroundTransparency = 0.92 }):Play()
		if OpenButtonMain.Compact and not OpenButtonMain.OnlyIcon then
			Title.Visible = true
		end
	end)
	track(PillButton.MouseLeave, function()
		Tween(PillButton, 0.12, { BackgroundTransparency = 1 }):Play()
		if OpenButtonMain.Compact then
			Title.Visible = false
		end
	end)

	local DragModule = Creator.Drag(Container, { Drag, Container }, function(dragging, _, targetPos)
		if not dragging then
			restingPos = getClampedPosition(targetPos or Container.Position)
		end
	end)

	function OpenButtonMain:SetIslandMode(enabled)
		OpenButtonMain.IslandMode = (enabled ~= false)
		return OpenButtonMain.IslandMode
	end

	function OpenButtonMain:Visible(v)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		cancelIslandTweens()
		Container.Visible = (v == true)
		UIScale.Scale = getRestScale()
		setIslandAlpha(0)
		if v then
			local target = getClampedPosition(restingPos or Container.Position)
			Container.Position = target
			restingPos = target
		end
	end

	function OpenButtonMain:MorphMinimize(fromPos, fromSize)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		cancelIslandTweens()

		local restPos = getClampedPosition(restingPos or Container.Position)
		restingPos = restPos
		local restScale = getRestScale()

		if not OpenButtonMain.IslandMode or isReducedMotion() then
			Container.Position = restPos
			UIScale.Scale = restScale
			setIslandAlpha(0)
			Container.Visible = true
			return
		end

		local startPos = restPos
		if typeof(fromPos) == "UDim2" then
			startPos = getClampedPosition(fromPos)
		end
		local startScale = math.max(0.5, restScale * 0.68)
		if typeof(fromSize) == "Vector2" and fromSize.X > 0 and fromSize.Y > 0 then
			startScale = math.clamp(restScale * 0.66, 0.5, restScale * 0.85)
		end

		Container.Position = startPos
		UIScale.Scale = startScale
		setIslandAlpha(1)
		Container.Visible = true

		tweenIslandAlpha(0.22, 0)
		Motion.Spring(UIScale, "Scale", restScale, "Pop")
		if startPos ~= restPos then
			Motion.Spring(Container, "Position", restPos, { response = 0.28, damping = 0.84 })
		end
	end

	function OpenButtonMain:MorphRestore(onDone)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		local myGen = islandGen
		cancelIslandTweens()

		local doneCalled = false
		local function fireDone()
			if doneCalled or OpenButtonMain.Destroyed or islandGen ~= myGen then
				return
			end
			doneCalled = true
			if type(onDone) == "function" then
				pcall(onDone)
			end
		end

		if not OpenButtonMain.IslandMode or isReducedMotion() or not Container.Visible then
			Container.Visible = false
			UIScale.Scale = getRestScale()
			setIslandAlpha(0)
			fireDone()
			return
		end

		local dur = 0.16
		tweenIslandAlpha(dur, 1)
		Motion.Spring(UIScale, "Scale", math.max(0.45, getRestScale() * 0.72), {
			response = 0.18,
			damping = 0.9,
			onComplete = function()
				if OpenButtonMain.Destroyed or islandGen ~= myGen then
					return
				end
				Container.Visible = false
				UIScale.Scale = getRestScale()
				setIslandAlpha(0)
				fireDone()
			end,
		})
		task.delay(dur + 0.06, function()
			if OpenButtonMain.Destroyed or islandGen ~= myGen then
				return
			end
			Container.Visible = false
			UIScale.Scale = getRestScale()
			setIslandAlpha(0)
			fireDone()
		end)
	end

	function OpenButtonMain:SetScale(scale)
		if typeof(scale) == "number" then
			userScale = math.clamp(scale, 0.5, 2)
			UIScale.Scale = userScale
		end
	end

	function OpenButtonMain:Edit(cfg)
		cfg = cfg or {}
		if cfg.Enabled ~= nil then
			Window.IsOpenButtonEnabled = (cfg.Enabled ~= false)
		end
		if cfg.OnlyMobile ~= nil then
			OpenButtonMain.OnlyMobile = (cfg.OnlyMobile == true)
		end
		if cfg.Draggable ~= nil then
			local canDrag = (cfg.Draggable ~= false)
			Drag.Visible = canDrag
			Divider.Visible = canDrag
			if DragModule and DragModule.Set then
				DragModule:Set(canDrag)
			end
		end
		if cfg.Position and Container then
			Container.Position = cfg.Position
			restingPos = getClampedPosition(cfg.Position)
		end
		if cfg.OnlyIcon ~= nil then
			OpenButtonMain.OnlyIcon = (cfg.OnlyIcon == true)
			applyCompactVisuals()
		end
		if cfg.Compact ~= nil then
			OpenButtonMain:SetCompact(cfg.Compact)
		end
		if Title and cfg.Title then
			Title.Text = cfg.Title
			if Creator.ChangeTranslationKey then
				Creator:ChangeTranslationKey(Title, cfg.Title)
			end
		end
		if cfg.Icon ~= nil then
			OpenButtonMain:SetIcon(cfg.Icon)
		end
		if cfg.Scale then
			OpenButtonMain:SetScale(cfg.Scale)
		end
		-- Maintain monochrome pill geometry + hairline border
		Button.UICorner.CornerRadius = UDim.new(1, 0)
		PillButton.UICorner.CornerRadius = UDim.new(1, 0)
		Button.UIStroke.Thickness = 1
		Button.UIStroke.Transparency = 0
		return OpenButtonMain
	end

	local flashSeq = 0
	local savedTitle = nil
	function OpenButtonMain:Flash(text, duration)
		if OpenButtonMain.Destroyed or not Title then
			return
		end
		flashSeq = flashSeq + 1
		local mySeq = flashSeq
		if savedTitle == nil then
			savedTitle = Title.Text
		end
		Title.Text = tostring(text or savedTitle)
		Title.Visible = true
		Motion.Spring(UIScale, "Scale", 1.07, "Pop")
		task.delay(math.clamp(tonumber(duration) or 1.6, 0.5, 4), function()
			if OpenButtonMain.Destroyed or flashSeq ~= mySeq then
				return
			end
			if savedTitle ~= nil then
				Title.Text = savedTitle
				savedTitle = nil
			end
			applyCompactVisuals()
			Motion.Spring(UIScale, "Scale", getRestScale(), "Snappy")
		end)
	end

	function OpenButtonMain:Destroy()
		if OpenButtonMain.Destroyed then
			return
		end
		OpenButtonMain.Destroyed = true
		islandGen = islandGen + 1
		cancelIslandTweens()
		if DragModule and DragModule.Destroy then
			pcall(function()
				DragModule:Destroy()
			end)
		end
		for i = #Conns, 1, -1 do
			local c = Conns[i]
			Conns[i] = nil
			if c then
				pcall(function()
					c:Disconnect()
				end)
			end
		end
		if Container then
			Container:Destroy()
		end
	end

	if Window.Parent and Window.Parent:IsA("GuiBase2d") then
		track(Window.Parent:GetPropertyChangedSignal("AbsoluteSize"), clampToViewport)
	end

	return OpenButtonMain
end

return OpenButton
