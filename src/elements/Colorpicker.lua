local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local CreateButton = require("../components/ui/Button").New
local CreateInput = require("../components/ui/Input").New

local Element = {
	UICorner = 9,
}

local function GetGuiInsetTop()
	local top = 0
	pcall(function()
		local inset = GuiService:GetGuiInset()
		if inset then
			top = inset.Y or 0
		end
	end)
	return top
end

local function ToGuiPosition(inputPos, screenGui)
	local y = inputPos.Y
	if screenGui and screenGui.IgnoreGuiInset then
		y = y + GetGuiInsetTop()
	end
	return Vector2.new(inputPos.X, y)
end

local function ResolveScreenGui(inst, fallback)
	local sg = nil
	if inst and inst.FindFirstAncestorOfClass then
		pcall(function()
			sg = inst:FindFirstAncestorOfClass("ScreenGui")
		end)
	end
	return sg or fallback
end

local function ClampNumber(val, min, max)
	return math.clamp(tonumber(val) or 0, min, max)
end

local function ToRGB(color)
	return {
		R = math.floor(color.R * 255 + 0.5),
		G = math.floor(color.G * 255 + 0.5),
		B = math.floor(color.B * 255 + 0.5),
	}
end

function Element:Colorpicker(Config, Window, ArkxiUI, OnApply)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title,
		Desc = Config.Desc,
		Default = Config.Value or Config.Default or Color3.fromHex("#F5F5F7"),
		Callback = Config.Callback,
		Transparency = Config.Transparency,
		UIElements = {},
		TextPadding = 10,
	}

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (ArkxiUI and ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local Connections = {}
	local ActiveSlider = nil
	local activeInput = nil
	local cleanedUp = false
	local IsTransparency = Colorpicker.Transparency ~= nil
	local CurInput = ArkxiUI.GenerateGUID()
	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local prevScrollingEnabled = nil

	local function RestoreTabScroll()
		if prevScrollingEnabled ~= nil then
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = prevScrollingEnabled
			end
			prevScrollingEnabled = nil
		end
	end

	local function ResolveAlpha(transparencyOverride)
		local alpha = Colorpicker.Transparency
		if alpha == nil then
			alpha = transparencyOverride
		end
		if alpha == nil then
			alpha = 0
		end
		return math.clamp(alpha, 0, 1)
	end

	local function CleanupConnections()
		if cleanedUp then
			return
		end
		cleanedUp = true
		ActiveSlider = nil
		activeInput = nil
		Config.IsShowed = false
		RestoreTabScroll()
		if ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
		for i = #Connections, 1, -1 do
			local conn = Connections[i]
			Connections[i] = nil
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
	end

	local function Track(conn)
		if conn then
			table.insert(Connections, conn)
		end
		return conn
	end

	function Colorpicker:SetHSVFromRGB(Color)
		local H, S, V = Color3.toHSV(Color)
		Colorpicker.Hue = H
		Colorpicker.Sat = S
		Colorpicker.Vib = V
	end

	Colorpicker:SetHSVFromRGB(Colorpicker.Default)

	local ColorpickerModule = require("../components/window/Dialog")
	local ColorpickerFrame = ColorpickerModule.Create(nil, "Dialog", Window, ArkxiUI, Window.UIElements.Main.Main)

	Colorpicker.ColorpickerFrame = ColorpickerFrame

	local padding = ColorpickerFrame.UIPadding or 14
	local dialogW = IsTransparency and 372 or 342
	local contentH = 216
	local buttonsY = 222
	local buttonsH = 36
	local outerW = dialogW + padding * 2
	local outerH = buttonsY + buttonsH + padding * 2
	local inputsX = IsTransparency and 204 or 182
	local inputsW = dialogW - inputsX

	ColorpickerFrame.UIElements.Main.AutomaticSize = "None"
	ColorpickerFrame.UIElements.Main.Size = UDim2.fromOffset(outerW, outerH)
	if ColorpickerFrame.UIElements.MainContainer then
		ColorpickerFrame.UIElements.MainContainer.AutomaticSize = "None"
		ColorpickerFrame.UIElements.MainContainer.Size = UDim2.fromOffset(outerW, outerH)
	end

	local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib

	Colorpicker.UIElements.Title = New("TextLabel", {
		Text = Colorpicker.Title or "Colorpicker",
		TextSize = 16,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextXAlignment = "Left",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromOffset(dialogW, 24),
		Position = UDim2.fromOffset(0, 0),
		AutomaticSize = "None",
		ThemeTag = {
			TextColor3 = "Text",
		},
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	})

	local SatCursor = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(Sat, 0, 1 - Vib, 0),
		BackgroundColor3 = Colorpicker.Default,
		ZIndex = 3,
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local SatVibMap = New("ImageLabel", {
		Size = UDim2.fromOffset(148, 148),
		Position = UDim2.fromOffset(0, 32),
		Image = "rbxassetid://4155801252",
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
		BackgroundTransparency = 0,
		Active = true,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		Creator.NewRoundFrame(8, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 2,
		}),
		SatCursor,
	})
	Colorpicker.UIElements.SatVibMap = SatVibMap

	Colorpicker.UIElements.Inputs = New("Frame", {
		Size = UDim2.fromOffset(inputsW, contentH - 32),
		Position = UDim2.fromOffset(inputsX, 32),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			FillDirection = "Vertical",
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local initialAlpha = ResolveAlpha(Colorpicker.Transparency)

	local OldColorFrame = New("Frame", {
		BackgroundColor3 = Colorpicker.Default,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = initialAlpha,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
	})

	New("ImageLabel", {
		Image = "rbxassetid://14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(78, 188),
		Size = UDim2.fromOffset(70, 22),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		Creator.NewRoundFrame(6, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 2,
		}),
		OldColorFrame,
	})

	local NewDisplayFrame = New("Frame", {
		BackgroundColor3 = Colorpicker.Default,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = initialAlpha,
		ZIndex = 2,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
	})

	New("ImageLabel", {
		Image = "rbxassetid://14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 188),
		Size = UDim2.fromOffset(70, 22),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		Creator.NewRoundFrame(6, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 3,
		}),
		NewDisplayFrame,
	})

	local SequenceTable = {}
	for i = 0, 10 do
		local c = i / 10
		table.insert(SequenceTable, ColorSequenceKeypoint.new(c, Color3.fromHSV(c, 1, 1)))
	end

	local HueDragHolder = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	})

	local HueDrag = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, Hue, 0),
		Parent = HueDragHolder,
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local HueHitbox = New("Frame", {
		Size = UDim2.new(0, 32, 1, 12),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 5,
		Name = "HueHitbox",
	})

	local HueSlider = New("Frame", {
		Size = UDim2.fromOffset(10, 148),
		Position = UDim2.fromOffset(158, 32),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Thickness = 1,
			Transparency = 0.35,
			Color = Color3.fromHex("#2E2E33"),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		New("UIGradient", {
			Color = ColorSequence.new(SequenceTable),
			Rotation = 90,
		}),
		HueDragHolder,
		HueHitbox,
	})
	Colorpicker.UIElements.Hue = HueSlider

	local function CreateNewInput(Title, Value)
		local InputFrame = CreateInput(Title, nil, Colorpicker.UIElements.Inputs, nil, nil, nil, 7, nil, true)

		New("TextLabel", {
			BackgroundTransparency = 1,
			TextTransparency = 0.3,
			TextSize = 11,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			AutomaticSize = "XY",
			ThemeTag = {
				TextColor3 = "Placeholder",
			},
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			ZIndex = 3,
			Parent = InputFrame.Frame,
			Text = Title,
		})

		local surface = InputFrame.Frame and InputFrame.Frame.Frame
		if surface and surface.FindFirstChild then
			local outline = surface:FindFirstChild("Outline")
			if outline then
				outline.Transparency = 0
				outline.Color = Color3.fromHex("#2E2E33")
			end
		end
		if surface and surface.FindFirstChildOfClass then
			local inPad = surface:FindFirstChildOfClass("UIPadding")
			if inPad then
				inPad.PaddingLeft = UDim.new(0, 10)
				inPad.PaddingRight = UDim.new(0, 28)
			end
		end

		local textBox = InputFrame.Frame.Frame.TextBox
		textBox.TextSize = 12
		textBox.Text = tostring(Value)
		InputFrame.Size = UDim2.fromOffset(inputsW, 28)

		return InputFrame
	end

	local initRGB = ToRGB(Colorpicker.Default)
	local HexInput = CreateNewInput("Hex", "#" .. Colorpicker.Default:ToHex())
	local RedInput = CreateNewInput("R", initRGB.R)
	local GreenInput = CreateNewInput("G", initRGB.G)
	local BlueInput = CreateNewInput("B", initRGB.B)
	local AlphaInput
	if IsTransparency then
		AlphaInput = CreateNewInput("A", math.floor((1 - initialAlpha) * 100 + 0.5) .. "%")
	end

	local ButtonsContent = New("Frame", {
		Size = UDim2.fromOffset(dialogW, buttonsH),
		AutomaticSize = "None",
		Position = UDim2.fromOffset(0, buttonsY),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
		LayoutOrder = 4,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Center",
		}),
	})
	Colorpicker.UIElements.Buttons = ButtonsContent

	local Buttons = {
		{
			Title = "Cancel",
			Variant = "Secondary",
			Callback = function()
				CleanupConnections()
			end,
		},
		{
			Title = "Apply",
			Variant = "Primary",
			Callback = function()
				local chosenColor = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
				local chosenAlpha = IsTransparency and ResolveAlpha() or nil
				CleanupConnections()
				if OnApply then
					OnApply(chosenColor, chosenAlpha)
				end
			end,
		},
	}

	for _, Button in next, Buttons do
		local ButtonFrame = CreateButton(
			Button.Title,
			Button.Icon,
			Button.Callback,
			Button.Variant,
			ButtonsContent,
			ColorpickerFrame,
			true
		)
		ButtonFrame.Size = UDim2.new(0.5, -4, 0, buttonsH)
		ButtonFrame.AutomaticSize = "None"
		if ButtonFrame.FindFirstChildOfClass then
			local constraint = ButtonFrame:FindFirstChildOfClass("UISizeConstraint")
			if constraint then
				constraint.MinSize = Vector2.new(44, buttonsH)
			end
		end
	end

	local TransparencySlider, TransparencyDrag, TransparencyColor, TransparencyHitbox
	if IsTransparency then
		local TransparencyDragHolder = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		})

		TransparencyDrag = New("ImageLabel", {
			Size = UDim2.new(0, 14, 0, 14),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 1 - initialAlpha, 0),
			BackgroundColor3 = Colorpicker.Default,
			Parent = TransparencyDragHolder,
		}, {
			New("UIStroke", {
				Thickness = 2,
				Transparency = 0.1,
				ThemeTag = {
					Color = "Text",
				},
			}),
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		})

		TransparencyColor = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Colorpicker.Default,
		}, {
			New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Rotation = 270,
			}),
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		})

		TransparencyHitbox = New("Frame", {
			Size = UDim2.new(0, 32, 1, 12),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = 5,
			Name = "TransparencyHitbox",
		})

		TransparencySlider = New("Frame", {
			Size = UDim2.fromOffset(10, 148),
			Position = UDim2.fromOffset(180, 32),
			Parent = ColorpickerFrame.UIElements.Main,
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.35,
				Color = Color3.fromHex("#2E2E33"),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			New("ImageLabel", {
				Image = "rbxassetid://14204231522",
				ImageTransparency = 0.45,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
			TransparencyColor,
			TransparencyDragHolder,
			TransparencyHitbox,
		})
		Colorpicker.UIElements.Transparency = TransparencySlider
	end

	function Colorpicker:Round(Number, Factor)
		if Factor == 0 then
			return math.floor(Number + 0.5)
		end
		local s = tostring(Number)
		local dot = s:find("%.")
		return dot and tonumber(s:sub(1, dot + Factor)) or Number
	end

	function Colorpicker:Update(color, transparency)
		if color then
			Hue, Sat, Vib = Color3.toHSV(color)
			Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = Hue, Sat, Vib
		else
			Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
		end

		local currentColor = Color3.fromHSV(Hue, Sat, Vib)
		local rgb = ToRGB(currentColor)

		SatVibMap.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		SatCursor.Position = UDim2.new(Sat, 0, 1 - Vib, 0)
		SatCursor.BackgroundColor3 = currentColor
		NewDisplayFrame.BackgroundColor3 = currentColor
		HueDrag.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		HueDrag.Position = UDim2.new(0.5, 0, Hue, 0)

		HexInput.Frame.Frame.TextBox.Text = "#" .. currentColor:ToHex()
		RedInput.Frame.Frame.TextBox.Text = tostring(rgb.R)
		GreenInput.Frame.Frame.TextBox.Text = tostring(rgb.G)
		BlueInput.Frame.Frame.TextBox.Text = tostring(rgb.B)

		if (transparency ~= nil or IsTransparency) and TransparencyColor and TransparencyDrag and AlphaInput then
			local alpha = ResolveAlpha(transparency)
			NewDisplayFrame.BackgroundTransparency = alpha
			TransparencyColor.BackgroundColor3 = currentColor
			TransparencyDrag.BackgroundColor3 = currentColor
			TransparencyDrag.BackgroundTransparency = alpha
			TransparencyDrag.Position = UDim2.new(0.5, 0, 1 - alpha, 0)
			AlphaInput.Frame.Frame.TextBox.Text = tostring(Colorpicker:Round((1 - alpha) * 100, 0)) .. "%"
		end
	end

	Colorpicker:Update(Colorpicker.Default, Colorpicker.Transparency)

	local function GetRGB()
		local val = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
		return ToRGB(val)
	end

	Track(Creator.AddSignal(HexInput.Frame.Frame.TextBox.FocusLost, function(Enter)
		if Enter then
			local hex = HexInput.Frame.Frame.TextBox.Text:gsub("#", "")
			local Success, Result = pcall(Color3.fromHex, hex)
			if Success and typeof(Result) == "Color3" then
				Colorpicker:SetHSVFromRGB(Result)
				Colorpicker:Update()
			end
		end
	end))

	local function updateColorFromInput(inputBox, component)
		Track(Creator.AddSignal(inputBox.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = inputBox.Frame.Frame.TextBox
				local current = GetRGB()
				local clamped = math.floor(ClampNumber(textBox.Text, 0, 255) + 0.5)
				textBox.Text = tostring(clamped)

				current[component] = clamped
				local Result = Color3.fromRGB(current.R, current.G, current.B)
				Colorpicker:SetHSVFromRGB(Result)
				Colorpicker:Update()
			end
		end))
	end

	updateColorFromInput(RedInput, "R")
	updateColorFromInput(GreenInput, "G")
	updateColorFromInput(BlueInput, "B")

	if IsTransparency and AlphaInput then
		Track(Creator.AddSignal(AlphaInput.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = AlphaInput.Frame.Frame.TextBox
				local raw = tostring(textBox.Text):gsub("%%", "")
				local clamped = ClampNumber(raw, 0, 100)
				Colorpicker.Transparency = 1 - (clamped * 0.01)
				Colorpicker:Update(nil, Colorpicker.Transparency)
			end
		end))
	end

	local function UpdateSatVib(pos)
		local MinX = SatVibMap.AbsolutePosition.X
		local Width = math.max(SatVibMap.AbsoluteSize.X, 1)
		local MinY = SatVibMap.AbsolutePosition.Y
		local Height = math.max(SatVibMap.AbsoluteSize.Y, 1)

		local clampedX = math.clamp(pos.X, MinX, MinX + Width)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Sat = (clampedX - MinX) / Width
		Colorpicker.Vib = 1 - ((clampedY - MinY) / Height)
		Colorpicker:Update()
	end

	local function UpdateHue(pos)
		local MinY = HueSlider.AbsolutePosition.Y
		local Height = math.max(HueSlider.AbsoluteSize.Y, 1)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Hue = (clampedY - MinY) / Height
		Colorpicker:Update()
	end

	local function UpdateTransparency(pos)
		if not TransparencySlider then
			return
		end
		local MinY = TransparencySlider.AbsolutePosition.Y
		local Height = math.max(TransparencySlider.AbsoluteSize.Y, 1)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Transparency = 1 - ((clampedY - MinY) / Height)
		Colorpicker:Update()
	end

	local function BeginSliderDrag(sliderName, input, updater)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
			return
		end
		if ActiveSlider and ActiveSlider ~= sliderName then
			return
		end
		ArkxiUI.CurrentInput = CurInput
		ActiveSlider = sliderName
		activeInput = input
		if ScrollingFrameParent and ScrollingFrameParent.Parent then
			if prevScrollingEnabled == nil then
				prevScrollingEnabled = ScrollingFrameParent.ScrollingEnabled
			end
			ScrollingFrameParent.ScrollingEnabled = false
		end
		local sg = ResolveScreenGui(ColorpickerFrame.UIElements.Main, ArkxiUI.ScreenGui)
		updater(ToGuiPosition(input.Position, sg))
	end

	Track(Creator.AddSignal(UserInputService.InputChanged, function(input)
		if not ActiveSlider then
			return
		end
		local isTouchDrag = activeInput and activeInput.UserInputType == Enum.UserInputType.Touch
		if isTouchDrag then
			if input.UserInputType ~= Enum.UserInputType.Touch or input ~= activeInput then
				return
			end
		else
			if input.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
		end

		local sg = ResolveScreenGui(ColorpickerFrame.UIElements.Main, ArkxiUI.ScreenGui)
		local guiPos = ToGuiPosition(input.Position, sg)
		if ActiveSlider == "SatVib" then
			UpdateSatVib(guiPos)
		elseif ActiveSlider == "Hue" then
			UpdateHue(guiPos)
		elseif ActiveSlider == "Transparency" then
			UpdateTransparency(guiPos)
		end
	end))

	Track(Creator.AddSignal(SatVibMap.InputBegan, function(input)
		BeginSliderDrag("SatVib", input, UpdateSatVib)
	end))

	Track(Creator.AddSignal(HueHitbox.InputBegan, function(input)
		BeginSliderDrag("Hue", input, UpdateHue)
	end))

	if TransparencyHitbox then
		Track(Creator.AddSignal(TransparencyHitbox.InputBegan, function(input)
			BeginSliderDrag("Transparency", input, UpdateTransparency)
		end))
	end

	Track(Creator.AddSignal(UserInputService.InputEnded, function(input)
		if not ActiveSlider then
			return
		end
		local isTouchDrag = activeInput and activeInput.UserInputType == Enum.UserInputType.Touch
		local matched = isTouchDrag
			and (input.UserInputType == Enum.UserInputType.Touch and input == activeInput)
			or (not isTouchDrag and input.UserInputType == Enum.UserInputType.MouseButton1)
		if not matched then
			return
		end
		ActiveSlider = nil
		activeInput = nil
		RestoreTabScroll()
		if ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
	end))

	Track(Creator.AddSignal(ColorpickerFrame.UIElements.Main.Destroying, function()
		RestoreTabScroll()
		CleanupConnections()
	end))

	if ColorpickerFrame.OnClose then
		ColorpickerFrame:OnClose(CleanupConnections)
	end

	return Colorpicker
end

function Element:New(Config)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title or "Colorpicker",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Default = Config.Default or Color3.fromHex("#F5F5F7"),
		Callback = Config.Callback or function() end,
		UIScale = Config.UIScale,
		Transparency = Config.Transparency,
		Tab = Config.Tab,
		UIElements = {},
		IsShowed = false,
	}

	local CanCallback = true

	Colorpicker.ColorpickerFrame = require("../components/window/Element")({
		Title = Colorpicker.Title,
		Desc = Colorpicker.Desc,
		Parent = Config.Parent,
		TextOffset = 48,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Colorpicker,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local Swatch = Creator.NewRoundFrame(Element.UICorner, "Squircle", {
		ImageTransparency = Colorpicker.Transparency or 0,
		Active = false,
		ImageColor3 = Colorpicker.Default,
		Parent = Colorpicker.ColorpickerFrame.UIElements.Main,
		Size = UDim2.new(0, 26, 0, 26),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ZIndex = 2,
	}, {
		Creator.NewRoundFrame(Element.UICorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.2,
		}),
	})

	local SwatchHitbox = New("TextButton", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
		Name = "SwatchHitbox",
		Parent = Swatch,
	})

	Colorpicker.UIElements.Colorpicker = Swatch

	function Colorpicker:Lock()
		Colorpicker.Locked = true
		CanCallback = false
		return Colorpicker.ColorpickerFrame:Lock(Colorpicker.LockedTitle)
	end
	function Colorpicker:Unlock()
		Colorpicker.Locked = false
		CanCallback = true
		return Colorpicker.ColorpickerFrame:Unlock()
	end

	if Colorpicker.Locked then
		Colorpicker:Lock()
	end

	function Colorpicker:Update(Color, Transparency)
		if Color then
			Colorpicker.Default = Color
			Swatch.ImageColor3 = Color
		end
		if Transparency ~= nil then
			Colorpicker.Transparency = Transparency
			Swatch.ImageTransparency = Transparency
		else
			Swatch.ImageTransparency = Colorpicker.Transparency or 0
		end
	end

	function Colorpicker:Set(c, t)
		return Colorpicker:Update(c, t)
	end

	Creator.AddSignal(SwatchHitbox.MouseButton1Click, function()
		if CanCallback and not Colorpicker.IsShowed then
			Colorpicker.IsShowed = true

			Element:Colorpicker(Colorpicker, Config.Window, Config.ArkxiUI, function(color, transparency)
				Colorpicker:Update(color, transparency)
				Creator.SafeCallback(Colorpicker.Callback, color, transparency)
			end).ColorpickerFrame:Open()
		end
	end)

	return Colorpicker.__type, Colorpicker
end

return Element
