local Creator = require("../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local function trim(s)
	if s == nil then
		return ""
	end
	return (tostring(s):match("^%s*(.-)%s*$")) or ""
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

local function isReducedMotion(ui)
	if ui and (ui.ReducedMotion == true or ui.ReducedMotionEnabled == true) then
		return true
	end
	return false
end

local function purgeCreatorRefs(root)
	if not root then
		return
	end
	local objs = Creator.Objects
	local fonts = Creator.FontObjects
	if not objs and not fonts then
		return
	end
	local function drop(inst)
		if objs then
			objs[inst] = nil
		end
		if fonts then
			fonts[inst] = nil
		end
	end
	drop(root)
	local ok, desc = pcall(function()
		return root:GetDescendants()
	end)
	if ok and type(desc) == "table" then
		for i = 1, #desc do
			drop(desc[i])
		end
	end
end

local function setDropdownSilent(dd, values, value)
	if not dd then
		return
	end
	dd.Value = value
	if dd.Refresh then
		dd:Refresh(values, true)
	elseif dd.Display then
		dd.Values = values
		dd:Display()
	end
end

function Element:New(Config)
	Config = Config or {}
	local Window = Config.Window or {}
	local ArkxiUI = Config.ArkxiUI
	local ElementsModule = Config.ElementsModule
	local ElementConfig = Window.ElementConfig or {}
	local Corner = ElementConfig.UICorner or 10
	local ShowLog = Config.ShowLog ~= false
	local ShowCustomColors = Config.ShowCustomColors ~= false

	local ThemeManager = {
		__type = "ThemeManager",
		Title = Config.Title or "Theme Manager",
		Desc = Config.Desc or nil,
		ShowLog = ShowLog,
		ShowCustomColors = ShowCustomColors,
		UIElements = {},
		Index = Config.Index,
	}

	local destroyed = false
	local suppress = true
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

	local function notify(title, content, duration, icon)
		if ArkxiUI and type(ArkxiUI.Notify) == "function" then
			pcall(ArkxiUI.Notify, ArkxiUI, {
				Title = title,
				Content = tostring(content or ""),
				Duration = duration or 3,
				Icon = icon,
			})
		end
	end

	local function getCurrentThemeName()
		if ArkxiUI then
			if type(ArkxiUI.GetCurrentTheme) == "function" then
				local ok, cur = pcall(ArkxiUI.GetCurrentTheme, ArkxiUI)
				if ok and type(cur) == "string" and cur ~= "" then
					return cur
				end
			end
			if type(ArkxiUI.Theme) == "table" and type(ArkxiUI.Theme.Name) == "string" then
				return ArkxiUI.Theme.Name
			end
		end
		return "Arkxi-Theme"
	end

	local function getDefaultThemeName()
		if ArkxiUI then
			if type(ArkxiUI.GetDefaultTheme) == "function" then
				local ok, def = pcall(ArkxiUI.GetDefaultTheme, ArkxiUI)
				if ok and type(def) == "string" and def ~= "" then
					return def
				end
			end
			if type(ArkxiUI._defaultThemeName) == "string" and ArkxiUI._defaultThemeName ~= "" then
				return ArkxiUI._defaultThemeName
			end
		end
		return "Arkxi-Theme"
	end

	local function getThemeList()
		local names = {}
		if ArkxiUI and type(ArkxiUI.ListThemes) == "function" then
			local ok, list = pcall(ArkxiUI.ListThemes, ArkxiUI)
			if ok and type(list) == "table" then
				for i = 1, #list do
					if type(list[i]) == "string" then
						names[#names + 1] = list[i]
					end
				end
			end
		elseif ArkxiUI and type(ArkxiUI.Themes) == "table" then
			for k in pairs(ArkxiUI.Themes) do
				if type(k) == "string" then
					names[#names + 1] = k
				end
			end
			table.sort(names)
		end
		if #names == 0 then
			names[1] = getCurrentThemeName()
		end
		return names
	end

	local function getThemeTable(name)
		if not ArkxiUI then
			return nil
		end
		if type(ArkxiUI.GetTheme) == "function" then
			local ok, tbl = pcall(ArkxiUI.GetTheme, ArkxiUI, name)
			if ok and type(tbl) == "table" then
				return tbl
			end
		end
		if type(ArkxiUI.Themes) == "table" and name and type(ArkxiUI.Themes[name]) == "table" then
			return ArkxiUI.Themes[name]
		end
		if type(ArkxiUI.Theme) == "table" then
			return ArkxiUI.Theme
		end
		return nil
	end

	local function colorFromTheme(themeTbl, key, fallbackHex)
		if type(themeTbl) == "table" and typeof(themeTbl[key]) == "Color3" then
			return themeTbl[key]
		end
		return getThemeColor(key, fallbackHex)
	end

	local function containsName(list, target)
		for i = 1, #list do
			if list[i] == target then
				return true
			end
		end
		return false
	end

	local selectedName = getCurrentThemeName()
	local seedTheme = getThemeTable(selectedName)
	local customColors = {
		Accent = colorFromTheme(seedTheme, "Accent", "#F5F5F7"),
		Background = colorFromTheme(seedTheme, "Background", "#0C0C0E"),
		ElementBackground = colorFromTheme(seedTheme, "ElementBackground", "#141417"),
	}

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

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "ThemeManagerCard",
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
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 6),
			SortOrder = "LayoutOrder",
		}),
	})

	local hasTitle = ThemeManager.Title ~= nil and tostring(ThemeManager.Title) ~= ""
	local hasDesc = ThemeManager.Desc ~= nil and tostring(ThemeManager.Desc) ~= ""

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
			Padding = UDim.new(0, 2),
			SortOrder = "LayoutOrder",
		}),
	})

	local TitleLabel = New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = hasTitle and tostring(ThemeManager.Title) or "",
		TextSize = 14,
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
		Text = hasDesc and tostring(ThemeManager.Desc) or "",
		TextSize = 12,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextColor3 = getThemeColor("ElementDesc", "#A1A1AA"),
		ThemeTag = { TextColor3 = "ElementDesc" },
		Visible = hasDesc,
		LayoutOrder = 2,
		Parent = HeaderFrame,
	})

	local BodyFrame = New("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = Inner,
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 6),
			SortOrder = "LayoutOrder",
		}),
	})

	local function refreshHeaderVisibility()
		local tOk = ThemeManager.Title ~= nil and tostring(ThemeManager.Title) ~= ""
		local dOk = ThemeManager.Desc ~= nil and tostring(ThemeManager.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk
	end

	local inner = {
		__type = "ThemeManagerInner",
		Elements = {},
		UIElements = (Config.Tab and Config.Tab.UIElements) or {},
	}

	local statusElem, themeDropdown, nameInput, logElem
	local colorPickers = {}
	local actionRow1, actionRow2

	local function addLog(msg, tone)
		if logElem and logElem.Add then
			logElem:Add(msg, tone)
		end
	end

	local function updateStatus(customMsg, tone)
		if not statusElem then
			return
		end
		if customMsg and customMsg ~= "" then
			statusElem:Set(customMsg, tone or "Danger")
			return
		end
		local active = getCurrentThemeName()
		local def = getDefaultThemeName()
		local badgeText = (active == def) and (active .. " (Default)") or (active .. " / " .. def)
		statusElem:Set(badgeText, tone or "Accent")
	end

	local function syncColorPickersFromTheme(themeName)
		local tbl = getThemeTable(themeName)
		customColors.Accent = colorFromTheme(tbl, "Accent", "#F5F5F7")
		customColors.Background = colorFromTheme(tbl, "Background", "#0C0C0E")
		customColors.ElementBackground = colorFromTheme(tbl, "ElementBackground", "#141417")
		if colorPickers.Accent and colorPickers.Accent.Update then
			colorPickers.Accent:Update(customColors.Accent)
		end
		if colorPickers.Background and colorPickers.Background.Update then
			colorPickers.Background:Update(customColors.Background)
		end
		if colorPickers.ElementBackground and colorPickers.ElementBackground.Update then
			colorPickers.ElementBackground:Update(customColors.ElementBackground)
		end
	end

	local function resolveTargetName()
		local typed = nameInput and trim(nameInput.Value) or ""
		if typed ~= "" then
			return typed
		end
		local sel = trim(selectedName)
		if sel ~= "" then
			return sel
		end
		return getCurrentThemeName()
	end

	local function handleError(title, err, defaultErr)
		local msg = tostring(err or defaultErr or "Operation failed")
		addLog(msg, "Danger")
		updateStatus(msg, "Danger")
		notify(title, msg, 4, "alert-circle")
	end

	if ElementsModule and ElementsModule.Load then
		ElementsModule.Load(
			inner,
			BodyFrame,
			ElementsModule.Elements,
			Window,
			ArkxiUI,
			nil,
			ElementsModule,
			Config.UIScale,
			inner
		)
	end

	local function buildControls()
		if not inner.Status then
			return
		end

		statusElem = inner:Status({
			Style = "Badge",
			Title = "Active / Default",
			Value = getCurrentThemeName(),
			Tone = "Accent",
		})
		updateStatus()

		local initList = getThemeList()
		if not containsName(initList, selectedName) then
			selectedName = initList[1]
		end

		if inner.Dropdown then
			themeDropdown = inner:Dropdown({
				Title = "Themes",
				Values = initList,
				Value = selectedName,
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if type(v) == "string" and v ~= "" then
						selectedName = v
						if nameInput and nameInput.Set then
							nameInput:Set(v, false, true)
						end
						syncColorPickersFromTheme(v)
					end
				end,
			})
		end

		if inner.Input then
			nameInput = inner:Input({
				Title = "Theme Name",
				Placeholder = "Enter theme name...",
				Value = selectedName,
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					local clean = trim(v)
					if clean ~= "" then
						selectedName = clean
					end
				end,
			})
		end

		if ShowCustomColors and inner.Colorpicker then
			colorPickers.Accent = inner:Colorpicker({
				Title = "Accent Color",
				Default = customColors.Accent,
				Callback = function(c)
					if destroyed or suppress then
						return
					end
					if typeof(c) == "Color3" then
						customColors.Accent = c
					end
				end,
			})
			colorPickers.Background = inner:Colorpicker({
				Title = "Background Color",
				Default = customColors.Background,
				Callback = function(c)
					if destroyed or suppress then
						return
					end
					if typeof(c) == "Color3" then
						customColors.Background = c
					end
				end,
			})
			colorPickers.ElementBackground = inner:Colorpicker({
				Title = "Element Background",
				Default = customColors.ElementBackground,
				Callback = function(c)
					if destroyed or suppress then
						return
					end
					if typeof(c) == "Color3" then
						customColors.ElementBackground = c
					end
				end,
			})
		end

		if inner.ButtonRow then
			actionRow1 = inner:ButtonRow({
				Buttons = {
					{
						Title = "Load/Apply",
						Variant = "Primary",
						Callback = function()
							if destroyed then
								return
							end
							local target = resolveTargetName()
							local ok, resOrErr
							if ArkxiUI and type(ArkxiUI.LoadTheme) == "function" then
								resOrErr = nil
								local loaded, err = ArkxiUI:LoadTheme(target, true)
								ok = loaded ~= nil
								resOrErr = err
							elseif ArkxiUI and type(ArkxiUI.SetTheme) == "function" then
								local applied = ArkxiUI:SetTheme(target)
								ok = applied ~= nil
								resOrErr = ok and nil or "Theme not found"
							else
								ok, resOrErr = false, "Theme API unavailable"
							end
							if ok then
								selectedName = target
								ThemeManager:Refresh()
								local msg = "Applied theme: " .. target
								addLog(msg, "Success")
								notify("Theme Manager", msg, 3)
							else
								handleError("Load Theme Failed", resOrErr, "Theme not found")
							end
						end,
					},
					{
						Title = "Create",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							local target = resolveTargetName()
							if not ArkxiUI or type(ArkxiUI.CreateTheme) ~= "function" then
								handleError("Create Theme Failed", "Theme API unavailable")
								return
							end
							local overrides = nil
							if ShowCustomColors then
								overrides = {
									Accent = customColors.Accent,
									Background = customColors.Background,
									ElementBackground = customColors.ElementBackground,
								}
							end
							local created, err = ArkxiUI:CreateTheme(target, overrides, getCurrentThemeName())
							if created then
								selectedName = created.Name or target
								if type(ArkxiUI.SetTheme) == "function" then
									ArkxiUI:SetTheme(selectedName)
								end
								ThemeManager:Refresh()
								local msg = "Created theme: " .. selectedName
								addLog(msg, "Success")
								notify("Theme Manager", msg, 3)
							else
								handleError("Create Theme Failed", err, "Failed to create theme")
							end
						end,
					},
					{
						Title = "Save",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							local target = resolveTargetName()
							if not ArkxiUI or type(ArkxiUI.SaveTheme) ~= "function" then
								handleError("Save Theme Failed", "Theme API unavailable")
								return
							end
							local themeToSave = getThemeTable(target)
							local isBuiltin = ArkxiUI._builtinThemes and ArkxiUI._builtinThemes[target]
							if themeToSave and ShowCustomColors and not isBuiltin and themeToSave.Name == target then
								themeToSave.Accent = customColors.Accent
								themeToSave.Background = customColors.Background
								themeToSave.ElementBackground = customColors.ElementBackground
							end
							local ok, err = ArkxiUI:SaveTheme(target, (themeToSave and themeToSave.Name == target) and themeToSave or nil)
							if ok then
								selectedName = target
								ThemeManager:Refresh()
								local msg = "Saved theme: " .. target
								addLog(msg, "Success")
								notify("Theme Manager", msg, 3)
							else
								handleError("Save Theme Failed", err, "Failed to save theme")
							end
						end,
					},
				},
			})

			actionRow2 = inner:ButtonRow({
				Buttons = {
					{
						Title = "Set Default",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							local target = resolveTargetName()
							if not ArkxiUI or type(ArkxiUI.SetDefaultTheme) ~= "function" then
								handleError("Set Default Failed", "Theme API unavailable")
								return
							end
							local ok, err = ArkxiUI:SetDefaultTheme(target)
							if ok then
								selectedName = target
								ThemeManager:Refresh()
								local msg = "Default theme set: " .. target
								addLog(msg, "Success")
								notify("Theme Manager", msg, 3)
							else
								handleError("Set Default Failed", err, "Failed to set default theme")
							end
						end,
					},
					{
						Title = "Delete",
						Variant = "Danger",
						Callback = function()
							if destroyed then
								return
							end
							local target = resolveTargetName()
							if not ArkxiUI or type(ArkxiUI.DeleteTheme) ~= "function" then
								handleError("Delete Theme Failed", "Theme API unavailable")
								return
							end
							local ok, err = ArkxiUI:DeleteTheme(target)
							if ok then
								selectedName = getCurrentThemeName()
								ThemeManager:Refresh()
								local msg = "Deleted theme: " .. target
								addLog(msg, "Warning")
								notify("Theme Manager", msg, 3)
							else
								handleError("Delete Blocked", err, "Cannot delete theme")
							end
						end,
					},
					{
						Title = "Refresh",
						Variant = "Ghost",
						Callback = function()
							if destroyed then
								return
							end
							ThemeManager:Refresh()
							addLog("Refreshed theme list", "TextSecondary")
						end,
					},
				},
			})
		end

		if ShowLog and inner.Log then
			logElem = inner:Log({
				Title = "History",
				MaxRows = 4,
				MaxEntries = 30,
				ShowClear = true,
			})
		end
	end

	buildControls()
	suppress = false

	function ThemeManager:Refresh()
		if destroyed then
			return ThemeManager
		end
		local prevSuppress = suppress
		suppress = true
		local list = getThemeList()
		if not containsName(list, selectedName) then
			local cur = getCurrentThemeName()
			selectedName = containsName(list, cur) and cur or list[1]
		end
		setDropdownSilent(themeDropdown, list, selectedName)
		if nameInput and nameInput.Set then
			nameInput:Set(selectedName, false, true)
		end
		syncColorPickersFromTheme(selectedName)
		updateStatus()
		suppress = prevSuppress
		return ThemeManager
	end

	function ThemeManager:GetSelected()
		return selectedName
	end

	function ThemeManager:SetTitle(t)
		if destroyed then
			return ThemeManager
		end
		ThemeManager.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return ThemeManager
	end

	function ThemeManager:SetDesc(d)
		if destroyed then
			return ThemeManager
		end
		ThemeManager.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return ThemeManager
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
		if OutlineFrame and Creator.CancelTweens then
			Creator.CancelTweens(OutlineFrame)
		end
		if inner.Elements then
			local snapshot = {}
			for i = 1, #inner.Elements do
				snapshot[i] = inner.Elements[i]
			end
			for i = #snapshot, 1, -1 do
				local el = snapshot[i]
				if el and el.Destroy then
					pcall(el.Destroy, el)
				end
			end
			for i = #inner.Elements, 1, -1 do
				inner.Elements[i] = nil
			end
		end
		purgeCreatorRefs(OutlineFrame)
		purgeCreatorRefs(TitleLabel)
		purgeCreatorRefs(DescLabel)
		purgeCreatorRefs(Main)
	end

	local setTitleImpl = ThemeManager.SetTitle
	local setDescImpl = ThemeManager.SetDesc
	local ThemeManagerFrame
	ThemeManagerFrame = {
		UIElements = {
			Main = Main,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			Body = BodyFrame,
			Status = statusElem,
			Dropdown = themeDropdown,
			NameInput = nameInput,
			Colorpickers = colorPickers,
			ActionRow1 = actionRow1,
			ActionRow2 = actionRow2,
			Log = logElem,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(ThemeManager, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(ThemeManager, d)
		end,
		Highlight = function()
			if destroyed or not OutlineFrame then
				return
			end
			local origColor = getThemeColor("Outline", "#2E2E33")
			local flashColor = getThemeColor("Text", "#F5F5F7")
			OutlineFrame.ImageColor3 = flashColor
			OutlineFrame.ImageTransparency = 0
			if not isReducedMotion(ArkxiUI) then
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
				ThemeManagerFrame.Index or ThemeManager.Index,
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

	function ThemeManager:Destroy()
		ThemeManagerFrame:Destroy()
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not Main or not Main.Parent then
			cleanup()
			return
		end
		if not suppress then
			updateStatus()
		end
	end)

	trackSignal(Main.Destroying, cleanup)

	ThemeManager.ThemeManagerFrame = ThemeManagerFrame
	ThemeManager.UIElements = ThemeManagerFrame.UIElements
	ThemeManager.ElementFrame = Main

	return ThemeManager.__type, ThemeManager
end

return Element
