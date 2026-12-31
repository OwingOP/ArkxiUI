local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local CreateButton = require("./ui/Button").New

local NotificationModule = {
	Size = UDim2.new(0, 300, 1, -100 - 56),
	SizeLower = UDim2.new(0, 300, 1, -56),
	UICorner = 16,
	UIPadding = 14,
	Holder = nil,
	NotificationIndex = 0,
	Notifications = {},
}

function NotificationModule.Init(Parent)
	local NotModule = {
		Lower = false,
	}

	function NotModule.SetLower(val)
		NotModule.Lower = val
		NotModule.Frame.Size = val and NotificationModule.SizeLower or NotificationModule.Size
	end

	NotModule.Frame = New("Frame", {
		Position = UDim2.new(1, -18, 0, 56),
		AnchorPoint = Vector2.new(1, 0),
		Size = NotificationModule.Size,
		Parent = Parent,
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			HorizontalAlignment = "Center",
			SortOrder = "LayoutOrder",
			VerticalAlignment = "Bottom",
			Padding = UDim.new(0, 8),
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 20),
		}),
	})

	local function clampWidth()
		local cam = workspace.CurrentCamera
		local vpW = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
		local w = math.clamp(vpW - 36, 220, 320)
		local hOffset = NotModule.Lower and -56 or -156
		NotModule.Frame.Size = UDim2.new(0, w, 1, hOffset)
	end

	clampWidth()
	if Parent and Parent:IsA("GuiBase2d") then
		Creator.AddSignal(Parent:GetPropertyChangedSignal("AbsoluteSize"), clampWidth)
	end

	return NotModule
end

function NotificationModule.New(Config)
	local Notification = {
		Title = Config.Title or "Notification",
		Content = Config.Content or nil,
		Icon = Config.Icon or nil,
		IconThemed = Config.IconThemed,
		Background = Config.Background,
		BackgroundImageTransparency = Config.BackgroundImageTransparency or 0,
		Duration = Config.Duration or 5,
		Buttons = Config.Buttons or {},
		CanClose = Config.CanClose ~= false,
		UIElements = {},
		Closed = false,
	}

	NotificationModule.NotificationIndex = NotificationModule.NotificationIndex + 1
	local myIndex = NotificationModule.NotificationIndex
	NotificationModule.Notifications[myIndex] = Notification

	local Icon
	if Notification.Icon then
		Icon = Creator.Image(
			Notification.Icon,
			Notification.Title .. ":" .. Notification.Icon,
			0,
			(type(Config.Window) == "table" and Config.Window.Folder) or "Temp",
			"Notification",
			Notification.IconThemed ~= false,
			Notification.IconThemed ~= false,
			"Icon"
		)
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.Position = UDim2.new(0, NotificationModule.UIPadding, 0, NotificationModule.UIPadding + 1)
	end

	local CloseButton
	if Notification.CanClose then
		local CloseIconData = Creator.Icon("x")
		CloseButton = New("ImageButton", {
			Image = CloseIconData and CloseIconData[1] or "",
			ImageRectSize = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectSize,
			ImageRectOffset = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectPosition,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 16, 0, 16),
			Position = UDim2.new(1, -NotificationModule.UIPadding, 0, NotificationModule.UIPadding + 2),
			AnchorPoint = Vector2.new(1, 0),
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageTransparency = 0.35,
			ZIndex = 6,
		}, {
			New("TextButton", {
				Size = UDim2.new(0, 44, 0, 44),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Text = "",
				ZIndex = 7,
			}),
		})
	end

	local DurationBar = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ThemeTag = {
			BackgroundTransparency = "NotificationDurationTransparency",
			BackgroundColor3 = "NotificationDuration",
		},
	})

	local DurationTrack = New("Frame", {
		Size = UDim2.new(1, -NotificationModule.UIPadding * 2, 0, 2),
		Position = UDim2.new(0.5, 0, 1, -1),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Name = "DurationFrame",
		ZIndex = 5,
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		DurationBar,
	})

	local TextContainer = New("Frame", {
		Size = UDim2.new(1, Notification.Icon and (-22 - NotificationModule.UIPadding) or 0, 0, 0),
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		ZIndex = 4,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, NotificationModule.UIPadding),
			PaddingLeft = UDim.new(0, NotificationModule.UIPadding),
			PaddingRight = UDim.new(0, NotificationModule.UIPadding),
			PaddingBottom = UDim.new(0, NotificationModule.UIPadding),
		}),
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, -28, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			TextSize = 15,
			ThemeTag = {
				TextColor3 = "NotificationTitle",
				TextTransparency = "NotificationTitleTransparency",
			},
			Text = Notification.Title,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
		}),
	})

	if Notification.Content then
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, 0, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			TextSize = 13.5,
			ThemeTag = {
				TextColor3 = "NotificationContent",
				TextTransparency = "NotificationContentTransparency",
			},
			Text = Notification.Content,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			Parent = TextContainer,
		})
	end

	if #Notification.Buttons > 0 then
		local ButtonsRow = New("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			LayoutOrder = 10,
			Parent = TextContainer,
		}, {
			New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, 8),
				VerticalAlignment = "Center",
				HorizontalAlignment = "Left",
			}),
		})

		for _, b in ipairs(Notification.Buttons) do
			local cb = b.Callback
			local btn = CreateButton(b.Title or "OK", b.Icon, function()
				if cb then
					Creator.SafeCallback(cb)
				end
				Notification:Close()
			end, b.Variant or "Secondary", ButtonsRow, nil, false, 8)
			if btn then
				btn.Size = UDim2.new(0, 0, 0, 44)
				btn.AutomaticSize = "X"
			end
		end
	end

	local BgImage = nil
	if Notification.Background and Notification.Background ~= "" then
		BgImage = New("ImageLabel", {
			Name = "Background",
			Image = Notification.Background,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ScaleType = "Crop",
			ImageTransparency = Notification.BackgroundImageTransparency,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, NotificationModule.UICorner),
			}),
		})
	end

	local Main = Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(1.3, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		AutomaticSize = "Y",
		ImageTransparency = 0.06,
		ThemeTag = {
			ImageColor3 = "Notification",
		},
	}, {
		Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Notification2",
				ImageTransparency = "Notification2Transparency",
			},
		}),
		Creator.NewRoundFrame(NotificationModule.UICorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.82,
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ZIndex = 5,
		}),
		DurationTrack,
		BgImage,
		TextContainer,
		Icon,
		CloseButton,
	})

	local MainContainer = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Config.Holder,
	}, {
		Main,
	})

	function Notification:Close()
		if Notification.Closed then
			return
		end
		Notification.Closed = true
		NotificationModule.Notifications[myIndex] = nil

		Tween(
			MainContainer,
			0.35,
			{ Size = UDim2.new(1, 0, 0, -8) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		Tween(
			Main,
			0.4,
			{ Position = UDim2.new(1.3, 0, 1, 0) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()

		task.delay(0.42, function()
			if MainContainer then
				MainContainer:Destroy()
			end
		end)
	end

	task.spawn(function()
		task.wait()
		if Notification.Closed then
			return
		end
		local liveScale = (typeof(Creator.UIScale) == "number" and Creator.UIScale > 0) and Creator.UIScale or 1
		local targetH = Main.AbsoluteSize.Y
		if MainContainer.Parent and MainContainer.Parent:IsA("GuiObject") and MainContainer.Parent:FindFirstChildOfClass("UIScale") then
			targetH = targetH / liveScale
		end
		Tween(
			MainContainer,
			0.35,
			{ Size = UDim2.new(1, 0, 0, targetH) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		Tween(Main, 0.35, { Position = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		if Notification.Duration and Notification.Duration > 0 then
			Tween(
				DurationBar,
				Notification.Duration,
				{ Size = UDim2.new(0, 0, 1, 0) },
				Enum.EasingStyle.Linear,
				Enum.EasingDirection.InOut
			):Play()
			task.delay(Notification.Duration, function()
				Notification:Close()
			end)
		end
	end)

	if CloseButton then
		Creator.AddSignal(CloseButton.TextButton.MouseButton1Click, function()
			Notification:Close()
		end)
	end

	return Notification
end

return NotificationModule
