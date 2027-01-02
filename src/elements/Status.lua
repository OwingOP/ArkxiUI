local Creator = require("../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local STATUS_HEIGHT = {
	Plain = 20,
	Row = 24,
	Badge = 26,
	Dot = 22,
	Bar = 36,
	Stat = 48,
}

local STYLE_MAP = {
	plain = "Plain",
	row = "Row",
	badge = "Badge",
	dot = "Dot",
	bar = "Bar",
	stat = "Stat",
}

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

local function clamp(val, minVal, maxVal)
	if val < minVal then
		return minVal
	end
	if val > maxVal then
		return maxVal
	end
	return val
end

local function isFinite(n)
	return type(n) == "number" and n == n and math.abs(n) ~= math.huge
end

local function formatNumber(n)
	if n % 1 == 0 then
		return tostring(math.floor(n + 0.5))
	end
	return tostring(tonumber(string.format("%.2f", n)) or n)
end

local function normalizeStyle(style)
	if typeof(style) ~= "string" then
		return "Plain"
	end
	return STYLE_MAP[string.lower(style)] or "Plain"
end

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

local function isMonochromeTone(tone)
	if tone == nil then
		return true
	end
	if typeof(tone) == "string" then
		local low = string.lower(tone)
		return low == "accent" or low == "primary" or low == "text" or low == "textsecondary" or low == "secondary" or low == "muted" or low == "dim"
	end
	return false
end

local function resolveToneColor(tone, defaultKey, defaultHex)
	if typeof(tone) == "Color3" then
		return tone
	end
	if typeof(tone) == "string" and tone ~= "" then
		local hex = parseHexColor(tone)
		if hex then
			return hex
		end
		local mapped = TONE_KEYS[string.lower(tone)]
		if mapped then
			return getThemeColor(mapped.key, mapped.fallback)
		end
		if Creator.GetThemeProperty and Creator.Theme then
			local ok, val = pcall(Creator.GetThemeProperty, tone, Creator.Theme)
			if ok and typeof(val) == "Color3" then
				return val
			end
		end
		if Creator.Colors and Creator.Colors[tone] then
			local namedHex = parseHexColor(Creator.Colors[tone])
			if namedHex then
				return namedHex
			end
		end
	end
	return getThemeColor(defaultKey or "Text", defaultHex or "#F5F5F7")
end

local function parseProgress(val, maxVal, fallbackMax)
	if typeof(val) == "number" and isFinite(val) then
		local denom = (typeof(maxVal) == "number" and isFinite(maxVal)) and maxVal or fallbackMax
		if typeof(denom) == "number" and isFinite(denom) then
			if denom == 0 then
				return 0, formatNumber(val) .. "/0"
			end
			local ratio = clamp(val / denom, 0, 1)
			return ratio, formatNumber(val) .. "/" .. formatNumber(denom)
		end
		local ratio = clamp(val, 0, 1)
		return ratio, tostring(math.floor(ratio * 100 + 0.5)) .. "%"
	end
	if typeof(val) == "string" then
		local a, b = val:match("^%s*([%-%d%.]+)%s*/%s*([%-%d%.]+)%s*$")
		if a and b then
			local cur, mx = tonumber(a), tonumber(b)
			if isFinite(cur) and isFinite(mx) then
				if mx == 0 then
					return 0, val
				end
				return clamp(cur / mx, 0, 1), val
			end
		end
		local pctStr = val:match("^%s*([%-%d%.]+)%s*%%%s*$")
		if pctStr then
			local pct = tonumber(pctStr)
			if isFinite(pct) then
				return clamp(pct / 100, 0, 1), val
			end
		end
		local num = tonumber(val)
		if isFinite(num) then
			return parseProgress(num, maxVal, fallbackMax)
		end
		return nil, val
	end
	return nil, nil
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
	local Style = normalizeStyle(Config.Style or Config.Variant)
	local BaseHeight = STATUS_HEIGHT[Style] or 20
	local Corner = ElementConfig.UICorner or 10
	local UseCard = (Config.Card == true) or (Config.Card ~= false and (Style == "Bar" or Style == "Stat"))
	local DefaultToneKey = (Style == "Bar") and "Accent" or "Text"
	local DefaultToneHex = "#F5F5F7"

	local initialMax = (typeof(Config.Max) == "number" and isFinite(Config.Max)) and Config.Max or nil
	local initialRatio = 0
	local initialValue = Config.Value
	local initialDisplay = ""

	if Style == "Bar" then
		local rawInput = Config.Progress
		if rawInput == nil then
			rawInput = Config.Value
		end
		local parsedRatio, parsedDisplay = parseProgress(rawInput, initialMax, nil)
		initialRatio = parsedRatio or 0
		if Config.Value ~= nil and typeof(Config.Value) == "string" then
			initialDisplay = Config.Value
			initialValue = Config.Value
		else
			initialDisplay = parsedDisplay or (tostring(math.floor(initialRatio * 100 + 0.5)) .. "%")
			if initialValue == nil then
				initialValue = initialRatio
			end
		end
	else
		if initialValue ~= nil then
			initialDisplay = tostring(initialValue)
		end
	end

	local Status = {
		__type = "Status",
		Style = Style,
		Title = Config.Title or Config.Label or nil,
		Desc = Config.Desc or Config.Description or Config.Caption or nil,
		Value = initialValue,
		Progress = initialRatio,
		Max = initialMax,
		Tone = Config.Tone,
		UIElements = {},
		Index = Config.Index,
	}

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

	local function getToneColor()
		return resolveToneColor(Status.Tone, DefaultToneKey, DefaultToneHex)
	end

	local function getPlainText()
		local hasTitle = Status.Title ~= nil and tostring(Status.Title) ~= ""
		local hasVal = Status.Value ~= nil and tostring(Status.Value) ~= ""
		if hasTitle and hasVal then
			return tostring(Status.Title) .. ": " .. tostring(Status.Value)
		elseif hasVal then
			return tostring(Status.Value)
		elseif hasTitle then
			return tostring(Status.Title)
		end
		return ""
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
			ThemeTag = {
				ImageColor3 = "Outline",
			},
		}, nil, nil, true)
	end

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "Status_" .. Style,
		Size = UDim2.new(1, 0, 0, BaseHeight),
		AutomaticSize = (Style == "Stat" and Status.Desc ~= nil) and "Y" or "None",
		ImageColor3 = UseCard and getThemeColor("ElementBackground", "#141417") or Color3.new(1, 1, 1),
		ImageTransparency = UseCard and 0 or 1,
		Parent = Config.Parent,
		ThemeTag = UseCard and {
			ImageColor3 = "ElementBackground",
			ImageTransparency = "ElementBackgroundTransparency",
		} or nil,
	}, {
		New("UISizeConstraint", {
			MinSize = Vector2.new(0, BaseHeight),
		}),
		OutlineFrame,
	}, nil, true)

	local padX = UseCard and 10 or 2
	local Content = New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = Main,
		ZIndex = 3,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, padX),
			PaddingRight = UDim.new(0, padX),
		}),
	})

	local TitleLabel, ValueLabel, DescLabel
	local DotFrame, BadgeBg, BadgeOutline, BarTrack, BarFill

	local function applyToneColors()
		if destroyed then
			return
		end
		local toneColor = getToneColor()
		local isMono = isMonochromeTone(Status.Tone)
		if Style == "Plain" then
			if TitleLabel then
				TitleLabel.TextColor3 = isMono and getThemeColor(Status.Tone and TONE_KEYS[string.lower(tostring(Status.Tone))] and TONE_KEYS[string.lower(tostring(Status.Tone))].key or "Text", "#F5F5F7") or toneColor
			end
		elseif Style == "Row" then
			if ValueLabel then
				ValueLabel.TextColor3 = toneColor
			end
		elseif Style == "Badge" then
			if BadgeBg and BadgeOutline and ValueLabel then
				if isMono then
					BadgeBg.ImageColor3 = getThemeColor("Control", "#222226")
					BadgeBg.ImageTransparency = 0
					BadgeOutline.ImageColor3 = getThemeColor("ControlBorder", "#36363D")
					BadgeOutline.ImageTransparency = 0.08
					ValueLabel.TextColor3 = getThemeColor("Text", "#F5F5F7")
				else
					BadgeBg.ImageColor3 = toneColor
					BadgeBg.ImageTransparency = 0.84
					BadgeOutline.ImageColor3 = toneColor
					BadgeOutline.ImageTransparency = 0.58
					ValueLabel.TextColor3 = toneColor
				end
			end
		elseif Style == "Dot" then
			if DotFrame then
				DotFrame.ImageColor3 = toneColor
			end
			if ValueLabel then
				ValueLabel.TextColor3 = isMono and getThemeColor("TextSecondary", "#A1A1AA") or toneColor
			end
		elseif Style == "Bar" then
			if BarFill then
				BarFill.ImageColor3 = toneColor
			end
			if ValueLabel then
				ValueLabel.TextColor3 = isMono and getThemeColor("Text", "#F5F5F7") or toneColor
			end
		elseif Style == "Stat" then
			if ValueLabel then
				ValueLabel.TextColor3 = toneColor
			end
		end
	end

	if Style == "Plain" then
		TitleLabel = New("TextLabel", {
			Name = "Text",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = getPlainText(),
			TextSize = 12.5,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("Text", "#F5F5F7"),
			Parent = Content,
		})
	elseif Style == "Row" then
		TitleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(0.55, -4, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Text = Status.Title and tostring(Status.Title) or "",
			TextSize = 12.5,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			ThemeTag = { TextColor3 = "TextSecondary" },
			Parent = Content,
		})
		ValueLabel = New("TextLabel", {
			Name = "Value",
			Size = UDim2.new(0.45, -4, 1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Text = initialDisplay,
			TextSize = 12.5,
			TextXAlignment = "Right",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextColor3 = getToneColor(),
			Parent = Content,
		})
	elseif Style == "Badge" then
		TitleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -110, 1, 0),
			BackgroundTransparency = 1,
			Text = Status.Title and tostring(Status.Title) or "",
			TextSize = 12.5,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			ThemeTag = { TextColor3 = "TextSecondary" },
			Parent = Content,
		})
		BadgeOutline = NewRoundFrame(999, "SquircleOutline", {
			Name = "BadgeOutline",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = getThemeColor("ControlBorder", "#36363D"),
			ImageTransparency = 0.08,
			ZIndex = 4,
		})
		ValueLabel = New("TextLabel", {
			Name = "Value",
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			BackgroundTransparency = 1,
			Text = initialDisplay,
			TextSize = 11.5,
			TextXAlignment = "Center",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextColor3 = getToneColor(),
			ZIndex = 5,
		})
		BadgeBg = NewRoundFrame(999, "Squircle", {
			Name = "Badge",
			Size = UDim2.new(0, 0, 0, 20),
			AutomaticSize = "X",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			ImageColor3 = getThemeColor("Control", "#222226"),
			ImageTransparency = 0,
			Parent = Content,
			ZIndex = 3,
		}, {
			BadgeOutline,
			New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = "X",
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 9),
					PaddingRight = UDim.new(0, 9),
				}),
				ValueLabel,
			}),
		})
	elseif Style == "Dot" then
		DotFrame = NewRoundFrame(999, "Squircle", {
			Name = "Dot",
			Size = UDim2.new(0, 8, 0, 8),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			ImageColor3 = getToneColor(),
			Parent = Content,
		})
		TitleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -100, 1, 0),
			Position = UDim2.new(0, 16, 0, 0),
			BackgroundTransparency = 1,
			Text = Status.Title and tostring(Status.Title) or "",
			TextSize = 12.5,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("Text", "#F5F5F7"),
			ThemeTag = { TextColor3 = "Text" },
			Parent = Content,
		})
		ValueLabel = New("TextLabel", {
			Name = "Value",
			Size = UDim2.new(0, 80, 1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Text = initialDisplay,
			TextSize = 12,
			TextXAlignment = "Right",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			Visible = initialDisplay ~= "",
			Parent = Content,
		})
	elseif Style == "Bar" then
		local Header = New("Frame", {
			Name = "Header",
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.new(0, 0, 0, 5),
			BackgroundTransparency = 1,
			Parent = Content,
		})
		TitleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(0.65, -4, 1, 0),
			BackgroundTransparency = 1,
			Text = Status.Title and tostring(Status.Title) or "",
			TextSize = 12,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			ThemeTag = { TextColor3 = "TextSecondary" },
			Parent = Header,
		})
		ValueLabel = New("TextLabel", {
			Name = "Value",
			Size = UDim2.new(0.35, -4, 1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Text = initialDisplay,
			TextSize = 12,
			TextXAlignment = "Right",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextColor3 = getToneColor(),
			Parent = Header,
		})
		BarFill = NewRoundFrame(999, "Squircle", {
			Name = "Fill",
			Size = UDim2.new(Status.Progress, 0, 1, 0),
			ImageColor3 = getToneColor(),
			ZIndex = 4,
		})
		BarTrack = NewRoundFrame(999, "Squircle", {
			Name = "Track",
			Size = UDim2.new(1, 0, 0, 6),
			Position = UDim2.new(0, 0, 1, -10),
			ClipsDescendants = true,
			ImageColor3 = getThemeColor("SliderTrack", "#323238"),
			ImageTransparency = 0,
			ThemeTag = { ImageColor3 = "SliderTrack" },
			Parent = Content,
			ZIndex = 3,
		}, {
			BarFill,
		})
	elseif Style == "Stat" then
		local Inner = New("Frame", {
			Name = "StatContent",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Parent = Content,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
			}),
			New("UIListLayout", {
				FillDirection = "Vertical",
				VerticalAlignment = "Center",
				HorizontalAlignment = "Left",
				Padding = UDim.new(0, 1),
			}),
		})
		ValueLabel = New("TextLabel", {
			Name = "Value",
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = initialDisplay,
			TextSize = 20,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Bold),
			TextColor3 = getToneColor(),
			LayoutOrder = 1,
			Parent = Inner,
		})
		TitleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = (Status.Title and tostring(Status.Title)) or (Status.Desc and tostring(Status.Desc)) or "",
			TextSize = 11.5,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			ThemeTag = { TextColor3 = "TextSecondary" },
			Visible = (Status.Title ~= nil and Status.Title ~= "") or (Status.Desc ~= nil and Status.Desc ~= ""),
			LayoutOrder = 2,
			Parent = Inner,
		})
		DescLabel = New("TextLabel", {
			Name = "Desc",
			Size = UDim2.new(1, 0, 0, 13),
			BackgroundTransparency = 1,
			Text = (Status.Title ~= nil and Status.Desc ~= nil) and tostring(Status.Desc) or "",
			TextSize = 11,
			TextXAlignment = "Left",
			TextTruncate = "AtEnd",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			TextTransparency = 0.25,
			ThemeTag = { TextColor3 = "TextSecondary" },
			Visible = (Status.Title ~= nil and Status.Title ~= "" and Status.Desc ~= nil and Status.Desc ~= ""),
			LayoutOrder = 3,
			Parent = Inner,
		})
	end

	applyToneColors()

	local function animateBar(ratio)
		if not BarFill then
			return
		end
		local target = UDim2.new(ratio, 0, 1, 0)
		if isReducedMotion(Config.ArkxiUI) then
			BarFill.Size = target
		else
			Tween(BarFill, 0.18, { Size = target }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	local function applyDisplay(text)
		local str = (text ~= nil) and tostring(text) or ""
		if Style == "Plain" then
			if TitleLabel then
				TitleLabel.Text = getPlainText()
			end
		elseif ValueLabel then
			ValueLabel.Text = str
			if Style == "Dot" then
				ValueLabel.Visible = str ~= ""
			end
		end
	end

	function Status:SetTone(tone)
		if destroyed then
			return Status
		end
		Status.Tone = tone
		applyToneColors()
		return Status
	end

	function Status:SetProgress(val, maxVal)
		if destroyed then
			return Status
		end
		local ratio, display = parseProgress(val, maxVal, Status.Max)
		if ratio ~= nil then
			Status.Progress = ratio
			animateBar(ratio)
		end
		if display ~= nil then
			Status.Value = (Style == "Bar" and typeof(val) == "string") and val or (ratio ~= nil and (maxVal ~= nil and display or val) or display)
			applyDisplay(display)
		end
		return Status
	end

	function Status:Set(value, maxOrTone)
		if destroyed then
			return Status
		end
		if Style == "Bar" then
			if typeof(maxOrTone) == "number" and isFinite(maxOrTone) then
				return Status:SetProgress(value, maxOrTone)
			end
			if maxOrTone ~= nil then
				Status:SetTone(maxOrTone)
			end
			local ratio, display = parseProgress(value, nil, Status.Max)
			if ratio ~= nil then
				Status.Progress = ratio
				animateBar(ratio)
				Status.Value = value
				applyDisplay(display)
			else
				Status.Value = value
				applyDisplay(value)
			end
			return Status
		end

		Status.Value = value
		applyDisplay(value)
		if maxOrTone ~= nil and typeof(maxOrTone) ~= "number" then
			Status:SetTone(maxOrTone)
		end
		return Status
	end

	function Status:SetValue(v)
		return Status:Set(v)
	end

	function Status:Get()
		return Status.Value
	end

	function Status:GetProgress()
		return Status.Progress
	end

	function Status:SetTitle(t)
		if destroyed then
			return Status
		end
		Status.Title = t
		if Style == "Plain" then
			if TitleLabel then
				TitleLabel.Text = getPlainText()
			end
		elseif Style == "Stat" then
			if TitleLabel then
				local hasTitle = t ~= nil and tostring(t) ~= ""
				local hasDesc = Status.Desc ~= nil and tostring(Status.Desc) ~= ""
				TitleLabel.Text = hasTitle and tostring(t) or (hasDesc and tostring(Status.Desc) or "")
				TitleLabel.Visible = hasTitle or hasDesc
			end
			if DescLabel then
				local showBoth = (t ~= nil and tostring(t) ~= "") and (Status.Desc ~= nil and tostring(Status.Desc) ~= "")
				DescLabel.Text = showBoth and tostring(Status.Desc) or ""
				DescLabel.Visible = showBoth
			end
		elseif TitleLabel then
			TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		end
		return Status
	end

	function Status:SetDesc(d)
		if destroyed then
			return Status
		end
		Status.Desc = d
		if Style == "Stat" then
			local hasTitle = Status.Title ~= nil and tostring(Status.Title) ~= ""
			local hasDesc = d ~= nil and tostring(d) ~= ""
			if TitleLabel and not hasTitle then
				TitleLabel.Text = hasDesc and tostring(d) or ""
				TitleLabel.Visible = hasDesc
			end
			if DescLabel then
				DescLabel.Text = (hasTitle and hasDesc) and tostring(d) or ""
				DescLabel.Visible = hasTitle and hasDesc
			end
			Main.AutomaticSize = hasDesc and "Y" or "None"
		end
		return Status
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
			if BarFill then Creator.CancelTweens(BarFill) end
			if OutlineFrame then Creator.CancelTweens(OutlineFrame) end
		end
	end

	local setTitleImpl = Status.SetTitle
	local setDescImpl = Status.SetDesc
	local StatusFrame
	StatusFrame = {
		UIElements = {
			Main = Main,
			Title = TitleLabel,
			Value = ValueLabel,
			Desc = DescLabel,
			Dot = DotFrame,
			Badge = BadgeBg,
			Track = BarTrack,
			Fill = BarFill,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(Status, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(Status, d)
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
				StatusFrame.Index or Status.Index,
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

	function Status:Destroy()
		StatusFrame:Destroy()
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not Main or not Main.Parent then
			cleanup()
			return
		end
		applyToneColors()
	end)

	trackSignal(Main.Destroying, cleanup)

	Status.StatusFrame = StatusFrame
	Status.UIElements = {
		Main = Main,
		Title = TitleLabel,
		Value = ValueLabel,
		Desc = DescLabel,
		Dot = DotFrame,
		Badge = BadgeBg,
		Track = BarTrack,
		Fill = BarFill,
	}
	Status.ElementFrame = Main

	return Status.__type, Status
end

return Element
