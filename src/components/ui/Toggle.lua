local Toggle = {}

local Creator = require("../../modules/Creator")
local Motion = require("../../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Toggle.New(Value, Icon, IconSize, Parent, Callback, NewElement, Config)
	local ToggleObj = {}
	local Window = Config and Config.Window
	local ArkxiUI = Config and Config.ArkxiUI
	local ReducedMotion = function()
		return (ArkxiUI and ArkxiUI.ReducedMotion) or false
	end

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (ArkxiUI and ArkxiUI.UIScale)
			or (Config and Config.UIScale)
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local TrackWidth = NewElement and 50 or 44
	local TrackHeight = NewElement and 26 or 24
	local Radius = math.floor(TrackHeight / 2)
	local ThumbPadding = 3
	local ThumbRestSize = TrackHeight - (ThumbPadding * 2)
	local ThumbWidth = NewElement and (ThumbRestSize + 4) or ThumbRestSize
	local CurrentValue = Value == true

	local IconToggleFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData then
		local sz = math.clamp(tonumber(IconSize) and math.min(IconSize, ThumbRestSize - 6) or (ThumbRestSize - 6), 10, 14)
		IconToggleFrame = New("ImageLabel", {
			Size = UDim2.new(0, sz, 0, sz),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Image = IconData[1],
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageTransparency = CurrentValue and 0 or 1,
			ImageColor3 = Color3.fromHex("#0A0A0B"),
			ZIndex = 3,
		})
	end

	local function GetOnColors()
		local trackOn = GetThemeColor("Toggle", "#F5F5F7")
		local thumbOn = GetThemeColor("OnAccent", "#0A0A0B")
		if Creator.GetPerceivedBrightness and Creator.GetTextColorForHSB then
			thumbOn = Creator.GetTextColorForHSB(trackOn)
		end
		return trackOn, thumbOn
	end

	local function GetOffColors()
		local trackOff = GetThemeColor("ToggleOff", "#2E2E33")
		local thumbOff = Color3.fromHex("#D4D4D8")
		if Creator.GetPerceivedBrightness and Creator.GetPerceivedBrightness(trackOff) > 0.5 then
			thumbOff = Color3.fromHex("#18181B")
		end
		return trackOff, thumbOff
	end

	local ToggleContainer = New("Frame", {
		Size = UDim2.new(0, 2, 0, 26),
		BackgroundTransparency = 1,
		Parent = Parent,
	})

	local initTrackOn, initThumbOn = GetOnColors()
	local initTrackOff, initThumbOff = GetOffColors()

	local TrackLayer = Creator.NewRoundFrame(Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Layer",
		ImageColor3 = CurrentValue and initTrackOn or initTrackOff,
		ImageTransparency = 0,
		ZIndex = 1,
	})

	local TrackStroke = Creator.NewRoundFrame(Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Stroke",
		ImageColor3 = Color3.fromHex("#FFFFFF"),
		ImageTransparency = CurrentValue and 0.78 or 0.88,
		ZIndex = 2,
	}, {
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.7),
			}),
		}),
	})

	local ThumbHighlight = Creator.NewRoundFrame(Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Rim",
		ImageColor3 = Color3.fromHex("#FFFFFF"),
		ImageTransparency = CurrentValue and 0.86 or 0.65,
		ZIndex = 2,
	})

	local ThumbBar = Creator.NewRoundFrame(Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 0,
		ImageColor3 = CurrentValue and initThumbOn or initThumbOff,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Bar",
		ZIndex = 2,
	}, {
		ThumbHighlight,
		IconToggleFrame,
		New("UIScale", {
			Scale = 1,
		}),
	})

	local ThumbHolder = New("Frame", {
		Size = UDim2.new(0, ThumbWidth, 0, ThumbRestSize),
		Position = UDim2.new(0, CurrentValue and (TrackWidth - ThumbWidth - ThumbPadding) or ThumbPadding, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Name = "Frame",
		ZIndex = 3,
	}, {
		ThumbBar,
	})

	local Hitbox = New("TextButton", {
		Size = UDim2.new(1, 16, 0, 44),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Name = "Hitbox",
		Text = "",
		ZIndex = 5,
		AutoButtonColor = false,
	})

	local ToggleFrame = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 1,
		ImageColor3 = initTrackOff,
		Parent = ToggleContainer,
		Size = UDim2.new(0, TrackWidth, 0, TrackHeight),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Name = "ToggleFrame",
	}, {
		TrackLayer,
		TrackStroke,
		ThumbHolder,
		Hitbox,
	})

	local dragConnection
	local endConnection
	local themeConnection
	local isThisDragging = false
	local activeOwnerToken = nil
	local destroyed = false

	local function CleanupDrag(resetWindowFlag)
		if dragConnection then
			dragConnection:Disconnect()
			dragConnection = nil
		end
		if endConnection then
			endConnection:Disconnect()
			endConnection = nil
		end
		if isThisDragging then
			isThisDragging = false
			if resetWindowFlag ~= false and Window then
				Window.IsToggleDragging = false
			end
			if resetWindowFlag ~= false and ArkxiUI then
				if type(ArkxiUI.ReleaseInput) == "function" then
					if activeOwnerToken then
						ArkxiUI:ReleaseInput(activeOwnerToken)
					end
				elseif not activeOwnerToken or ArkxiUI.CurrentInput == activeOwnerToken then
					ArkxiUI.CurrentInput = nil
				end
			end
			if resetWindowFlag ~= false then
				activeOwnerToken = nil
			end
		end
	end

	local ApplyVisualState

	function ToggleObj:ForceCancelDrag()
		if not isThisDragging and not dragConnection and not endConnection then
			return
		end
		CleanupDrag(true)
		if not destroyed then
			if not ReducedMotion() then
				Tween(ThumbBar.UIScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				ThumbBar.UIScale.Scale = 1
			end
			ApplyVisualState(CurrentValue, false)
		end
	end

	ApplyVisualState = function(toggled, instant)
		local trackOn, thumbOn = GetOnColors()
		local trackOff, thumbOff = GetOffColors()
		local targetX = toggled and (TrackWidth - ThumbWidth - ThumbPadding) or ThumbPadding
		local targetTrack = toggled and trackOn or trackOff
		local targetThumb = toggled and thumbOn or thumbOff
		local targetStrokeTrans = toggled and 0.78 or 0.88
		local targetRimTrans = toggled and 0.86 or 0.65
		local targetIconTrans = toggled and 0 or 1
		local iconColor = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(targetThumb) or targetTrack

		if instant or ReducedMotion() then
			ThumbHolder.Position = UDim2.new(0, targetX, 0.5, 0)
			ThumbHolder.Size = UDim2.new(0, ThumbWidth, 0, ThumbRestSize)
			TrackLayer.ImageColor3 = targetTrack
			TrackStroke.ImageTransparency = targetStrokeTrans
			ThumbBar.ImageColor3 = targetThumb
			ThumbHighlight.ImageTransparency = targetRimTrans
			if IconToggleFrame then
				IconToggleFrame.ImageTransparency = targetIconTrans
				IconToggleFrame.ImageColor3 = iconColor
			end
		else
			-- Elastic Apple Fluid spring stretch-squish + overshoot settle
			local stretchW = math.min(ThumbWidth + 7, TrackWidth - (ThumbPadding * 2))
			local midX = ThumbPadding + math.floor((TrackWidth - (ThumbPadding * 2) - stretchW) * (toggled and 0.65 or 0.35))
			Motion.Spring(ThumbHolder, "Size", UDim2.new(0, stretchW, 0, ThumbRestSize), {
				response = 0.14,
				damping = 0.8,
				onComplete = function()
					if not destroyed then
						Motion.Spring(ThumbHolder, "Size", UDim2.new(0, ThumbWidth, 0, ThumbRestSize), "Bounce")
					end
				end,
			})
			ThumbHolder.Position = UDim2.new(0, ThumbHolder.Position.X.Offset, 0.5, 0)
			local _ = midX
			Motion.Spring(ThumbHolder, "Position", UDim2.new(0, targetX, 0.5, 0), "Bounce")
			Motion.Spring(TrackLayer, "ImageColor3", targetTrack, "Snappy")
			Motion.Spring(TrackStroke, "ImageTransparency", targetStrokeTrans, "Snappy")
			Motion.Spring(ThumbBar, "ImageColor3", targetThumb, "Snappy")
			Motion.Spring(ThumbHighlight, "ImageTransparency", targetRimTrans, "Snappy")
			if IconToggleFrame then
				IconToggleFrame.ImageColor3 = iconColor
				Motion.Spring(IconToggleFrame, "ImageTransparency", targetIconTrans, "Snappy")
			end
			if toggled then
				local pulse = Creator.NewRoundFrame(Radius, "SquircleOutline", {
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ImageColor3 = targetTrack,
					ImageTransparency = 0.45,
					ZIndex = 0,
					Parent = ToggleFrame,
				})
				local tw = Tween(pulse, 0.34, {
					Size = UDim2.new(1, 14, 1, 12),
					ImageTransparency = 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tw.Completed:Connect(function()
					pcall(function() pulse:Destroy() end)
				end)
				tw:Play()
			end
		end
	end

	local function BlendColor(c1, c2, alpha)
		return Color3.new(
			c1.R + (c2.R - c1.R) * alpha,
			c1.G + (c2.G - c1.G) * alpha,
			c1.B + (c2.B - c1.B) * alpha
		)
	end

	function ToggleObj:Set(Toggled, isCallback, isAnim)
		if destroyed then
			return
		end
		local nextVal = Toggled == true
		CurrentValue = nextVal
		ApplyVisualState(nextVal, isAnim == true)

		isCallback = isCallback ~= false
		if Callback and isCallback then
			task.spawn(function()
				if not destroyed then
					Creator.SafeCallback(Callback, nextVal)
				end
			end)
		end
	end

	function ToggleObj:Animate(input, OwnerToggle, ownerToken)
		if destroyed or (Window and Window.IsToggleDragging) then
			return
		end
		if Window then
			Window.IsToggleDragging = true
		end
		activeOwnerToken = ownerToken
		isThisDragging = true

		local activeInput = input
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		local startMouseX = input.Position.X
		local startMouseY = input.Position.Y
		local startFrameX = ThumbHolder.Position.X.Offset
		local hasDragged = false
		local isScrolling = false
		local maxOffset = TrackWidth - ThumbWidth - ThumbPadding
		local travel = math.max(maxOffset - ThumbPadding, 1)
		local trackOn, thumbOn = GetOnColors()
		local trackOff, thumbOff = GetOffColors()
		local stretchWidth = math.min(ThumbWidth + 4, TrackWidth - (ThumbPadding * 2))

		if not ReducedMotion() then
			Tween(ThumbBar.UIScale, 0.16, { Scale = 1.08 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ThumbHolder, 0.14, { Size = UDim2.new(0, stretchWidth, 0, ThumbRestSize) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end

		CleanupDrag(false)
		activeOwnerToken = ownerToken
		isThisDragging = true

		dragConnection = UserInputService.InputChanged:Connect(function(inputChanged)
			if destroyed or not isThisDragging then
				return
			end
			if isTouch then
				if inputChanged.UserInputType ~= Enum.UserInputType.Touch or inputChanged ~= activeInput then
					return
				end
			else
				if inputChanged.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
			end
			if isScrolling then
				return
			end

			local scale = GetUIScale()
			local deltaX = math.abs(inputChanged.Position.X - startMouseX) / scale
			local deltaY = math.abs(inputChanged.Position.Y - startMouseY) / scale

			if not hasDragged and deltaY > 20 and deltaY > deltaX * 1.4 then
				isScrolling = true
				return
			end
			if not hasDragged and deltaX > 6 then
				hasDragged = true
			end

			local mouseDelta = (inputChanged.Position.X - startMouseX) / scale
			local newX = math.clamp(startFrameX + mouseDelta, ThumbPadding, maxOffset)
			local pct = math.clamp((newX - ThumbPadding) / travel, 0, 1)

			TrackLayer.ImageColor3 = BlendColor(trackOff, trackOn, pct)
			ThumbBar.ImageColor3 = BlendColor(thumbOff, thumbOn, pct)
			ThumbHolder.Position = UDim2.new(0, newX, 0.5, 0)
		end)

		endConnection = UserInputService.InputEnded:Connect(function(inputEnded)
			if destroyed or not isThisDragging then
				return
			end
			if isTouch then
				if inputEnded.UserInputType ~= Enum.UserInputType.Touch or inputEnded ~= activeInput then
					return
				end
			else
				if inputEnded.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end
			end

			CleanupDrag(true)

			if not ReducedMotion() then
				Tween(ThumbBar.UIScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				ThumbBar.UIScale.Scale = 1
			end

			if isScrolling and not hasDragged then
				ApplyVisualState(OwnerToggle.Value == true, false)
				return
			end

			if not hasDragged then
				OwnerToggle:Set(not OwnerToggle.Value, true, false)
			else
				local currentX = ThumbHolder.Position.X.Offset
				local barCenter = currentX + (ThumbWidth / 2)
				local newValue = barCenter > (TrackWidth / 2)
				OwnerToggle:Set(newValue, true, false)
			end
		end)
	end

	themeConnection = Creator:OnThemeChange(function()
		if destroyed or not ToggleContainer.Parent then
			if themeConnection then
				themeConnection:Disconnect()
				themeConnection = nil
			end
			return
		end
		ApplyVisualState(CurrentValue, true)
	end)

	Creator.AddSignal(ToggleContainer.Destroying, function()
		destroyed = true
		CleanupDrag(true)
		if themeConnection then
			themeConnection:Disconnect()
			themeConnection = nil
		end
	end)

	ApplyVisualState(CurrentValue, true)

	return ToggleContainer, ToggleObj
end

return Toggle
