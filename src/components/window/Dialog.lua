local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local DialogModule = {
	Holder = nil,
	Parent = nil,
}

local function GetViewportSize()
	local vp = Vector2.new(1280, 720)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
			vp = cam.ViewportSize
		end
	end)
	return vp
end

local function GetGuiInsetTop()
	local top = 0
	pcall(function()
		local inset = GuiService:GetGuiInset()
		if inset and typeof(inset.Y) == "number" then
			top = inset.Y
		end
	end)
	return top
end

function DialogModule.Create(Key, Type, Window, ArkxiUI, Parent)
	local Dialog = {
		UICorner = Key and 24 or 22,
		UIPadding = Key and 0 or 14,

		Window = Window,
		ArkxiUI = ArkxiUI,
		Closed = false,
		OnCloseCallback = nil,

		UIElements = {},
	}

	Type = Type or "Dialog"

	local function getDur(base)
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return 0
		end
		return base
	end

	local dismissConns = {}
	local function cleanupDismiss()
		for i = #dismissConns, 1, -1 do
			local conn = dismissConns[i]
			dismissConns[i] = nil
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
	end

	local cornerRadius = (Window and Window.UICorner) or 20
	if not Key then
		Dialog.UIElements.FullScreen = New("TextButton", {
			ZIndex = 999,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 1, 0),
			Active = false,
			Visible = false,
			ThemeTag = {
				BackgroundColor3 = "WindowShadow",
			},
			Parent = DialogModule.Parent
				or (Window and Window.UIElements and Window.UIElements.Main and Window.UIElements.Main.Main)
				or Parent,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, cornerRadius),
			}),
		})
	end

	Dialog.UIElements.Main = New("Frame", {
		Size = UDim2.new(0, 280, 0, 0),
		ThemeTag = {
			BackgroundColor3 = Type .. "Background",
		},
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Visible = false,
		Active = true,
		ZIndex = 99999,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, Dialog.UIPadding),
			PaddingLeft = UDim.new(0, Dialog.UIPadding),
			PaddingRight = UDim.new(0, Dialog.UIPadding),
			PaddingBottom = UDim.new(0, Dialog.UIPadding),
		}),
	})

	local DialogScale = New("UIScale", {
		Scale = 0.96,
	})
	Dialog.UIElements.Scale = DialogScale

	local targetScale = 1

	Dialog.UIElements.MainContainer = Creator.NewRoundFrame(Dialog.UICorner, "Squircle", {
		Visible = false,
		ImageTransparency = Key and 0 or 1,
		Parent = (not Key and Dialog.UIElements.FullScreen) or Parent,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = "XY",
		ThemeTag = {
			ImageColor3 = Type .. "Background",
			ImageTransparency = Type .. "BackgroundTransparency",
		},
		ZIndex = 9999,
	}, {
		DialogScale,
		Creator.NewRoundFrame(Dialog.UICorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.15,
			Active = false,
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ZIndex = 10000,
		}),
		Dialog.UIElements.Main,
	})

	local function getHostScale()
		local winMain = Window and Window.UIElements and Window.UIElements.Main and Window.UIElements.Main.Main
		local host = (not Key and Dialog.UIElements.FullScreen and Dialog.UIElements.FullScreen.Parent)
			or (Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Parent)
		if winMain and host == winMain and Window.GetUIScale then
			local ok, s = pcall(function()
				return Window:GetUIScale()
			end)
			if ok and typeof(s) == "number" and s > 0 then
				return s
			end
		end
		return 1
	end

	local function guardAutoSizeFeedback()
		local m = Dialog.UIElements.Main
		local mc = Dialog.UIElements.MainContainer
		if not (m and mc and m.Size) then
			return
		end
		local mcAuto = mc.AutomaticSize
		if m.Size.X.Scale > 0 and (mcAuto == Enum.AutomaticSize.XY or mcAuto == "XY" or mcAuto == Enum.AutomaticSize.X or mcAuto == "X") then
			local vp = GetViewportSize()
			local fallbackW = math.min(math.max(vp.X - 48, 260), 380)
			m.Size = UDim2.new(0, fallbackW, 0, m.Size.Y.Offset)
		end
	end

	local function computeFitScale()
		guardAutoSizeFeedback()
		local vp = GetViewportSize()
		local insetTop = GetGuiInsetTop()
		local maxW = math.max(vp.X - 32, 200)
		local maxH = math.max(vp.Y - insetTop - 24, 180)
		local mc = Dialog.UIElements.MainContainer
		local m = Dialog.UIElements.Main
		local dw, dh = 0, 0

		if mc and mc.Size and mc.Size.X.Scale == 0 and mc.Size.Y.Scale == 0 and mc.Size.X.Offset > 0 and mc.Size.Y.Offset > 0 then
			dw, dh = mc.Size.X.Offset, mc.Size.Y.Offset
		elseif m and m.Size and m.Size.X.Scale == 0 and m.Size.Y.Scale == 0 and m.Size.X.Offset > 0 and m.Size.Y.Offset > 0 then
			dw, dh = m.Size.X.Offset, m.Size.Y.Offset
		else
			local curScale = (DialogScale and DialogScale.Scale and DialogScale.Scale > 0.05) and DialogScale.Scale or 1
			if mc and mc.AbsoluteSize and mc.AbsoluteSize.X > 0 and mc.AbsoluteSize.Y > 0 then
				dw, dh = mc.AbsoluteSize.X / curScale, mc.AbsoluteSize.Y / curScale
			elseif m and m.AbsoluteSize and m.AbsoluteSize.X > 0 and m.AbsoluteSize.Y > 0 then
				dw, dh = m.AbsoluteSize.X / curScale, m.AbsoluteSize.Y / curScale
			end
		end

		if dw > 0 and dh > 0 then
			local hostScale = getHostScale()
			targetScale = math.clamp(math.min(1, maxW / math.max(dw * hostScale, 1), maxH / math.max(dh * hostScale, 1)), 0.45, 1)
		else
			targetScale = 1
		end
		return targetScale
	end

	function Dialog:FitToViewport()
		local s = computeFitScale()
		if DialogScale and not Dialog.Closed then
			DialogScale.Scale = s
		end
		return s
	end

	function Dialog:GetTargetScale()
		return targetScale
	end

	function Dialog:OnClose(fn)
		Dialog.OnCloseCallback = fn
	end

	function Dialog:Open()
		Dialog.Closed = false
		computeFitScale()
		if DialogScale then
			DialogScale.Scale = targetScale * 0.96
		end
		if not Key and Dialog.UIElements.FullScreen then
			Dialog.UIElements.FullScreen.Visible = true
			Dialog.UIElements.FullScreen.Active = true
		end

		cleanupDismiss()
		if not Key then
			if Dialog.UIElements.FullScreen then
				table.insert(dismissConns, Creator.AddSignal(Dialog.UIElements.FullScreen.MouseButton1Click, function()
					if not Dialog.Closed then
						Dialog:Close()
					end
				end))
			end
			table.insert(dismissConns, Creator.AddSignal(UserInputService.InputBegan, function(input, gpe)
				if not gpe and input.KeyCode == Enum.KeyCode.Escape and not Dialog.Closed then
					Dialog:Close()
				end
			end))
		end
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam and cam.GetPropertyChangedSignal then
				table.insert(dismissConns, Creator.AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
					if not Dialog.Closed then
						Dialog:FitToViewport()
					end
				end))
			end
		end)
		if Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Destroying then
			table.insert(dismissConns, Creator.AddSignal(Dialog.UIElements.MainContainer.Destroying, cleanupDismiss))
		end

		local openDur = getDur(0.14)
		task.spawn(function()
			if Dialog.Closed then
				return
			end
			Dialog.UIElements.MainContainer.Visible = true
			if not Key and Dialog.UIElements.FullScreen then
				Tween(Dialog.UIElements.FullScreen, openDur, { BackgroundTransparency = 0.55 }):Play()
			end
			local targetAlpha = Creator.GetThemeProperty(Type .. "BackgroundTransparency", Creator.Theme)
			if typeof(targetAlpha) ~= "number" then
				targetAlpha = 0
			end
			Tween(Dialog.UIElements.MainContainer, openDur, { ImageTransparency = targetAlpha }):Play()
			Tween(DialogScale, openDur, { Scale = targetScale }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			task.delay(getDur(0.03), function()
				if not Dialog.Closed and Dialog.UIElements.Main then
					Dialog.UIElements.Main.Visible = true
					task.defer(function()
						if not Dialog.Closed then
							local prev = targetScale
							local updated = computeFitScale()
							if math.abs(updated - prev) > 0.005 then
								Tween(DialogScale, getDur(0.12), { Scale = updated }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
							end
						end
					end)
				end
			end)
		end)
	end

	function Dialog:Close()
		if Dialog.Closed then
			return function() end
		end
		Dialog.Closed = true
		cleanupDismiss()

		if Dialog.OnCloseCallback then
			task.spawn(function()
				Creator.SafeCallback(Dialog.OnCloseCallback)
			end)
		end

		local closeDur = getDur(0.12)
		if not Key and Dialog.UIElements.FullScreen then
			Tween(Dialog.UIElements.FullScreen, closeDur, { BackgroundTransparency = 1 }):Play()
			Dialog.UIElements.FullScreen.Active = false
		end
		if Dialog.UIElements.Main then
			Dialog.UIElements.Main.Visible = false
		end
		if Dialog.UIElements.MainContainer then
			Tween(Dialog.UIElements.MainContainer, closeDur, { ImageTransparency = 1 }):Play()
			Tween(DialogScale, closeDur, { Scale = targetScale * 0.96 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end

		task.delay(closeDur + 0.02, function()
			if not Key then
				if Dialog.UIElements.FullScreen then
					Dialog.UIElements.FullScreen:Destroy()
				end
				if Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Parent then
					Dialog.UIElements.MainContainer:Destroy()
				end
			else
				if Dialog.UIElements.MainContainer then
					Dialog.UIElements.MainContainer:Destroy()
				end
			end
		end)

		return function() end
	end

	return Dialog
end

return DialogModule
