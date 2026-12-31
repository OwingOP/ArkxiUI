local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local DialogModule = {
	Holder = nil,
	Parent = nil,
}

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

	Dialog.UIElements.MainContainer = Creator.NewRoundFrame(Dialog.UICorner, "Squircle", {
		Visible = false,
		ImageTransparency = Key and 0.12 or 1,
		Parent = Parent or Dialog.UIElements.FullScreen,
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
			ImageTransparency = 0.84,
			Active = false,
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ZIndex = 10000,
		}),
		Dialog.UIElements.Main,
	})

	function Dialog:OnClose(fn)
		Dialog.OnCloseCallback = fn
	end

	function Dialog:Open()
		Dialog.Closed = false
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
				targetAlpha = 0.04
			end
			Tween(Dialog.UIElements.MainContainer, openDur, { ImageTransparency = targetAlpha }):Play()
			Tween(DialogScale, openDur, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			task.delay(getDur(0.03), function()
				if not Dialog.Closed and Dialog.UIElements.Main then
					Dialog.UIElements.Main.Visible = true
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
			Tween(DialogScale, closeDur, { Scale = 0.96 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end

		task.delay(closeDur + 0.02, function()
			if not Key then
				if Dialog.UIElements.FullScreen then
					Dialog.UIElements.FullScreen:Destroy()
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
