-- ArkxiUI Opt-In Apple UIPickerView Scroll Wheel (Lua 5.1 / Luau)
-- Cylindrical perspective fade + flick momentum + rubber-band overscroll + detent snap.

local cloneref = cloneref or clonereference or function(i)
	return i
end

local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))

local Creator = require("../modules/Creator")
local Motion = require("../modules/Motion")
local New = Creator.New

local ScrollWheel = {}

function ScrollWheel.RubberBand(offset, limit, c)
	c = c or 0.55
	local sign = offset < 0 and -1 or 1
	local x = math.abs(offset)
	if limit <= 0 then
		return 0
	end
	return sign * ((x * limit * c) / (limit + c * x))
end

function ScrollWheel.New(_, Config)
	Config = Config or {}
	local Values = (type(Config.Values) == "table" and Config.Values) or { "One", "Two", "Three" }
	local RowH = math.max(tonumber(Config.RowHeight) or 28, 24)
	local VisibleRows = math.max(tonumber(Config.VisibleRows) or 3, 1)
	local WheelH = tonumber(Config.Height) or (RowH * VisibleRows)
	local Callback = Config.Callback or function() end

	local SelectedIdx = 1
	if Config.Value ~= nil then
		for i, v in ipairs(Values) do
			if tostring(v) == tostring(Config.Value) then
				SelectedIdx = i
				break
			end
		end
	end

	local Element = {
		__type = "ScrollWheel",
		Title = Config.Title or "Picker",
		Desc = Config.Desc,
		Values = Values,
		Value = Values[SelectedIdx],
		Index = SelectedIdx,
		Callback = Callback,
		UIElements = {},
	}

	local FrameObj = require("../components/window/Element")({
		Title = Element.Title,
		Desc = Element.Desc,
		Parent = Config.Parent,
		TextOffset = 156,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Element,
		ParentConfig = Config,
		Tags = Config.Tags,
	})
	Element.WheelFrame = FrameObj

	local WheelBox = New("Frame", {
		Size = UDim2.new(0, 148, 0, WheelH),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		Active = true,
		ThemeTag = {
			BackgroundColor3 = "Control",
		},
		BackgroundColor3 = Color3.fromHex("#1E1E22"),
		Parent = FrameObj.UIElements.Main,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = { Color = "InputOutline" },
			Color = Color3.fromHex("#36363D"),
		}),
		New("Frame", {
			Name = "SelectionLens",
			Size = UDim2.new(1, -10, 0, RowH),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundColor3 = Color3.fromHex("#FFFFFF"),
			BackgroundTransparency = 0.90,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 7) }),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.78,
				Color = Color3.fromHex("#F5F5F7"),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		}),
		New("Frame", {
			Name = "TopFade",
			Size = UDim2.new(1, 0, 0, math.floor(WheelH * 0.34)),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = Color3.fromHex("#1E1E22"),
			ThemeTag = {
				BackgroundColor3 = "Control",
			},
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 9) }),
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),
		New("Frame", {
			Name = "BottomFade",
			Size = UDim2.new(1, 0, 0, math.floor(WheelH * 0.34)),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = Color3.fromHex("#1E1E22"),
			ThemeTag = {
				BackgroundColor3 = "Control",
			},
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 9) }),
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),
		}),
	})
	Element.UIElements.WheelBox = WheelBox

	if FrameObj and FrameObj.UIElements and FrameObj.UIElements.Main then
		local mainCard = FrameObj.UIElements.Main
		local padY = 20
		if mainCard.FindFirstChildOfClass then
			local uiPad = mainCard:FindFirstChildOfClass("UIPadding")
			if uiPad then
				local pt = (uiPad.PaddingTop and uiPad.PaddingTop.Offset) or 0
				local pb = (uiPad.PaddingBottom and uiPad.PaddingBottom.Offset) or 0
				padY = math.max(pt + pb, 18)
			end
		end
		local minCardH = WheelH + padY
		mainCard.Size = UDim2.new(1, 0, 0, minCardH)
		local sizeConstraint = mainCard.FindFirstChildOfClass and mainCard:FindFirstChildOfClass("UISizeConstraint")
		if sizeConstraint then
			local curMinX = (sizeConstraint.MinSize and sizeConstraint.MinSize.X) or 0
			local curMinY = (sizeConstraint.MinSize and sizeConstraint.MinSize.Y) or 0
			sizeConstraint.MinSize = Vector2.new(curMinX, math.max(curMinY, minCardH))
		else
			New("UISizeConstraint", {
				Name = "WheelSizeConstraint",
				MinSize = Vector2.new(0, minCardH),
				Parent = mainCard,
			})
		end
	end

	local Items = {}
	local scrollPos = (SelectedIdx - 1) * RowH
	local velocity = 0
	local dragging = false
	local dragConn, endConn, inertiaConn
	local destroyed = false
	local ArkxiUI = Config.ArkxiUI
	local CurInput = (ArkxiUI and ArkxiUI.GenerateGUID and ArkxiUI.GenerateGUID()) or tostring(WheelBox)
	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local prevScrollingEnabled = nil
	local function detachConn(c)
		if not c then return nil end
		if Creator.RemoveSignal then
			Creator.RemoveSignal(c)
		else
			c:Disconnect()
		end
		return nil
	end
	local function restoreTabScroll()
		if prevScrollingEnabled ~= nil then
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = prevScrollingEnabled
			end
			prevScrollingEnabled = nil
		end
	end

	local function buildItems()
		for _, lbl in ipairs(Items) do
			lbl:Destroy()
		end
		Items = {}
		for i, v in ipairs(Values) do
			local lbl = New("TextLabel", {
				Size = UDim2.new(1, -16, 0, RowH),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Text = tostring(v),
				TextSize = 13.5,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				ThemeTag = { TextColor3 = "Text" },
				TextColor3 = Color3.fromHex("#F5F5F7"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
				Parent = WheelBox,
			})
			Items[i] = lbl
		end
	end

	local function renderWheel()
		local radius = WheelH * 0.46
		local spread = math.max(VisibleRows * 0.5 + 0.35, 1.85)
		for i, lbl in ipairs(Items) do
			local distRows = ((i - 1) * RowH - scrollPos) / RowH
			local norm = math.clamp(distRows / spread, -1, 1)
			local theta = norm * (math.pi * 0.5)
			local yOffset = math.sin(theta) * radius
			local cosT = math.max(math.cos(theta), 0)
			lbl.Visible = math.abs(distRows) < (spread + 0.2)
			lbl.Position = UDim2.new(0.5, 0, 0.5, yOffset)
			lbl.TextSize = math.floor(9.5 + 4.5 * cosT + 0.5)
			lbl.TextTransparency = 1 - (cosT ^ 1.6)
		end
	end

	local function stopInertia()
		if inertiaConn then
			inertiaConn:Disconnect()
			inertiaConn = nil
		end
	end

	local function commitIndex(idx, fire)
		idx = math.clamp(idx, 1, math.max(1, #Values))
		local changed = idx ~= SelectedIdx
		SelectedIdx = idx
		Element.Index = idx
		Element.Value = Values[idx]
		if fire and changed then
			Creator.SafeCallback(Element.Callback, Element.Value, idx)
		end
	end

	local function snapToNearest(fire)
		local targetIdx = math.clamp(math.floor(scrollPos / RowH + 0.5) + 1, 1, math.max(1, #Values))
		local targetPos = (targetIdx - 1) * RowH
		commitIndex(targetIdx, fire)
		if Motion.IsReduced() then
			scrollPos = targetPos
			renderWheel()
			return
		end
		stopInertia()
		local sig = RunService.PreRender or RunService.RenderStepped
		inertiaConn = sig:Connect(function(dt)
			if destroyed then
				stopInertia()
				return
			end
			dt = math.min(dt or 1 / 60, 0.05)
			local diff = targetPos - scrollPos
			local step = diff * math.min(1, dt * 14)
			scrollPos = scrollPos + step
			if math.abs(diff) < 0.4 then
				scrollPos = targetPos
				renderWheel()
				stopInertia()
				return
			end
			renderWheel()
		end)
	end

	local function startMomentum()
		stopInertia()
		if Motion.IsReduced() or math.abs(velocity) < 30 then
			snapToNearest(true)
			return
		end
		local maxScroll = math.max(0, (#Values - 1) * RowH)
		local sig = RunService.PreRender or RunService.RenderStepped
		inertiaConn = sig:Connect(function(dt)
			if destroyed or dragging then
				stopInertia()
				return
			end
			dt = math.min(dt or 1 / 60, 0.05)
			scrollPos = scrollPos + velocity * dt
			velocity = velocity * math.exp(-5.2 * dt)
			if scrollPos < 0 or scrollPos > maxScroll then
				velocity = velocity * 0.65
				if math.abs(velocity) < 60 then
					snapToNearest(true)
					return
				end
			elseif math.abs(velocity) < 28 then
				snapToNearest(true)
				return
			end
			renderWheel()
		end)
	end

	buildItems()
	renderWheel()

	Creator.AddSignal(WheelBox.InputBegan, function(inp)
		if destroyed or dragging then
			return
		end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if ArkxiUI and ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
			return
		end
		if ArkxiUI then
			ArkxiUI.CurrentInput = CurInput
		end
		stopInertia()
		dragging = true
		if ScrollingFrameParent and ScrollingFrameParent.Parent then
			if prevScrollingEnabled == nil then
				prevScrollingEnabled = ScrollingFrameParent.ScrollingEnabled
			end
			ScrollingFrameParent.ScrollingEnabled = false
		end
		local lastY = inp.Position.Y
		local maxScroll = math.max(0, (#Values - 1) * RowH)
		local rawScroll = scrollPos
		local activeInp = inp

		dragConn = detachConn(dragConn)
		endConn = detachConn(endConn)

		dragConn = Creator.AddSignal(UserInputService.InputChanged, function(mv)
			if destroyed or not dragging then return end
			if activeInp.UserInputType == Enum.UserInputType.Touch then
				if mv ~= activeInp then return end
			elseif mv.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local dy = lastY - mv.Position.Y
			lastY = mv.Position.Y
			rawScroll = rawScroll + dy
			velocity = dy * 48
			if rawScroll < 0 then
				scrollPos = ScrollWheel.RubberBand(rawScroll, RowH * 1.4, 0.55)
			elseif rawScroll > maxScroll then
				scrollPos = maxScroll + ScrollWheel.RubberBand(rawScroll - maxScroll, RowH * 1.4, 0.55)
			else
				scrollPos = rawScroll
			end
			renderWheel()
		end)

		endConn = Creator.AddSignal(UserInputService.InputEnded, function(en)
			if destroyed or not dragging then return end
			if activeInp.UserInputType == Enum.UserInputType.Touch then
				if en ~= activeInp then return end
			elseif en.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			dragging = false
			if ArkxiUI and ArkxiUI.CurrentInput == CurInput then
				ArkxiUI.CurrentInput = nil
			end
			restoreTabScroll()
			dragConn = detachConn(dragConn)
			endConn = detachConn(endConn)
			startMomentum()
		end)
	end)

	Creator.AddSignal(WheelBox.InputChanged, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseWheel then
			scrollPos = math.clamp(scrollPos - inp.Position.Z * RowH, 0, math.max(0, (#Values - 1) * RowH))
			snapToNearest(true)
		end
	end)

	function Element:Set(val)
		for i, v in ipairs(Values) do
			if tostring(v) == tostring(val) then
				scrollPos = (i - 1) * RowH
				commitIndex(i, false)
				renderWheel()
				return
			end
		end
	end

	function Element:Refresh(newValues)
		Values = type(newValues) == "table" and newValues or Values
		Element.Values = Values
		SelectedIdx = math.clamp(SelectedIdx, 1, math.max(1, #Values))
		scrollPos = (SelectedIdx - 1) * RowH
		buildItems()
		renderWheel()
	end

	Creator.AddSignal(WheelBox.Destroying, function()
		destroyed = true
		dragging = false
		if ArkxiUI and ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
		restoreTabScroll()
		stopInertia()
		dragConn = detachConn(dragConn)
		endConn = detachConn(endConn)
	end)

	return FrameObj, Element
end

return ScrollWheel
