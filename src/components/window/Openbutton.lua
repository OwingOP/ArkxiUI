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
		Destroyed = false,
	}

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
	for row = 0, 2 do
		for col = 0, 1 do
			table.insert(dotChildren, New("Frame", {
				Size = UDim2.fromOffset(3, 3),
				Position = UDim2.new(0.5, col == 0 and -4 or 1, 0.5, (row - 1) * 5 - 1),
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ThemeTag = {
					BackgroundColor3 = "Icon",
				},
			}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }))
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
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = "Border",
			Transparency = 0,
			ThemeTag = {
				Color = "Outline",
			},
		}),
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
		Tween(UIScale, 0.16, { Scale = OpenButtonMain.Compact and 0.94 or 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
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

	local function clampToViewport()
		local parent = Container.Parent
		if not parent or not parent:IsA("GuiBase2d") then
			return
		end
		local vp = parent.AbsoluteSize
		if vp.X <= 0 or vp.Y <= 0 then
			return
		end
		local halfW = math.max(Container.AbsoluteSize.X, 44) * 0.5
		local halfH = math.max(Container.AbsoluteSize.Y, 44) * 0.5
		local topMin = GetSafeTopY() - 28 + halfH
		local absX = Container.Position.X.Scale * vp.X + Container.Position.X.Offset
		local absY = Container.Position.Y.Scale * vp.Y + Container.Position.Y.Offset
		local clampedX = math.clamp(absX, halfW + 8, math.max(halfW + 8, vp.X - halfW - 8))
		local clampedY = math.clamp(absY, topMin + 8, math.max(topMin + 8, vp.Y - halfH - 8))
		if clampedX ~= absX or clampedY ~= absY then
			Container.Position = UDim2.new(0, clampedX, 0, clampedY)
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

	local DragModule = Creator.Drag(Container, { Drag, Container })

	function OpenButtonMain:Visible(v)
		if OpenButtonMain.Destroyed then
			return
		end
		Container.Visible = (v == true)
		if v then
			clampToViewport()
		end
	end

	function OpenButtonMain:SetScale(scale)
		if typeof(scale) == "number" then
			UIScale.Scale = math.clamp(scale, 0.5, 2)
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
			Motion.Spring(UIScale, "Scale", OpenButtonMain.Compact and 0.94 or 1, "Snappy")
		end)
	end

	function OpenButtonMain:Destroy()
		if OpenButtonMain.Destroyed then
			return
		end
		OpenButtonMain.Destroyed = true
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
