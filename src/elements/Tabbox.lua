local Creator = require("../modules/Creator")
local Motion = require("../modules/Motion")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local TabFactory
local function getTabFactory()
	if not TabFactory then
		TabFactory = require("../components/window/Tab")
	end
	return TabFactory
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

local function getThemeNumber(key, fallback)
	if Creator.GetThemeProperty and Creator.Theme then
		local ok, val = pcall(Creator.GetThemeProperty, key, Creator.Theme)
		if ok and type(val) == "number" then
			return val
		end
	end
	return fallback
end

local function isReducedMotion(ui)
	if ui and (ui.ReducedMotion == true or ui.ReducedMotionEnabled == true) then
		return true
	end
	return false
end

local function setGroupTransparency(obj, val)
	if obj then
		pcall(function()
			obj.GroupTransparency = val
		end)
	end
end

local function cancelPageMotion(obj)
	if not obj then
		return
	end
	if Creator.CancelTweens then
		Creator.CancelTweens(obj)
	end
	if Motion.Cancel then
		Motion.Cancel(obj, "Position")
		Motion.Cancel(obj, "AnchorPoint")
		Motion.Cancel(obj, "GroupTransparency")
	end
end

function Element:New(Config)
	Config = Config or {}
	local Window = Config.Window or {}
	local ElementConfig = Window.ElementConfig or {}
	local Corner = ElementConfig.UICorner or 10
	local WellRadius = math.max(Corner - 2, 7)
	local PillRadius = math.max(Corner - 4, 6)
	local Gap = (Config.Tab and Config.Tab.Gap) or (Window.NewElements and 1 or 6)

	local hasTitle = Config.Title ~= nil and tostring(Config.Title) ~= ""
	local hasDesc = Config.Desc ~= nil and tostring(Config.Desc) ~= ""

	local Tabbox = {
		__type = "Tabbox",
		Title = Config.Title or nil,
		Desc = Config.Desc or nil,
		Tabs = {},
		UIElements = {},
		Index = Config.Index,
	}

	local subTabs = Tabbox.Tabs
	local state = {
		_tabGen = 0,
		SelectedTab = nil,
		Containers = {},
	}
	local destroyed = false
	local conns = {}
	local themeObjects = {}
	local themeConn = nil

	local function trackSignal(sig, fn)
		if not sig then
			return nil
		end
		local conn = Creator.AddSignal(sig, fn)
		conns[#conns + 1] = conn
		return conn
	end

	local function trackThemeObj(obj)
		if obj then
			themeObjects[#themeObjects + 1] = obj
		end
		return obj
	end

	local OutlineFrame, OutlineTable = NewRoundFrame(Corner, "SquircleOutline", {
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
	trackThemeObj(OutlineFrame)

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "TabboxCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		ImageColor3 = getThemeColor("ElementBackground", "#141417"),
		ImageTransparency = getThemeNumber("ElementBackgroundTransparency", 0),
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = "ElementBackground",
			ImageTransparency = "ElementBackgroundTransparency",
		},
	}, {
		OutlineFrame,
	}, nil, true)
	trackThemeObj(Main)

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
			Padding = UDim.new(0, 8),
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

	local TitleLabel = trackThemeObj(New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasTitle and tostring(Tabbox.Title) or "",
		TextSize = 13.5,
		TextXAlignment = "Left",
		TextTruncate = "AtEnd",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextColor3 = getThemeColor("ElementTitle", "#F5F5F7"),
		ThemeTag = { TextColor3 = "ElementTitle" },
		Visible = hasTitle,
		LayoutOrder = 1,
		Parent = HeaderFrame,
	}))

	local DescLabel = trackThemeObj(New("TextLabel", {
		Name = "Desc",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasDesc and tostring(Tabbox.Desc) or "",
		TextSize = 11.5,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextColor3 = getThemeColor("ElementDesc", "#A1A1AA"),
		ThemeTag = { TextColor3 = "ElementDesc" },
		Visible = hasDesc,
		LayoutOrder = 2,
		Parent = HeaderFrame,
	}))

	local PillWellOutline = trackThemeObj(NewRoundFrame(WellRadius, "SquircleOutline", {
		Name = "WellOutline",
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ImageColor3 = getThemeColor("Outline", "#2E2E33"),
		ImageTransparency = 0.35,
		Active = false,
		ZIndex = 2,
		ThemeTag = { ImageColor3 = "Outline" },
	}))

	local PillWell = trackThemeObj(NewRoundFrame(WellRadius, "Squircle", {
		Name = "TabBar",
		Size = UDim2.new(1, 0, 0, 38),
		ImageColor3 = getThemeColor("Background", "#0C0C0E"),
		ImageTransparency = 0,
		LayoutOrder = 2,
		Parent = Inner,
		ZIndex = 3,
		ThemeTag = { ImageColor3 = "Background" },
	}, {
		New("UISizeConstraint", {
			MinSize = Vector2.new(0, 36),
		}),
		PillWellOutline,
	}))

	local PillScroll = New("ScrollingFrame", {
		Name = "TabScroll",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "X",
		ScrollingDirection = "X",
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = PillWell,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			HorizontalAlignment = "Left",
			VerticalAlignment = "Center",
			Padding = UDim.new(0, 4),
			SortOrder = "LayoutOrder",
		}),
	})

	local PagesHolder = New("Frame", {
		Name = "Pages",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 3,
		ZIndex = 3,
		Parent = Inner,
	})

	local function refreshHeaderVisibility()
		local tOk = Tabbox.Title ~= nil and tostring(Tabbox.Title) ~= ""
		local dOk = Tabbox.Desc ~= nil and tostring(Tabbox.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk
	end

	local function applyPillVisual(subTab, isTarget, isInstant, dur)
		local ui = subTab.UIElements
		if not ui then
			return
		end
		if ui.Background then
			local bgKey = isTarget and "TabBackgroundActive" or "TabBackgroundHover"
			local bgTrans = isTarget and getThemeNumber("TabBackgroundActiveTransparency", 0) or 1
			local bgColor = getThemeColor(bgKey, isTarget and "#222226" or "#1C1C20")
			if Creator.AddThemeObject then
				Creator.AddThemeObject(ui.Background, { ImageColor3 = bgKey }, true)
			end
			if isInstant then
				if Creator.CancelTweens then
					Creator.CancelTweens(ui.Background)
				end
				ui.Background.ImageColor3 = bgColor
				ui.Background.ImageTransparency = bgTrans
			else
				Tween(ui.Background, dur, {
					ImageColor3 = bgColor,
					ImageTransparency = bgTrans,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		if ui.Outline then
			local outTrans = isTarget and 0.12 or 1
			if isInstant then
				if Creator.CancelTweens then
					Creator.CancelTweens(ui.Outline)
				end
				ui.Outline.ImageTransparency = outTrans
			else
				Tween(ui.Outline, dur, {
					ImageTransparency = outTrans,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		if ui.Label then
			local textKey = isTarget and "Text" or "TextSecondary"
			local textTransKey = isTarget and "TabTextTransparencyActive" or "TabTextTransparency"
			if isInstant then
				if Creator.CancelTweens then
					Creator.CancelTweens(ui.Label)
				end
				if Creator.AddThemeObject then
					Creator.AddThemeObject(ui.Label, {
						TextColor3 = textKey,
						TextTransparency = textTransKey,
					}, true)
				end
				ui.Label.TextColor3 = getThemeColor(textKey, isTarget and "#F5F5F7" or "#A1A1AA")
				ui.Label.TextTransparency = getThemeNumber(textTransKey, isTarget and 0 or 0.3)
			else
				Creator.SetThemeTag(ui.Label, {
					TextColor3 = textKey,
					TextTransparency = textTransKey,
				}, dur)
			end
		end
		if ui.Icon and not subTab.IconColor then
			local iconTransKey = isTarget and "TabIconTransparencyActive" or "TabIconTransparency"
			if isInstant then
				if Creator.CancelTweens then
					Creator.CancelTweens(ui.Icon)
				end
				if Creator.AddThemeObject then
					Creator.AddThemeObject(ui.Icon, {
						ImageTransparency = iconTransKey,
					}, true)
				end
				ui.Icon.ImageTransparency = getThemeNumber(iconTransKey, isTarget and 0.1 or 0.4)
			else
				Creator.SetThemeTag(ui.Icon, {
					ImageTransparency = iconTransKey,
				}, dur)
			end
		end
	end

	local function resolveTabIndex(idxOrTitle)
		if type(idxOrTitle) == "number" then
			if subTabs[idxOrTitle] then
				return idxOrTitle
			end
			return nil
		end
		if type(idxOrTitle) == "table" and type(idxOrTitle.Index) == "number" and subTabs[idxOrTitle.Index] == idxOrTitle then
			return idxOrTitle.Index
		end
		if type(idxOrTitle) == "string" then
			for i = 1, #subTabs do
				if subTabs[i].Title == idxOrTitle then
					return i
				end
			end
			local low = string.lower(idxOrTitle)
			for i = 1, #subTabs do
				if string.lower(tostring(subTabs[i].Title or "")) == low then
					return i
				end
			end
		end
		return nil
	end

	function Tabbox:SelectTab(idxOrTitle)
		if destroyed then
			return nil
		end
		local idx = resolveTabIndex(idxOrTitle)
		if not idx then
			return nil
		end
		local targetTab = subTabs[idx]
		if not targetTab or targetTab.Locked then
			return nil
		end

		local prevIdx = state.SelectedTab
		local isInstant = isReducedMotion(Config.ArkxiUI) or Motion.IsReduced() or (prevIdx == nil)
		local dur = isInstant and 0 or 0.18

		for i = 1, #subTabs do
			local t = subTabs[i]
			if not t.Locked then
				local isTarget = (i == idx)
				t.Selected = isTarget
				applyPillVisual(t, isTarget, isInstant, dur)
			end
		end

		getTabFactory().AnimateSwitch(state, idx, targetTab.UIElements.Page, {
			prevIdx = prevIdx,
			instant = isInstant,
			reducedMotion = isReducedMotion(Config.ArkxiUI),
		})

		return targetTab
	end

	local function createSubTab(cfg, skipAutoSelect)
		if destroyed then
			return nil
		end
		if type(cfg) == "string" then
			cfg = { Title = cfg }
		elseif type(cfg) ~= "table" then
			cfg = {}
		end

		local idx = #subTabs + 1
		local title = cfg.Title or cfg.Name or cfg.Text or ("Tab " .. tostring(idx))
		local locked = cfg.Locked == true

		local pillBg = trackThemeObj(NewRoundFrame(PillRadius, "Squircle", {
			Name = "Bg",
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = getThemeColor("TabBackgroundHover", "#1C1C20"),
			ImageTransparency = 1,
			ZIndex = 4,
			ThemeTag = { ImageColor3 = "TabBackgroundHover" },
		}))

		local pillOutline = trackThemeObj(NewRoundFrame(PillRadius, "SquircleOutline", {
			Name = "Outline",
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ImageColor3 = getThemeColor("ControlBorder", "#36363D"),
			ImageTransparency = 1,
			Active = false,
			ZIndex = 5,
			ThemeTag = { ImageColor3 = "ControlBorder" },
		}))

		local pillIcon
		if cfg.Icon and cfg.Icon ~= "" then
			local iconImg, rectSize, rectOffset
			if Creator.Icon then
				local okIcon, iconData = pcall(Creator.Icon, cfg.Icon)
				if okIcon and iconData and iconData[1] and iconData[1] ~= "" then
					iconImg = iconData[1]
					rectSize = (iconData[2] and iconData[2].ImageRectSize) or Vector2.new(0, 0)
					rectOffset = (iconData[2] and iconData[2].ImageRectPosition) or Vector2.new(0, 0)
				end
			end
			if not iconImg and type(cfg.Icon) == "string" and (cfg.Icon:find("rbxassetid://") or cfg.Icon:find("rbxasset://")) then
				iconImg = cfg.Icon
			end
			if iconImg then
				pillIcon = trackThemeObj(New("ImageLabel", {
					Name = "Icon",
					Image = iconImg,
					ImageRectSize = rectSize or Vector2.new(0, 0),
					ImageRectOffset = rectOffset or Vector2.new(0, 0),
					Size = UDim2.new(0, 14, 0, 14),
					BackgroundTransparency = 1,
					ImageColor3 = cfg.IconColor or getThemeColor("TabIcon", "#D4D4D8"),
					ImageTransparency = locked and 0.72 or 0.4,
					LayoutOrder = 1,
					ZIndex = 6,
					ThemeTag = (not cfg.IconColor) and { ImageColor3 = "TabIcon" } or nil,
				}))
			end
		end

		local pillLabel = trackThemeObj(New("TextLabel", {
			Name = "Label",
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			BackgroundTransparency = 1,
			Text = tostring(title),
			TextSize = 12.5,
			TextXAlignment = "Center",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextColor3 = getThemeColor("TextSecondary", "#A1A1AA"),
			TextTransparency = locked and 0.72 or 0.3,
			LayoutOrder = 2,
			ZIndex = 6,
			ThemeTag = { TextColor3 = "TextSecondary" },
		}))

		local pillContent = New("Frame", {
			Name = "Content",
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				HorizontalAlignment = "Center",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, 5),
				SortOrder = "LayoutOrder",
			}),
			pillIcon,
			pillLabel,
		})

		local pillBtn = New("TextButton", {
			Name = "TabPill_" .. tostring(idx),
			Size = UDim2.new(0, 0, 0, 32),
			AutomaticSize = "X",
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = idx,
			ZIndex = 4,
			Parent = PillScroll,
		}, {
			New("UISizeConstraint", {
				MinSize = Vector2.new(44, 32),
			}),
			pillBg,
			pillOutline,
			pillContent,
		})

		local pageContent = New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			ZIndex = 5,
		}, {
			New("UIListLayout", {
				FillDirection = "Vertical",
				HorizontalAlignment = "Center",
				Padding = UDim.new(0, Gap),
				SortOrder = "LayoutOrder",
			}),
		})

		local okCanvas, pageFrame = pcall(function()
			return New("CanvasGroup", {
				Name = "Page_" .. tostring(idx),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 5,
				Parent = PagesHolder,
			}, {
				pageContent,
			})
		end)
		if not okCanvas or not pageFrame then
			pageFrame = New("Frame", {
				Name = "Page_" .. tostring(idx),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 5,
				Parent = PagesHolder,
			}, {
				pageContent,
			})
		end
		setGroupTransparency(pageFrame, 0)

		local subTab = {
			__type = "SubTab",
			Title = tostring(title),
			Icon = cfg.Icon,
			IconColor = cfg.IconColor,
			IconThemed = cfg.IconThemed,
			Locked = locked,
			Selected = false,
			Index = idx,
			Elements = {},
			ContainerFrame = pageContent,
			UIElements = {
				Main = pillBtn,
				Background = pillBg,
				Outline = pillOutline,
				Label = pillLabel,
				Icon = pillIcon,
				Page = pageFrame,
				Content = pageContent,
			},
		}

		function subTab:Select()
			return Tabbox:SelectTab(subTab.Index)
		end

		subTabs[idx] = subTab
		state.Containers[idx] = pageFrame

		if Config.ElementsModule and Config.ElementsModule.Load then
			Config.ElementsModule.Load(
				subTab,
				pageContent,
				Config.ElementsModule.Elements,
				Config.Window,
				Config.ArkxiUI,
				nil,
				Config.ElementsModule,
				Config.UIScale,
				Config.Tab
			)
		end

		trackSignal(pillBtn.MouseButton1Click, function()
			if not destroyed and not subTab.Locked then
				Tabbox:SelectTab(subTab.Index)
			end
		end)
		trackSignal(pillBtn.MouseEnter, function()
			if not destroyed and not subTab.Locked and not subTab.Selected then
				local d = (isReducedMotion(Config.ArkxiUI) or Motion.IsReduced()) and 0 or 0.1
				if d <= 0 then
					pillBg.ImageColor3 = getThemeColor("TabBackgroundHover", "#1C1C20")
					pillBg.ImageTransparency = 0
				else
					Tween(pillBg, d, {
						ImageColor3 = getThemeColor("TabBackgroundHover", "#1C1C20"),
						ImageTransparency = 0,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end
		end)
		trackSignal(pillBtn.MouseLeave, function()
			if not destroyed and not subTab.Locked and not subTab.Selected then
				local d = (isReducedMotion(Config.ArkxiUI) or Motion.IsReduced()) and 0 or 0.1
				if d <= 0 then
					pillBg.ImageTransparency = 1
				else
					Tween(pillBg, d, {
						ImageTransparency = 1,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end
		end)

		if not skipAutoSelect and state.SelectedTab == nil and not subTab.Locked then
			Tabbox:SelectTab(idx)
		end

		return subTab
	end

	function Tabbox:Tab(cfg)
		return createSubTab(cfg, false)
	end
	Tabbox.AddTab = Tabbox.Tab
	Tabbox.CreateTab = Tabbox.Tab

	function Tabbox:GetCurrentTab()
		if state.SelectedTab then
			return subTabs[state.SelectedTab]
		end
		return nil
	end

	function Tabbox:GetTabs()
		local copy = {}
		for i = 1, #subTabs do
			copy[i] = subTabs[i]
		end
		return copy
	end

	function Tabbox:SetTitle(t)
		if destroyed then
			return Tabbox
		end
		Tabbox.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return Tabbox
	end

	function Tabbox:SetDesc(d)
		if destroyed then
			return Tabbox
		end
		Tabbox.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return Tabbox
	end

	local function cleanup()
		if destroyed then
			return
		end
		destroyed = true
		state._tabGen = (state._tabGen or 0) + 1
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
		for i = 1, #subTabs do
			local t = subTabs[i]
			if t and t.UIElements then
				local ui = t.UIElements
				cancelPageMotion(ui.Page)
				if Creator.CancelTweens then
					if ui.Background then Creator.CancelTweens(ui.Background) end
					if ui.Outline then Creator.CancelTweens(ui.Outline) end
					if ui.Label then Creator.CancelTweens(ui.Label) end
					if ui.Icon then Creator.CancelTweens(ui.Icon) end
				end
			end
			if t and t.Elements then
				for j = #t.Elements, 1, -1 do
					local el = t.Elements[j]
					if el and el.Destroy then
						pcall(el.Destroy, el)
					end
				end
			end
		end
		if OutlineFrame and Creator.CancelTweens then
			Creator.CancelTweens(OutlineFrame)
		end
		if Creator.Objects then
			for i = #themeObjects, 1, -1 do
				local obj = themeObjects[i]
				themeObjects[i] = nil
				if obj then
					Creator.Objects[obj] = nil
				end
			end
		end
		for i = #subTabs, 1, -1 do
			subTabs[i] = nil
		end
		for k in next, state.Containers do
			state.Containers[k] = nil
		end
		state.SelectedTab = nil
	end

	local setTitleImpl = Tabbox.SetTitle
	local setDescImpl = Tabbox.SetDesc
	local TabboxFrame
	TabboxFrame = {
		UIElements = {
			Main = Main,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			TabBar = PillWell,
			TabScroll = PillScroll,
			Pages = PagesHolder,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(Tabbox, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(Tabbox, d)
		end,
		Highlight = function()
			if destroyed or not OutlineFrame then
				return
			end
			local origColor = getThemeColor("Outline", "#2E2E33")
			local flashColor = getThemeColor("Text", "#F5F5F7")
			OutlineFrame.ImageColor3 = flashColor
			OutlineFrame.ImageTransparency = 0
			if not isReducedMotion(Config.ArkxiUI) and not Motion.IsReduced() then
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
				TabboxFrame.Index or Tabbox.Index,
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

	function Tabbox:Destroy()
		TabboxFrame:Destroy()
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not Main or not Main.Parent then
			cleanup()
			return
		end
		for i = 1, #subTabs do
			local t = subTabs[i]
			if t and not t.Locked then
				applyPillVisual(t, t.Selected == true, true, 0)
			end
		end
	end)

	trackSignal(Main.Destroying, cleanup)

	local defaultSpec = Config.DefaultTab
	if defaultSpec == nil then
		defaultSpec = Config.Selected
	end
	if type(Config.Tabs) == "table" and #Config.Tabs > 0 then
		for i = 1, #Config.Tabs do
			createSubTab(Config.Tabs[i], true)
		end
		local selected = nil
		if defaultSpec ~= nil then
			selected = Tabbox:SelectTab(defaultSpec)
		end
		if not selected then
			for i = 1, #subTabs do
				if not subTabs[i].Locked then
					Tabbox:SelectTab(i)
					break
				end
			end
		end
	end

	Tabbox.TabboxFrame = TabboxFrame
	Tabbox.UIElements = TabboxFrame.UIElements
	Tabbox.ElementFrame = Main

	return Tabbox.__type, Tabbox
end

return Element
