-- ArkxiUI Apple Dynamic Island Open Pill
local OpenButton = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function OpenButton.New(Window)
	local OpenButtonMain = {
		Button = nil,
	}

	local Icon
	local Title = New("TextLabel", {
		Text = Window.Title or "arkxi",
		TextSize = 14,
		TextColor3 = Color3.fromHex("#f8f8fa"),
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		LayoutOrder = 2,
	})

	local DragIconData = Creator.Icon("grip-vertical") or Creator.Icon("move")
	local Drag = New("Frame", {
		Size = UDim2.new(0, 22, 0, 28),
		BackgroundTransparency = 1,
		Name = "Drag",
		LayoutOrder = 0,
	}, {
		New("ImageLabel", {
			Image = DragIconData and DragIconData[1] or "",
			ImageRectOffset = DragIconData and DragIconData[2] and DragIconData[2].ImageRectPosition or Vector2.new(0, 0),
			ImageRectSize = DragIconData and DragIconData[2] and DragIconData[2].ImageRectSize or Vector2.new(0, 0),
			Size = UDim2.new(0, 14, 0, 14),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = Color3.fromHex("#b8b8c4"),
			ImageTransparency = 0.25,
		}),
	})

	local Divider = New("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.88,
		LayoutOrder = 1,
	})

	local Container = New("Frame", {
		Size = UDim2.new(0, 0, 0, 0),
		Position = UDim2.new(0.5, 0, 0, 26),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = Window.Parent,
		BackgroundTransparency = 1,
		Active = true,
		Visible = false,
	})

	local UIScale = New("UIScale", { Scale = 1 })

	local Button = New("Frame", {
		Size = UDim2.new(0, 0, 0, 38),
		AutomaticSize = "X",
		Parent = Container,
		Active = false,
		BackgroundTransparency = 0.14,
		ZIndex = 99,
		BackgroundColor3 = Color3.fromHex("#0c0c10"),
	}, {
		UIScale,
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = "Border",
			Color = Color3.new(1, 1, 1),
			Transparency = 0.80,
		}, {
			New("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.fromHex("#ffffff"), Color3.fromHex("#7c7c88")),
			}),
		}),
		Drag,
		Divider,
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		New("TextButton", {
			AutomaticSize = "XY",
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 0, 32),
			BackgroundColor3 = Color3.new(1, 1, 1),
			LayoutOrder = 2,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIListLayout", {
				Padding = UDim.new(0, 7),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
			}),
			Title,
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 12),
			}),
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 4),
		}),
	})

	OpenButtonMain.Button = Button

	function OpenButtonMain:SetIcon(newIcon)
		if Icon then Icon:Destroy() Icon = nil end
		if newIcon then
			Icon = Creator.Image(newIcon, Window.Title, 0, Window.Folder, "OpenButton", false, false)
			Icon.Size = UDim2.new(0, 18, 0, 18)
			Icon.LayoutOrder = 0
			if Icon:FindFirstChild("ImageLabel") then
				Icon.ImageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
				Icon.ImageLabel.ScaleType = Enum.ScaleType.Fit
			end
			Icon.Parent = OpenButtonMain.Button.TextButton
		end
	end

	if Window.Icon then
		OpenButtonMain:SetIcon(Window.Icon)
	end

	Creator.AddSignal(Button:GetPropertyChangedSignal("AbsoluteSize"), function()
		Container.Size = UDim2.new(0, Button.AbsoluteSize.X, 0, Button.AbsoluteSize.Y)
	end)
	Creator.AddSignal(Button.TextButton.MouseEnter, function()
		Tween(Button.TextButton, 0.12, { BackgroundTransparency = 0.92 }):Play()
	end)
	Creator.AddSignal(Button.TextButton.MouseLeave, function()
		Tween(Button.TextButton, 0.12, { BackgroundTransparency = 1 }):Play()
	end)

	local DragModule = Creator.Drag(Container)

	function OpenButtonMain:Visible(v)
		Container.Visible = v
	end
	function OpenButtonMain:SetScale(scale)
		UIScale.Scale = scale
	end
	function OpenButtonMain:Edit(cfg)
		cfg = cfg or {}
		if cfg.Enabled == false then Window.IsOpenButtonEnabled = false end
		if cfg.OnlyMobile ~= false then
			Window.IsPC = Window.IsPC
		else
			Window.IsPC = false
		end
		if cfg.Draggable == false and Drag and Divider then
			Drag.Visible = false
			Divider.Visible = false
			if DragModule then DragModule:Set(false) end
		end
		if cfg.Position and Container then Container.Position = cfg.Position end
		if cfg.OnlyIcon == true and Title then
			Title.Visible = false
			Button.TextButton.UIPadding.PaddingLeft = UDim.new(0, 6)
			Button.TextButton.UIPadding.PaddingRight = UDim.new(0, 6)
		elseif cfg.OnlyIcon == false and Title then
			Title.Visible = true
		end
		if Title and cfg.Title then
			Title.Text = cfg.Title
			Creator:ChangeTranslationKey(Title, cfg.Title)
		end
		if cfg.Icon then OpenButtonMain:SetIcon(cfg.Icon) end
		if cfg.Scale then OpenButtonMain:SetScale(cfg.Scale) end
		-- Keep true Apple Dynamic Island pill geometry + subtle monochrome glass hairline
		Button.UICorner.CornerRadius = UDim.new(1, 0)
		Button.TextButton.UICorner.CornerRadius = UDim.new(1, 0)
		Button.UIStroke.Thickness = 1
		Button.UIStroke.Transparency = 0.80
		Button.UIStroke.UIGradient.Color = ColorSequence.new(Color3.fromHex("#ffffff"), Color3.fromHex("#7c7c88"))
	end

	return OpenButtonMain
end

return OpenButton
