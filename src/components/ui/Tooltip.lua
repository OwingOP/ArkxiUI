local Tooltip = {}

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function Tooltip.New(Title, Parent, IsArrow, ColorType, Size, IsTextWrap)
	local TooltipModule = {
		Container = nil,
		TooltipSize = 16,
		TooltipArrowSizeX = Size == "Small" and 16 or 24,
		TooltipArrowSizeY = Size == "Small" and 6 or 9,
		PaddingX = Size == "Small" and 12 or 14,
		PaddingY = Size == "Small" and 7 or 9,
		Radius = 999,
		TitleFrame = nil,
	}

	ColorType = ColorType or ""
	IsTextWrap = IsTextWrap ~= false
	local stateSeq = 0
	local destroyed = false
	local touchDismissConn

	local TooltipTitle = New("TextLabel", {
		AutomaticSize = "XY",
		TextWrapped = IsTextWrap,
		BackgroundTransparency = 1,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		Text = Title,
		TextSize = Size == "Small" and 13 or 15,
		TextTransparency = 1,
		ThemeTag = {
			TextColor3 = "Tooltip" .. ColorType .. "Text",
		},
		ZIndex = 102,
	})

	TooltipModule.TitleFrame = TooltipTitle

	local UIScaleObj = New("UIScale", {
		Scale = 0.92,
	})

	local ArrowImg = New("ImageLabel", {
		Size = UDim2.new(0, TooltipModule.TooltipArrowSizeX, 0, TooltipModule.TooltipArrowSizeY),
		BackgroundTransparency = 1,
		Image = "rbxassetid://105854070513330",
		ImageTransparency = 1,
		ThemeTag = {
			ImageColor3 = "Tooltip" .. ColorType,
		},
	})

	local Container = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Parent = Parent,
		Visible = false,
		ZIndex = 100,
	}, {
		New("UISizeConstraint", {
			MaxSize = Vector2.new(360, math.huge),
		}),
		New("Frame", {
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			LayoutOrder = 99,
			Visible = IsArrow and true or false,
			Name = "Arrow",
		}, {
			ArrowImg,
		}),
		Creator.NewRoundFrame(TooltipModule.Radius, "Squircle", {
			AutomaticSize = "XY",
			ThemeTag = {
				ImageColor3 = "Tooltip" .. ColorType,
			},
			ImageTransparency = 1,
			Name = "Background",
			ZIndex = 101,
		}, {
			Creator.NewRoundFrame(TooltipModule.Radius, "SquircleOutline", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Outline",
				},
				ImageTransparency = 0.2,
				Name = "Stroke",
				ZIndex = 103,
			}),
			New("Frame", {
				AutomaticSize = "XY",
				BackgroundTransparency = 1,
				ZIndex = 102,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 14),
				}),
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				TooltipTitle,
				New("UIPadding", {
					PaddingTop = UDim.new(0, TooltipModule.PaddingY),
					PaddingLeft = UDim.new(0, TooltipModule.PaddingX),
					PaddingRight = UDim.new(0, TooltipModule.PaddingX),
					PaddingBottom = UDim.new(0, TooltipModule.PaddingY),
				}),
			}),
		}),
		UIScaleObj,
		New("UIListLayout", {
			Padding = UDim.new(0, 0),
			FillDirection = "Vertical",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
	})
	TooltipModule.Container = Container

	local function DisconnectDismiss()
		if touchDismissConn then
			touchDismissConn:Disconnect()
			touchDismissConn = nil
		end
	end

	local function ClampToViewport()
		if destroyed or not Container or not Container.Parent then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		if vp.X <= 0 or vp.Y <= 0 then
			return
		end
		local margin = 8
		local topInset = 0
		pcall(function()
			local inset = GuiService:GetGuiInset()
			topInset = inset and inset.Y or 0
		end)
		local absPos = Container.AbsolutePosition
		local absSize = Container.AbsoluteSize
		if absSize.X <= 0 or absSize.Y <= 0 then
			return
		end
		local dx, dy = 0, 0
		if absPos.X < margin then
			dx = margin - absPos.X
		elseif absPos.X + absSize.X > vp.X - margin then
			dx = (vp.X - margin) - (absPos.X + absSize.X)
		end
		if absPos.Y < topInset + margin then
			dy = (topInset + margin) - absPos.Y
		elseif absPos.Y + absSize.Y > vp.Y - margin then
			dy = (vp.Y - margin) - (absPos.Y + absSize.Y)
		end
		if dx ~= 0 or dy ~= 0 then
			local cur = Container.Position
			Container.Position = UDim2.new(cur.X.Scale, cur.X.Offset + dx, cur.Y.Scale, cur.Y.Offset + dy)
		end
	end

	function TooltipModule:Clamp()
		ClampToViewport()
	end

	function TooltipModule:Open()
		if destroyed then
			return
		end
		stateSeq = stateSeq + 1
		Container.Visible = true
		task.defer(ClampToViewport)

		Tween(Container.Background, 0.18, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(ArrowImg, 0.18, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(TooltipTitle, 0.18, { TextTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(UIScaleObj, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		DisconnectDismiss()
		touchDismissConn = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				if destroyed or not Container.Visible then
					DisconnectDismiss()
					return
				end
				local pos = input.Position
				local absPos = Container.AbsolutePosition
				local absSize = Container.AbsoluteSize
				local inside = pos.X >= absPos.X
					and pos.X <= absPos.X + absSize.X
					and pos.Y >= absPos.Y
					and pos.Y <= absPos.Y + absSize.Y
				if not inside then
					TooltipModule:Close(false)
				end
			end
		end)
	end

	function TooltipModule:Close(IsDestroy)
		if destroyed then
			return
		end
		stateSeq = stateSeq + 1
		local mySeq = stateSeq
		DisconnectDismiss()

		Tween(Container.Background, 0.2, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(ArrowImg, 0.16, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(TooltipTitle, 0.2, { TextTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(UIScaleObj, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In):Play()

		local shouldDestroy = IsDestroy ~= false
		task.delay(0.22, function()
			if destroyed or stateSeq ~= mySeq then
				return
			end
			if Container then
				Container.Visible = false
				if shouldDestroy then
					destroyed = true
					Container:Destroy()
				end
			end
		end)
	end

	Creator.AddSignal(Container.Destroying, function()
		destroyed = true
		DisconnectDismiss()
	end)

	return TooltipModule
end

return Tooltip
