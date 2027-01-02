local Creator = require("../modules/Creator")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local DEFAULT_DENSITIES = { "Compact", "Default", "Comfortable" }
local DEFAULT_DRAG_STYLES = { "Outline", "Brackets", "Ghost", "Frame", "Off" }
local DEFAULT_MATERIAL_PROFILES = {
	"Solid Surface",
	"Clear Glass",
	"Frosted Glass",
	"Dark Glass",
	"Performance Mode",
}

local function trim(s)
	if s == nil then
		return ""
	end
	return (tostring(s):match("^%s*(.-)%s*$")) or ""
end

local function clamp(val, minVal, maxVal)
	if val < minVal then
		return minVal
	end
	if val > maxVal then
		return maxVal
	end
	return val
end

local function copyArray(src, fallback)
	local out = {}
	if type(src) == "table" and #src > 0 then
		for i = 1, #src do
			out[i] = src[i]
		end
		return out
	end
	for i = 1, #fallback do
		out[i] = fallback[i]
	end
	return out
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

	local SettingsPanel = {
		__type = "SettingsPanel",
		Title = Config.Title or "Appearance & Settings",
		Desc = Config.Desc or nil,
		UIElements = {},
		Index = Config.Index,
	}

	local destroyed = false
	local suppress = true
	local conns = {}

	local function trackSignal(sig, fn)
		if not sig then
			return nil
		end
		local conn = Creator.AddSignal(sig, fn)
		conns[#conns + 1] = conn
		return conn
	end

	local function readUIScale()
		local raw = nil
		if Window then
			if type(Window._userScale) == "number" then
				raw = Window._userScale
			elseif type(Window.GetUIScale) == "function" then
				local ok, v = pcall(Window.GetUIScale, Window)
				if ok and type(v) == "number" then
					raw = v
				end
			end
		end
		if raw == nil and ArkxiUI and type(ArkxiUI.UIScale) == "number" then
			raw = ArkxiUI.UIScale
		end
		return clamp(tonumber(raw) or 1, 0.70, 1.35)
	end

	local function readDensity()
		if Window then
			if type(Window.GetDensity) == "function" then
				local ok, v = pcall(Window.GetDensity, Window)
				if ok and type(v) == "string" and v ~= "" then
					return v
				end
			end
			if type(Window.Density) == "string" and Window.Density ~= "" then
				return Window.Density
			end
		end
		return "Default"
	end

	local function readRoundness()
		local raw = nil
		if Window then
			if type(Window.GetRoundness) == "function" then
				local ok, v = pcall(Window.GetRoundness, Window)
				if ok and type(v) == "number" then
					raw = v
				end
			end
			if raw == nil and type(Window.Roundness) == "number" then
				raw = Window.Roundness
			end
		end
		if raw == nil and ArkxiUI then
			if type(ArkxiUI.GetRoundness) == "function" then
				local ok, v = pcall(ArkxiUI.GetRoundness, ArkxiUI)
				if ok and type(v) == "number" then
					raw = v
				end
			end
			if raw == nil and type(ArkxiUI.Roundness) == "number" then
				raw = ArkxiUI.Roundness
			end
		end
		return clamp(tonumber(raw) or 1.0, 0.0, 1.5)
	end

	local function readDragStyles()
		return copyArray((Window and Window.DragStyles) or (ArkxiUI and ArkxiUI.DragStyles), DEFAULT_DRAG_STYLES)
	end

	local function readDragStyle()
		if Window and type(Window.DragStyle) == "string" and Window.DragStyle ~= "" then
			return Window.DragStyle
		end
		return "Off"
	end

	local function readMaterialProfiles()
		if ArkxiUI and type(ArkxiUI.GetMaterialProfiles) == "function" then
			local ok, list = pcall(ArkxiUI.GetMaterialProfiles, ArkxiUI)
			if ok and type(list) == "table" and #list > 0 then
				return copyArray(list, DEFAULT_MATERIAL_PROFILES)
			end
		end
		return copyArray(ArkxiUI and ArkxiUI.MaterialProfileOrder, DEFAULT_MATERIAL_PROFILES)
	end

	local function readMaterialProfile()
		if ArkxiUI and type(ArkxiUI.MaterialProfileName) == "string" and ArkxiUI.MaterialProfileName ~= "" then
			return ArkxiUI.MaterialProfileName
		end
		if Window and type(Window.MaterialProfile) == "string" and Window.MaterialProfile ~= "" then
			return Window.MaterialProfile
		end
		return "Solid Surface"
	end

	local function readGlassAlpha()
		if Window and type(Window.GlassAlpha) == "number" then
			return clamp(Window.GlassAlpha, 0, 0.9)
		end
		if ArkxiUI and type(ArkxiUI.AcrylicEngine) == "table" and type(ArkxiUI.AcrylicEngine._glassAlpha) == "number" then
			return clamp(ArkxiUI.AcrylicEngine._glassAlpha, 0, 0.9)
		end
		if ArkxiUI and type(ArkxiUI.GlassAlpha) == "number" then
			return clamp(ArkxiUI.GlassAlpha, 0, 0.9)
		end
		if ArkxiUI and ArkxiUI.Transparent == true and type(ArkxiUI.TransparencyValue) == "number" then
			return clamp(ArkxiUI.TransparencyValue, 0, 0.9)
		end
		return 0
	end

	local function readBgImage()
		if Window and type(Window.BackgroundImage) == "string" then
			return Window.BackgroundImage
		end
		return ""
	end

	local function readReducedMotion()
		if ArkxiUI then
			if type(ArkxiUI.IsReducedMotion) == "function" then
				local ok, v = pcall(ArkxiUI.IsReducedMotion, ArkxiUI)
				if ok then
					return v == true
				end
			end
			if type(ArkxiUI.ReducedMotion) == "boolean" then
				return ArkxiUI.ReducedMotion
			end
		end
		return false
	end

	local function readHighContrast()
		if ArkxiUI then
			if type(ArkxiUI.IsHighContrast) == "function" then
				local ok, v = pcall(ArkxiUI.IsHighContrast, ArkxiUI)
				if ok then
					return v == true
				end
			end
			if type(ArkxiUI.HighContrast) == "boolean" then
				return ArkxiUI.HighContrast
			end
		end
		return false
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

	local Main, MainTable = NewRoundFrame(Corner, "Squircle", {
		Name = "SettingsPanelCard",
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

	local hasTitle = SettingsPanel.Title ~= nil and tostring(SettingsPanel.Title) ~= ""
	local hasDesc = SettingsPanel.Desc ~= nil and tostring(SettingsPanel.Desc) ~= ""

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
		Text = hasTitle and tostring(SettingsPanel.Title) or "",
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
		Text = hasDesc and tostring(SettingsPanel.Desc) or "",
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
		local tOk = SettingsPanel.Title ~= nil and tostring(SettingsPanel.Title) ~= ""
		local dOk = SettingsPanel.Desc ~= nil and tostring(SettingsPanel.Desc) ~= ""
		TitleLabel.Visible = tOk
		DescLabel.Visible = dOk
		HeaderFrame.Visible = tOk or dOk
	end

	local inner = {
		__type = "SettingsPanelInner",
		Elements = {},
		UIElements = (Config.Tab and Config.Tab.UIElements) or {},
	}

	local scaleSlider, densityDropdown, radiusSlider, dragDropdown
	local materialDropdown, glassSlider, bgInput, bgActionRow
	local reducedToggle, contrastToggle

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
		if inner.Slider then
			scaleSlider = inner:Slider({
				Title = "UI Scale",
				Step = 0.05,
				Value = {
					Min = 0.70,
					Max = 1.35,
					Default = readUIScale(),
				},
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if Window and type(Window.SetUIScale) == "function" then
						Window:SetUIScale(v)
					end
				end,
			})
		end

		if inner.Dropdown then
			densityDropdown = inner:Dropdown({
				Title = "Density",
				Values = copyArray(nil, DEFAULT_DENSITIES),
				Value = readDensity(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if Window and type(Window.SetDensity) == "function" then
						Window:SetDensity(v)
					end
				end,
			})
		end

		if inner.Slider then
			radiusSlider = inner:Slider({
				Title = "Corner Radius",
				Step = 0.05,
				Value = {
					Min = 0.0,
					Max = 1.5,
					Default = readRoundness(),
				},
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if Window and type(Window.SetCornerRadius) == "function" then
						Window:SetCornerRadius(v)
					elseif ArkxiUI and type(ArkxiUI.SetCornerRadius) == "function" then
						ArkxiUI:SetCornerRadius(v)
					end
				end,
			})
		end

		if inner.Dropdown then
			dragDropdown = inner:Dropdown({
				Title = "Drag Style",
				Values = readDragStyles(),
				Value = readDragStyle(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if Window and type(Window.SetDragStyle) == "function" then
						Window:SetDragStyle(v)
					end
				end,
			})

			materialDropdown = inner:Dropdown({
				Title = "Material Profile",
				Values = readMaterialProfiles(),
				Value = readMaterialProfile(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if ArkxiUI and type(ArkxiUI.SetMaterialProfile) == "function" then
						ArkxiUI:SetMaterialProfile(v)
					elseif Window and type(Window.SetMaterialProfile) == "function" then
						Window:SetMaterialProfile(v)
					end
				end,
			})
		end

		if inner.Slider then
			glassSlider = inner:Slider({
				Title = "Glass Transparency",
				Step = 0.05,
				Value = {
					Min = 0,
					Max = 0.9,
					Default = readGlassAlpha(),
				},
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if ArkxiUI and type(ArkxiUI.SetGlassAlpha) == "function" then
						ArkxiUI:SetGlassAlpha(v)
					elseif Window and type(Window.SetGlassAlpha) == "function" then
						Window:SetGlassAlpha(v)
					end
				end,
			})
		end

		if inner.Input then
			bgInput = inner:Input({
				Title = "Background Image URL",
				Placeholder = "Blank = none",
				Value = readBgImage(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					local clean = trim(v)
					if Window and type(Window.SetBackgroundImage) == "function" then
						Window:SetBackgroundImage(clean)
					end
				end,
			})
		end

		if inner.ButtonRow then
			bgActionRow = inner:ButtonRow({
				Buttons = {
					{
						Title = "Clear Background",
						Variant = "Secondary",
						Callback = function()
							if destroyed then
								return
							end
							if bgInput and bgInput.Set then
								bgInput:Set("", false, true)
							end
							if Window and type(Window.SetBackgroundImage) == "function" then
								Window:SetBackgroundImage("")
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
							SettingsPanel:Refresh()
						end,
					},
				},
			})
		end

		if inner.Toggle then
			reducedToggle = inner:Toggle({
				Title = "Reduced Motion",
				Desc = "Disable non-essential animations",
				Value = readReducedMotion(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if ArkxiUI and type(ArkxiUI.SetReducedMotion) == "function" then
						ArkxiUI:SetReducedMotion(v == true)
					elseif ArkxiUI then
						ArkxiUI.ReducedMotion = (v == true)
					end
				end,
			})

			contrastToggle = inner:Toggle({
				Title = "High Contrast",
				Desc = "Stronger borders and surface contrast",
				Value = readHighContrast(),
				Callback = function(v)
					if destroyed or suppress then
						return
					end
					if ArkxiUI and type(ArkxiUI.SetHighContrast) == "function" then
						ArkxiUI:SetHighContrast(v == true)
					elseif ArkxiUI then
						ArkxiUI.HighContrast = (v == true)
					end
				end,
			})
		end
	end

	buildControls()
	suppress = false

	function SettingsPanel:Refresh()
		if destroyed then
			return SettingsPanel
		end
		local prevSuppress = suppress
		suppress = true
		if scaleSlider and scaleSlider.Set then
			scaleSlider:Set(readUIScale())
		end
		setDropdownSilent(densityDropdown, copyArray(nil, DEFAULT_DENSITIES), readDensity())
		if radiusSlider and radiusSlider.Set then
			radiusSlider:Set(readRoundness())
		end
		setDropdownSilent(dragDropdown, readDragStyles(), readDragStyle())
		setDropdownSilent(materialDropdown, readMaterialProfiles(), readMaterialProfile())
		if glassSlider and glassSlider.Set then
			glassSlider:Set(readGlassAlpha())
		end
		if bgInput and bgInput.Set then
			bgInput:Set(readBgImage(), false, true)
		end
		if reducedToggle and reducedToggle.Set then
			reducedToggle:Set(readReducedMotion(), false, false)
		end
		if contrastToggle and contrastToggle.Set then
			contrastToggle:Set(readHighContrast(), false, false)
		end
		suppress = prevSuppress
		return SettingsPanel
	end

	function SettingsPanel:SetTitle(t)
		if destroyed then
			return SettingsPanel
		end
		SettingsPanel.Title = t
		TitleLabel.Text = (t ~= nil) and tostring(t) or ""
		refreshHeaderVisibility()
		return SettingsPanel
	end

	function SettingsPanel:SetDesc(d)
		if destroyed then
			return SettingsPanel
		end
		SettingsPanel.Desc = d
		DescLabel.Text = (d ~= nil) and tostring(d) or ""
		refreshHeaderVisibility()
		return SettingsPanel
	end

	local function cleanup()
		if destroyed then
			return
		end
		destroyed = true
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

	local setTitleImpl = SettingsPanel.SetTitle
	local setDescImpl = SettingsPanel.SetDesc
	local SettingsPanelFrame
	SettingsPanelFrame = {
		UIElements = {
			Main = Main,
			Header = HeaderFrame,
			Title = TitleLabel,
			Desc = DescLabel,
			Body = BodyFrame,
			ScaleSlider = scaleSlider,
			DensityDropdown = densityDropdown,
			RadiusSlider = radiusSlider,
			DragDropdown = dragDropdown,
			MaterialDropdown = materialDropdown,
			GlassSlider = glassSlider,
			BgInput = bgInput,
			BgActionRow = bgActionRow,
			ReducedToggle = reducedToggle,
			ContrastToggle = contrastToggle,
		},
		Index = Config.Index,
		SetTitle = function(_, t)
			return setTitleImpl(SettingsPanel, t)
		end,
		SetDesc = function(_, d)
			return setDescImpl(SettingsPanel, d)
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
				SettingsPanelFrame.Index or SettingsPanel.Index,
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

	function SettingsPanel:Destroy()
		SettingsPanelFrame:Destroy()
	end

	trackSignal(Main.Destroying, cleanup)

	SettingsPanel.SettingsPanelFrame = SettingsPanelFrame
	SettingsPanel.UIElements = SettingsPanelFrame.UIElements
	SettingsPanel.ElementFrame = Main

	return SettingsPanel.__type, SettingsPanel
end

return Element
