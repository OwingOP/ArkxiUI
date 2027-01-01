-- ArkxiUI Top-Anchored Command Palette (Ctrl+K)
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local SearchBar = {
	Margin = 12,
	Padding = 10,
}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function SearchBar.new(TabModule, Parent, OnClose, Window)
	local SearchBarModule = {
		IconSize = 18,
		Padding = 12,
		Radius = 16,
		Width = 420,
		MaxHeight = 320,
		Closed = false,

		Icons = require("./Icons"),
	}

	local ArkxiUI = TabModule and TabModule.ArkxiUI
	local function getDur(base)
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return 0
		end
		return base
	end

	local function getPaletteDims()
		local parentW, parentH = 640, 440
		if Parent and Parent:IsA("GuiBase2d") and Parent.AbsoluteSize.X > 0 then
			local scale = (typeof(Creator.UIScale) == "number" and Creator.UIScale > 0) and Creator.UIScale or 1
			parentW = Parent.AbsoluteSize.X / scale
			parentH = Parent.AbsoluteSize.Y / scale
		end
		local w = math.clamp(parentW - 32, 240, SearchBarModule.Width)
		local maxH = math.clamp(parentH - 96, 120, SearchBarModule.MaxHeight)
		return w, maxH
	end

	local paletteWidth, paletteMaxH = getPaletteDims()
	local Conns = {}
	local function track(sig, fn)
		local c = Creator.AddSignal(sig, fn)
		table.insert(Conns, c)
		return c
	end
	local function cleanupConns()
		for i = #Conns, 1, -1 do
			local c = Conns[i]
			Conns[i] = nil
			if c then
				pcall(function()
					c:Disconnect()
				end)
			end
		end
	end

	local resultItems = {}
	local selectedIdx = 0

	local function updateSelectionVisual()
		for i, item in ipairs(resultItems) do
			if item.Main and item.Main.Parent then
				Tween(item.Main, getDur(0.08), {
					ImageTransparency = (i == selectedIdx) and 0.88 or 1,
				}):Play()
			end
		end
	end

	local Backdrop = New("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 99999990,
		Parent = Parent,
	})

	local TextBox = New("TextBox", {
		Text = "",
		PlaceholderText = "Search tabs, elements, or actions... (Esc to close)",
		ThemeTag = {
			PlaceholderColor3 = "Placeholder",
			TextColor3 = "Text",
		},
		Size = UDim2.new(1, -((SearchBarModule.IconSize * 2) + (SearchBarModule.Padding * 2) + 8), 0, 44),
		ClipsDescendants = true,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		TextXAlignment = "Left",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		TextSize = 15,
	})

	local CloseIconData = Creator.Icon("x")
	local CloseButton = New("ImageLabel", {
		Image = CloseIconData and CloseIconData[1] or "",
		ImageRectSize = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectSize,
		ImageRectOffset = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectPosition,
		BackgroundTransparency = 1,
		ThemeTag = {
			ImageColor3 = "Icon",
		},
		ImageTransparency = 0.25,
		Size = UDim2.new(0, SearchBarModule.IconSize, 0, SearchBarModule.IconSize),
	}, {
		New("TextButton", {
			Size = UDim2.new(0, 44, 0, 44),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = 999999999,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Text = "",
		}),
	})

	local ScrollingFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollingDirection = "Y",
		ElasticBehavior = "Never",
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 2),
			FillDirection = "Vertical",
		}),
		New("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
		}),
	})

	local DividerLine = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		ThemeTag = {
			BackgroundColor3 = "Outline",
		},
		BackgroundTransparency = 0.85,
		Visible = false,
	})

	local SearchIconData = Creator.Icon("search")
	local SearchFrame = Creator.NewRoundFrame(SearchBarModule.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromHex("#101013"),
		BackgroundTransparency = 0,
		ImageColor3 = Color3.fromHex("#101013"),
		ImageTransparency = 0,
		ZIndex = 1,
		ThemeTag = {
			BackgroundColor3 = "WindowSearchBarBackground",
			ImageColor3 = "WindowSearchBarBackground",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, SearchBarModule.Radius) }),
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = "Border",
			Color = Color3.fromHex("#2E2E33"),
			Transparency = 0,
			ThemeTag = { Color = "Outline" },
		}),
		New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Visible = false,
			Name = "Frame",
			ZIndex = 3,
		}, {
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundTransparency = 1,
			}, {
				New("ImageLabel", {
					Image = SearchIconData and SearchIconData[1] or "",
					ImageRectSize = SearchIconData and SearchIconData[2] and SearchIconData[2].ImageRectSize,
					ImageRectOffset = SearchIconData and SearchIconData[2] and SearchIconData[2].ImageRectPosition,
					BackgroundTransparency = 1,
					ThemeTag = {
						ImageColor3 = "Icon",
					},
					ImageTransparency = 0.15,
					Size = UDim2.new(0, SearchBarModule.IconSize, 0, SearchBarModule.IconSize),
				}),
				TextBox,
				CloseButton,
				New("UIListLayout", {
					Padding = UDim.new(0, SearchBarModule.Padding),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, SearchBarModule.Padding + 2),
					PaddingRight = UDim.new(0, SearchBarModule.Padding + 2),
				}),
			}),
			New("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = "Y",
				Size = UDim2.new(1, 0, 0, 0),
				Name = "Results",
				ClipsDescendants = true,
			}, {
				DividerLine,
				ScrollingFrame,
				New("UISizeConstraint", {
					MaxSize = Vector2.new(SearchBarModule.Width, paletteMaxH),
				}),
				New("UIListLayout", {
					FillDirection = "Vertical",
					Padding = UDim.new(0, 0),
				}),
			}),
			New("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = "Vertical",
			}),
		}),
	})

	local PaletteScale = New("UIScale", {
		Scale = 0.94,
	})

	local SearchFrameContainer = New("Frame", {
		Size = UDim2.new(0, paletteWidth, 0, 0),
		AutomaticSize = "Y",
		Parent = Parent,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, 16),
		AnchorPoint = Vector2.new(0.5, 0),
		Visible = false,
		Active = true,
		ZIndex = 99999999,
	}, {
		PaletteScale,
		SearchFrame,
	})

	local function CreateSearchRow(Title, Desc, Icon, RowParent, IsParent, Callback)
		local TabIconData = Creator.Icon(Icon)
		local MainRow = Creator.NewRoundFrame(10, "Squircle", {
			Size = UDim2.new(1, 0, 0, 44),
			AutomaticSize = "Y",
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 1,
			Name = "Main",
		}, {
			New("UISizeConstraint", {
				MinSize = Vector2.new(0, 44),
			}),
			New("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 8),
			}),
			New("ImageLabel", {
				Image = TabIconData and TabIconData[1] or "",
				ImageRectSize = TabIconData and TabIconData[2] and TabIconData[2].ImageRectSize,
				ImageRectOffset = TabIconData and TabIconData[2] and TabIconData[2].ImageRectPosition,
				BackgroundTransparency = 1,
				ThemeTag = {
					ImageColor3 = "Icon",
				},
				ImageTransparency = 0.2,
				Size = UDim2.new(0, SearchBarModule.IconSize, 0, SearchBarModule.IconSize),
			}),
			New("Frame", {
				Size = UDim2.new(1, -SearchBarModule.IconSize - 12, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
			}, {
				New("TextLabel", {
					Text = Title or "",
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 14,
					BackgroundTransparency = 1,
					TextXAlignment = "Left",
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
					Size = UDim2.new(1, 0, 0, 0),
					TextTruncate = "AtEnd",
					AutomaticSize = "Y",
					Name = "Title",
				}),
				New("TextLabel", {
					Text = Desc or "",
					Visible = (Desc ~= nil and Desc ~= ""),
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 12,
					TextTransparency = 0.4,
					BackgroundTransparency = 1,
					TextXAlignment = "Left",
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
					Size = UDim2.new(1, 0, 0, 0),
					TextTruncate = "AtEnd",
					AutomaticSize = "Y",
					Name = "Desc",
				}),
				New("UIListLayout", {
					Padding = UDim.new(0, 2),
					FillDirection = "Vertical",
				}),
			}),
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
			}),
		}, true)

		local ChildHolder = New("Frame", {
			Size = UDim2.new(1, -14, 0, 0),
			AutomaticSize = "Y",
			Position = UDim2.new(0, 14, 0, 0),
			BackgroundTransparency = 1,
			Name = "Frame",
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 2),
				FillDirection = "Vertical",
			}),
		})

		local RowContainer = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = RowParent,
		}, {
			MainRow,
			IsParent and New("Frame", {
				Name = "ParentContainer",
				Size = UDim2.new(1, -10, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
			}, {
				Creator.NewRoundFrame(99, "Squircle", {
					Size = UDim2.new(0, 2, 1, -4),
					Position = UDim2.new(0, 4, 0, 2),
					ThemeTag = {
						ImageColor3 = "Outline",
					},
					ImageTransparency = 0.78,
				}),
				ChildHolder,
			}) or nil,
			New("UIListLayout", {
				Padding = UDim.new(0, 2),
				FillDirection = "Vertical",
				HorizontalAlignment = "Right",
			}),
		})

		table.insert(resultItems, {
			Main = MainRow,
			Callback = Callback,
		})
		local myIdx = #resultItems

		Creator.AddSignal(MainRow.MouseEnter, function()
			selectedIdx = myIdx
			updateSelectionVisual()
		end)
		Creator.AddSignal(MainRow.MouseLeave, function()
			if selectedIdx == myIdx then
				Tween(MainRow, getDur(0.08), { ImageTransparency = 1 }):Play()
			end
		end)
		Creator.AddSignal(MainRow.MouseButton1Click, function()
			if Callback then
				Callback()
			end
		end)

		return RowContainer, ChildHolder
	end

	local function ContainsText(str, query)
		if not query or query == "" or not str or str == "" then
			return false
		end
		return string.find(string.lower(str), string.lower(query), 1, true) ~= nil
	end

	local function clearResults()
		resultItems = {}
		selectedIdx = 0
		for _, item in next, ScrollingFrame:GetChildren() do
			if item.ClassName ~= "UIListLayout" and item.ClassName ~= "UIPadding" then
				item:Destroy()
			end
		end
	end

	local function buildQuickActions()
		clearResults()
		ScrollingFrame.Visible = true
		DividerLine.Visible = true

		if TabModule and TabModule.Tabs then
			for tabindex, tab in next, TabModule.Tabs do
				if not tab.Locked then
					CreateSearchRow(tab.Title or "Tab", "Jump to tab", tab.Icon or SearchBarModule.Icons.Tab, ScrollingFrame, false, function()
						SearchBarModule:Close(true)
						TabModule:SelectTab(tabindex)
					end)
				end
			end
		end

		if Window then
			CreateSearchRow("Center Window", "Reset window position", "maximize", ScrollingFrame, false, function()
				SearchBarModule:Close(true)
				if Window.SetToTheCenter then
					Window:SetToTheCenter()
				end
			end)
			CreateSearchRow("Toggle Fullscreen", "Expand or restore window", "maximize", ScrollingFrame, false, function()
				SearchBarModule:Close(true)
				if Window.ToggleFullscreen then
					Window:ToggleFullscreen()
				end
			end)
			if Window.SetAcrylic then
				CreateSearchRow("Toggle Acrylic", "Turn glass blur on or off", "sparkles", ScrollingFrame, false, function()
					SearchBarModule:Close(true)
					Window:SetAcrylic(not Window.Acrylic)
				end)
			end
		end

		if #resultItems > 0 then
			selectedIdx = 1
			updateSelectionVisual()
		end
	end

	function SearchBarModule:Search(query)
		query = query or ""
		if query == "" then
			buildQuickActions()
			return
		end

		clearResults()
		ScrollingFrame.Visible = true
		DividerLine.Visible = true

		local foundAny = false
		if TabModule and TabModule.Tabs then
			for tabindex, tab in next, TabModule.Tabs do
				local tabMatches = ContainsText(tab.Title or "", query)
				local elemMatches = {}
				for elemindex, elem in next, tab.Elements or {} do
					if elem.__type ~= "Section" and (ContainsText(elem.Title or "", query) or ContainsText(elem.Desc or "", query)) then
						table.insert(elemMatches, { Index = elemindex, Elem = elem })
					end
				end

				if tabMatches or #elemMatches > 0 then
					foundAny = true
					local _, childHolder = CreateSearchRow(
						tab.Title or "Tab",
						nil,
						tab.Icon or SearchBarModule.Icons.Tab,
						ScrollingFrame,
						#elemMatches > 0,
						function()
							SearchBarModule:Close(true)
							TabModule:SelectTab(tabindex)
						end
					)
					for _, match in ipairs(elemMatches) do
						local e = match.Elem
						CreateSearchRow(
							e.Title or e.__type,
							e.Desc,
							SearchBarModule.Icons[e.__type] or "circle",
							childHolder,
							false,
							function()
								SearchBarModule:Close(true)
								TabModule:SelectTab(tabindex)
								if tab.ScrollToTheElement then
									tab:ScrollToTheElement(match.Index)
								end
							end
						)
					end
				end
			end
		end

		if not foundAny then
			New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 56),
				Text = "No matching tabs or elements",
				TextSize = 14,
				ThemeTag = {
					TextColor3 = "Placeholder",
				},
				BackgroundTransparency = 1,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				Parent = ScrollingFrame,
				Name = "NotFound",
			})
		elseif #resultItems > 0 then
			selectedIdx = 1
			updateSelectionVisual()
		end
	end

	track(ScrollingFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		local _, curMaxH = getPaletteDims()
		local targetH = math.clamp(ScrollingFrame.UIListLayout.AbsoluteContentSize.Y + 16, 0, curMaxH)
		Tween(ScrollingFrame, getDur(0.08), {
			Size = UDim2.new(1, 0, 0, targetH),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
	end)

	function SearchBarModule:Open()
		if SearchBarModule.Closed then
			return
		end
		SearchFrame.Frame.Visible = true
		SearchFrameContainer.Visible = true
		buildQuickActions()
		Tween(PaletteScale, getDur(0.14), { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		task.defer(function()
			if not SearchBarModule.Closed and TextBox then
				pcall(function()
					TextBox:CaptureFocus()
				end)
			end
		end)
	end

	function SearchBarModule:Close(IsDestroy)
		if SearchBarModule.Closed then
			return
		end
		SearchBarModule.Closed = true
		cleanupConns()

		if OnClose then
			Creator.SafeCallback(OnClose)
		end
		local shouldDestroy = (IsDestroy ~= false)
		SearchFrame.Frame.Visible = false
		Tween(PaletteScale, getDur(0.12), { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		task.delay(getDur(0.13), function()
			if SearchFrameContainer then
				SearchFrameContainer.Visible = false
				if shouldDestroy then
					SearchFrameContainer:Destroy()
				end
			end
			if Backdrop then
				Backdrop:Destroy()
			end
		end)
	end

	track(CloseButton.TextButton.MouseButton1Click, function()
		SearchBarModule:Close(true)
	end)
	track(Backdrop.MouseButton1Click, function()
		SearchBarModule:Close(true)
	end)
	track(UserInputService.InputBegan, function(input)
		if SearchBarModule.Closed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			SearchBarModule:Close(true)
		elseif input.KeyCode == Enum.KeyCode.Down and #resultItems > 0 then
			selectedIdx = (selectedIdx % #resultItems) + 1
			updateSelectionVisual()
		elseif input.KeyCode == Enum.KeyCode.Up and #resultItems > 0 then
			selectedIdx = ((selectedIdx - 2) % #resultItems) + 1
			updateSelectionVisual()
		elseif input.KeyCode == Enum.KeyCode.Return and selectedIdx >= 1 and resultItems[selectedIdx] then
			local item = resultItems[selectedIdx]
			if item.Callback then
				item.Callback()
			end
		end
	end)
	track(TextBox:GetPropertyChangedSignal("Text"), function()
		SearchBarModule:Search(TextBox.Text)
	end)
	if Parent and Parent:IsA("GuiBase2d") then
		track(Parent:GetPropertyChangedSignal("AbsoluteSize"), function()
			local newW = getPaletteDims()
			SearchFrameContainer.Size = UDim2.new(0, newW, 0, 0)
		end)
	end

	SearchBarModule:Open()

	return SearchBarModule
end

return SearchBar
