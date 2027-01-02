local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../../modules/Creator")
local Motion = require("../../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local CreateToolTip = require("../ui/Tooltip").New
local CreateScrollSlider = require("../ui/ScrollSlider").New

local TabFactory = {}

local function getLiveScale(Window, fallback)
	if Window and Window.GetUIScale then
		local s = Window:GetUIScale()
		if typeof(s) == "number" and s > 0 then
			return s
		end
	end
	if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
		return Creator.UIScale
	end
	if typeof(fallback) == "number" and fallback > 0 then
		return fallback
	end
	return 1
end

local function supportsGroupTransparency(obj)
	if not obj then
		return false
	end
	local ok, isCg = pcall(function()
		return obj:IsA("CanvasGroup")
	end)
	if ok and isCg then
		return true
	end
	local okProp, val = pcall(function()
		return obj.GroupTransparency
	end)
	return okProp and val ~= nil
end

local function setGroupTransparency(obj, val)
	if obj then
		pcall(function()
			obj.GroupTransparency = val
		end)
	end
end

local function cancelContainerMotion(container)
	if not container then
		return
	end
	if Creator.CancelTweens then
		Creator.CancelTweens(container)
	end
	if Motion.Cancel then
		Motion.Cancel(container, "Position")
		Motion.Cancel(container, "AnchorPoint")
		Motion.Cancel(container, "GroupTransparency")
	end
end

function TabFactory.AnimateSwitch(state, nextIdx, nextContainer, opts)
	opts = opts or {}
	local prevIdx = opts.prevIdx
	if prevIdx == nil then
		prevIdx = state.SelectedTab
	end
	local isSame = (prevIdx == nextIdx)
	local dir = opts.dir
	if dir == nil then
		dir = (prevIdx ~= nil and type(nextIdx) == "number" and type(prevIdx) == "number" and nextIdx < prevIdx) and -1 or 1
	end

	local myGen
	if opts.gen ~= nil then
		myGen = opts.gen
		state._tabGen = myGen
	else
		state._tabGen = (state._tabGen or 0) + 1
		myGen = state._tabGen
	end
	state.SelectedTab = nextIdx

	local isInstant = (opts.instant == true)
		or (opts.reducedMotion == true)
		or Motion.IsReduced()
		or (prevIdx == nil)

	local containers = state.Containers or {}
	local baseZ = opts.baseZIndex or 5
	local activeZ = opts.activeZIndex or (baseZ + 1)
	local prevContainer = (prevIdx ~= nil and not isSame) and containers[prevIdx] or nil
	local activeContainer = nextContainer or containers[nextIdx]

	-- Immediately hide any older outgoing containers so at most 2 are ever visible
	for idx, ContainerObject in next, containers do
		if idx ~= nextIdx and ContainerObject ~= activeContainer and not (not isInstant and idx == prevIdx and ContainerObject == prevContainer) then
			cancelContainerMotion(ContainerObject)
			setGroupTransparency(ContainerObject, 0)
			ContainerObject.Position = UDim2.new(0, 0, 0, 0)
			ContainerObject.AnchorPoint = Vector2.new(0, 0)
			ContainerObject.ZIndex = baseZ
			ContainerObject.Visible = false
		end
	end

	local function fireSettled()
		if opts.onSettled and state._tabGen == myGen then
			opts.onSettled(myGen)
		end
	end

	if prevContainer and prevContainer ~= activeContainer and not isInstant then
		cancelContainerMotion(prevContainer)
		prevContainer.ZIndex = baseZ
		local prevHasCg = supportsGroupTransparency(prevContainer)
		local outProps = { Position = UDim2.new(0, 0, 0, -14 * dir) }
		if prevHasCg then
			outProps.GroupTransparency = 1
		end
		local outDone = false
		local function hideOutgoing()
			if outDone then
				return
			end
			outDone = true
			if state._tabGen == myGen and prevContainer and prevContainer.Parent and state.SelectedTab ~= prevIdx then
				prevContainer.Visible = false
				setGroupTransparency(prevContainer, 0)
				prevContainer.Position = UDim2.new(0, 0, 0, 0)
				prevContainer.AnchorPoint = Vector2.new(0, 0)
			end
		end
		local twOut = Tween(prevContainer, 0.14, outProps, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local hooked = false
		if twOut and twOut.Completed then
			hooked = pcall(function()
				local c
				c = twOut.Completed:Connect(function()
					if c then
						pcall(function() c:Disconnect() end)
						c = nil
					end
					hideOutgoing()
				end)
			end)
		end
		if twOut and twOut.Play then
			twOut:Play()
		end
		if not hooked then
			hideOutgoing()
		end
	end

	if activeContainer then
		cancelContainerMotion(activeContainer)
		activeContainer.ZIndex = activeZ
		activeContainer.Visible = true
		if opts.onBeforeShow then
			opts.onBeforeShow(activeContainer, myGen)
		end
		if isInstant or isSame then
			setGroupTransparency(activeContainer, 0)
			activeContainer.Position = UDim2.new(0, 0, 0, 0)
			activeContainer.AnchorPoint = Vector2.new(0, 0)
			fireSettled()
		else
			local hasCg = supportsGroupTransparency(activeContainer)
			setGroupTransparency(activeContainer, hasCg and 1 or 0)
			activeContainer.Position = UDim2.new(0, 0, 0, 16 * dir)
			activeContainer.AnchorPoint = Vector2.new(0, 0)
			if hasCg then
				local twIn = Tween(activeContainer, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				if twIn and twIn.Completed then
					pcall(function()
						local c
						c = twIn.Completed:Connect(function()
							if c then
								pcall(function() c:Disconnect() end)
								c = nil
							end
							if state._tabGen == myGen and activeContainer and activeContainer.Parent then
								setGroupTransparency(activeContainer, 0)
							end
						end)
					end)
				end
				if twIn and twIn.Play then
					twIn:Play()
				end
			end
			Motion.Spring(activeContainer, "Position", UDim2.new(0, 0, 0, 0), {
				response = 0.28,
				damping = 0.84,
				onComplete = function()
					if state._tabGen == myGen and activeContainer and activeContainer.Parent then
						activeContainer.Position = UDim2.new(0, 0, 0, 0)
						activeContainer.AnchorPoint = Vector2.new(0, 0)
						setGroupTransparency(activeContainer, 0)
						fireSettled()
					end
				end,
			})
		end
	else
		fireSettled()
	end

	return myGen, dir
end

local function createTabController(Window, ArkxiUI, ToolTipParent, TabHighlight)
	local TabModule = {
		Window = Window,
		ArkxiUI = ArkxiUI,
		Tabs = {},
		Containers = {},
		SelectedTab = nil,
		TabCount = 0,
		ToolTipParent = ToolTipParent,
		TabHighlight = TabHighlight,
		_tabGen = 0,
		OnChangeFunc = function() end,
	}

	local function getDur(base)
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return 0
		end
		return base
	end

	function TabModule.New(Config, UIScale)
		local Tab = {
			__type = "Tab",
			Title = Config.Title or "Tab",
			Desc = Config.Desc,
			Icon = Config.Icon,
			IconColor = Config.IconColor,
			IconShape = Config.IconShape,
			IconThemed = Config.IconThemed,
			Locked = Config.Locked,
			ShowTabTitle = Config.ShowTabTitle,
			TabTitleAlign = Config.TabTitleAlign or "Left",
			CustomEmptyPage = (Config.CustomEmptyPage and next(Config.CustomEmptyPage) ~= nil) and Config.CustomEmptyPage
				or { Icon = "lucide:frown", IconSize = 48, Title = "This tab is Empty", Desc = nil },
			Border = Config.Border,
			Selected = false,
			Index = nil,
			Parent = Config.Parent,
			UIElements = {},
			Elements = {},
			ContainerFrame = nil,
			UICorner = 10,

			Gap = Window.NewElements and 1 or 6,

			TabPaddingX = 6 + (Window.UIPadding / 2),
			TabPaddingY = 5 + (Window.UIPadding / 2),
			TitlePaddingY = 0,
		}

		if Tab.IconShape then
			Tab.TabPaddingX = 4 + (Window.UIPadding / 4)
			Tab.TabPaddingY = 4 + (Window.UIPadding / 4)
			Tab.TitlePaddingY = 2 + (Window.UIPadding / 4)
		end

		TabModule.TabCount = TabModule.TabCount + 1
		local TabIndex = TabModule.TabCount
		Tab.Index = TabIndex

		local minTabHeight = (Window.IsPC == false) and 44 or 36

		Tab.UIElements.Main = Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -7, 0, minTabHeight),
			AutomaticSize = "Y",
			Parent = Config.Parent,
			ThemeTag = {
				ImageColor3 = "TabBackgroundActive",
			},
			ImageTransparency = 1,
		}, {
			New("UISizeConstraint", {
				MinSize = Vector2.new(0, minTabHeight),
			}),
			Creator.NewRoundFrame(Tab.UICorner - 1, "Glass-1.4", {
				Size = UDim2.new(1, 1, 1, 1),
				ThemeTag = {
					ImageColor3 = "TabBorder",
				},
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageTransparency = 1,
				Name = "Outline",
			}),
			Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
				Size = UDim2.new(1, 0, 0, minTabHeight),
				AutomaticSize = "Y",
				ThemeTag = {
					ImageColor3 = "TabBackgroundHover",
				},
				ImageTransparency = 1,
				Name = "Frame",
			}, {
				New("UIListLayout", {
					SortOrder = "LayoutOrder",
					Padding = UDim.new(0, 4 + (Window.UIPadding / 2)),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				New("TextLabel", {
					Text = Tab.Title,
					ThemeTag = {
						TextColor3 = "TabTitle",
					},
					TextTransparency = not Tab.Locked and 0.42 or 0.72,
					TextSize = 13.5,
					Size = UDim2.new(1, 0, 0, 0),
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
					TextWrapped = true,
					RichText = true,
					AutomaticSize = "Y",
					LayoutOrder = 2,
					TextXAlignment = "Left",
					BackgroundTransparency = 1,
				}, {
					New("UIPadding", {
						PaddingTop = UDim.new(0, Tab.TitlePaddingY),
						PaddingBottom = UDim.new(0, Tab.TitlePaddingY),
					}),
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, Tab.TabPaddingY),
					PaddingLeft = UDim.new(0, Tab.TabPaddingX),
					PaddingRight = UDim.new(0, Tab.TabPaddingX),
					PaddingBottom = UDim.new(0, Tab.TabPaddingY),
				}),
			}),
		}, true)

		local TextOffset = 0
		local Icon
		local Icon2

		if Tab.Icon then
			Icon = Creator.Image(
				Tab.Icon,
				Tab.Icon .. ":" .. Tab.Title,
				0,
				Window.Folder,
				Tab.__type,
				Tab.IconColor and false or true,
				Tab.IconThemed,
				"TabIcon"
			)
			Icon.Size = UDim2.new(0, 16, 0, 16)
			local iconImg = Icon:FindFirstChild("ImageLabel")
			if Tab.IconColor and iconImg then
				iconImg.ImageColor3 = Tab.IconColor
			end
			if not Tab.IconShape then
				Icon.Parent = Tab.UIElements.Main.Frame
				Tab.UIElements.Icon = Icon
				if iconImg then
					iconImg.ImageTransparency = not Tab.Locked and 0.35 or 0.72
				end
				TextOffset = -16 - 4 - (Window.UIPadding / 2)
				Tab.UIElements.Main.Frame.TextLabel.Size = UDim2.new(1, TextOffset, 0, 0)
			elseif Tab.IconColor then
				Creator.NewRoundFrame(
					Tab.IconShape ~= "Circle" and (Tab.UICorner + 5 - (2 + (Window.UIPadding / 4))) or 9999,
					"Squircle",
					{
						Size = UDim2.new(0, 26, 0, 26),
						ImageColor3 = Tab.IconColor,
						Parent = Tab.UIElements.Main.Frame,
					},
					{
						Icon,
						Creator.NewRoundFrame(
							Tab.IconShape ~= "Circle" and (Tab.UICorner + 5 - (2 + (Window.UIPadding / 4))) or 9999,
							"Glass-1.4",
							{
								Size = UDim2.new(1, 0, 1, 0),
								ThemeTag = {
									ImageColor3 = "Outline",
								},
								ImageTransparency = 0.6,
								Name = "Outline",
							}
						),
					}
				)
				Icon.AnchorPoint = Vector2.new(0.5, 0.5)
				Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				if iconImg then
					iconImg.ImageTransparency = 0
					iconImg.ImageColor3 = Creator.GetTextColorForHSB(Tab.IconColor, 0.68)
				end
				TextOffset = -26 - 4 - (Window.UIPadding / 2)
				Tab.UIElements.Main.Frame.TextLabel.Size = UDim2.new(1, TextOffset, 0, 0)
			end

			Icon2 = Creator.Image(
				Tab.Icon,
				Tab.Icon .. ":" .. Tab.Title,
				0,
				Window.Folder,
				Tab.__type,
				true,
				Tab.IconThemed,
				"TabIcon"
			)
			Icon2.Size = UDim2.new(0, 18, 0, 18)
			local icon2Img = Icon2:FindFirstChild("ImageLabel")
			if icon2Img then
				icon2Img.ImageTransparency = not Tab.Locked and 0.1 or 0.7
			end
		end

		Tab.UIElements.ContainerFrame = New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, Tab.ShowTabTitle and -((Window.UIPadding * 2.4) + 12) or 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			ElasticBehavior = "Never",
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			AutomaticCanvasSize = "Y",
			ScrollingDirection = "Y",
			ClipsDescendants = true,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingLeft = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingRight = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingBottom = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
			}),
			New("UIListLayout", {
				SortOrder = "LayoutOrder",
				Padding = UDim.new(0, Tab.Gap),
				HorizontalAlignment = "Center",
			}),
		})

		local canvasChildren = {
			Tab.UIElements.ContainerFrame,
			New("Frame", {
				Name = "TopEdgeScrim",
				Size = UDim2.new(1, 0, 0, 22),
				Position = UDim2.new(0, 0, 0, Tab.ShowTabTitle and ((Window.UIPadding * 2.4) + 12) or 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 9,
				Active = false,
				ThemeTag = { BackgroundColor3 = "WindowBackground" },
			}, {
				New("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			New("Frame", {
				Name = "BottomEdgeScrim",
				Size = UDim2.new(1, 0, 0, 22),
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 9,
				Active = false,
				ThemeTag = { BackgroundColor3 = "WindowBackground" },
			}, {
				New("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			New("Frame", {
				Size = UDim2.new(1, -14, 1, -14),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Name = "ScrollSliderHolder",
			}),
			New("Frame", {
				Size = UDim2.new(1, 0, 0, ((Window.UIPadding * 2.4) + 12)),
				BackgroundTransparency = 1,
				Visible = Tab.ShowTabTitle or false,
				Name = "TabTitle",
			}, {
				Icon2,
				New("TextLabel", {
					Text = Tab.Title,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 18,
					TextTransparency = 0.08,
					Size = UDim2.new(0, 0, 1, 0),
					FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
					RichText = true,
					LayoutOrder = 2,
					TextXAlignment = "Left",
					BackgroundTransparency = 1,
					AutomaticSize = "X",
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, 14),
					PaddingLeft = UDim.new(0, 16),
					PaddingRight = UDim.new(0, 16),
					PaddingBottom = UDim.new(0, 14),
				}),
				New("UIListLayout", {
					SortOrder = "LayoutOrder",
					Padding = UDim.new(0, 10),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = Tab.TabTitleAlign,
				}),
			}),
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundTransparency = 0.88,
				ThemeTag = {
					BackgroundColor3 = "Outline",
				},
				Position = UDim2.new(0, 0, 0, ((Window.UIPadding * 2.4) + 12)),
				Visible = Tab.ShowTabTitle or false,
			}),
		}

		local okCanvas, canvasInst = pcall(function()
			return New("CanvasGroup", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				Parent = Window.UIElements.MainBar,
				ZIndex = 5,
			}, canvasChildren)
		end)
		if not okCanvas or not canvasInst then
			canvasInst = New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				Parent = Window.UIElements.MainBar,
				ZIndex = 5,
			}, canvasChildren)
		end
		setGroupTransparency(canvasInst, 0)
		Tab.UIElements.ContainerFrameCanvas = canvasInst

		TabModule.Containers[TabIndex] = Tab.UIElements.ContainerFrameCanvas
		TabModule.Tabs[TabIndex] = Tab
		Tab.ContainerFrame = Tab.UIElements.ContainerFrameCanvas

		Creator.AddSignal(Tab.UIElements.Main.MouseButton1Click, function()
			if not Tab.Locked then
				TabModule:SelectTab(TabIndex)
			end
		end)

		if Window.ScrollBarEnabled then
			CreateScrollSlider(
				Tab.UIElements.ContainerFrame,
				Tab.UIElements.ContainerFrameCanvas.ScrollSliderHolder,
				Window,
				3,
				ArkxiUI
			)
		end

		local ToolTip
		local hoverTimer
		local MoveConn
		local IsHovering = false

		local function hideTooltip()
			IsHovering = false
			if hoverTimer then
				pcall(function()
					task.cancel(hoverTimer)
				end)
				hoverTimer = nil
			end
			if MoveConn then
				pcall(function()
					MoveConn:Disconnect()
				end)
				MoveConn = nil
			end
			if ToolTip then
				local tt = ToolTip
				ToolTip = nil
				task.spawn(function()
					tt:Close()
				end)
			end
		end

		if Tab.Desc then
			Creator.AddSignal(Tab.UIElements.Main.MouseEnter, function()
				if Window.IsPC == false then
					return
				end
				IsHovering = true
				hoverTimer = task.spawn(function()
					task.wait(0.35)
					if IsHovering and not ToolTip and TabModule.ToolTipParent then
						ToolTip = CreateToolTip(Tab.Desc, TabModule.ToolTipParent, true)
						ToolTip.Container.AnchorPoint = Vector2.new(0.5, 1)

						local function updatePosition(pos)
							if ToolTip and ToolTip.Container then
								local p = pos
								if not p then
									local ok, loc = pcall(function()
										return UserInputService:GetMouseLocation()
									end)
									p = ok and loc or Vector2.new(0, 0)
								end
								ToolTip.Container.Position = UDim2.new(0, p.X, 0, p.Y - 12)
							end
						end

						updatePosition()
						MoveConn = Creator.AddSignal(UserInputService.InputChanged, function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement then
								updatePosition(input.Position)
							end
						end)
						ToolTip:Open()
					end
				end)
			end)
			Creator.AddSignal(Tab.UIElements.Main.Destroying, hideTooltip)
		end

		Creator.AddSignal(Tab.UIElements.Main.MouseEnter, function()
			if not Tab.Locked and not Tab.Selected then
				Creator.SetThemeTag(Tab.UIElements.Main.Frame, {
					ImageTransparency = "TabBackgroundHoverTransparency",
					ImageColor3 = "TabBackgroundHover",
				}, getDur(0.1))
			end
		end)

		local function onHoverEnd()
			if Tab.Desc then
				hideTooltip()
			end
			if not Tab.Locked then
				Tween(Tab.UIElements.Main.Frame, getDur(0.1), {
					ImageTransparency = 1,
				}):Play()
			end
		end

		Creator.AddSignal(Tab.UIElements.Main.MouseLeave, onHoverEnd)
		Creator.AddSignal(Tab.UIElements.Main.InputEnded, function(input)
			if input and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				onHoverEnd()
			end
		end)

		function Tab:ScrollToTheElement(elemindex)
			local target = Tab.Elements[elemindex]
			if not target or not target.ElementFrame then
				return Tab
			end
			local sf = Tab.UIElements.ContainerFrame
			local liveScale = getLiveScale(Window, UIScale)
			local padTop = sf:FindFirstChildOfClass("UIPadding")
			local padOffset = padTop and padTop.PaddingTop.Offset or 0
			local targetCanvasY = sf.CanvasPosition.Y
				+ ((target.ElementFrame.AbsolutePosition.Y - sf.AbsolutePosition.Y) / liveScale)
				- padOffset
			local maxCanvasY = math.max(0, (sf.AbsoluteCanvasSize.Y - sf.AbsoluteWindowSize.Y) / liveScale)
			targetCanvasY = math.clamp(targetCanvasY, 0, math.max(maxCanvasY, targetCanvasY))

			sf.ScrollingEnabled = false
			Creator.Tween(sf, getDur(0.35), {
				CanvasPosition = Vector2.new(0, targetCanvasY),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			task.delay(getDur(0.38), function()
				if target.Highlight then
					target:Highlight()
				end
				if sf and sf.Parent then
					sf.ScrollingEnabled = true
				end
			end)

			return Tab
		end

		local ElementsModule = require("../../elements/Init")
		ElementsModule.Load(
			Tab,
			Tab.UIElements.ContainerFrame,
			ElementsModule.Elements,
			Window,
			ArkxiUI,
			nil,
			ElementsModule,
			UIScale,
			Tab
		)

		function Tab:LockAll()
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Lock then
					element:Lock()
				end
			end
		end
		function Tab:UnlockAll()
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Unlock then
					element:Unlock()
				end
			end
		end
		function Tab:GetLocked()
			local LockedElements = {}
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == true then
					table.insert(LockedElements, element)
				end
			end
			return LockedElements
		end
		function Tab:GetUnlocked()
			local UnlockedElements = {}
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == false then
					table.insert(UnlockedElements, element)
				end
			end
			return UnlockedElements
		end

		function Tab:Select()
			return TabModule:SelectTab(Tab.Index)
		end

		task.spawn(function()
			local EmptyPageIcon
			if Tab.CustomEmptyPage.Icon then
				EmptyPageIcon = Creator.Image(Tab.CustomEmptyPage.Icon, Tab.CustomEmptyPage.Icon, 0, Window.Folder or "Temp", "EmptyPage", true)
				EmptyPageIcon.Size = UDim2.fromOffset(Tab.CustomEmptyPage.IconSize or 48, Tab.CustomEmptyPage.IconSize or 48)
			end

			local liveScale = getLiveScale(Window, UIScale)
			local topbarH = Window.Topbar and Window.Topbar.Height or 52
			if Window.UIElements and Window.UIElements.Main and Window.UIElements.Main:FindFirstChild("Main") then
				local tb = Window.UIElements.Main.Main:FindFirstChild("Topbar")
				if tb and tb.AbsoluteSize.Y > 0 then
					topbarH = tb.AbsoluteSize.Y / liveScale
				end
			end

			local Empty = New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -topbarH),
				Parent = Tab.UIElements.ContainerFrame,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = "LayoutOrder",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Center",
					FillDirection = "Vertical",
				}),
				EmptyPageIcon,
				Tab.CustomEmptyPage.Title and New("TextLabel", {
					AutomaticSize = "XY",
					Text = Tab.CustomEmptyPage.Title,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 16,
					TextTransparency = 0.45,
					BackgroundTransparency = 1,
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				}) or nil,
				Tab.CustomEmptyPage.Desc and New("TextLabel", {
					AutomaticSize = "XY",
					Text = Tab.CustomEmptyPage.Desc,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 13,
					TextTransparency = 0.6,
					BackgroundTransparency = 1,
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
				}) or nil,
			})

			local CreationConn
			CreationConn = Creator.AddSignal(Tab.UIElements.ContainerFrame.ChildAdded, function()
				Empty.Visible = false
				if CreationConn then
					CreationConn:Disconnect()
					CreationConn = nil
				end
			end)
		end)

		local function syncEdgeScrims()
			local canvas = Tab.UIElements.ContainerFrameCanvas
			local scroller = Tab.UIElements.ContainerFrame
			if not canvas or not scroller then return end
			local topScrim = canvas:FindFirstChild("TopEdgeScrim")
			local botScrim = canvas:FindFirstChild("BottomEdgeScrim")
			local yPos = (scroller.CanvasPosition and scroller.CanvasPosition.Y) or 0
			local maxY = math.max(0, (scroller.AbsoluteCanvasSize and scroller.AbsoluteCanvasSize.Y or 0) - (scroller.AbsoluteSize and scroller.AbsoluteSize.Y or 0))
			if topScrim then topScrim.BackgroundTransparency = yPos > 4 and 0.14 or 1 end
			if botScrim then botScrim.BackgroundTransparency = (maxY > 4 and yPos < maxY - 4) and 0.20 or 1 end
		end
		Creator.AddSignal(Tab.UIElements.ContainerFrame:GetPropertyChangedSignal("CanvasPosition"), syncEdgeScrims)

		if not TabModule.SelectedTab and not Tab.Locked then
			TabModule:SelectTab(TabIndex)
		end

		return Tab
	end

	function TabModule:OnChange(func)
		TabModule.OnChangeFunc = func
	end

	function TabModule:SelectTab(TabIndex)
		local targetTab = TabModule.Tabs[TabIndex]
		if not targetTab or targetTab.Locked then
			return
		end
		local prevIdx = TabModule.SelectedTab

		local dur = getDur(0.18)
		local isInstant = (dur <= 0) or Motion.IsReduced() or (prevIdx == nil)
		for _, TabObject in next, TabModule.Tabs do
			if not TabObject.Locked then
				local isTarget = (TabObject == targetTab)
				Tween(TabObject.UIElements.Main, dur, {
					ImageTransparency = isTarget and (Creator.GetThemeProperty("TabBackgroundActiveTransparency", Creator.Theme) or 0) or 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				if TabObject.Border then
					Creator.SetThemeTag(TabObject.UIElements.Main.Outline, {
						ImageTransparency = isTarget and "TabBorderTransparencyActive" or "TabBorderTransparency",
					}, dur)
				end
				Creator.SetThemeTag(TabObject.UIElements.Main.Frame.TextLabel, {
					TextTransparency = isTarget and "TabTextTransparencyActive" or "TabTextTransparency",
				}, dur)
				if TabObject.UIElements.Icon and not TabObject.IconColor then
					local iconImg = TabObject.UIElements.Icon:FindFirstChild("ImageLabel")
					if iconImg then
						Creator.SetThemeTag(iconImg, {
							ImageTransparency = isTarget and "TabIconTransparencyActive" or "TabIconTransparency",
						}, dur)
					end
				end
				TabObject.Selected = isTarget
			end
		end

		if TabModule.TabHighlight and targetTab.UIElements.Main then
			local bar = TabModule.TabHighlight
			local mainPos = targetTab.UIElements.Main.AbsolutePosition
			if mainPos then
				local parentPos = bar.Parent and bar.Parent.AbsolutePosition
				local targetY = mainPos.Y - (parentPos and parentPos.Y or 0)
				local curX = bar.Position and bar.Position.X
				local nextPos = UDim2.new(curX and curX.Scale or 0, curX and curX.Offset or 0, 0, targetY)
				if isInstant then
					bar.Position = nextPos
					bar.Visible = true
				else
					bar.Visible = true
					Motion.Spring(bar, "Position", nextPos, "Tab")
				end
			end
		end

		TabFactory.AnimateSwitch(TabModule, TabIndex, TabModule.Containers[TabIndex], {
			prevIdx = prevIdx,
			instant = isInstant,
			reducedMotion = (dur <= 0),
			onBeforeShow = function(activeContainer)
				local topScrim = activeContainer:FindFirstChild("TopEdgeScrim")
				local botScrim = activeContainer:FindFirstChild("BottomEdgeScrim")
				local scroller = targetTab.UIElements and targetTab.UIElements.ContainerFrame
				if scroller and (topScrim or botScrim) then
					local yPos = (scroller.CanvasPosition and scroller.CanvasPosition.Y) or 0
					if topScrim then topScrim.BackgroundTransparency = yPos > 4 and 0.14 or 1 end
					local maxY = math.max(0, (scroller.AbsoluteCanvasSize and scroller.AbsoluteCanvasSize.Y or 0) - (scroller.AbsoluteSize and scroller.AbsoluteSize.Y or 0))
					if botScrim then botScrim.BackgroundTransparency = (maxY > 4 and yPos < maxY - 4) and 0.20 or 1 end
				end
			end,
		})

		if TabModule.OnChangeFunc then
			TabModule.OnChangeFunc(TabIndex)
		end
	end

	return TabModule
end

function TabFactory.Init(WindowTable, ArkxiUITable, ToolTipParent, TabHighlight)
	return createTabController(WindowTable, ArkxiUITable, ToolTipParent, TabHighlight)
end

-- Safe fallback proxy if called directly outside Init
function TabFactory.New(Config, UIScale)
	local win = Config and Config.Window
	if win and win.TabModule and win.TabModule.New then
		return win.TabModule.New(Config, UIScale)
	end
	return createTabController(win or { UIPadding = 12, Gap = 5, NewElements = true, Topbar = { Height = 52 }, UIElements = {} }, nil, nil, nil).New(Config, UIScale)
end

return TabFactory
