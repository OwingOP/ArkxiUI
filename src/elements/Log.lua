local Creator = require("../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local TONE_KEYS = {
	success = { key = "Success", fallback = "#6BBF86" },
	warning = { key = "Warning", fallback = "#D4B46A" },
	warn = { key = "Warning", fallback = "#D4B46A" },
	danger = { key = "Danger", fallback = "#CF6B6B" },
	error = { key = "Danger", fallback = "#CF6B6B" },
	destructive = { key = "Danger", fallback = "#CF6B6B" },
	accent = { key = "Accent", fallback = "#F5F5F7" },
	primary = { key = "Accent", fallback = "#F5F5F7" },
	text = { key = "Text", fallback = "#F5F5F7" },
	textsecondary = { key = "TextSecondary", fallback = "#A1A1AA" },
	secondary = { key = "TextSecondary", fallback = "#A1A1AA" },
	muted = { key = "TextSecondary", fallback = "#A1A1AA" },
	dim = { key = "TextSecondary", fallback = "#A1A1AA" },
}

local function getThemeColor(key, fallbackHex)
	if Creator.GetThemeProperty and Creator.Theme then
		local ok, val = pcall(Creator.GetThemeProperty, key, Creator.Theme)
		if ok and typeof(val) == "Color3" then
			return val
		end
	end
	return Color3.fromHex(fallbackHex)
end

local function parseHexColor(hex)
	if typeof(hex) ~= "string" then
		return nil
	end
	local clean = hex:match("^#?(%x%x%x%x%x%x)$")
	if not clean then
		return nil
	end
	local ok, c = pcall(Color3.fromHex, "#" .. clean)
	if ok and typeof(c) == "Color3" then
		return c
	end
	return nil
end

local function resolveEntryColor(tone)
	if typeof(tone) == "Color3" then
		return tone, false
	end
	if typeof(tone) == "string" and tone ~= "" then
		local hex = parseHexColor(tone)
		if hex then
			return hex, false
		end
		local mapped = TONE_KEYS[string.lower(tone)]
		if mapped then
			return getThemeColor(mapped.key, mapped.fallback), true
		end
		if Creator.GetThemeProperty and Creator.Theme then
			local ok, val = pcall(Creator.GetThemeProperty, tone, Creator.Theme)
			if ok and typeof(val) == "Color3" then
				return val, true
			end
		end
		if Creator.Colors and Creator.Colors[tone] then
			local namedHex = parseHexColor(Creator.Colors[tone])
			if namedHex then
				return namedHex, false
			end
		end
	end
	return getThemeColor("Text", "#F5F5F7"), true
end

local function getTimestamp()
	local ok, res = pcall(os.date, "%H:%M:%S")
	if ok and type(res) == "string" then
		return res
	end
	return "00:00:00"
end

local function toPositiveInt(v, fallback)
	local n = tonumber(v)
	if n == nil or n ~= n or math.abs(n) == math.huge then
		return fallback
	end
	return math.max(math.floor(n), 1)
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
	local ShowClear = Config.ShowClear ~= false
	local MaxEntries = toPositiveInt(Config.MaxEntries or Config.Max or Config.Limit, 100)
	local MaxRows = toPositiveInt(Config.MaxRows or Config.Lines, 6)
	local RowHeight = 18
	local BodyHeight = MaxRows * RowHeight + 10

	local Log = {
		__type = "Log",
		Title = Config.Title or nil,
		Desc = Config.Desc or nil,
		MaxEntries = MaxEntries,
		MaxRows = MaxRows,
		Timestamps = Config.Timestamps ~= false,
		AutoScroll = Config.AutoScroll ~= false,
		ShowClear = ShowClear,
		UIElements = {},
		Index = Config.Index,
	}

	local entries = {}
	local nextOrder = 0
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

	local hasTitle = Log.Title ~= nil and tostring(Log.Title) ~= ""
	local hasDesc = Log.Desc ~= nil and tostring(Log.Desc) ~= ""
	local hasHeader = hasTitle or hasDesc or ShowClear

	local OutlineFrame, OutlineTable = NewRoundFrame(Corner, "SquircleOutline", {
		Name = "Outline",
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ImageColor3 = getThemeColor("Outline", "#2E2E33"),
		ImageTransparency = 0.15,
		Active = false,
		ZIndex = 2,
		ThemeTag = {
			ImageColor3 = "Outline",
		},
	}, nil, nil, true)

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "LogCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		ImageColor3 = getThemeColor("ElementBackground", "#141417"),
		ImageTransparency = 0,
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = "ElementBackground",
			ImageTransparency = "ElementBackgroundTransparency",
		},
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
		New("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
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
		Visible = hasHeader,
		LayoutOrder = 1,
		Parent = Inner,
	})

	local HeaderText = New("Frame", {
		Name = "HeaderText",
		Size = UDim2.new(1, ShowClear and -60 or 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = HeaderFrame,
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
		Text = hasTitle and tostring(Log.Title) or "",
		TextSize = 13.5,
		TextXAlignment = "Left",
		TextTruncate = "AtEnd",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextColor3 = getThemeColor("ElementTitle", "#F5F5F7"),
		ThemeTag = { TextColor3 = "ElementTitle" },
		Visible = hasTitle,
		LayoutOrder = 1,
		Parent = HeaderText,
	})

	local DescLabel = New("TextLabel", {
		Name = "Desc",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasDesc and tostring(Log.Desc) or "",
		TextSize = 11.5,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextColor3 = getThemeColor("ElementDesc", "#A1A1AA"),
		ThemeTag = { TextColor3 = "ElementDesc" },
		Visible = hasDesc,
		LayoutOrder = 2,
		Parent = HeaderText,
	})

	local ClearButton, ClearBg, ClearOutline, ClearLabel
	if ShowClear then
		ClearOutline = NewRoundFrame(999, "SquircleOutline", {
			Name = "Outline",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = getThemeColor("ControlBorder", "#36363D"),
			ImageTransparency = 0.08,
			ThemeTag = { ImageColor3 = "ControlBorder" },
			ZIndex = 5,
		})
		ClearBg = NewRoundFrame(999, "Squircle", {
			Name = "Bg",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = getThemeColor("Control", "#222226"),
			ImageTransparency = 0,
			ThemeTag = { ImageColor3 = "Control" },
			ZIndex = 4,
		})
		ClearLabel = New("TextLabel", {
			Name = "Label",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "Clear",
			TextSize = 11,
			TextXAlignment = "Center",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			ThemeTag = { TextColor3 = "TextSecondary" },
			ZIndex = 6,
		})
		ClearButton = New("TextButton", {
			Name = "ClearButton",
			Size = UDim2.new(0, 52, 0, 24),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
			Parent = HeaderFrame,
		}, {
			ClearBg,
			ClearOutline,
			ClearLabel,
		})
	end

	local Surface = NewRoundFrame(math.max(Corner - 4, 6), "Squircle", {
		Name = "Surface",
		Size = UDim2.new(1, 0, 0, BodyHeight),
		ImageColor3 = getThemeColor("Background", "#0C0C0E"),
		ImageTransparency = 0,
		ThemeTag = { ImageColor3 = "Background" },
		LayoutOrder = 2,
		Parent = Inner,
	}, {
		NewRoundFrame(math.max(Corner - 4, 6), "SquircleOutline", {
			Name = "SurfaceOutline",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = getThemeColor("Outline", "#2E2E33"),
			ImageTransparency = 0.45,
			ThemeTag = { ImageColor3 = "Outline" },
			Active = false,
			ZIndex = 2,
		}),
	})

	local ListLayout = New("UIListLayout", {
		FillDirection = "Vertical",
		SortOrder = "LayoutOrder",
		Padding = UDim.new(0, 2),
	})

	local ScrollFrame = New("ScrollingFrame", {
		Name = "LogScroll",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollingDirection = "Y",
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
		ScrollBarImageTransparency = 0.65,
		ZIndex = 3,
		Parent = Surface,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		ListLayout,
	})

	local function refreshHeaderVisibility()
		local tOk = Log.Title ~= nil and tostring(Log.Title) ~= ""
		local dOk = Log.Desc ~= nil and tostring(Log.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk or ShowClear
	end

	local function trimTo(limit)
		while #entries > limit do
			local oldest = table.remove(entries, 1)
			if oldest and oldest.Label then
				pcall(function()
					oldest.Label:Destroy()
				end)
				oldest.Label = nil
			end
		end
	end

	local function scrollToBottom()
		if destroyed or not Log.AutoScroll or not ScrollFrame then
			return
		end
		pcall(function()
			local contentY = (ScrollFrame.AbsoluteCanvasSize and ScrollFrame.AbsoluteCanvasSize.Y) or 0
			local listY = (ListLayout and ListLayout.AbsoluteContentSize and ListLayout.AbsoluteContentSize.Y) or 0
			local viewY = (ScrollFrame.AbsoluteSize and ScrollFrame.AbsoluteSize.Y) or BodyHeight
			local maxY = math.max(contentY, listY)
			ScrollFrame.CanvasPosition = Vector2.new(0, math.max(0, maxY - viewY))
		end)
	end

	local function refreshThemeEntryColors()
		if destroyed then
			return
		end
		for i = 1, #entries do
			local entry = entries[i]
			if entry.IsThemeColor and entry.Label then
				local nextColor = resolveEntryColor(entry.Tone)
				entry.Color = nextColor
				entry.Label.TextColor3 = nextColor
			end
		end
	end

	function Log:Add(text, tone)
		if destroyed then
			return nil
		end
		local textStr = (text ~= nil) and tostring(text) or ""
		local timeStr = Log.Timestamps and getTimestamp() or ""
		local color, isThemeColor = resolveEntryColor(tone)
		local display = Log.Timestamps and ("[" .. timeStr .. "] " .. textStr) or textStr
		nextOrder = nextOrder + 1

		local label = New("TextLabel", {
			Name = "Entry_" .. tostring(nextOrder),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			RichText = false,
			Text = display,
			TextSize = 11.5,
			TextColor3 = color,
			TextXAlignment = "Left",
			TextWrapped = true,
			LayoutOrder = nextOrder,
			ZIndex = 4,
			Parent = ScrollFrame,
		})
		label.Font = Enum.Font.Code

		local entry = {
			Text = textStr,
			Color = color,
			Tone = tone,
			IsThemeColor = isThemeColor,
			Time = timeStr,
			Label = label,
		}
		entries[#entries + 1] = entry
		trimTo(Log.MaxEntries)

		if Log.AutoScroll then
			scrollToBottom()
			if task and task.defer then
				task.defer(scrollToBottom)
			end
		end

		return {
			Text = entry.Text,
			Color = entry.Color,
			Time = entry.Time,
		}
	end

	Log.Append = Log.Add
	Log.Push = Log.Add
	Log.Log = Log.Add

	function Log:Clear()
		if destroyed then
			return Log
		end
		for i = #entries, 1, -1 do
			local entry = entries[i]
			entries[i] = nil
			if entry and entry.Label then
				pcall(function()
					entry.Label:Destroy()
				end)
				entry.Label = nil
			end
		end
		if ScrollFrame then
			pcall(function()
				ScrollFrame.CanvasPosition = Vector2.new(0, 0)
			end)
		end
		return Log
	end

	function Log:Get()
		local out = {}
		for i = 1, #entries do
			local e = entries[i]
			out[i] = {
				Text = e.Text,
				Color = e.Color,
				Time = e.Time,
			}
		end
		return out
	end

	function Log:Count()
		return #entries
	end

	function Log:SetMaxEntries(count)
		local nextMax = toPositiveInt(count, Log.MaxEntries)
		Log.MaxEntries = nextMax
		trimTo(nextMax)
		return Log
	end

	function Log:SetTitle(t)
		if destroyed then
			return Log
		end
		Log.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return Log
	end

	function Log:SetDesc(d)
		if destroyed then
			return Log
		end
		Log.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return Log
	end

	if ClearButton then
		trackSignal(ClearButton.MouseButton1Click, function()
			if not destroyed then
				Log:Clear()
			end
		end)
		trackSignal(ClearButton.MouseEnter, function()
			if not destroyed and ClearLabel then
				Tween(ClearLabel, 0.08, { TextColor3 = getThemeColor("Text", "#F5F5F7") }):Play()
			end
		end)
		trackSignal(ClearButton.MouseLeave, function()
			if not destroyed and ClearLabel then
				Tween(ClearLabel, 0.1, { TextColor3 = getThemeColor("TextSecondary", "#A1A1AA") }):Play()
			end
		end)
	end

	if typeof(Config.Entries) == "table" then
		for i = 1, #Config.Entries do
			local item = Config.Entries[i]
			if typeof(item) == "table" then
				Log:Add(item.Text or item[1], item.Tone or item.Color or item[2])
			else
				Log:Add(item)
			end
		end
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
		if Creator.CancelTweens then
			if ClearLabel then Creator.CancelTweens(ClearLabel) end
			if OutlineFrame then Creator.CancelTweens(OutlineFrame) end
		end
		for i = #entries, 1, -1 do
			local entry = entries[i]
			entries[i] = nil
			if entry and entry.Label then
				pcall(function()
					entry.Label:Destroy()
				end)
				entry.Label = nil
			end
		end
	end

	local setTitleImpl = Log.SetTitle
	local setDescImpl = Log.SetDesc
	local LogFrame
	LogFrame = {
		UIElements = {
			Main = Main,
			Scroll = ScrollFrame,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			ClearButton = ClearButton,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(Log, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(Log, d)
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
			if not Window.NewElements or not containerTbl or not containerTbl.Elements then
				return
			end
			local newShape = Creator:GetElementPosition(
				containerTbl.Elements,
				LogFrame.Index or Log.Index,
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

	function Log:Destroy()
		LogFrame:Destroy()
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not Main or not Main.Parent then
			cleanup()
			return
		end
		refreshThemeEntryColors()
	end)

	trackSignal(Main.Destroying, cleanup)

	Log.LogFrame = LogFrame
	Log.UIElements = LogFrame.UIElements
	Log.ElementFrame = Main

	return Log.__type, Log
end

return Element
