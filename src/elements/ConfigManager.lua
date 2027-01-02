local Creator = require("../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local EMPTY_VALUE = "(none)"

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

local function containsName(list, target)
	if not target or target == "" then
		return false
	end
	for i = 1, #list do
		if list[i] == target then
			return true
		end
	end
	return false
end

function Element:New(Config)
	Config = Config or {}
	local Window = Config.Window or {}
	local ArkxiUI = Config.ArkxiUI
	local ElementsModule = Config.ElementsModule
	local ElementConfig = Window.ElementConfig or {}
	local Corner = ElementConfig.UICorner or 10
	local ShowLog = Config.ShowLog ~= false

	local ConfigManagerElem = {
		__type = "ConfigManager",
		Title = Config.Title or "Config Manager",
		Desc = Config.Desc or nil,
		ShowLog = ShowLog,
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

	local function getCM()
		local cm = Window and Window.ConfigManager
		if type(cm) == "table" then
			return cm
		end
		return nil
	end

	local function listConfigs()
		local cm = getCM()
		if not cm or type(cm.AllConfigs) ~= "function" then
			return {}
		end
		local ok, files = pcall(cm.AllConfigs, cm)
		if not ok or type(files) ~= "table" then
			return {}
		end
		local out = {}
		for i = 1, #files do
			if type(files[i]) == "string" and files[i] ~= "" then
				out[#out + 1] = files[i]
			end
		end
		table.sort(out)
		return out
	end

	local function getCurrentConfigName()
		local cur = Window and Window.CurrentConfig
		if type(cur) == "table" then
			if type(cur.Name) == "string" and cur.Name ~= "" then
				return cur.Name
			end
			if type(cur.Path) == "string" then
				local parsed = cur.Path:match("([^\\/]+)%.json$")
				if parsed then
					return parsed
				end
			end
		end
		return nil
	end

	local function getAutoLoadCount()
		local cm = getCM()
		if not cm or type(cm.GetAutoLoadConfigs) ~= "function" then
			return 0
		end
		local ok, list = pcall(cm.GetAutoLoadConfigs, cm)
		if ok and type(list) == "table" then
			return #list
		end
		return 0
	end

	local function getConfigAutoLoad(name)
		if not name or name == "" then
			return false
		end
		local cm = getCM()
		if not cm then
			return false
		end
		local cur = Window and Window.CurrentConfig
		if type(cur) == "table" and cur.Name == name then
			return cur.AutoLoad == true
		end
		local mod = nil
		if type(cm.GetConfig) == "function" then
			local ok, res = pcall(cm.GetConfig, cm, name)
			if ok then
				mod = res
			end
		elseif type(cm.Configs) == "table" then
			mod = cm.Configs[name]
		end
		return type(mod) == "table" and mod.AutoLoad == true
	end

	local function ensureConfigModule(cm, name)
		local cur = Window and Window.CurrentConfig
		if type(cur) == "table" and cur.Name == name and type(cur.Save) == "function" and type(cur.Load) == "function" then
			return cur
		end
		if type(cm.Configs) == "table" then
			local existing = cm.Configs[name]
			if type(existing) == "table" and type(existing.Save) == "function" and type(existing.Load) == "function" then
				return existing
			end
		end
		if type(cm.CreateConfig) == "function" then
			return cm:CreateConfig(name)
		end
		return nil, "ConfigManager cannot create config"
	end

	local initialList = listConfigs()
	local selectedName = getCurrentConfigName() or (initialList[1] or "")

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
		Name = "ConfigManagerCard",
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

	local hasTitle = ConfigManagerElem.Title ~= nil and tostring(ConfigManagerElem.Title) ~= ""
	local hasDesc = ConfigManagerElem.Desc ~= nil and tostring(ConfigManagerElem.Desc) ~= ""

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
		Text = hasTitle and tostring(ConfigManagerElem.Title) or "",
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
		Text = hasDesc and tostring(ConfigManagerElem.Desc) or "",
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
		local tOk = ConfigManagerElem.Title ~= nil and tostring(ConfigManagerElem.Title) ~= ""
		local dOk = ConfigManagerElem.Desc ~= nil and tostring(ConfigManagerElem.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk
	end

	local inner = {
		__type = "ConfigManagerInner",
		Elements = {},
		UIElements = (Config.Tab and Config.Tab.UIElements) or {},
	}

	local statusElem, configDropdown, nameInput, renameInput, autoLoadToggle, logElem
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
		if not getCM() then
			statusElem:Set("Unavailable (Studio/no FS)", "Warning")
			return
		end
		local cur = getCurrentConfigName()
		local autoCount = getAutoLoadCount()
		local text = (cur or "none") .. " · AutoLoad: " .. tostring(autoCount)
		statusElem:Set(text, cur and "Success" or "TextSecondary")
	end

	local function resolveTargetName()
		local typed = nameInput and trim(nameInput.Value) or ""
		if typed ~= "" and typed ~= EMPTY_VALUE then
			return typed
		end
		local sel = trim(selectedName)
		if sel ~= "" and sel ~= EMPTY_VALUE then
			return sel
		end
		return getCurrentConfigName() or ""
	end

	local function handleError(title, err, defaultErr)
		local msg = tostring(err or defaultErr or "Operation failed")
		addLog(msg, "Danger")
		updateStatus(msg, "Danger")
		notify(title, msg, 4, "alert-circle")
	end

	local function requireCM(actionTitle)
		local cm = getCM()
		if not cm then
			local msg = "Unavailable (Studio/no FS)"
			addLog(msg, "Warning")
			updateStatus(msg, "Warning")
			notify(actionTitle or "Config Manager", msg, 3, "alert-circle")
			return nil
		end
		return cm
	end

	local function syncToggleSilent(val)
		if autoLoadToggle and autoLoadToggle.Set then
			local prev = suppress
			suppress = true
			autoLoadToggle:Set(val == true, false, false)
			suppress = prev
		end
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
			Style = "Row",
			Title = "Config",
			Value = "Unavailable (Studio/no FS)",
			Tone = "Warning",
		})
		updateStatus()

		local values = (#initialList > 0) and initialList or { EMPTY_VALUE }
		local ddVal = (#initialList > 0 and containsName(initialList, selectedName)) and selectedName or values[1]

		if inner.Dropdown then
			configDropdown = inner:Dropdown({
				Title = "Configs",
				Values = values,
				Value = ddVal,
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if type(v) == "string" and v ~= "" and v ~= EMPTY_VALUE then
						selectedName = v
						if nameInput and nameInput.Set then
							nameInput:Set(v, false, true)
						end
						syncToggleSilent(getConfigAutoLoad(v))
					end
				end,
			})
		end

		if inner.Input then
			nameInput = inner:Input({
				Title = "Config Name",
				Placeholder = "Save / create config name...",
				Value = selectedName,
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					local clean = trim(v)
					if clean ~= "" and clean ~= EMPTY_VALUE then
						selectedName = clean
					end
				end,
			})

			renameInput = inner:Input({
				Title = "New Name",
				Placeholder = "Rename target name...",
				Value = "",
				Callback = function() end,
			})
		end

		if inner.Toggle then
			autoLoadToggle = inner:Toggle({
				Title = "AutoLoad",
				Desc = "Load selected config on startup",
				Value = getConfigAutoLoad(selectedName),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					local cm = requireCM("AutoLoad")
					if not cm then
						syncToggleSilent(false)
						return
					end
					local target = resolveTargetName()
					if target == "" then
						handleError("AutoLoad Failed", "No config selected")
						syncToggleSilent(false)
						return
					end
					local cfg, err = ensureConfigModule(cm, target)
					if not cfg or type(cfg.SetAutoLoad) ~= "function" then
						handleError("AutoLoad Failed", err, "Failed to access config")
						syncToggleSilent(false)
						return
					end
					cfg:SetAutoLoad(v == true)
					if type(cfg.Save) == "function" then
						local okSave, saveErr = pcall(cfg.Save, cfg)
						if not okSave then
							handleError("AutoLoad Save Failed", saveErr, "Failed to save config")
							return
						end
					end
					selectedName = target
					updateStatus()
					local msg = "AutoLoad " .. (v and "enabled" or "disabled") .. ": " .. target
					addLog(msg, v and "Success" or "TextSecondary")
				end,
			})
		end

		if inner.ButtonRow then
			actionRow1 = inner:ButtonRow({
				Buttons = {
					{
						Title = "Save",
						Variant = "Primary",
						Callback = function()
							if destroyed then
								return
							end
							local cm = requireCM("Save Config")
							if not cm then
								return
							end
							local target = resolveTargetName()
							if target == "" then
								handleError("Save Config Failed", "Enter a config name")
								return
							end
							local cfg, err = ensureConfigModule(cm, target)
							if not cfg or type(cfg.Save) ~= "function" then
								handleError("Save Config Failed", err, "Failed to prepare config")
								return
							end
							local ok, saveErr = pcall(cfg.Save, cfg)
							if ok then
								selectedName = target
								ConfigManagerElem:Refresh()
								local msg = "Saved config: " .. target
								addLog(msg, "Success")
								notify("Config Manager", msg, 3)
							else
								handleError("Save Config Failed", saveErr, "Failed to save config")
							end
						end,
					},
					{
						Title = "Load",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							local cm = requireCM("Load Config")
							if not cm then
								return
							end
							local target = resolveTargetName()
							if target == "" then
								handleError("Load Config Failed", "Select a config to load")
								return
							end
							local cfg, err = ensureConfigModule(cm, target)
							if not cfg or type(cfg.Load) ~= "function" then
								handleError("Load Config Failed", err, "Failed to open config")
								return
							end
							local ok, res, loadErr = pcall(cfg.Load, cfg)
							if ok and res ~= false then
								selectedName = target
								ConfigManagerElem:Refresh()
								local msg = "Loaded config: " .. target
								addLog(msg, "Success")
								notify("Config Manager", msg, 3)
							else
								handleError("Load Config Failed", ok and loadErr or res, "Config failed to load")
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
							local cm = requireCM("Create Config")
							if not cm then
								return
							end
							local target = resolveTargetName()
							if target == "" then
								handleError("Create Config Failed", "Enter a config name")
								return
							end
							if type(cm.CreateConfig) ~= "function" then
								handleError("Create Config Failed", "CreateConfig unavailable")
								return
							end
							local wantAuto = autoLoadToggle and autoLoadToggle.Value == true or false
							local cfg, err = cm:CreateConfig(target, wantAuto)
							if cfg then
								if wantAuto and type(cfg.SetAutoLoad) == "function" then
									cfg:SetAutoLoad(true)
								end
								if type(cfg.Save) == "function" then
									pcall(cfg.Save, cfg)
								end
								selectedName = cfg.Name or target
								ConfigManagerElem:Refresh()
								local msg = "Created config: " .. selectedName
								addLog(msg, "Success")
								notify("Config Manager", msg, 3)
							else
								handleError("Create Config Failed", err, "Failed to create config")
							end
						end,
					},
				},
			})

			actionRow2 = inner:ButtonRow({
				Buttons = {
					{
						Title = "Rename",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							local cm = requireCM("Rename Config")
							if not cm then
								return
							end
							local oldName = resolveTargetName()
							local newName = renameInput and trim(renameInput.Value) or ""
							if oldName == "" then
								handleError("Rename Failed", "Select a config to rename")
								return
							end
							if newName == "" then
								handleError("Rename Failed", "Enter a new config name")
								return
							end
							if type(cm.RenameConfig) ~= "function" then
								handleError("Rename Failed", "RenameConfig unavailable")
								return
							end
							local ok, msg = cm:RenameConfig(oldName, newName)
							if ok then
								selectedName = newName
								if renameInput and renameInput.Set then
									renameInput:Set("", false, true)
								end
								ConfigManagerElem:Refresh()
								local info = "Renamed: " .. oldName .. " -> " .. newName
								addLog(info, "Success")
								notify("Config Manager", info, 3)
							else
								handleError("Rename Failed", msg, "Failed to rename config")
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
							local cm = requireCM("Delete Config")
							if not cm then
								return
							end
							local target = resolveTargetName()
							if target == "" then
								handleError("Delete Failed", "Select a config to delete")
								return
							end
							if type(cm.DeleteConfig) ~= "function" then
								handleError("Delete Failed", "DeleteConfig unavailable")
								return
							end
							local ok, msg = cm:DeleteConfig(target)
							if ok then
								if selectedName == target then
									selectedName = getCurrentConfigName() or ""
								end
								ConfigManagerElem:Refresh()
								local info = "Deleted config: " .. target
								addLog(info, "Warning")
								notify("Config Manager", info, 3)
							else
								handleError("Delete Failed", msg, "Failed to delete config")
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
							ConfigManagerElem:Refresh()
							addLog("Refreshed config list", "TextSecondary")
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

	function ConfigManagerElem:Refresh()
		if destroyed then
			return ConfigManagerElem
		end
		local prevSuppress = suppress
		suppress = true
		local list = listConfigs()
		if #list == 0 then
			if not getCurrentConfigName() then
				selectedName = ""
			end
			setDropdownSilent(configDropdown, { EMPTY_VALUE }, EMPTY_VALUE)
		else
			if not containsName(list, selectedName) then
				local cur = getCurrentConfigName()
				selectedName = (cur and containsName(list, cur)) and cur or list[1]
			end
			setDropdownSilent(configDropdown, list, selectedName)
		end
		if nameInput and nameInput.Set then
			nameInput:Set(selectedName, false, true)
		end
		syncToggleSilent(getConfigAutoLoad(selectedName))
		updateStatus()
		suppress = prevSuppress
		return ConfigManagerElem
	end

	function ConfigManagerElem:GetSelected()
		if selectedName == "" or selectedName == EMPTY_VALUE then
			return nil
		end
		return selectedName
	end

	function ConfigManagerElem:SetTitle(t)
		if destroyed then
			return ConfigManagerElem
		end
		ConfigManagerElem.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return ConfigManagerElem
	end

	function ConfigManagerElem:SetDesc(d)
		if destroyed then
			return ConfigManagerElem
		end
		ConfigManagerElem.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return ConfigManagerElem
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

	local setTitleImpl = ConfigManagerElem.SetTitle
	local setDescImpl = ConfigManagerElem.SetDesc
	local ConfigManagerFrame
	ConfigManagerFrame = {
		UIElements = {
			Main = Main,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			Body = BodyFrame,
			Status = statusElem,
			Dropdown = configDropdown,
			NameInput = nameInput,
			RenameInput = renameInput,
			AutoLoadToggle = autoLoadToggle,
			ActionRow1 = actionRow1,
			ActionRow2 = actionRow2,
			Log = logElem,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(ConfigManagerElem, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(ConfigManagerElem, d)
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
				ConfigManagerFrame.Index or ConfigManagerElem.Index,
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

	function ConfigManagerElem:Destroy()
		ConfigManagerFrame:Destroy()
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

	ConfigManagerElem.ConfigManagerFrame = ConfigManagerFrame
	ConfigManagerElem.UIElements = ConfigManagerFrame.UIElements
	ConfigManagerElem.ElementFrame = Main

	return ConfigManagerElem.__type, ConfigManagerElem
end

return Element
