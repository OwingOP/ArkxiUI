local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../modules/Creator")
local Motion = require("../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

local function ComputeRatio(val, minVal, maxVal)
	if maxVal == minVal then
		return val >= maxVal and 1 or 0
	end
	return math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
end

function Element:New(Config)
	local Slider = {
		__type = "Slider",
		Title = Config.Title or nil,
		Desc = Config.Desc or nil,
		Locked = Config.Locked or nil,
		LockedTitle = Config.LockedTitle,
		Value = Config.Value or {},
		Icons = Config.Icons or nil,
		IsTooltip = Config.IsTooltip or false,
		IsTextbox = Config.IsTextbox,
		Step = (Config.Step and Config.Step > 0) and Config.Step or 1,
		Callback = Config.Callback or function() end,
		UIElements = {},
		IsFocusing = false,

		Width = Config.Width or 136,
		TextBoxWidth = Config.Window.NewElements and 44 or 36,
		ThumbSize = 14,
		IconSize = 22,
	}

	if typeof(Slider.Icons) == "table" and next(Slider.Icons) == nil then
		Slider.Icons = {
			From = "sfsymbols:sunMinFill",
			To = "sfsymbols:sunMaxFill",
		}
	end
	if Slider.IsTextbox == nil and Slider.Title == nil then
		Slider.IsTextbox = false
	else
		Slider.IsTextbox = Slider.IsTextbox ~= false
	end

	local MinVal = Slider.Value.Min or 0
	local MaxVal = Slider.Value.Max or 100
	if MinVal > MaxVal then
		MinVal, MaxVal = MaxVal, MinVal
	end
	Slider.Value.Min = MinVal
	Slider.Value.Max = MaxVal

	local isDragging = false
	local destroyed = false
	local moveconnection
	local releaseconnection
	local activeInput
	local Value = math.clamp(Slider.Value.Default or MinVal, MinVal, MaxVal)
	local LastValue = Value
	local delta = ComputeRatio(Value, MinVal, MaxVal)
	local CanCallback = true
	local IsFloat = Slider.Step % 1 ~= 0

	local function FormatValue(val)
		if IsFloat then
			return tonumber(string.format("%.2f", val)) or val
		end
		return math.floor(val + 0.5)
	end

	local function CalculateValue(rawValue)
		local minV = Slider.Value.Min or 0
		local maxV = Slider.Value.Max or 100
		local snapped = math.floor(rawValue / Slider.Step + 0.5) * Slider.Step
		return math.clamp(snapped, minV, maxV)
	end

	local IconFrom, IconTo
	local TotalSliderWidth = 28
	if Slider.Icons then
		if Slider.Icons.From then
			IconFrom = Creator.Image(
				Slider.Icons.From,
				Slider.Icons.From,
				0,
				Config.Window.Folder,
				"SliderIconFrom",
				true,
				true,
				"SliderIconFrom"
			)
			IconFrom.Size = UDim2.new(0, Slider.IconSize, 0, Slider.IconSize)
			TotalSliderWidth = TotalSliderWidth + Slider.IconSize - 2
		end
		if Slider.Icons.To then
			IconTo = Creator.Image(
				Slider.Icons.To,
				Slider.Icons.To,
				0,
				Config.Window.Folder,
				"SliderIconTo",
				true,
				true,
				"SliderIconTo"
			)
			IconTo.Size = UDim2.new(0, Slider.IconSize, 0, Slider.IconSize)
			TotalSliderWidth = TotalSliderWidth + Slider.IconSize - 2
		end
	end

	Slider.SliderFrame = require("../components/window/Element")({
		Title = Slider.Title,
		Desc = Slider.Desc,
		Parent = Config.Parent,
		TextOffset = Slider.Width,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Slider,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local TouchHitbox = New("Frame", {
		Size = UDim2.new(1, 16, 0, 44),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		Name = "TouchHitbox",
		ZIndex = 5,
	})

	local ThumbRestW = Config.Window.NewElements and (Slider.ThumbSize * 2) or (Slider.ThumbSize + 2)
	local ThumbRestH = Config.Window.NewElements and (Slider.ThumbSize + 4) or (Slider.ThumbSize + 2)

	Slider.UIElements.SliderIcon = Creator.NewRoundFrame(99, "Squircle", {
		ImageTransparency = 0,
		ImageColor3 = (Creator.GetThemeProperty and Creator.GetThemeProperty("SliderTrack", Creator.Theme)) or Color3.fromHex("#323238"),
		Size = UDim2.new(1, not Slider.IsTextbox and -TotalSliderWidth or (-Slider.TextBoxWidth - 8), 0, 5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = "SliderTrack",
		},
		ZIndex = 2,
	}, {
		TouchHitbox,
		Creator.NewRoundFrame(99, "Squircle", {
			Name = "Frame",
			Size = UDim2.new(delta, 0, 1, 0),
			ImageTransparency = 0,
			ThemeTag = {
				ImageColor3 = "Slider",
			},
			ZIndex = 3,
		}, {
			Creator.NewRoundFrame(99, "Squircle", {
				Size = UDim2.new(0, ThumbRestW, 0, ThumbRestH),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ThemeTag = {
					ImageColor3 = "SliderThumb",
				},
				Name = "Thumb",
				ZIndex = 4,
			}, {
				Creator.NewRoundFrame(999, "SquircleOutline", {
					Size = UDim2.new(1, 0, 1, 0),
					ImageColor3 = Color3.new(1, 1, 1),
					Name = "Highlight",
					ImageTransparency = 0.72,
					ZIndex = 5,
				}),
			}),
		}),
	})

	local ValueTextBox = New("TextBox", {
		Size = UDim2.new(0, Slider.TextBoxWidth, 0, 32),
		TextXAlignment = "Right",
		Text = tostring(FormatValue(Value)),
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextTransparency = 0.1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		BackgroundTransparency = 1,
		LayoutOrder = -1,
		Visible = Slider.IsTextbox,
		ZIndex = 3,
	})

	Slider.UIElements.SliderContainer = New("Frame", {
		Size = UDim2.new(Slider.Title == nil and 1 or 0, Slider.Title == nil and 0 or Slider.Width, 0, 44),
		Position = UDim2.new(1, Slider.IsTextbox and (Config.Window.NewElements and -12 or 0) or 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Parent = Slider.SliderFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, Slider.Title ~= nil and 8 or 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = Slider.Icons
					and (Slider.Icons.From and (Slider.Icons.To and "Center" or "Left") or Slider.Icons.To and "Right")
				or "Center",
		}),
		IconFrom,
		Slider.UIElements.SliderIcon,
		IconTo,
		ValueTextBox,
	})

	local Tooltip
	if Slider.IsTooltip then
		Tooltip = require("../components/ui/Tooltip").New(
			tostring(FormatValue(Value)),
			Slider.UIElements.SliderIcon.Frame.Thumb,
			true,
			"Secondary",
			"Small",
			false
		)
		Tooltip.Container.AnchorPoint = Vector2.new(0.5, 1)
		Tooltip.Container.Position = UDim2.new(0.5, 0, 0, -8)
	end

	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local CurInput = Config.ArkxiUI.GenerateGUID()

	local function CleanupDrag()
		if moveconnection then
			moveconnection:Disconnect()
			moveconnection = nil
		end
		if releaseconnection then
			releaseconnection:Disconnect()
			releaseconnection = nil
		end
		activeInput = nil
		if isDragging then
			isDragging = false
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = true
			end
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput == CurInput then
				Config.ArkxiUI.CurrentInput = nil
			end
			if not destroyed and Config.Window.NewElements then
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "Size", UDim2.new(0, ThumbRestW, 0, ThumbRestH), "Bounce")
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "ImageTransparency", 0, "Snappy")
			end
			if Tooltip then
				Tooltip:Close(false)
			end
		end
	end

	local function ApplyFromPositionX(posX)
		local track = Slider.UIElements.SliderIcon
		local width = math.max(track.AbsoluteSize.X, 1)
		local minV = Slider.Value.Min or 0
		local maxV = Slider.Value.Max or 100
		local ratio = math.clamp((posX - track.AbsolutePosition.X) / width, 0, 1)
		local nextVal = (maxV == minV) and minV or CalculateValue(minV + ratio * (maxV - minV))
		nextVal = math.clamp(nextVal, minV, maxV)
		local displayRatio = ComputeRatio(nextVal, minV, maxV)

		if nextVal ~= LastValue then
			local formatted = FormatValue(nextVal)
			Tween(track.Frame, 0.05, { Size = UDim2.new(displayRatio, 0, 1, 0) }):Play()
			ValueTextBox.Text = tostring(formatted)
			if Tooltip then
				Tooltip.TitleFrame.Text = tostring(formatted)
			end
			Slider.Value.Default = formatted
			LastValue = nextVal
			Creator.SafeCallback(Slider.Callback, formatted)
		end
	end

	function Slider:Lock()
		Slider.Locked = true
		CanCallback = false
		CleanupDrag()
		return Slider.SliderFrame:Lock(Slider.LockedTitle)
	end
	function Slider:Unlock()
		Slider.Locked = false
		CanCallback = true
		return Slider.SliderFrame:Unlock()
	end

	if Slider.Locked then
		Slider:Lock()
	end

	function Slider:Set(newVal, input)
		if destroyed or not CanCallback or Slider.IsFocusing then
			return
		end
		if input then
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			if isDragging then
				return
			end
			CleanupDrag()
			isDragging = true
			activeInput = input
			local isTouch = input.UserInputType == Enum.UserInputType.Touch
			if ScrollingFrameParent then
				ScrollingFrameParent.ScrollingEnabled = false
			end

			ApplyFromPositionX(input.Position.X)

			if Config.Window.NewElements then
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "Size", UDim2.new(0, ThumbRestW + 8, 0, ThumbRestH + 7), "Pop")
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "ImageTransparency", 0.15, "Snappy")
			end
			if Tooltip then
				Tooltip:Open()
			end

			moveconnection = UserInputService.InputChanged:Connect(function(moveInput)
				if destroyed or not isDragging then
					return
				end
				if isTouch then
					if moveInput.UserInputType ~= Enum.UserInputType.Touch or moveInput ~= activeInput then
						return
					end
				else
					if moveInput.UserInputType ~= Enum.UserInputType.MouseMovement then
						return
					end
				end
				ApplyFromPositionX(moveInput.Position.X)
			end)

			releaseconnection = UserInputService.InputEnded:Connect(function(endInput)
				if isTouch then
					if endInput.UserInputType ~= Enum.UserInputType.Touch or endInput ~= activeInput then
						return
					end
				else
					if endInput.UserInputType ~= Enum.UserInputType.MouseButton1 then
						return
					end
				end
				CleanupDrag()
			end)
		else
			if isDragging then
				return
			end
			local minV = Slider.Value.Min or 0
			local maxV = Slider.Value.Max or 100
			local clamped = math.clamp(tonumber(newVal) or minV, minV, maxV)
			local nextVal = CalculateValue(clamped)
			local displayRatio = ComputeRatio(nextVal, minV, maxV)

			if nextVal ~= LastValue then
				local formatted = FormatValue(nextVal)
				Tween(Slider.UIElements.SliderIcon.Frame, 0.08, { Size = UDim2.new(displayRatio, 0, 1, 0) }):Play()
				ValueTextBox.Text = tostring(formatted)
				if Tooltip then
					Tooltip.TitleFrame.Text = tostring(formatted)
				end
				Slider.Value.Default = formatted
				LastValue = nextVal
				Creator.SafeCallback(Slider.Callback, formatted)
			end
		end
	end

	function Slider:SetMax(newMax)
		Slider.Value.Max = newMax
		if Slider.Value.Min > newMax then
			Slider.Value.Min = newMax
		end
		local currentValue = tonumber(Slider.Value.Default) or LastValue
		if currentValue > newMax then
			Slider:Set(newMax)
		else
			local newDelta = ComputeRatio(currentValue, Slider.Value.Min or 0, newMax)
			Tween(Slider.UIElements.SliderIcon.Frame, 0.1, { Size = UDim2.new(newDelta, 0, 1, 0) }):Play()
		end
	end

	function Slider:SetMin(newMin)
		Slider.Value.Min = newMin
		if Slider.Value.Max < newMin then
			Slider.Value.Max = newMin
		end
		local currentValue = tonumber(Slider.Value.Default) or LastValue
		if currentValue < newMin then
			Slider:Set(newMin)
		else
			local newDelta = ComputeRatio(currentValue, newMin, Slider.Value.Max or 100)
			Tween(Slider.UIElements.SliderIcon.Frame, 0.1, { Size = UDim2.new(newDelta, 0, 1, 0) }):Play()
		end
	end

	Creator.AddSignal(ValueTextBox.FocusLost, function()
		local newValue = tonumber(ValueTextBox.Text)
		if newValue then
			Slider:Set(newValue)
		else
			ValueTextBox.Text = tostring(FormatValue(LastValue))
			if Tooltip then
				Tooltip.TitleFrame.Text = tostring(FormatValue(LastValue))
			end
		end
	end)

	local function OnPress(input)
		if destroyed or Slider.Locked or isDragging then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			if Config.ArkxiUI then
				Config.ArkxiUI.CurrentInput = CurInput
			end
			Slider:Set(Value, input)
		end
	end

	Creator.AddSignal(TouchHitbox.InputBegan, OnPress)
	Creator.AddSignal(Slider.SliderFrame.UIElements.Main.Destroying, function()
		destroyed = true
		CleanupDrag()
	end)

	return Slider.__type, Slider
end

return Element
