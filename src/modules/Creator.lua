local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local LocalizationService = cloneref(game:GetService("LocalizationService"))
local HttpService = cloneref(game:GetService("HttpService"))

local DynamicShapeModule = require("./DynamicShape")

local RenderStepped = RunService.Heartbeat

local Icons = require("../Icons/Main-v2")

Icons.SetIconsType("solar")

local ArkxiUI

local Creator
Creator = {
	Font = "rbxassetid://12187365364",
	Localization = nil,
	CanDraggable = true,
	Theme = nil,
	Themes = nil,
	Icons = Icons,
	Signals = {},
	Objects = {},
	LocalizationObjects = {},
	UIScale = 1,
	FontObjects = {},
	Language = string.match(LocalizationService.SystemLocaleId, "^[a-z]+"),
	Request = http_request or (syn and syn.request) or request,
	DefaultProperties = {
		ScreenGui = {
			ResetOnSpawn = false,
			ZIndexBehavior = "Sibling",
		},
		CanvasGroup = {
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
		},
		Frame = {
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
		},
		TextLabel = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Text = "",
			RichText = true,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 14,
		},
		TextButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 14,
		},
		TextBox = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ClearTextOnFocus = false,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		ImageLabel = {
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
		},
		ImageButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			AutoButtonColor = false,
		},
		UIListLayout = {
			SortOrder = "LayoutOrder",
		},
		ScrollingFrame = {
			ScrollBarImageTransparency = 1,
			BorderSizePixel = 0,
		},
		VideoFrame = {
			BorderSizePixel = 0,
		},
	},
	Colors = {
		Red = "#e53935",
		Orange = "#f57c00",
		Green = "#43a047",
		Blue = "#039be5",
		White = "#ffffff",
		Grey = "#484848",
	},
	ThemeFallbacks = nil,
	--[[Shapes = {
		["Square"] = "rbxassetid://82909646051652",
		["Square-Outline"] = "rbxassetid://72946211851948",

		["Squircle"] = "rbxassetid://80999662900595",
		["SquircleOutline"] = "rbxassetid://117788349049947",
		["Squircle-Outline"] = "rbxassetid://117817408534198",

		["SquircleOutline2"] = "rbxassetid://117817408534198",

		["Shadow-sm"] = "rbxassetid://84825982946844",

		["Squircle-TL-TR"] = "rbxassetid://73569156276236",
		["Squircle-BL-BR"] = "rbxassetid://93853842912264",
		["Squircle-TL-TR-Outline"] = "rbxassetid://136702870075563",
		["Squircle-BL-BR-Outline"] = "rbxassetid://75035847706564",

		["Glass-0.7"] = "rbxassetid://79047752995006",
		["Glass-1"] = "rbxassetid://97324581055162",
		["Glass-1.4"] = "rbxassetid://95071123641270",
	},]]
	ThemeChangeCallbacks = {},
}

function Creator.Init(ArkxiUITable)
	ArkxiUI = ArkxiUITable

	Creator.ThemeFallbacks = require("../themes/Fallbacks")(Creator)

	Creator.UIScale = ArkxiUITable.UIScale

	DynamicShapeModule:Init(Creator)
end

local ActiveTweens = setmetatable({}, { __mode = "k" })

function Creator.SetUIScale(Scale)
	Scale = math.max(tonumber(Scale) or 1, 0.05)
	local changed = (Creator.UIScale ~= Scale)
	Creator.UIScale = Scale
	if ArkxiUI then
		ArkxiUI.UIScale = Scale
	end
	if changed and DynamicShapeModule and type(DynamicShapeModule.SyncAll) == "function" then
		DynamicShapeModule.SyncAll()
	end
	return Scale
end

function Creator.AddSignal(Signal, Function)
	local conn = Signal:Connect(Function)
	table.insert(Creator.Signals, conn)
	return conn
end

function Creator.RemoveSignal(conn)
	if not conn then
		return
	end
	for i = #Creator.Signals, 1, -1 do
		if Creator.Signals[i] == conn then
			table.remove(Creator.Signals, i)
			break
		end
	end
	pcall(function()
		conn:Disconnect()
	end)
end

function Creator.GetSignalCount()
	local n = #Creator.Signals
	for _ in pairs(Creator.ThemeChangeCallbacks) do
		n = n + 1
	end
	return n
end

function Creator.GetThemeCallbackCount()
	local n = 0
	for _ in pairs(Creator.ThemeChangeCallbacks) do
		n = n + 1
	end
	return n
end

function Creator.CancelTweens(Object)
	if not Object then
		return
	end
	local map = ActiveTweens[Object]
	if map then
		for prop, tw in pairs(map) do
			map[prop] = nil
			pcall(function()
				tw:Cancel()
			end)
		end
		ActiveTweens[Object] = nil
	end
end

function Creator.DisconnectAll()
	for i = #Creator.Signals, 1, -1 do
		local Connection = Creator.Signals[i]
		Creator.Signals[i] = nil
		if Connection then
			pcall(function() Connection:Disconnect() end)
		end
	end
	for obj, map in pairs(ActiveTweens) do
		for prop, tw in pairs(map) do
			map[prop] = nil
			pcall(function() tw:Cancel() end)
		end
		ActiveTweens[obj] = nil
	end
	Creator.ThemeChangeCallbacks = {}
	Creator.FontObjects = {}
	Creator.Objects = {}
	if DynamicShapeModule and type(DynamicShapeModule.ResetViewportWatch) == "function" then
		DynamicShapeModule.ResetViewportWatch()
	end
end

function Creator.SafeCallback(Function, ...)
	if not Function then
		return
	end

	local Success, Event = pcall(Function, ...)
	if not Success then
		if ArkxiUI and ArkxiUI.Window and ArkxiUI.Window.Debug then
			local _, i = Event:find(":%d+: ")

			warn("[ ArkxiUI: DEBUG Mode ] " .. Event)

			return ArkxiUI:Notify({
				Title = "DEBUG Mode: Error",
				Content = not i and Event or Event:sub(i + 1),
				Duration = 8,
			})
		end
	end
end

function Creator.Gradient(stops, props)
	if ArkxiUI and ArkxiUI.Gradient then
		return ArkxiUI:Gradient(stops, props)
	end

	local colorSequence = {}
	local transparencySequence = {}

	for posStr, stop in next, stops do
		local position = tonumber(posStr)
		if position then
			position = math.clamp(position / 100, 0, 1)
			table.insert(colorSequence, ColorSequenceKeypoint.new(position, stop.Color))
			table.insert(transparencySequence, NumberSequenceKeypoint.new(position, stop.Transparency or 0))
		end
	end

	table.sort(colorSequence, function(a, b)
		return a.Time < b.Time
	end)
	table.sort(transparencySequence, function(a, b)
		return a.Time < b.Time
	end)

	if #colorSequence < 2 then
		error("ColorSequence requires at least 2 keypoints")
	end

	local gradientData = {
		Color = ColorSequence.new(colorSequence),
		Transparency = NumberSequence.new(transparencySequence),
	}

	if props then
		for k, v in pairs(props) do
			gradientData[k] = v
		end
	end

	return gradientData
end

function Creator.SetTheme(Theme)
	local PreviousTheme = Creator.Theme
	Creator.Theme = Theme
	Creator.UpdateTheme(nil, false)

	for _, Callback in next, Creator.ThemeChangeCallbacks do
		Creator.SafeCallback(Callback, Theme, PreviousTheme)
	end
end

function Creator.AddFontObject(Object)
	if not Object then
		return
	end
	Creator.FontObjects[Object] = true
	if Creator.Font and typeof(Object) == "Instance" and (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) then
		pcall(function()
			Object.FontFace = Font.new(Creator.Font, Object.FontFace.Weight, Object.FontFace.Style)
		end)
	end
end

function Creator.UpdateFont(FontId)
	Creator.Font = FontId
	for Obj in pairs(Creator.FontObjects) do
		if Obj and Obj.Parent ~= nil then
			pcall(function()
				Obj.FontFace = Font.new(FontId, Obj.FontFace.Weight, Obj.FontFace.Style)
			end)
		else
			Creator.FontObjects[Obj] = nil
		end
	end
end

function Creator.GetThemeProperty(Property, Theme)
	local function getValue(prop, themeTable)
		local value = themeTable[prop]

		if value == nil then
			return nil
		end

		if typeof(value) == "string" and string.sub(value, 1, 1) == "#" then
			return Color3.fromHex(value)
		end

		if typeof(value) == "Color3" then
			return value
		end

		if typeof(value) == "number" then
			return value
		end

		if typeof(value) == "table" and value.Color and value.Transparency then
			return value
		end

		if typeof(value) == "function" then
			return value(themeTable)
		end

		return value
	end

	local value = getValue(Property, Theme)
	if value ~= nil then
		if typeof(value) == "string" and string.sub(value, 1, 1) ~= "#" then
			local referencedValue = Creator.GetThemeProperty(value, Theme)
			if referencedValue ~= nil then
				return referencedValue
			end
		else
			return value
		end
	end

	local fallbackProperty = Creator.ThemeFallbacks[Property]
	if fallbackProperty ~= nil then
		if typeof(fallbackProperty) == "string" and string.sub(fallbackProperty, 1, 1) ~= "#" then
			return Creator.GetThemeProperty(fallbackProperty, Theme)
		else
			return getValue(Property, { [Property] = fallbackProperty })
		end
	end

	value = getValue(Property, Creator.Themes["Dark"])
	if value ~= nil then
		if typeof(value) == "string" and string.sub(value, 1, 1) ~= "#" then
			local referencedValue = Creator.GetThemeProperty(value, Creator.Themes["Dark"])
			if referencedValue ~= nil then
				return referencedValue
			end
		else
			return value
		end
	end

	if fallbackProperty ~= nil then
		if typeof(fallbackProperty) == "string" and string.sub(fallbackProperty, 1, 1) ~= "#" then
			return Creator.GetThemeProperty(fallbackProperty, Creator.Themes["Dark"])
		else
			return getValue(Property, { [Property] = fallbackProperty })
		end
	end

	return nil
end

function Creator.AddThemeObject(Object, Properties, skipUpdate)
	if Creator.Objects[Object] then
		for prop, value in pairs(Properties) do
			Creator.Objects[Object].Properties[prop] = value
		end
	else
		Creator.Objects[Object] = { Object = Object, Properties = Properties }
	end

	if not skipUpdate then
		Creator.UpdateTheme(Object, false)
	end
	return Object
end

function Creator.AddLangObject(idx)
	local currentObj = Creator.LocalizationObjects[idx]
	if not currentObj then
		return
	end

	local Object = currentObj.Object

	Creator.SetLangForObject(idx)

	return Object
end

function Creator.UpdateTheme(TargetObject, isTween, isTweenTarget, Duration, EasingStyle, EasingDirection)
	local function ApplyTheme(objData)
		for Property, ColorKey in pairs(objData.Properties or {}) do
			local value = Creator.GetThemeProperty(ColorKey, Creator.Theme)
			if value ~= nil then
				if typeof(value) == "Color3" then
					local gradient = objData.Object:FindFirstChild("LibraryGradient")
					if gradient then
						gradient:Destroy()
					end

					if isTweenTarget then
						Creator.Tween(
							objData.Object,
							Duration or 0.2,
							{ [Property] = value },
							EasingStyle or Enum.EasingStyle.Quint,
							EasingDirection or Enum.EasingDirection.Out
						):Play()
					elseif isTween then
						Creator.Tween(objData.Object, 0.08, { [Property] = value }):Play()
					else
						objData.Object[Property] = value
					end
				elseif typeof(value) == "table" and value.Color and value.Transparency then
					objData.Object[Property] = Color3.new(1, 1, 1)

					local gradient = objData.Object:FindFirstChild("LibraryGradient")
					if not gradient then
						gradient = Instance.new("UIGradient")
						gradient.Name = "LibraryGradient"
						gradient.Parent = objData.Object
					end

					gradient.Color = value.Color
					gradient.Transparency = value.Transparency

					for prop, propValue in pairs(value) do
						if prop ~= "Color" and prop ~= "Transparency" and gradient[prop] ~= nil then
							gradient[prop] = propValue
						end
					end
				elseif typeof(value) == "number" then
					if isTweenTarget then
						Creator.Tween(
							objData.Object,
							Duration or 0.2,
							{ [Property] = value },
							EasingStyle or Enum.EasingStyle.Quint,
							EasingDirection or Enum.EasingDirection.Out
						):Play()
					elseif isTween then
						Creator.Tween(objData.Object, 0.08, { [Property] = value }):Play()
					else
						objData.Object[Property] = value
					end
				end
			else
				local gradient = objData.Object:FindFirstChild("LibraryGradient")
				if gradient then
					gradient:Destroy()
				end
			end
		end
	end

	if TargetObject then
		local objData = Creator.Objects[TargetObject]
		if objData then
			ApplyTheme(objData)
		end
	else
		for _, objData in pairs(Creator.Objects) do
			ApplyTheme(objData)
		end
	end
end

function Creator.SetThemeTag(Object, ThemeTag, Duration, EasingStyle, EasingDirection)
	Creator.AddThemeObject(Object, ThemeTag)
	Creator.UpdateTheme(Object, false, true, Duration, EasingStyle, EasingDirection)
end

function Creator.SetLangForObject(index)
	if Creator.Localization and Creator.Localization.Enabled then
		local data = Creator.LocalizationObjects[index]
		if not data then
			return
		end

		local obj = data.Object
		local translationId = data.TranslationId

		local translations = Creator.Localization.Translations[Creator.Language]
		if translations and translations[translationId] then
			obj.Text = translations[translationId]
		else
			local enTranslations = Creator.Localization
					and Creator.Localization.Translations
					and Creator.Localization.Translations.en
				or nil
			if enTranslations and enTranslations[translationId] then
				obj.Text = enTranslations[translationId]
			else
				obj.Text = "[" .. translationId .. "]"
			end
		end
	end
end

function Creator:ChangeTranslationKey(object, newKey)
	if Creator.Localization and Creator.Localization.Enabled then
		local ParsedKey = string.match(newKey, "^" .. Creator.Localization.Prefix .. "(.+)")
		if ParsedKey then
			for i, data in ipairs(Creator.LocalizationObjects) do
				if data.Object == object then
					data.TranslationId = ParsedKey
					Creator.SetLangForObject(i)
					return
				end
			end

			table.insert(Creator.LocalizationObjects, {
				TranslationId = ParsedKey,
				Object = object,
			})
			Creator.SetLangForObject(#Creator.LocalizationObjects)
		end
	end
end

function Creator.UpdateLang(newLang)
	if newLang then
		Creator.Language = newLang
	end

	for i = 1, #Creator.LocalizationObjects do
		local data = Creator.LocalizationObjects[i]
		if data.Object and data.Object.Parent ~= nil then
			Creator.SetLangForObject(i)
		else
			Creator.LocalizationObjects[i] = nil
		end
	end
end

function Creator.SetLanguage(lang)
	Creator.Language = lang
	Creator.UpdateLang()
end

function Creator.Icon(Icon, formatdefault)
	local IconData = Icons.Icon2(Icon, nil, formatdefault ~= false)
	if IconData == nil then
		return {
			"",
			{
				ImageRectPosition = Vector2.new(0, 0),
				ImageRectSize = Vector2.new(0, 0),
			},
		}
	end
	return IconData
end

function Creator.AddIcons(packName, iconsData)
	return Icons.AddIcons(packName, iconsData)
end

function Creator.New(Name, Properties, Children)
	local Object = Instance.new(Name)

	for Name, Value in next, Creator.DefaultProperties[Name] or {} do
		Object[Name] = Value
	end

	for Name, Value in next, Properties or {} do
		if Name ~= "ThemeTag" then
			Object[Name] = Value
		end
		if Creator.Localization and Creator.Localization.Enabled and Name == "Text" then
			local TranslationId = string.match(Value, "^" .. Creator.Localization.Prefix .. "(.+)")
			if TranslationId then
				local currentId = #Creator.LocalizationObjects + 1
				Creator.LocalizationObjects[currentId] = { TranslationId = TranslationId, Object = Object }

				Creator.SetLangForObject(currentId)
			end
		end
	end

	for _, Child in next, Children or {} do
		Child.Parent = Object
	end

	if Properties and Properties.ThemeTag then
		Creator.AddThemeObject(Object, Properties.ThemeTag)
	end
	if Properties and Properties.FontFace then
		Creator.AddFontObject(Object)
	end
	return Object
end

local TweenInfoCache = {}
function Creator.Tween(Object, Time, Properties, ...)
	if not Object or not Properties then
		return { Play = function() end, Cancel = function() end, Completed = { Connect = function() return { Disconnect = function() end } end } }
	end
	if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
		Time = 0
	end
	local info
	if select("#", ...) <= 2 then
		local style, dir = ...
		local key = tostring(Time) .. ":" .. tostring(style or "Q") .. ":" .. tostring(dir or "O")
		info = TweenInfoCache[key]
		if not info then
			info = TweenInfo.new(Time, ...)
			TweenInfoCache[key] = info
		end
	else
		info = TweenInfo.new(Time, ...)
	end
	local tw = TweenService:Create(Object, info, Properties)
	if Object and type(Properties) == "table" then
		local map = ActiveTweens[Object]
		if not map then
			map = {}
			ActiveTweens[Object] = map
		end
		for prop in pairs(Properties) do
			local prev = map[prop]
			if prev and prev ~= tw then
				pcall(function()
					prev:Cancel()
				end)
			end
			map[prop] = tw
		end
		local c
		pcall(function()
			c = tw.Completed:Connect(function()
				if c then
					pcall(function() c:Disconnect() end)
					c = nil
				end
				local cur = ActiveTweens[Object]
				if cur then
					for prop in pairs(Properties) do
						if cur[prop] == tw then
							cur[prop] = nil
						end
					end
				end
			end)
		end)
	end
	return tw
end

--[[function Creator.NewRoundFrame(Radius, Type, Properties, Children, isButton, ReturnTable)
	local function getImageForType(shapeType)
		return Creator.Shapes[shapeType]
	end

	local function getSliceCenterForType(shapeType)
		return not table.find({ "Shadow-sm", "Glass-0.7", "Glass-1", "Glass-1.4" }, shapeType)
				and Rect.new(512 / 2, 512 / 2, 512 / 2, 512 / 2)
			or Rect.new(512, 512, 512, 512)
	end

	local Image = Creator.New(isButton and "ImageButton" or "ImageLabel", {
		Image = getImageForType(Type),
		ScaleType = "Slice",
		SliceCenter = getSliceCenterForType(Type),
		SliceScale = 1,
		BackgroundTransparency = 1,
		ThemeTag = Properties.ThemeTag and Properties.ThemeTag,
	}, Children)

	for k, v in pairs(Properties or {}) do
		if k ~= "ThemeTag" then
			Image[k] = v
		end
	end

	local function UpdateSliceScale(newRadius)
		local sliceScale = not table.find({ "Shadow-sm", "Glass-0.7", "Glass-1", "Glass-1.4" }, Type)
				and (newRadius / (512 / 2))
			or (newRadius / 512)
		Image.SliceScale = math.max(sliceScale, 0.0001)
	end

	local Wrapper = {}

	function Wrapper:SetRadius(newRadius)
		UpdateSliceScale(newRadius)
	end

	function Wrapper:SetType(newType)
		Type = newType
		Image.Image = getImageForType(newType)
		Image.SliceCenter = getSliceCenterForType(newType)
		UpdateSliceScale(Radius)
	end

	function Wrapper:UpdateShape(newRadius, newType)
		if newType then
			Type = newType
			Image.Image = getImageForType(newType)
			Image.SliceCenter = getSliceCenterForType(newType)
		end
		if newRadius then
			Radius = newRadius
		end
		UpdateSliceScale(Radius)
	end

	function Wrapper:GetRadius()
		return Radius
	end

	function Wrapper:GetType()
		return Type
	end

	UpdateSliceScale(Radius)

	return Image, ReturnTable and Wrapper or nil
end]]

function Creator.NewRoundFrame(Radius, Type, Properties, Children, IsButton, ReturnTable)
	return DynamicShapeModule:New(Radius, Type, Properties, Children, IsButton, nil)
end

local New = Creator.New
local Tween = Creator.Tween

function Creator.SetDraggable(can)
	Creator.CanDraggable = can
end

function Creator.Drag(mainFrame, dragFrames, ondrag, dragFadeOpts)
	local CurInput = ArkxiUI.GenerateGUID()

	local currentDragFrame = nil
	local dragging = false
	local dragStart, startPos
	local activeInput = nil
	local dragConns = {}
	local destroyed = false
	local dragSnapshot = nil
	local fadeRestoreGen = 0

	local function applyDragFade(active)
		if not dragFadeOpts or dragFadeOpts.Enabled == false or not mainFrame then
			return
		end
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return
		end
		local fadeDur = active and (dragFadeOpts.Duration or 0.16) or (dragFadeOpts.RestoreDuration or 0.22)
		if active then
			fadeRestoreGen = fadeRestoreGen + 1
			if dragSnapshot then
				for _, entry in ipairs(dragSnapshot) do
					if entry.obj and entry.obj.Parent then
						Tween(entry.obj, fadeDur, { [entry.prop] = entry.target }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
					end
				end
				return
			end
			dragSnapshot = {}
			local bgTarget = dragFadeOpts.BackgroundAlpha or 0.54
			local contentTarget = dragFadeOpts.ContentAlpha or 0.42
			local targets = { mainFrame }
			local okDesc, desc = pcall(function() return mainFrame:GetDescendants() end)
			if okDesc and type(desc) == "table" then
				for _, d in ipairs(desc) do
					targets[#targets + 1] = d
				end
			end
			for _, obj in ipairs(targets) do
				local skip = false
				pcall(function()
					if obj:GetAttribute("NoDragFade") == true then skip = true end
				end)
				if not skip then
					if obj:IsA("UIStroke") then
						local orig = obj.Transparency
						if orig < 0.99 then
							local tgt = math.max(orig, bgTarget)
							dragSnapshot[#dragSnapshot + 1] = { obj = obj, prop = "Transparency", orig = orig, target = tgt }
							Tween(obj, fadeDur, { Transparency = tgt }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
						end
					elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
						local orig = obj.ImageTransparency
						if orig < 0.99 then
							local tgt = math.max(orig, contentTarget)
							dragSnapshot[#dragSnapshot + 1] = { obj = obj, prop = "ImageTransparency", orig = orig, target = tgt }
							Tween(obj, fadeDur, { ImageTransparency = tgt }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
						end
					elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
						local orig = obj.TextTransparency
						if orig < 0.99 then
							local tgt = math.max(orig, contentTarget)
							dragSnapshot[#dragSnapshot + 1] = { obj = obj, prop = "TextTransparency", orig = orig, target = tgt }
							Tween(obj, fadeDur, { TextTransparency = tgt }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
						end
					elseif obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
						local orig = obj.BackgroundTransparency
						if orig < 0.99 then
							local tgt = math.max(orig, bgTarget)
							dragSnapshot[#dragSnapshot + 1] = { obj = obj, prop = "BackgroundTransparency", orig = orig, target = tgt }
							Tween(obj, fadeDur, { BackgroundTransparency = tgt }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
						end
					end
				end
			end
		else
			if not dragSnapshot then
				return
			end
			fadeRestoreGen = fadeRestoreGen + 1
			local myGen = fadeRestoreGen
			local snap = dragSnapshot
			for _, entry in ipairs(snap) do
				if entry.obj and entry.obj.Parent then
					Tween(entry.obj, fadeDur, { [entry.prop] = entry.orig }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end
			if destroyed then
				dragSnapshot = nil
			else
				task.delay(fadeDur + 0.03, function()
					if fadeRestoreGen == myGen then
						dragSnapshot = nil
					end
				end)
			end
		end
	end

	local DragModule = {
		CanDraggable = true,
	}

	if not dragFrames or typeof(dragFrames) ~= "table" then
		dragFrames = { mainFrame }
	end

	local function trackDragConn(sig, fn)
		local conn = Creator.AddSignal(sig, fn)
		dragConns[#dragConns + 1] = conn
		return conn
	end

	local function clampPosition(pos)
		local cam = workspace and workspace.CurrentCamera
		local vp = cam and cam.ViewportSize
		if not vp or vp.X <= 0 or vp.Y <= 0 or not mainFrame then
			return pos
		end
		local absSz = mainFrame.AbsoluteSize or Vector2.new(0, 0)
		local anchor = mainFrame.AnchorPoint or Vector2.new(0, 0)
		local parent = mainFrame.Parent
		local pSz = (parent and parent:IsA("GuiBase2d") and parent.AbsoluteSize) or vp
		if pSz.X <= 0 or pSz.Y <= 0 then
			pSz = vp
		end
		local centerX = pos.X.Scale * pSz.X + pos.X.Offset
		local centerY = pos.Y.Scale * pSz.Y + pos.Y.Offset
		local leftEdge = centerX - absSz.X * anchor.X
		local topEdge = centerY - absSz.Y * anchor.Y
		local maxLeft = math.max(0, vp.X - math.max(absSz.X, 44))
		local maxTop = math.max(0, vp.Y - math.max(absSz.Y, 44))
		local keepMargin = 44
		local minLeft = -(math.max(absSz.X - keepMargin, 0))
		local minTop = 0
		local clampedLeft = math.clamp(leftEdge, minLeft, math.max(minLeft, vp.X - keepMargin))
		local clampedTop = math.clamp(topEdge, minTop, math.max(minTop, vp.Y - keepMargin))
		if absSz.X > 0 and absSz.Y > 0 and absSz.X <= vp.X and absSz.Y <= vp.Y then
			clampedLeft = math.clamp(leftEdge, 0, maxLeft)
			clampedTop = math.clamp(topEdge, 0, maxTop)
		end
		local newX = clampedLeft + absSz.X * anchor.X - pos.X.Scale * pSz.X
		local newY = clampedTop + absSz.Y * anchor.Y - pos.Y.Scale * pSz.Y
		return UDim2.new(pos.X.Scale, math.round(newX), pos.Y.Scale, math.round(newY))
	end

	local function update(input)
		if destroyed or not dragging or not DragModule.CanDraggable then
			return
		end

		local delta = input.Position - dragStart
		local targetPos = clampPosition(UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		))
		Creator.Tween(mainFrame, 0.02, {
			Position = targetPos,
		}):Play()
	end

	local function cancelDrag()
		if not dragging then
			return
		end
		dragging = false
		activeInput = nil
		currentDragFrame = nil
		applyDragFade(false)

		if ondrag and typeof(ondrag) == "function" then
			ondrag(false, nil)
		end
	end

	for _, dragFrame in pairs(dragFrames) do
		if dragFrame then
			trackDragConn(dragFrame.InputBegan, function(input)
				if destroyed or not DragModule.CanDraggable or dragging then
					return
				end

				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					if ArkxiUI and type(ArkxiUI.ClaimInput) == "function" then
						if not ArkxiUI:ClaimInput(CurInput, input, cancelDrag) then
							return
						end
					elseif ArkxiUI then
						if ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
							return
						end
						ArkxiUI.CurrentInput = CurInput
					end

					dragging = true
					activeInput = input
					currentDragFrame = dragFrame
					dragStart = input.Position
					startPos = mainFrame.Position
					applyDragFade(true)

					if ondrag and typeof(ondrag) == "function" then
						ondrag(true, currentDragFrame)
					end
				end
			end)
		end
	end

	trackDragConn(UserInputService.InputChanged, function(input)
		if destroyed or not dragging then
			return
		end
		if ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
			return
		end

		if activeInput.UserInputType == Enum.UserInputType.MouseButton1 then
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				update(input)
			end
		elseif activeInput.UserInputType == Enum.UserInputType.Touch then
			if input == activeInput then
				update(input)
			end
		end
	end)

	trackDragConn(UserInputService.InputEnded, function(input)
		if destroyed or not dragging or ArkxiUI.CurrentInput ~= CurInput then
			return
		end

		if
			input == activeInput
			or (
				activeInput.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			if ArkxiUI and type(ArkxiUI.ReleaseInput) == "function" then
				ArkxiUI:ReleaseInput(CurInput)
			elseif ArkxiUI and ArkxiUI.CurrentInput == CurInput then
				ArkxiUI.CurrentInput = nil
			end
			dragging = false
			activeInput = nil
			currentDragFrame = nil
			applyDragFade(false)

			if ondrag and typeof(ondrag) == "function" then
				ondrag(false, nil)
			end
		end
	end)

	function DragModule:Set(v)
		DragModule.CanDraggable = v
	end

	function DragModule:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		if ArkxiUI and type(ArkxiUI.ReleaseInput) == "function" then
			ArkxiUI:ReleaseInput(CurInput)
		elseif ArkxiUI and ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
		dragging = false
		activeInput = nil
		currentDragFrame = nil
		applyDragFade(false)
		for i = #dragConns, 1, -1 do
			local c = dragConns[i]
			dragConns[i] = nil
			Creator.RemoveSignal(c)
		end
	end

	if mainFrame and mainFrame.Destroying then
		trackDragConn(mainFrame.Destroying, function()
			DragModule:Destroy()
		end)
	end

	return DragModule
end

Icons.Init(New, "Icon")

function Creator.SanitizeFilename(url)
	local filename = url:match("([^/]+)$") or url

	filename = filename:gsub("%.[^%.]+$", "")

	filename = filename:gsub("[^%w%-_]", "_")

	if #filename > 50 then
		filename = filename:sub(1, 50)
	end

	return filename
end

function Creator.Image(Img, Name, Corner, Folder, Type, IsThemeTag, Themed, ThemeTagName)
	if type(Folder) == "table" then
		Folder = Folder.Folder
	end
	Folder = tostring(Folder or "Temp")
	Name = Creator.SanitizeFilename(Name)

	local ImageFrame = New("Frame", {
		Size = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
	}, {
		New("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ScaleType = (Type == "Thumbnail") and "Crop" or "Fit",
			ThemeTag = (Icons.Icon2(Img) or Themed) and {
				ImageColor3 = IsThemeTag and (ThemeTagName or "Icon") or nil,
			} or nil,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Corner),
			}),
		}),
	})
	if Icons.Icon2(Img) then
		ImageFrame.ImageLabel:Destroy()

		local IconLabel = Icons.Image({
			Icon = Img,
			Size = UDim2.new(1, 0, 1, 0),
			Colors = {
				(IsThemeTag and (ThemeTagName or "Icon") or false),
				"Button",
			},
		}).IconFrame
		IconLabel.Parent = ImageFrame
	elseif string.find(Img, "http") and not string.find(Img, "roblox.com") then
		local FileName = "ArkxiUI/" .. Folder .. "/assets/." .. Type .. "-" .. Name .. ".png"
		local success, response = pcall(function()
			task.spawn(function()
				local response = Creator.Request
						and Creator.Request({
							Url = Img,
							Method = "GET",
						}).Body
					or {}

				if type(response) == "string" and #response > 16 then
					local b1, b2, b3, b4 = string.byte(response, 1, 4)
					local okImg = (b1 == 0x89 and b2 == 0x50 and b3 == 0x4E and b4 == 0x47)
						or (b1 == 0xFF and b2 == 0xD8 and b3 == 0xFF)
						or (b1 == 0x47 and b2 == 0x49 and b3 == 0x46 and b4 == 0x38)
						or (response:sub(1, 4) == "RIFF" and response:sub(9, 12) == "WEBP")
					if not okImg then
						ImageFrame:Destroy()
						return
					end
					if not RunService:IsStudio() and type(writefile) == "function" then
						pcall(function()
							if type(isfolder) == "function" and type(makefolder) == "function" then
								if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
								if not isfolder("ArkxiUI/" .. Folder) then makefolder("ArkxiUI/" .. Folder) end
								if not isfolder("ArkxiUI/" .. Folder .. "/assets") then makefolder("ArkxiUI/" .. Folder .. "/assets") end
							end
							writefile(FileName, response)
						end)
					end
				else
					ImageFrame:Destroy()
					return
				end
				--ImageFrame.ImageLabel.Image = getcustomasset(FileName)

				local assetSuccess, asset = pcall(getcustomasset, FileName)
				if assetSuccess then
					ImageFrame.ImageLabel.Image = asset
				else
					warn(
						string.format(
							"[ ArkxiUI.Creator ] Failed to load custom asset '%s': %s",
							FileName,
							tostring(asset)
						)
					)
					ImageFrame:Destroy()

					return
				end
			end)
		end)
		if not success then
			local execName = (type(identifyexecutor) == "function" and identifyexecutor()) or "Studio"
			warn("[ ArkxiUI.Creator ] '" .. tostring(execName) .. "' cannot load URL image: " .. tostring(response))

			ImageFrame:Destroy()
		end
	elseif Img == "" then
		ImageFrame.Visible = false
	else
		ImageFrame.ImageLabel.Image = Img
	end

	return ImageFrame
end

function Creator.Color3ToHSB(color)
	local r, g, b = color.R, color.G, color.B
	local max = math.max(r, g, b)
	local min = math.min(r, g, b)
	local delta = max - min

	local h = 0
	if delta ~= 0 then
		if max == r then
			h = (g - b) / delta % 6
		elseif max == g then
			h = (b - r) / delta + 2
		else
			h = (r - g) / delta + 4
		end
		h = h * 60
	else
		h = 0
	end

	local s = (max == 0) and 0 or (delta / max)
	local v = max

	return {
		h = math.floor(h + 0.5),
		s = s,
		b = v,
	}
end

function Creator.GetPerceivedBrightness(color)
	local r = color.R
	local g = color.G
	local b = color.B
	return 0.299 * r + 0.587 * g + 0.114 * b
end

function Creator.GetTextColorForHSB(color, contrast)
	local hsb = Creator.Color3ToHSB(color)
	local h, s, b = hsb.h, hsb.s, hsb.b
	if Creator.GetPerceivedBrightness(color) > (contrast or 0.5) then
		return Color3.fromHSV(h / 360, 0, 0.05)
	else
		return Color3.fromHSV(h / 360, 0, 0.98)
	end
end

function Creator.GetAverageColor(gradient)
	local r, g, b = 0, 0, 0
	local keypoints = gradient.Color.Keypoints
	for _, k in ipairs(keypoints) do
		-- bruh
		r = r + k.Value.R
		g = g + k.Value.G
		b = b + k.Value.B
	end
	local n = #keypoints
	return Color3.new(r / n, g / n, b / n)
end

function Creator:GenerateUniqueID()
	return HttpService:GenerateGUID(false)
end

function Creator:OnThemeChange(callback)
	if typeof(callback) ~= "function" then
		return
	end

	local id = HttpService:GenerateGUID(false)
	Creator.ThemeChangeCallbacks[id] = callback

	return {
		Disconnect = function()
			Creator.ThemeChangeCallbacks[id] = nil
		end,
	}
end

function Creator:AddColor(base, add, weight)
	weight = math.clamp(weight or 1, 0, 1)
	if typeof(add) == "string" then
		add = Color3.fromHex(add)
	end

	return function(theme)
		local baseColor
		if typeof(base) == "string" and string.sub(base, 1, 1) ~= "#" then
			baseColor = Creator.GetThemeProperty(base, theme)
		elseif typeof(base) == "string" then
			baseColor = Color3.fromHex(base)
		else
			baseColor = base
		end

		if not baseColor or typeof(baseColor) ~= "Color3" then
			return nil
		end

		return Color3.new(
			math.clamp(baseColor.R + add.R * weight, 0, 1),
			math.clamp(baseColor.G + add.G * weight, 0, 1),
			math.clamp(baseColor.B + add.B * weight, 0, 1)
		)
	end
end

function Creator:GetElementPosition(elements, targetIndex, isHStack)
	if type(targetIndex) ~= "number" or targetIndex ~= math.floor(targetIndex) then
		return nil, 1
	end

	-- local maxIndex = 0
	-- for k,_ in next, elements do
	--     if type(k) == "number" and k > maxIndex then maxIndex = k end
	-- end

	local maxIndex = #elements
	--print(maxIndex)

	if maxIndex == 0 or targetIndex < 1 or targetIndex > maxIndex then
		return nil, 2
	end

	local function isDelimiter(el)
		if el == nil then
			return true
		end
		local t = el.__type
		return t == "Divider" or t == "Space" or t == "Section"
	end

	if isDelimiter(elements[targetIndex]) then
		return nil, 3
	end

	local function calculate(pos, size)
		if size == 1 then
			return "Squircle"
		end
		if pos == 1 then
			return isHStack and "SquircleH-TL-TR" or "Squircle-TL-TR"
		end
		if pos == size then
			return isHStack and "SquircleH-BL-BR" or "Squircle-BL-BR"
		end
		return "Square"
	end

	local groupStart = 1
	local groupCount = 0

	for i = 1, maxIndex do
		local el = elements[i]
		if isDelimiter(el) then
			if targetIndex >= groupStart and targetIndex <= i - 1 then
				local pos = targetIndex - groupStart + 1
				return calculate(pos, groupCount)
			end
			groupStart = i + 1
			groupCount = 0
		else
			groupCount = groupCount + 1
		end
	end

	if targetIndex >= groupStart and targetIndex <= maxIndex then
		local pos = targetIndex - groupStart + 1
		return calculate(pos, groupCount)
	end

	return nil, 4
end

return Creator
