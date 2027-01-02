local Creator = require("../modules/Creator")
local Motion = require("../modules/Motion")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local function getThemeColor(key, fallbackHex)
	if Creator.GetThemeProperty and Creator.Theme then
		local ok, val = pcall(Creator.GetThemeProperty, key, Creator.Theme)
		if ok and typeof(val) == "Color3" then
			return val
		end
	end
	return Color3.fromHex(fallbackHex)
end

local function resolveVariant(variant)
	if typeof(variant) ~= "string" then
		return "Secondary"
	end
	local low = string.lower(variant)
	if low == "primary" or low == "accent" then
		return "Primary"
	elseif low == "danger" or low == "destructive" or low == "error" then
		return "Danger"
	elseif low == "ghost" or low == "outline" then
		return "Ghost"
	end
	return "Secondary"
end

local function resolveVariantColors(variant)
	if variant == "Primary" then
		local bg = getThemeColor("Primary", "#F5F5F7")
		local fg = (Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(bg)) or Color3.fromHex("#0A0A0B")
		return bg, fg, 0, Color3.fromHex("#FFFFFF"), 0.82
	elseif variant == "Danger" then
		local danger = getThemeColor("Danger", "#CF6B6B")
		return danger, danger, 0.84, danger, 0.55
	elseif variant == "Ghost" then
		local text = getThemeColor("Text", "#F5F5F7")
		local border = getThemeColor("Outline", "#2E2E33")
		return text, text, 0.92, border, 0.25
	end
	local bg = getThemeColor("Control", "#222226")
	local fg = getThemeColor("Text", "#F5F5F7")
	local border = getThemeColor("ControlBorder", "#36363D")
	return bg, fg, 0, border, 0.08
end

local function normalizeButtonSpec(item, idx)
	if typeof(item) == "string" then
		return {
			Title = item,
			Icon = nil,
			Variant = "Secondary",
			Callback = function() end,
			Locked = false,
		}
	elseif typeof(item) == "table" then
		return {
			Title = item.Title or item.Name or item.Text or item[1] or ("Button " .. tostring(idx)),
			Icon = item.Icon,
			Variant = resolveVariant(item.Variant or item.Style),
			Callback = (typeof(item.Callback) == "function" and item.Callback)
				or (typeof(item[2]) == "function" and item[2])
				or function() end,
			Locked = item.Locked == true,
		}
	end
	return {
		Title = "Button " .. tostring(idx),
		Icon = nil,
		Variant = "Secondary",
		Callback = function() end,
		Locked = false,
	}
end

local function isReducedMotion(ui)
	if ui and (ui.ReducedMotion == true or ui.ReducedMotionEnabled == true) then
		return true
	end
	return false
end

function Element:New(Config)
	Config = Config or {}
	local Window = Config.Window or {}
	local ElementConfig = Window.ElementConfig or {}
	local Corner = ElementConfig.UICorner or 10
	local Gap = math.max(tonumber(Config.Gap) or 6, 0)
	local ButtonHeight = math.max(tonumber(Config.Height) or 38, 36)
	local ButtonRadius = math.max(Corner - 2, 6)

	local rawButtons = Config.Buttons
	if typeof(rawButtons) ~= "table" then
		if #Config > 0 then
			rawButtons = {}
			for i = 1, #Config do
				rawButtons[i] = Config[i]
			end
		else
			rawButtons = {}
		end
	end

	local hasTitle = Config.Title ~= nil and tostring(Config.Title) ~= ""
	local hasDesc = Config.Desc ~= nil and tostring(Config.Desc) ~= ""
	local UseCard = (Config.Card == true) or hasTitle or hasDesc

	local ButtonRow = {
		__type = "ButtonRow",
		Title = Config.Title or nil,
		Desc = Config.Desc or nil,
		Buttons = {},
		Locked = Config.Locked == true,
		UIElements = {},
		Index = Config.Index,
	}

	local entries = {}
	local destroyed = false
	local conns = {}
	local themeConn = nil

	local function trackSignal(sig, fn)
		if not sig then
			return nil
		end
		local conn = Creator.AddSignal(sig, fn)
		conns[#conns + 1] = conn
		return conn
	end

	local OutlineFrame, OutlineTable
	if UseCard then
		OutlineFrame, OutlineTable = NewRoundFrame(Corner, "SquircleOutline", {
			Name = "Outline",
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ImageColor3 = getThemeColor("Outline", "#2E2E33"),
			ImageTransparency = 0.15,
			Active = false,
			ZIndex = 2,
			ThemeTag = { ImageColor3 = "Outline" },
		}, nil, nil, true)
	end

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "ButtonRow",
		Size = UDim2.new(1, 0, 0, UseCard and 0 or ButtonHeight),
		AutomaticSize = UseCard and "Y" or "None",
		ImageColor3 = UseCard and getThemeColor("ElementBackground", "#141417") or Color3.new(1, 1, 1),
		ImageTransparency = UseCard and 0 or 1,
		Parent = Config.Parent,
		ThemeTag = UseCard and {
			ImageColor3 = "ElementBackground",
			ImageTransparency = "ElementBackgroundTransparency",
		} or nil,
	}, {
		OutlineFrame,
	}, nil, true)

	local Inner = New("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = Main,
		ZIndex = 3,
	}, {
		UseCard and New("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}) or nil,
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 6),
			SortOrder = "LayoutOrder",
		}),
	})

	local HeaderFrame = New("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Visible = hasTitle or hasDesc,
		LayoutOrder = 1,
		Parent = Inner,
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 1),
			SortOrder = "LayoutOrder",
		}),
	})

	local TitleLabel = New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasTitle and tostring(ButtonRow.Title) or "",
		TextSize = 13.5,
		TextXAlignment = "Left",
		TextTruncate = "AtEnd",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextColor3 = getThemeColor("ElementTitle", "#F5F5F7"),
		ThemeTag = { TextColor3 = "ElementTitle" },
		Visible = hasTitle,
		LayoutOrder = 1,
		Parent = HeaderFrame,
	})

	local DescLabel = New("TextLabel", {
		Name = "Desc",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasDesc and tostring(ButtonRow.Desc) or "",
		TextSize = 11.5,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextColor3 = getThemeColor("ElementDesc", "#A1A1AA"),
		ThemeTag = { TextColor3 = "ElementDesc" },
		Visible = hasDesc,
		LayoutOrder = 2,
		Parent = HeaderFrame,
	})

	local RowContainer = New("Frame", {
		Name = "Row",
		Size = UDim2.new(1, 0, 0, ButtonHeight),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = Inner,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			HorizontalAlignment = "Left",
			VerticalAlignment = "Center",
			Padding = UDim.new(0, Gap),
			SortOrder = "LayoutOrder",
		}),
	})

	local function applyEntryVisual(entry)
		local bg, fg, bgTrans, border, borderTrans = resolveVariantColors(entry.Variant)
		local locked = entry.Locked or ButtonRow.Locked
		if entry.BgRound then
			entry.BgRound.ImageColor3 = bg
			entry.BgRound.ImageTransparency = locked and math.min(bgTrans + 0.35, 0.96) or bgTrans
		end
		if entry.OutlineRound then
			entry.OutlineRound.ImageColor3 = border
			entry.OutlineRound.ImageTransparency = locked and math.min(borderTrans + 0.3, 0.95) or borderTrans
		end
		if entry.LabelObj then
			entry.LabelObj.TextColor3 = fg
			entry.LabelObj.TextTransparency = locked and 0.55 or 0
		end
		if entry.IconLabel then
			entry.IconLabel.ImageColor3 = fg
			entry.IconLabel.ImageTransparency = locked and 0.55 or 0
		end
	end

	local count = #rawButtons
	local totalGap = Gap * math.max(count - 1, 0)
	local baseOffset = (count > 0) and math.floor(-totalGap / count) or 0
	local remainder = (count > 0) and (-totalGap - (baseOffset * count)) or 0
	local widthScale = (count > 0) and (1 / count) or 1

	for i = 1, count do
		local spec = normalizeButtonSpec(rawButtons[i], i)
		local offset = baseOffset + (i <= remainder and 1 or 0)
		local initBg, initFg, initBgTrans, initBorder, initBorderTrans = resolveVariantColors(spec.Variant)

		local iconLabel
		if spec.Icon and spec.Icon ~= "" and Creator.Icon then
			local okIcon, iconData = pcall(Creator.Icon, spec.Icon)
			if okIcon and iconData and iconData[1] and iconData[1] ~= "" then
				iconLabel = New("ImageLabel", {
					Name = "Icon",
					Image = iconData[1],
					ImageRectSize = (iconData[2] and iconData[2].ImageRectSize) or Vector2.new(0, 0),
					ImageRectOffset = (iconData[2] and iconData[2].ImageRectPosition) or Vector2.new(0, 0),
					Size = UDim2.new(0, 15, 0, 15),
					BackgroundTransparency = 1,
					ImageColor3 = initFg,
					LayoutOrder = 1,
					ZIndex = 6,
				})
			end
		end

		local labelObj = New("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			Text = tostring(spec.Title),
			TextColor3 = initFg,
			AutomaticSize = "X",
			Size = UDim2.new(0, 0, 1, 0),
			TextSize = 13,
			TextTruncate = "AtEnd",
			LayoutOrder = 2,
			ZIndex = 6,
		})

		local bgRound = NewRoundFrame(ButtonRadius, "Squircle", {
			Name = "Squircle",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = initBg,
			ImageTransparency = initBgTrans,
			ZIndex = 4,
		})

		local outlineRound = NewRoundFrame(ButtonRadius, "SquircleOutline", {
			Name = "Outline",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = initBorder,
			ImageTransparency = initBorderTrans,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ZIndex = 5,
		})

		local overlayRound = NewRoundFrame(ButtonRadius, "Squircle", {
			Name = "Overlay",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = (spec.Variant == "Primary") and Color3.fromHex("#0A0A0B") or getThemeColor("Text", "#F5F5F7"),
			ImageTransparency = 1,
			ZIndex = 5,
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
				Padding = UDim.new(0, 6),
				SortOrder = "LayoutOrder",
			}),
			iconLabel,
			labelObj,
		})

		local btnScale = New("UIScale", { Scale = 1 })
		local btn = New("TextButton", {
			Name = "Button_" .. tostring(i),
			Size = UDim2.new(widthScale, offset, 0, ButtonHeight),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			ZIndex = 4,
			Parent = RowContainer,
		}, {
			New("UISizeConstraint", {
				MinSize = Vector2.new(0, 36),
			}),
			btnScale,
			bgRound,
			outlineRound,
			overlayRound,
		})

		local entry = {
			Index = i,
			Title = spec.Title,
			Icon = spec.Icon,
			Variant = spec.Variant,
			Callback = spec.Callback,
			Locked = spec.Locked,
			Button = btn,
			BgRound = bgRound,
			OutlineRound = outlineRound,
			OverlayRound = overlayRound,
			LabelObj = labelObj,
			IconLabel = iconLabel,
			Scale = btnScale,
		}
		entries[i] = entry
		ButtonRow.Buttons[i] = btn
		applyEntryVisual(entry)

		trackSignal(btn.MouseEnter, function()
			if not destroyed and not entry.Locked and not ButtonRow.Locked then
				Tween(overlayRound, 0.08, { ImageTransparency = 0.92 }):Play()
			end
		end)
		trackSignal(btn.MouseLeave, function()
			if not destroyed then
				Tween(overlayRound, 0.1, { ImageTransparency = 1 }):Play()
				if not isReducedMotion(Config.ArkxiUI) and Motion.Spring then
					Motion.Spring(btnScale, "Scale", 1, "Pop")
				end
			end
		end)
		trackSignal(btn.InputBegan, function(input)
			if destroyed or entry.Locked or ButtonRow.Locked then
				return
			end
			if input and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				if not isReducedMotion(Config.ArkxiUI) and Motion.Spring then
					Motion.Spring(btnScale, "Scale", 0.968, { response = 0.14, damping = 0.9 })
				end
				Tween(overlayRound, 0.08, { ImageTransparency = 0.88 }):Play()
			end
		end)
		trackSignal(btn.InputEnded, function()
			if not destroyed then
				if not isReducedMotion(Config.ArkxiUI) and Motion.Spring then
					Motion.Spring(btnScale, "Scale", 1, "Pop")
				end
				Tween(overlayRound, 0.1, { ImageTransparency = 1 }):Play()
			end
		end)
		trackSignal(btn.MouseButton1Click, function()
			if destroyed or entry.Locked or ButtonRow.Locked then
				return
			end
			if entry.Callback then
				Creator.SafeCallback(entry.Callback)
			end
		end)
	end

	local function refreshHeaderVisibility()
		local tOk = ButtonRow.Title ~= nil and tostring(ButtonRow.Title) ~= ""
		local dOk = ButtonRow.Desc ~= nil and tostring(ButtonRow.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk
		local expandY = UseCard or tOk or dOk
		Main.AutomaticSize = expandY and "Y" or "None"
		Main.Size = UDim2.new(1, 0, 0, expandY and 0 or ButtonHeight)
	end

	function ButtonRow:SetText(index, text)
		if destroyed then
			return ButtonRow
		end
		local entry = entries[index]
		if entry and entry.LabelObj then
			entry.Title = (text ~= nil) and tostring(text) or ""
			entry.LabelObj.Text = entry.Title
		end
		return ButtonRow
	end

	function ButtonRow:SetCallback(index, fn)
		if destroyed then
			return ButtonRow
		end
		local entry = entries[index]
		if entry then
			entry.Callback = (typeof(fn) == "function") and fn or function() end
		end
		return ButtonRow
	end

	function ButtonRow:Lock(index)
		if destroyed then
			return ButtonRow
		end
		if index == nil then
			ButtonRow.Locked = true
			for i = 1, #entries do
				applyEntryVisual(entries[i])
			end
		else
			local entry = entries[index]
			if entry then
				entry.Locked = true
				applyEntryVisual(entry)
			end
		end
		return ButtonRow
	end

	function ButtonRow:Unlock(index)
		if destroyed then
			return ButtonRow
		end
		if index == nil then
			ButtonRow.Locked = false
			for i = 1, #entries do
				entries[i].Locked = false
				applyEntryVisual(entries[i])
			end
		else
			local entry = entries[index]
			if entry then
				entry.Locked = false
				applyEntryVisual(entry)
			end
		end
		return ButtonRow
	end

	function ButtonRow:GetButton(index)
		local entry = entries[index]
		return entry and entry.Button or nil
	end

	function ButtonRow:SetTitle(t)
		if destroyed then
			return ButtonRow
		end
		ButtonRow.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return ButtonRow
	end

	function ButtonRow:SetDesc(d)
		if destroyed then
			return ButtonRow
		end
		ButtonRow.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return ButtonRow
	end

	local function cleanup()
		if destroyed then
			return
		end
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
		for i = #conns, 1, -1 do
			local c = conns[i]
			conns[i] = nil
			if Creator.RemoveSignal then
				Creator.RemoveSignal(c)
			elseif c and c.Disconnect then
				pcall(function() c:Disconnect() end)
			end
		end
		for i = 1, #entries do
			local entry = entries[i]
			if entry then
				if entry.Scale and Motion.Cancel then
					Motion.Cancel(entry.Scale)
				end
				if entry.OverlayRound and Creator.CancelTweens then
					Creator.CancelTweens(entry.OverlayRound)
				end
			end
		end
		if OutlineFrame and Creator.CancelTweens then
			Creator.CancelTweens(OutlineFrame)
		end
	end

	local setTitleImpl = ButtonRow.SetTitle
	local setDescImpl = ButtonRow.SetDesc
	local ButtonRowFrame
	ButtonRowFrame = {
		UIElements = {
			Main = Main,
			Row = RowContainer,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			Buttons = ButtonRow.Buttons,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(ButtonRow, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(ButtonRow, d)
		end,
		Highlight = function()
			if destroyed or not OutlineFrame then
				return
			end
			local origColor = getThemeColor("Outline", "#2E2E33")
			local flashColor = getThemeColor("Text", "#F5F5F7")
			OutlineFrame.ImageColor3 = flashColor
			OutlineFrame.ImageTransparency = 0
			if not isReducedMotion(Config.ArkxiUI) then
				Tween(OutlineFrame, 0.35, { ImageColor3 = origColor, ImageTransparency = 0.15 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				OutlineFrame.ImageColor3 = origColor
				OutlineFrame.ImageTransparency = 0.15
			end
		end,
		Destroy = function()
			cleanup()
			if Main then
				pcall(function() Main:Destroy() end)
			end
		end,
		UpdateShape = function(containerTbl)
			if not UseCard or not Window.NewElements or not containerTbl or not containerTbl.Elements then
				return
			end
			local newShape = Creator:GetElementPosition(
				containerTbl.Elements,
				ButtonRowFrame.Index or ButtonRow.Index,
				Config.ParentConfig and Config.ParentConfig.ParentTable and (Config.ParentConfig.ParentTable.__type == "HStack" or Config.ParentConfig.ParentTable.__type == "Group")
			)
			if newShape then
				if MainTable and MainTable.SetType then
					MainTable:SetType(newShape)
				end
				if OutlineTable and OutlineTable.SetType then
					local outShape = (newShape == "Squircle-TL-TR" and "Squircle-TL-TR-Outline")
						or (newShape == "Squircle-BL-BR" and "Squircle-BL-BR-Outline")
						or ((newShape == "Square" or newShape == "SquircleH-TL-TR" or newShape == "SquircleH-BL-BR") and "Square-Outline")
						or "SquircleOutline"
					OutlineTable:SetType(outShape)
				end
			end
		end,
	}

	function ButtonRow:Destroy()
		ButtonRowFrame:Destroy()
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not Main or not Main.Parent then
			cleanup()
			return
		end
		for i = 1, #entries do
			applyEntryVisual(entries[i])
			if entries[i].OverlayRound and entries[i].Variant ~= "Primary" then
				entries[i].OverlayRound.ImageColor3 = getThemeColor("Text", "#F5F5F7")
			end
		end
	end)

	trackSignal(Main.Destroying, cleanup)

	ButtonRow.ButtonRowFrame = ButtonRowFrame
	ButtonRow.UIElements = ButtonRowFrame.UIElements
	ButtonRow.ElementFrame = Main

	return ButtonRow.__type, ButtonRow
end

return Element
