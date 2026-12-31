local ScrollSlider = {}

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function ScrollSlider.New(ScrollingFrame, Parent, Window, Thickness, ArkxiUI)
	local thumbThickness = math.max(tonumber(Thickness) or 4, 3)

	local Slider = New("Frame", {
		Size = UDim2.new(0, thumbThickness, 1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		Parent = Parent,
		ZIndex = 999,
		Active = false,
	})

	local Thumb = Creator.NewRoundFrame(thumbThickness / 2, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		ImageTransparency = 0.78,
		ThemeTag = { ImageColor3 = "Text" },
		Parent = Slider,
	})

	local Hitbox = New("Frame", {
		Size = UDim2.new(0, 44, 1, 16),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 999,
		Parent = Thumb,
	})

	local ScrollSliderActionId = Creator:GenerateUniqueID()
	local isDragging = false
	local destroyed = false
	local activeInput
	local connectionMove, connectionEnd

	local function UpdateVisuals()
		if destroyed or not ScrollingFrame or not Thumb then
			return
		end
		local canvasY = ScrollingFrame.AbsoluteCanvasSize.Y
		local windowY = ScrollingFrame.AbsoluteWindowSize.Y

		if canvasY <= windowY or windowY <= 0 then
			Thumb.Visible = false
			return
		end

		Thumb.Visible = true

		local sizeRatio = math.clamp(windowY / canvasY, 0.08, 1)
		Thumb.Size = UDim2.new(1, 0, sizeRatio, 0)

		local maxScroll = canvasY - windowY
		local maxThumbScale = 1 - sizeRatio

		if maxScroll > 0 then
			local scrollRatio = ScrollingFrame.CanvasPosition.Y / maxScroll
			Thumb.Position = UDim2.new(0, 0, math.clamp(scrollRatio * maxThumbScale, 0, maxThumbScale), 0)
		else
			Thumb.Position = UDim2.new(0, 0, 0, 0)
		end
	end

	local function StopDrag()
		if connectionMove then
			connectionMove:Disconnect()
			connectionMove = nil
		end
		if connectionEnd then
			connectionEnd:Disconnect()
			connectionEnd = nil
		end
		activeInput = nil
		if isDragging then
			isDragging = false
			if ArkxiUI and ArkxiUI.CurrentInput == ScrollSliderActionId then
				ArkxiUI.CurrentInput = nil
			end
			if ScrollingFrame and ScrollingFrame.Parent then
				ScrollingFrame.ScrollingEnabled = true
			end
			if Thumb and Thumb.Parent then
				Tween(Thumb, 0.12, { ImageTransparency = 0.78 }):Play()
			end
		end
	end

	Creator.AddSignal(Hitbox.InputBegan, function(input)
		if destroyed then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if isDragging then
			return
		end
		if ArkxiUI and ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= ScrollSliderActionId then
			return
		end

		if ArkxiUI then
			ArkxiUI.CurrentInput = ScrollSliderActionId
		end

		isDragging = true
		activeInput = input
		ScrollingFrame.ScrollingEnabled = false
		Tween(Thumb, 0.08, { ImageTransparency = 0.45 }):Play()

		local startY = input.Position.Y
		local startCanvasY = ScrollingFrame.CanvasPosition.Y
		local isTouch = input.UserInputType == Enum.UserInputType.Touch

		if connectionMove then
			connectionMove:Disconnect()
		end
		connectionMove = UserInputService.InputChanged:Connect(function(moveInput)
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

			local deltaY = moveInput.Position.Y - startY
			local canvasY = ScrollingFrame.AbsoluteCanvasSize.Y
			local windowY = ScrollingFrame.AbsoluteWindowSize.Y
			local maxScroll = math.max(canvasY - windowY, 0)

			local sliderPx = Slider.AbsoluteSize.Y
			local thumbPx = Thumb.AbsoluteSize.Y
			local maxThumbPx = math.max(sliderPx - thumbPx, 1)

			local scrollDelta = deltaY * (maxScroll / maxThumbPx)
			ScrollingFrame.CanvasPosition =
				Vector2.new(ScrollingFrame.CanvasPosition.X, math.clamp(startCanvasY + scrollDelta, 0, maxScroll))
		end)

		if connectionEnd then
			connectionEnd:Disconnect()
		end
		connectionEnd = UserInputService.InputEnded:Connect(function(endInput)
			if isTouch then
				if endInput.UserInputType ~= Enum.UserInputType.Touch or endInput ~= activeInput then
					return
				end
			else
				if endInput.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end
			end
			StopDrag()
		end)
	end)

	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"), UpdateVisuals)
	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"), UpdateVisuals)
	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"), UpdateVisuals)
	Creator.AddSignal(Slider.Destroying, function()
		destroyed = true
		StopDrag()
	end)
	Creator.AddSignal(ScrollingFrame.Destroying, function()
		destroyed = true
		StopDrag()
	end)

	UpdateVisuals()

	return Slider
end

return ScrollSlider
