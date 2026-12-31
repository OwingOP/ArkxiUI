local DropdownMenu = {}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local CreateInput = require("./Input").New

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local TabBackgroundTransparency = 0.18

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

	local MenuCorner = Element.MenuCorner or 14
	local MenuPadding = Element.MenuPadding or 6
	local TabPadding = Element.TabPadding or 10
	local SearchBarHeight = math.max(Element.SearchBarHeight or 44, 44)
	local RowHeight = 44

	Dropdown.UIElements.UIListLayout = New("UIListLayout", {
		Padding = UDim.new(0, math.max(math.floor(MenuPadding / 1.5), 3)),
		FillDirection = "Vertical",
		HorizontalAlignment = "Center",
	})

	Dropdown.UIElements.Menu = Creator.NewRoundFrame(MenuCorner, "Squircle", {
		ThemeTag = {
			ImageColor3 = "DropdownBackground",
		},
		ImageTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
	}, {
		Creator.NewRoundFrame(MenuCorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.25,
			Name = "Outline",
			ZIndex = 2,
		}),
		New("UIPadding", {
			PaddingTop = UDim.new(0, MenuPadding),
			PaddingLeft = UDim.new(0, MenuPadding),
			PaddingRight = UDim.new(0, MenuPadding),
			PaddingBottom = UDim.new(0, MenuPadding),
		}),
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, MenuPadding),
		}),
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, Dropdown.SearchBarEnabled and (-MenuPadding - SearchBarHeight) or 0),
			ClipsDescendants = true,
			LayoutOrder = 999,
			Name = "Frame",
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, math.max(MenuCorner - MenuPadding, 4)),
			}),
			New("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, 0),
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
				ScrollingDirection = "Y",
				AutomaticCanvasSize = "Y",
				CanvasSize = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				ScrollBarImageTransparency = 0.65,
			}, {
				Dropdown.UIElements.UIListLayout,
			}),
		}),
	})

	Dropdown.UIElements.MenuCanvas = New("Frame", {
		Size = UDim2.new(0, math.max(Dropdown.MenuWidth or 180, 180), 0, 200),
		BackgroundTransparency = 1,
		Position = UDim2.new(-10, 0, -10, 0),
		Visible = false,
		Active = false,
		Parent = Config.ArkxiUI.DropdownGui,
		AnchorPoint = Vector2.new(1, 0),
	}, {
		Dropdown.UIElements.Menu,
		New("UISizeConstraint", {
			MinSize = Vector2.new(176, 0),
			MaxSize = Vector2.new(320, 400),
		}),
	})

	local function RecalculateCanvasSize()
		if destroyed or not Dropdown.UIElements.Menu then
			return
		end
		local listLayout = Dropdown.UIElements.UIListLayout
		Dropdown.UIElements.Menu.Frame.ScrollingFrame.CanvasSize =
			UDim2.fromOffset(0, listLayout.AbsoluteContentSize.Y / GetUIScale())
	end

	local function RecalculateListSize()
		if destroyed or not Dropdown.UIElements.MenuCanvas or not Config.ArkxiUI.DropdownGui then
			return
		end
		local scale = GetUIScale()
		local guiHeight = Config.ArkxiUI.DropdownGui.AbsoluteSize.Y
		local topInset = GetGuiInsetTop()
		local maxHeight = math.max(guiHeight - topInset - 16, 120)
		local contentY = Dropdown.UIElements.UIListLayout.AbsoluteContentSize.Y / scale
		local searchBarOffset = Dropdown.SearchBarEnabled and (SearchBarHeight + (MenuPadding * 3)) or (MenuPadding * 2)
		local totalY = contentY + searchBarOffset
		local width = Dropdown.UIElements.MenuCanvas.Size.X.Offset
		if width <= 0 then
			width = math.max((Dropdown.MenuWidth or 180) + 28, 176)
		end
		Dropdown.UIElements.MenuCanvas.Size = UDim2.fromOffset(width, math.min(totalY, maxHeight))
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

		local cam = workspace.CurrentCamera
		local vpX = (cam and cam.ViewportSize.X) or dropdownGui.AbsoluteSize.X or 1280
		local vpY = (cam and cam.ViewportSize.Y) or dropdownGui.AbsoluteSize.Y or 720
		local insetTop = GetGuiInsetTop()
		local margin = 8

		local guiOrigin = dropdownGui.AbsolutePosition or Vector2.new(0, 0)
		local btnPos = button.AbsolutePosition
		local btnSize = button.AbsoluteSize
		local menuW = menu.AbsoluteSize.X > 0 and menu.AbsoluteSize.X or menu.Size.X.Offset
		local menuH = menu.AbsoluteSize.Y > 0 and menu.AbsoluteSize.Y or menu.Size.Y.Offset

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

				if isLocked then
					Tween(tab.UIElements.TabItem, 0.1, { ImageTransparency = 1 }):Play()
					Tween(tab.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0.6 }):Play()
					if tab.UIElements.TabIcon and tab.UIElements.TabIcon:FindFirstChild("ImageLabel") then
						Tween(tab.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0.6 }):Play()
					end

					tab.UIElements.TabItem.Active = false
					tab.Locked = true
				else
					if tab.Selected then
						Tween(tab.UIElements.TabItem, 0.1, { ImageTransparency = TabBackgroundTransparency }):Play()
						Tween(tab.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0 }):Play()
						if tab.UIElements.TabIcon and tab.UIElements.TabIcon:FindFirstChild("ImageLabel") then
							Tween(tab.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0 }):Play()
						end
					else
						Tween(tab.UIElements.TabItem, 0.1, { ImageTransparency = 1 }):Play()
						Tween(
							tab.UIElements.TabItem.Frame.Title.TextLabel,
							0.1,
							{ TextTransparency = Type == "Dropdown" and 0.35 or 0.05 }
						):Play()
						if tab.UIElements.TabIcon and tab.UIElements.TabIcon:FindFirstChild("ImageLabel") then
							Tween(
								tab.UIElements.TabIcon.ImageLabel,
								0.1,
								{ ImageTransparency = Type == "Dropdown" and 0.25 or 0 }
							):Play()
						end
					end

					tab.UIElements.TabItem.Active = true
					tab.Locked = false
				end
			end
		end
	end

	function DropdownModule:Refresh(Values, skipCallback)
		if destroyed or (Config.Window and Config.Window.Destroyed) then
			return
		end

		Values = Values or {}
		Dropdown.Values = Values

		for _, child in next, Dropdown.UIElements.Menu.Frame.ScrollingFrame:GetChildren() do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		Dropdown.Tabs = {}

		if Dropdown.SearchBarEnabled and not SearchLabel then
			SearchLabel = CreateInput("Search...", "search", Dropdown.UIElements.Menu, nil, function(val)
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
			SearchLabel.Position = UDim2.new(0, 0, 0, 0)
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
					if TabIcon:FindFirstChild("ImageLabel") then
						TabIcon.ImageLabel.ImageTransparency = Type == "Dropdown" and 0.25 or 0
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
						Parent = Dropdown.UIElements.Menu.Frame.ScrollingFrame,
						ThemeTag = {
							ImageColor3 = "DropdownTabBackground",
						},
						Active = not TabMain.Locked,
					},
					{
						Creator.NewRoundFrame(itemCorner, "SquircleOutline", {
							Size = UDim2.new(1, 0, 1, 0),
							ThemeTag = {
								ImageColor3 = "Outline",
							},
							ImageTransparency = 1,
							Name = "Highlight",
						}),
						New("Frame", {
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundTransparency = 1,
						}, {
							New("UIListLayout", {
								Padding = UDim.new(0, TabPadding),
								FillDirection = "Horizontal",
								VerticalAlignment = "Center",
							}),
							New("UIPadding", {
								PaddingTop = UDim.new(0, math.max(TabPadding - 2, 6)),
								PaddingLeft = UDim.new(0, TabPadding),
								PaddingRight = UDim.new(0, TabPadding),
								PaddingBottom = UDim.new(0, math.max(TabPadding - 2, 6)),
							}),
							New("UICorner", {
								CornerRadius = UDim.new(0, itemCorner),
							}),
							TabIcon,
							New("Frame", {
								Size = UDim2.new(1, TabIcon and -(TabPadding + (TabMain.IconSize or Element.TabIcon or 18)) or 0, 0, 0),
								BackgroundTransparency = 1,
								AutomaticSize = "Y",
								Name = "Title",
							}, {
								New("TextLabel", {
									Text = tostring(TabMain.Name),
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
									ThemeTag = {
										TextColor3 = "Text",
									},
									TextSize = 13.5,
									BackgroundTransparency = 1,
									TextTransparency = Type == "Dropdown" and 0.35 or 0.05,
									LayoutOrder = 999,
									AutomaticSize = "Y",
									Size = UDim2.new(1, 0, 0, 0),
								}),
								New("TextLabel", {
									Text = TabMain.Desc or "",
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
									ThemeTag = {
										TextColor3 = "Placeholder",
									},
									TextSize = 12,
									BackgroundTransparency = 1,
									TextTransparency = Type == "Dropdown" and 0.2 or 0.15,
									LayoutOrder = 999,
									AutomaticSize = "Y",
									TextWrapped = true,
									Size = UDim2.new(1, 0, 0, 0),
									Visible = TabMain.Desc and true or false,
									Name = "Desc",
								}),
								New("UIListLayout", {
									Padding = UDim.new(0, math.max(math.floor(TabPadding / 3), 2)),
									FillDirection = "Vertical",
								}),
							}),
						}),
					},
					true
				)

				if TabMain.Locked then
					TabMain.UIElements.TabItem.Frame.Title.TextLabel.TextTransparency = 0.6
					if TabMain.UIElements.TabIcon and TabMain.UIElements.TabIcon:FindFirstChild("ImageLabel") then
						TabMain.UIElements.TabIcon.ImageLabel.ImageTransparency = 0.6
					end
				end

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

				if TabMain.Selected and not TabMain.Locked then
					TabMain.UIElements.TabItem.ImageTransparency = TabBackgroundTransparency
					TabMain.UIElements.TabItem.Highlight.ImageTransparency = 0.55
					TabMain.UIElements.TabItem.Frame.Title.TextLabel.TextTransparency = 0
					if TabMain.UIElements.TabIcon and TabMain.UIElements.TabIcon:FindFirstChild("ImageLabel") then
						TabMain.UIElements.TabIcon.ImageLabel.ImageTransparency = 0
					end
				end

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
								Tween(TabMain.UIElements.TabItem, 0.1, { ImageTransparency = TabBackgroundTransparency }):Play()
								Tween(TabMain.UIElements.TabItem.Highlight, 0.1, { ImageTransparency = 0.55 }):Play()
								Tween(TabMain.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0 }):Play()
								if TabMain.UIElements.TabIcon and TabMain.UIElements.TabIcon:FindFirstChild("ImageLabel") then
									Tween(TabMain.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0 }):Play()
								end
								table.insert(Dropdown.Value, TabMain.Original)
							else
								if not Dropdown.AllowNone and #Dropdown.Value <= 1 then
									return
								end
								TabMain.Selected = false
								Tween(TabMain.UIElements.TabItem, 0.1, { ImageTransparency = 1 }):Play()
								Tween(TabMain.UIElements.TabItem.Highlight, 0.1, { ImageTransparency = 1 }):Play()
								Tween(TabMain.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0.35 }):Play()
								if TabMain.UIElements.TabIcon and TabMain.UIElements.TabIcon:FindFirstChild("ImageLabel") then
									Tween(TabMain.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0.25 }):Play()
								end

								for i, v in next, Dropdown.Value do
									if (typeof(v) == "table" and v.Title == TabMain.Name) or (v == TabMain.Name) then
										table.remove(Dropdown.Value, i)
										break
									end
								end
							end
						else
							for _, otherTab in next, Dropdown.Tabs do
								Tween(otherTab.UIElements.TabItem, 0.1, { ImageTransparency = 1 }):Play()
								Tween(otherTab.UIElements.TabItem.Highlight, 0.1, { ImageTransparency = 1 }):Play()
								Tween(otherTab.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0.35 }):Play()
								if otherTab.UIElements.TabIcon and otherTab.UIElements.TabIcon:FindFirstChild("ImageLabel") then
									Tween(otherTab.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0.25 }):Play()
								end
								otherTab.Selected = false
							end
							TabMain.Selected = true
							Tween(TabMain.UIElements.TabItem, 0.1, { ImageTransparency = TabBackgroundTransparency }):Play()
							Tween(TabMain.UIElements.TabItem.Highlight, 0.1, { ImageTransparency = 0.55 }):Play()
							Tween(TabMain.UIElements.TabItem.Frame.Title.TextLabel, 0.1, { TextTransparency = 0 }):Play()
							if TabMain.UIElements.TabIcon and TabMain.UIElements.TabIcon:FindFirstChild("ImageLabel") then
								Tween(TabMain.UIElements.TabIcon.ImageLabel, 0.1, { ImageTransparency = 0 }):Play()
							end
							Dropdown.Value = TabMain.Original
						end
						Callback()
					end)
				elseif Type == "Menu" then
					if not TabMain.Locked then
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseEnter, function()
							Tween(TabMain.UIElements.TabItem, 0.08, { ImageTransparency = TabBackgroundTransparency }):Play()
						end)
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseLeave, function()
							Tween(TabMain.UIElements.TabItem, 0.08, { ImageTransparency = 1 }):Play()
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
				require("../../elements/Divider"):New({ Parent = Dropdown.UIElements.Menu.Frame.ScrollingFrame })
			end
		end

		Dropdown.UIElements.MenuCanvas.Size = UDim2.new(
			0,
			(Dropdown.MenuWidth or 180) + 28,
			Dropdown.UIElements.MenuCanvas.Size.Y.Scale,
			Dropdown.UIElements.MenuCanvas.Size.Y.Offset
		)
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

	function DropdownModule:Open()
		if destroyed or Dropdown.Locked then
			return
		end
		openSeq = openSeq + 1
		local mySeq = openSeq
		Dropdown.Opened = true
		Dropdown.UIElements.Menu.Visible = true
		Dropdown.UIElements.MenuCanvas.Visible = true
		Dropdown.UIElements.MenuCanvas.Active = true
		RecalculateCanvasSize()
		RecalculateListSize()
		UpdatePosition()

		if Config.ArkxiUI and Config.ArkxiUI.ReducedMotion then
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 1, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 0.02
		else
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 0, 0)
			Tween(Dropdown.UIElements.Menu, 0.14, {
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0.02,
			}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out):Play()
		end

		task.delay(0.14, function()
			if destroyed or openSeq ~= mySeq or Dropdown.Locked then
				return
			end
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

		local dur = (Config.ArkxiUI and Config.ArkxiUI.ReducedMotion) and 0 or 0.18
		if dur == 0 then
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 0, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 1
			Dropdown.UIElements.Menu.Visible = false
			Dropdown.UIElements.MenuCanvas.Visible = false
			Dropdown.UIElements.MenuCanvas.Active = false
			return
		end

		Tween(Dropdown.UIElements.Menu, dur, {
			Size = UDim2.new(1, 0, 0, 0),
			ImageTransparency = 1,
		}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out):Play()

		task.delay(dur, function()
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
		local menuPy = GetScreenY(Input.Position.Y, dropdownGui)
		local btnPy = GetScreenY(Input.Position.Y, buttonGui)

		local btnPos, btnSize = triggerButton.AbsolutePosition, triggerButton.AbsoluteSize
		local menuPos, menuSize = menuCanvas.AbsolutePosition, menuCanvas.AbsoluteSize

		local isClickOnDropdown = px >= btnPos.X
			and px <= btnPos.X + btnSize.X
			and btnPy >= btnPos.Y
			and btnPy <= btnPos.Y + btnSize.Y

		local isClickOnMenu = px >= menuPos.X
			and px <= menuPos.X + menuSize.X
			and menuPy >= menuPos.Y
			and menuPy <= menuPos.Y + menuSize.Y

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
