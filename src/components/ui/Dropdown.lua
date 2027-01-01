local DropdownMenu = {}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local CreateInput = require("./Input").New

local Creator = require("../../modules/Creator")
local Motion = require("../../modules/Motion")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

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

local function GetScreenY(inputPosY, gui)
	if gui and gui.IgnoreGuiInset then
		return inputPosY + GetGuiInsetTop()
	end
	return inputPosY
end

function DropdownMenu.New(Config, Dropdown, Element, Type)
	local DropdownModule = {}
	local destroyed = false
	local openSeq = 0
	local openedAt = 0

	if not Dropdown.Callback then
		Type = "Menu"
	end

	local function GetUIScale()
		local s = (Config.Window and Config.Window.GetUIScale and Config.Window:GetUIScale())
			or (Config.ArkxiUI and Config.ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local MenuCorner = Element.MenuCorner or 12
	local MenuPadding = Element.MenuPadding or 6
	local TabPadding = Element.TabPadding or 10
	local SearchBarHeight = math.max(Element.SearchBarHeight or 44, 44)
	local RowHeight = 36
	local ItemGap = math.max(math.floor(MenuPadding / 1.5), 3)

	local function SyncDropdownScale()
		local scale = GetUIScale()
		if Config.ArkxiUI and Config.ArkxiUI.DropdownScaleObj then
			Config.ArkxiUI.DropdownScaleObj.Scale = scale
		end
		return scale
	end

	Dropdown.UIElements.UIListLayout = New("UIListLayout", {
		Padding = UDim.new(0, ItemGap),
		FillDirection = "Vertical",
		HorizontalAlignment = "Center",
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local ScrollingFrame = New("ScrollingFrame", {
		Name = "ScrollingFrame",
		Size = UDim2.new(1, 0, 1, 0),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
		ScrollingDirection = "Y",
		ScrollingEnabled = true,
		AutomaticCanvasSize = "Y",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ScrollBarImageTransparency = 0.55,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 13,
	}, {
		Dropdown.UIElements.UIListLayout,
	})

	local ListFrame = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, Dropdown.SearchBarEnabled and (-MenuPadding - SearchBarHeight) or 0),
		ClipsDescendants = true,
		LayoutOrder = 999,
		Name = "Frame",
		ZIndex = 12,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, math.max(MenuCorner - MenuPadding, 4)),
		}),
		ScrollingFrame,
	})

	local MenuContent = New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, MenuPadding),
			PaddingLeft = UDim.new(0, MenuPadding),
			PaddingRight = UDim.new(0, MenuPadding),
			PaddingBottom = UDim.new(0, MenuPadding),
		}),
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, MenuPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		ListFrame,
	})

	-- Keep Outline OUTSIDE MenuContent's UIListLayout so it never pushes rows off-screen
	local MenuOutline = Creator.NewRoundFrame(MenuCorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageColor3 = GetThemeColor("Outline", "#36363D"),
		ImageTransparency = 0.08,
		Name = "Outline",
		ZIndex = 15,
	})

	local MenuScale = New("UIScale", {
		Scale = 1,
	})

	Dropdown.UIElements.Menu = Creator.NewRoundFrame(MenuCorner, "Squircle", {
		ThemeTag = {
			ImageColor3 = "DropdownBackground",
		},
		ImageColor3 = GetThemeColor("DropdownBackground", "#141417"),
		ImageTransparency = 0,
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		ClipsDescendants = true,
		Active = true,
		ZIndex = 11,
	}, {
		MenuScale,
		MenuContent,
		MenuOutline,
	})

	Dropdown.UIElements.MenuCanvas = New("Frame", {
		Size = UDim2.new(0, math.max((Dropdown.MenuWidth or 180) + 28, 196), 0, 180),
		BackgroundTransparency = 1,
		Position = UDim2.new(-10, 0, -10, 0),
		Visible = false,
		Active = false,
		ZIndex = 10,
		Parent = Config.ArkxiUI.DropdownGui,
		AnchorPoint = Vector2.new(1, 0),
	}, {
		Dropdown.UIElements.Menu,
		New("UISizeConstraint", {
			MinSize = Vector2.new(176, 44),
			MaxSize = Vector2.new(320, 280),
		}),
	})

	local function EstimateContentHeight()
		local visibleCount = 0
		local dividerCount = 0
		for _, tab in next, Dropdown.Tabs do
			if tab and tab.UIElements and tab.UIElements.TabItem and tab.UIElements.TabItem.Visible then
				visibleCount = visibleCount + 1
			end
		end
		if visibleCount == 0 and Dropdown.Values then
			for _, v in next, Dropdown.Values do
				if typeof(v) == "table" and v.Type == "Divider" then
					dividerCount = dividerCount + 1
				else
					visibleCount = visibleCount + 1
				end
			end
		end
		local totalItems = visibleCount + dividerCount
		local est = (visibleCount * RowHeight) + (dividerCount * 7) + (math.max(totalItems - 1, 0) * ItemGap)
		return math.max(est, RowHeight)
	end

	local function RecalculateCanvasSize()
		if destroyed or not Dropdown.UIElements.Menu then
			return
		end
		local scale = GetUIScale()
		local rawY = Dropdown.UIElements.UIListLayout.AbsoluteContentSize.Y / scale
		local contentY = math.max(rawY, EstimateContentHeight())
		ScrollingFrame.CanvasSize = UDim2.fromOffset(0, contentY)
	end

	local function RecalculateListSize()
		if destroyed or not Dropdown.UIElements.MenuCanvas or not Config.ArkxiUI.DropdownGui then
			return
		end
		local scale = SyncDropdownScale()
		local cam = workspace.CurrentCamera
		local rawVpY = (cam and cam.ViewportSize.Y > 0 and cam.ViewportSize.Y)
			or (Config.ArkxiUI.DropdownGui.AbsoluteSize.Y > 0 and Config.ArkxiUI.DropdownGui.AbsoluteSize.Y)
			or 720
		local vpY = rawVpY / scale
		local topInset = GetGuiInsetTop() / scale
		local maxHeight = math.min(220, math.max(vpY - topInset - 28, 108))
		local rawY = Dropdown.UIElements.UIListLayout.AbsoluteContentSize.Y / scale
		local contentY = math.max(rawY, EstimateContentHeight())
		local searchBarOffset = Dropdown.SearchBarEnabled and (SearchBarHeight + (MenuPadding * 3)) or (MenuPadding * 2)
		local totalY = math.min(contentY + searchBarOffset, maxHeight)
		local width = Dropdown.UIElements.MenuCanvas.Size.X.Offset
		if width <= 0 then
			width = math.max((Dropdown.MenuWidth or 180) + 20, 176)
		end
		Dropdown.UIElements.MenuCanvas.Size = UDim2.fromOffset(width, math.max(totalY, RowHeight + MenuPadding * 2))
	end

	local function UpdatePosition()
		if destroyed or not Dropdown.UIElements.MenuCanvas then
			return
		end
		local button = Dropdown.UIElements.Dropdown or (Dropdown.DropdownFrame and Dropdown.DropdownFrame.UIElements.Main)
		local menu = Dropdown.UIElements.MenuCanvas
		local dropdownGui = Config.ArkxiUI.DropdownGui
		if not button or not dropdownGui then
			return
		end

		local scale = SyncDropdownScale()
		local cam = workspace.CurrentCamera
		local vpX = ((cam and cam.ViewportSize.X > 0 and cam.ViewportSize.X) or dropdownGui.AbsoluteSize.X or 1280) / scale
		local vpY = ((cam and cam.ViewportSize.Y > 0 and cam.ViewportSize.Y) or dropdownGui.AbsoluteSize.Y or 720) / scale
		local insetTop = GetGuiInsetTop() / scale
		local margin = 12

		local guiOriginRaw = dropdownGui.AbsolutePosition or Vector2.new(0, 0)
		local btnPosRaw = button.AbsolutePosition
		local btnSizeRaw = button.AbsoluteSize
		local guiOrigin = { X = guiOriginRaw.X / scale, Y = guiOriginRaw.Y / scale }
		local btnPos = { X = btnPosRaw.X / scale, Y = btnPosRaw.Y / scale }
		local btnSize = { X = btnSizeRaw.X / scale, Y = btnSizeRaw.Y / scale }
		local menuW = menu.Size.X.Offset > 0 and menu.Size.X.Offset or (menu.AbsoluteSize.X / scale)
		local menuH = menu.Size.Y.Offset > 0 and menu.Size.Y.Offset or (menu.AbsoluteSize.Y / scale)

		local targetX = (btnPos.X + btnSize.X) - guiOrigin.X
		local minX = menuW + margin
		local maxX = math.max(vpX - margin, minX)
		targetX = math.clamp(targetX, minX, maxX)

		local belowY = (btnPos.Y + btnSize.Y + MenuPadding) - guiOrigin.Y
		local spaceBelow = vpY - margin - (btnPos.Y + btnSize.Y + MenuPadding)
		local spaceAbove = (btnPos.Y - MenuPadding) - (insetTop + margin)

		local targetY
		if spaceBelow >= menuH or spaceBelow >= spaceAbove then
			targetY = belowY
		else
			targetY = (btnPos.Y - MenuPadding - menuH) - guiOrigin.Y
		end
		local minY = (dropdownGui.IgnoreGuiInset and insetTop or 0) + margin
		local maxY = math.max((vpY - margin - menuH) - guiOrigin.Y, minY)
		targetY = math.clamp(targetY, minY, maxY)

		menu.Position = UDim2.new(0, targetX, 0, targetY)
	end

	local SearchLabel

	function DropdownModule:Display()
		local Values = Dropdown.Values or {}
		local Str = ""

		if Dropdown.Multi then
			local selected = {}
			if typeof(Dropdown.Value) == "table" then
				for _, item in ipairs(Dropdown.Value) do
					local title = typeof(item) == "table" and item.Title or item
					if title ~= nil then
						selected[title] = true
					end
				end
			end

			for _, value in ipairs(Values) do
				local title = typeof(value) == "table" and value.Title or value
				if title ~= nil and selected[title] then
					Str = Str .. tostring(title) .. ", "
				end
			end

			if #Str > 0 then
				Str = Str:sub(1, #Str - 2)
			end
		else
			if typeof(Dropdown.Value) == "table" then
				Str = tostring(Dropdown.Value.Title or Dropdown.Value[1] or "")
			elseif Dropdown.Value ~= nil then
				Str = tostring(Dropdown.Value)
			end
		end

		if Dropdown.UIElements.Dropdown then
			Dropdown.UIElements.Dropdown.Frame.Frame.TextLabel.Text = (Str == "" and "--" or Str)
		end
	end

	local function Callback(customCallback)
		DropdownModule:Display()
		if Dropdown.Locked then
			return
		end

		if Dropdown.Callback then
			task.spawn(function()
				if destroyed or Dropdown.Locked then
					return
				end
				Creator.SafeCallback(Dropdown.Callback, Dropdown.Value)
			end)
		elseif customCallback then
			task.spawn(function()
				if destroyed or Dropdown.Locked then
					return
				end
				Creator.SafeCallback(customCallback)
			end)
		end
	end

	local function SetRowSelectedVisual(tab, selected, locked, instant)
		if not tab or not tab.UIElements or not tab.UIElements.TabItem then
			return
		end
		local item = tab.UIElements.TabItem
		local titleLabel = item.Frame.Title.TextLabel
		local iconFrame = tab.UIElements.TabIcon
		local iconImg = iconFrame and iconFrame:FindFirstChild("ImageLabel")
		local highlight = item:FindFirstChild("Highlight")

		local targetBgTrans = (selected and not locked) and 0 or 1
		local targetHighlightTrans = (selected and not locked) and 0.15 or 1
		local targetTextTrans = locked and 0.55 or (selected and 0 or 0.12)
		local targetIconTrans = locked and 0.55 or (selected and 0 or 0.18)

		if instant then
			item.ImageTransparency = targetBgTrans
			if highlight then
				highlight.ImageTransparency = targetHighlightTrans
			end
			titleLabel.TextTransparency = targetTextTrans
			if iconImg then
				iconImg.ImageTransparency = targetIconTrans
			end
		else
			Tween(item, 0.08, { ImageTransparency = targetBgTrans }):Play()
			if highlight then
				Tween(highlight, 0.08, { ImageTransparency = targetHighlightTrans }):Play()
			end
			Tween(titleLabel, 0.08, { TextTransparency = targetTextTrans }):Play()
			if iconImg then
				Tween(iconImg, 0.08, { ImageTransparency = targetIconTrans }):Play()
			end
		end
	end

	function DropdownModule:LockValues(lockedItems)
		if not lockedItems then
			return
		end

		for _, tab in next, Dropdown.Tabs do
			if tab and tab.UIElements and tab.UIElements.TabItem then
				local itemName = tab.Name
				local isLocked = false

				for _, lockedItem in next, lockedItems do
					if itemName == lockedItem then
						isLocked = true
						break
					end
				end

				tab.Locked = isLocked
				tab.UIElements.TabItem.Active = not isLocked
				SetRowSelectedVisual(tab, tab.Selected, isLocked, false)
			end
		end
	end

	function DropdownModule:Refresh(Values, skipCallback)
		if destroyed or (Config.Window and Config.Window.Destroyed) then
			return
		end

		Values = Values or {}
		Dropdown.Values = Values

		for _, child in next, ScrollingFrame:GetChildren() do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		Dropdown.Tabs = {}

		if Dropdown.SearchBarEnabled and not SearchLabel then
			SearchLabel = CreateInput("Search...", "magnifer-linear", MenuContent, nil, function(val)
				local needle = string.lower(tostring(val or ""))
				for _, tab in next, Dropdown.Tabs do
					local hit = needle == "" or string.find(string.lower(tostring(tab.Name)), needle, 1, true) ~= nil
					tab.UIElements.TabItem.Visible = hit
				end
				RecalculateListSize()
				RecalculateCanvasSize()
				UpdatePosition()
			end, true)
			SearchLabel.Size = UDim2.new(1, 0, 0, SearchBarHeight)
			SearchLabel.LayoutOrder = 1
			SearchLabel.ZIndex = 13
			SearchLabel.Name = "SearchBar"
		end

		for Index, Tab in next, Values do
			if typeof(Tab) ~= "table" or Tab.Type ~= "Divider" then
				local TabMain = {
					Name = typeof(Tab) == "table" and Tab.Title or Tab,
					Desc = typeof(Tab) == "table" and Tab.Desc or nil,
					Icon = typeof(Tab) == "table" and Tab.Icon or nil,
					IconSize = typeof(Tab) == "table" and Tab.IconSize or nil,
					Original = Tab,
					Selected = false,
					Locked = typeof(Tab) == "table" and Tab.Locked or false,
					UIElements = {},
				}
				local TabIcon
				if TabMain.Icon then
					TabIcon = Creator.Image(TabMain.Icon, TabMain.Icon, 0, Config.Window.Folder, "Dropdown", true)
					local iconSz = TabMain.IconSize or Element.TabIcon or 18
					TabIcon.Size = UDim2.new(0, iconSz, 0, iconSz)
					TabIcon.ZIndex = 14
					if TabIcon:FindFirstChild("ImageLabel") then
						TabIcon.ImageLabel.ImageTransparency = Type == "Dropdown" and 0.18 or 0
						TabIcon.ImageLabel.ZIndex = 14
					end
					TabMain.UIElements.TabIcon = TabIcon
				end

				local itemCorner = math.max(MenuCorner - MenuPadding, 6)
				TabMain.UIElements.TabItem = Creator.NewRoundFrame(
					itemCorner,
					"Squircle",
					{
						Size = UDim2.new(1, 0, 0, RowHeight),
						AutomaticSize = TabMain.Desc and "Y" or "None",
						ImageTransparency = 1,
						Parent = ScrollingFrame,
						LayoutOrder = Index,
						ThemeTag = {
							ImageColor3 = "DropdownTabBackground",
						},
						ImageColor3 = GetThemeColor("DropdownTabBackground", "#222226"),
						Active = not TabMain.Locked,
						ZIndex = 13,
					},
					{
						Creator.NewRoundFrame(itemCorner, "SquircleOutline", {
							Size = UDim2.new(1, 0, 1, 0),
							ThemeTag = {
								ImageColor3 = "Outline",
							},
							ImageColor3 = GetThemeColor("Outline", "#36363D"),
							ImageTransparency = 1,
							Name = "Highlight",
							ZIndex = 14,
						}),
						New("Frame", {
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundTransparency = 1,
							Name = "Frame",
							ZIndex = 14,
						}, {
							New("UIListLayout", {
								Padding = UDim.new(0, TabPadding),
								FillDirection = "Horizontal",
								VerticalAlignment = "Center",
							}),
							New("UIPadding", {
								PaddingTop = UDim.new(0, 6),
								PaddingLeft = UDim.new(0, TabPadding),
								PaddingRight = UDim.new(0, TabPadding),
								PaddingBottom = UDim.new(0, 6),
							}),
							TabIcon,
							New("Frame", {
								Size = UDim2.new(1, TabIcon and -(TabPadding + (TabMain.IconSize or Element.TabIcon or 18)) or 0, 0, 0),
								BackgroundTransparency = 1,
								AutomaticSize = "Y",
								Name = "Title",
								ZIndex = 14,
							}, {
								New("TextLabel", {
									Text = tostring(TabMain.Name),
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
									ThemeTag = {
										TextColor3 = "Text",
									},
									TextColor3 = GetThemeColor("Text", "#F5F5F7"),
									TextSize = 13.5,
									BackgroundTransparency = 1,
									TextTransparency = 0.12,
									LayoutOrder = 1,
									AutomaticSize = "Y",
									Size = UDim2.new(1, 0, 0, 0),
									ZIndex = 14,
								}),
								New("TextLabel", {
									Text = TabMain.Desc or "",
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
									ThemeTag = {
										TextColor3 = "Placeholder",
									},
									TextColor3 = GetThemeColor("Placeholder", "#8A8A93"),
									TextSize = 12,
									BackgroundTransparency = 1,
									TextTransparency = 0.15,
									LayoutOrder = 2,
									AutomaticSize = "Y",
									TextWrapped = true,
									Size = UDim2.new(1, 0, 0, 0),
									Visible = TabMain.Desc and true or false,
									Name = "Desc",
									ZIndex = 14,
								}),
								New("UIListLayout", {
									Padding = UDim.new(0, 2),
									FillDirection = "Vertical",
								}),
							}),
						}),
					},
					true
				)

				if Dropdown.Multi and typeof(Dropdown.Value) == "string" then
					for _, i in next, Dropdown.Values do
						if typeof(i) == "table" and i.Title == Dropdown.Value then
							Dropdown.Value = { i }
							break
						elseif i == Dropdown.Value then
							Dropdown.Value = { Dropdown.Value }
							break
						end
					end
				end

				if Dropdown.Multi then
					local found = false
					if typeof(Dropdown.Value) == "table" then
						for _, item in ipairs(Dropdown.Value) do
							local itemName = typeof(item) == "table" and item.Title or item
							if itemName == TabMain.Name then
								found = true
								break
							end
						end
					end
					TabMain.Selected = found
				else
					local currentValue = typeof(Dropdown.Value) == "table" and Dropdown.Value.Title or Dropdown.Value
					TabMain.Selected = currentValue == TabMain.Name
				end

				SetRowSelectedVisual(TabMain, TabMain.Selected, TabMain.Locked, true)
				Dropdown.Tabs[Index] = TabMain

				if Type == "Dropdown" then
					Creator.AddSignal(TabMain.UIElements.TabItem.MouseButton1Click, function()
						if Dropdown.Locked or TabMain.Locked then
							return
						end

						if Dropdown.Multi then
							if typeof(Dropdown.Value) ~= "table" then
								Dropdown.Value = {}
							end
							if not TabMain.Selected then
								TabMain.Selected = true
								table.insert(Dropdown.Value, TabMain.Original)
							else
								if not Dropdown.AllowNone and #Dropdown.Value <= 1 then
									return
								end
								TabMain.Selected = false
								for i, v in next, Dropdown.Value do
									if (typeof(v) == "table" and v.Title == TabMain.Name) or (v == TabMain.Name) then
										table.remove(Dropdown.Value, i)
										break
									end
								end
							end
							SetRowSelectedVisual(TabMain, TabMain.Selected, false, false)
						else
							for _, otherTab in next, Dropdown.Tabs do
								otherTab.Selected = false
								SetRowSelectedVisual(otherTab, false, otherTab.Locked, false)
							end
							TabMain.Selected = true
							SetRowSelectedVisual(TabMain, true, false, false)
							Dropdown.Value = TabMain.Original
						end
						Callback()
					end)
				elseif Type == "Menu" then
					if not TabMain.Locked then
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseEnter, function()
							SetRowSelectedVisual(TabMain, true, false, false)
						end)
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseLeave, function()
							SetRowSelectedVisual(TabMain, false, false, false)
						end)
					end
					Creator.AddSignal(TabMain.UIElements.TabItem.MouseButton1Click, function()
						if Dropdown.Locked or TabMain.Locked then
							return
						end
						Callback(Tab.Callback or function() end)
					end)
				end
			else
				require("../../elements/Divider"):New({ Parent = ScrollingFrame })
			end
		end

		local menuWidth = math.max((Dropdown.MenuWidth or 180) + 28, 196)
		Dropdown.UIElements.MenuCanvas.Size = UDim2.new(0, menuWidth, 0, Dropdown.UIElements.MenuCanvas.Size.Y.Offset)
		RecalculateCanvasSize()
		RecalculateListSize()

		if skipCallback then
			DropdownModule:Display()
		else
			Callback()
		end
	end

	DropdownModule:Refresh(Dropdown.Values, true)

	function DropdownModule:Select(Items)
		if Items ~= nil then
			Dropdown.Value = Items
		else
			Dropdown.Value = Dropdown.Multi and {} or nil
		end
		DropdownModule:Refresh(Dropdown.Values)
	end

	RecalculateListSize()
	RecalculateCanvasSize()

	local function SetChevronRotation(deg)
		local trig = Dropdown.UIElements.Dropdown
		if not trig then
			return
		end
		local chev = trig:FindFirstChild("Chevron", true) or trig:FindFirstChild("Arrow", true)
		if chev and chev:IsA("GuiObject") then
			Motion.Spring(chev, "Rotation", deg, "Snappy")
		end
	end

	function DropdownModule:Open()
		if destroyed or Dropdown.Locked then
			return
		end
		openSeq = openSeq + 1
		local mySeq = openSeq
		openedAt = os.clock()
		Dropdown.Opened = true
		Dropdown.UIElements.Menu.ImageColor3 = GetThemeColor("DropdownBackground", "#141417")
		Dropdown.UIElements.Menu.Visible = true
		Dropdown.UIElements.MenuCanvas.Visible = true
		Dropdown.UIElements.MenuCanvas.Active = true
		RecalculateCanvasSize()
		RecalculateListSize()
		UpdatePosition()
		SetChevronRotation(180)

		if Motion.IsReduced() then
			MenuScale.Scale = 1
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 1, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 0
		else
			MenuScale.Scale = 0.93
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 1, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 0
			Motion.Spring(MenuScale, "Scale", 1, "Pop")
		end

		task.delay(0.14, function()
			if destroyed or openSeq ~= mySeq or Dropdown.Locked then
				return
			end
			RecalculateCanvasSize()
			RecalculateListSize()
			UpdatePosition()
		end)
	end

	function DropdownModule:Close()
		if destroyed then
			return
		end
		openSeq = openSeq + 1
		local mySeq = openSeq
		Dropdown.Opened = false
		SetChevronRotation(0)

		if Motion.IsReduced() then
			MenuScale.Scale = 1
			Dropdown.UIElements.Menu.ImageTransparency = 1
			Dropdown.UIElements.Menu.Visible = false
			Dropdown.UIElements.MenuCanvas.Visible = false
			Dropdown.UIElements.MenuCanvas.Active = false
			return
		end

		Motion.Spring(MenuScale, "Scale", 0.93, { response = 0.16, damping = 0.95 })
		Tween(Dropdown.UIElements.Menu, 0.14, {
			ImageTransparency = 1,
		}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out):Play()

		task.delay(0.15, function()
			if destroyed or openSeq ~= mySeq then
				return
			end
			if Dropdown.UIElements.Menu then
				Dropdown.UIElements.Menu.Visible = false
			end
			if Dropdown.UIElements.MenuCanvas then
				Dropdown.UIElements.MenuCanvas.Visible = false
				Dropdown.UIElements.MenuCanvas.Active = false
			end
		end)
	end

	local triggerButton = Dropdown.UIElements.Dropdown or Dropdown.DropdownFrame.UIElements.Main

	Creator.AddSignal(triggerButton.MouseButton1Click, function()
		if Dropdown.Opened then
			DropdownModule:Close()
		else
			DropdownModule:Open()
		end
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(Input)
		if destroyed or not Dropdown.Opened then
			return
		end
		if os.clock() - openedAt < 0.12 then
			return
		end
		if
			Input.UserInputType ~= Enum.UserInputType.MouseButton1
			and Input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		local menuCanvas = Dropdown.UIElements.MenuCanvas
		local dropdownGui = Config.ArkxiUI.DropdownGui
		local buttonGui = Config.ArkxiUI.ScreenGui
		if not menuCanvas or not triggerButton then
			return
		end

		local px = Input.Position.X
		local rawPy = Input.Position.Y
		local menuPy = GetScreenY(rawPy, dropdownGui)
		local btnPy = GetScreenY(rawPy, buttonGui)

		local btnPos, btnSize = triggerButton.AbsolutePosition, triggerButton.AbsoluteSize
		local menuPos, menuSize = menuCanvas.AbsolutePosition, menuCanvas.AbsoluteSize

		local function hitRect(pos, sz, y1, y2)
			local inX = px >= pos.X and px <= pos.X + sz.X
			local inY = (y1 >= pos.Y and y1 <= pos.Y + sz.Y) or (y2 >= pos.Y and y2 <= pos.Y + sz.Y)
			return inX and inY
		end

		local isClickOnDropdown = hitRect(btnPos, btnSize, rawPy, btnPy)
		local isClickOnMenu = hitRect(menuPos, menuSize, rawPy, menuPy)

		if Config.Window.CanDropdown ~= false and not isClickOnDropdown and not isClickOnMenu then
			DropdownModule:Close()
		end
	end)

	Creator.AddSignal(triggerButton:GetPropertyChangedSignal("AbsolutePosition"), UpdatePosition)
	Creator.AddSignal(triggerButton.Destroying, function()
		destroyed = true
		openSeq = openSeq + 1
		if Dropdown.UIElements.MenuCanvas then
			Dropdown.UIElements.MenuCanvas:Destroy()
		end
	end)

	return DropdownModule
end

return DropdownMenu
