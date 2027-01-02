--[[
     ___       __        _ __  ______
    /   | ____/ /___  __(_) / / /  _/
   / /| |/ __  / // |/ / / / / // /  
  / ___ / /_/ / ,< / / / /_/ // /   
 /_/  |_\__,_/_/|_|/_/_/\____/___/   

    ArkxiUI v2.1.0-Arkxi  |  Monochrome AMOLED Glass  |  Apple G² Squircles
    5 Material Profiles • Solar Icons (linear, 7,330) • Koi-A Crest Brand Kit

    Arkxi-Hub: https://github.com/OwingOP/ArkxiUI
    Discord:   https://discord.gg/sMCHwCjEnp
    License:   MIT (see LICENSE)
]]

local __arkxi_mods = { cache = {}, defs = {} }
function __arkxi_mods.load(id)
	local cached = __arkxi_mods.cache[id]
	if cached ~= nil then return cached.v end
	local fn = __arkxi_mods.defs[id]
	if not fn then error("[ ArkxiUI ] Missing bundled module: " .. tostring(id)) end
	local val = fn()
	__arkxi_mods.cache[id] = { v = val }
	return val
end

__arkxi_mods.defs["src/modules/DynamicShape.lua"] = function()
local Creator

local DynamicShapeModule = {
	New = nil,
	Init = nil,
	Roundness = 1.0,
	Radii = {
		Window  = 24,
		Panel   = 18,
		Card    = 12,
		Control = 9,
		Mini    = 6,
		Pill    = 999,
	},
	Shapes = {
		Circle = {
			Image = "rbxassetid://111665032676235",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 1024 / 2,
		},
		CircleOutline = {
			Image = "rbxassetid://108556680453287",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 1024 / 2,
		},
		CircleGlass = {
			Image = "rbxassetid://95600044758841",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 1024 / 2,
		},

		-- * Apple Squircles * --
		-- * For horizontally/vertically stretched elements * --
		SquircleH = {
			Image = "rbxassetid://125083578015333",
			Rect = Rect.new(1024 / 2, 650 / 2, 1024 / 2, 650 / 2),
			Radius = 650 / 2,
		},
		SquircleHOutline = {
			Image = "rbxassetid://107043713170567",
			Rect = Rect.new(1024 / 2, 650 / 2, 1024 / 2, 650 / 2),
			Radius = 650 / 2,
		},
		SquircleHGlass = {
			Image = "rbxassetid://84819521201001",
			Rect = Rect.new(1024 / 2, 650 / 2, 1024 / 2, 650 / 2),
			Radius = 650 / 2,
		},
		["SquircleH-TL-TR"] = {
			Image = "rbxassetid://90680657206619",
			Rect = Rect.new(807, 1024 / 2, 807, 1024 / 2),
			Radius = 650 / 2,
			AutoChange = false,
		},
		["SquircleH-BL-BR"] = {
			Image = "rbxassetid://99216342056719",
			Rect = Rect.new(0, 1024 / 2, 0, 1024 / 2),
			Radius = 650 / 2,
			AutoChange = false,
		},

		SquircleV = {
			Image = "rbxassetid://124965260437653",
			Rect = Rect.new(650 / 2, 1024 / 2, 650 / 2, 1024 / 2),
			Radius = 650 / 2,
		},
		SquircleVOutline = {
			Image = "rbxassetid://88808835404198",
			Rect = Rect.new(650 / 2, 1024 / 2, 650 / 2, 1024 / 2),
			Radius = 650 / 2,
		},
		SquircleVGlass = {
			Image = "rbxassetid://124982801466667",
			Rect = Rect.new(650 / 2, 1024 / 2, 650 / 2, 1024 / 2),
			Radius = 650 / 2,
		},

		Squircle = {
			Image = "rbxassetid://89641024074289",
			Rect = Rect.new(460, 460, 460, 460),
			Radius = 620 / 2,
		},
		SquircleOutline = {
			Image = "rbxassetid://74029063732681",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 620 / 2,
		},
		SquircleGlass = {
			Image = "rbxassetid://131126436897551",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 620 / 2,
		},

		["Squircle-TL-TR"] = {
			Image = "rbxassetid://75712142040725",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 620 / 2,
			AutoChange = false,
		},
		["Squircle-BL-BR"] = {
			Image = "rbxassetid://83676684425544",
			Rect = Rect.new(1024 / 2, 0, 1024 / 2, 0),
			Radius = 620 / 2,
			AutoChange = false,
		},
		["Square"] = {
			Image = "rbxassetid://82909646051652",
			Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
			Radius = 1024 / 2,
			AutoChange = false,
		},
	},
}

function DynamicShapeModule:Init(CreatorObj)
	Creator = CreatorObj
	return self.New
end

-- Shared weak-keyed auto-shape registry (0 per-element RBXScriptConnections!)
local _autoShapes = setmetatable({}, { __mode = "k" })
local _viewportConn = nil
local _flushPending = false

local function _isFiniteNumber(v)
	return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local function _isScalableRadius(r)
	return _isFiniteNumber(r) and r > 0 and r < 99
end

local function _syncEntry(inst, entry)
	if not inst or not inst.Parent or not entry then
		return
	end
	local rawRadius = entry.radius
	local isScalable = _isScalableRadius(rawRadius)
	local targetRadius = isScalable and (rawRadius * DynamicShapeModule.Roundness) or rawRadius
	local abs = inst.AbsoluteSize
	local liveScale = math.max((Creator and Creator.UIScale) or 1, 0.05)
	local X = abs and math.floor((abs.X / liveScale) + 0.5) or 0
	local Y = abs and math.floor((abs.Y / liveScale) + 0.5) or 0
	if X <= 0 or Y <= 0 then
		if isScalable and entry.lastScaledRadius ~= targetRadius then
			entry.lastScaledRadius = targetRadius
			if entry.wrapper then
				entry.wrapper:SetRadius(targetRadius)
			else
				local sp = DynamicShapeModule.Shapes[entry.lastType]
				if sp then
					inst.SliceScale = math.max(targetRadius / sp.Radius, 0.0001)
				end
			end
		end
		return
	end
	local minDim = math.min(X, Y)
	local effectiveRadius
	if isScalable then
		effectiveRadius = math.min(targetRadius, minDim / 2)
	else
		effectiveRadius = (rawRadius and rawRadius ~= 0) and math.min(rawRadius, minDim / 2) or (minDim / 2)
	end
	local curType = (entry.wrapper and entry.wrapper:GetType()) or entry.lastType
	local curShape = curType and DynamicShapeModule.Shapes[curType]
	if curShape and curShape.AutoChange == false then
		if isScalable then
			if entry.wrapper then
				if entry.lastScaledRadius ~= targetRadius then
					entry.lastScaledRadius = targetRadius
					entry.wrapper:SetRadius(targetRadius)
				end
			elseif entry.lastScaledRadius ~= effectiveRadius then
				entry.lastScaledRadius = effectiveRadius
				inst.SliceScale = math.max(effectiveRadius / curShape.Radius, 0.0001)
			end
		end
		return
	end
	local SquircleRatio = DynamicShapeModule.Shapes.Squircle.Radius / 1024
	local RadiusRatio = effectiveRadius / minDim
	local suffix = entry.suffix or ""
	local newType
	if X > Y * 1.12 then
		newType = (RadiusRatio >= SquircleRatio and "SquircleH" or "Squircle") .. suffix
	elseif Y > X * 1.12 then
		newType = (RadiusRatio >= SquircleRatio and "SquircleV" or "Squircle") .. suffix
	elseif X == Y then
		newType = (RadiusRatio >= SquircleRatio and "Circle" or "Squircle") .. suffix
	else
		newType = "Squircle" .. suffix
	end
	if entry.wrapper then
		if newType ~= entry.wrapper:GetType() then
			entry.wrapper:SetType(newType, isScalable)
			if isScalable then
				entry.lastScaledRadius = targetRadius
				entry.wrapper:SetRadius(targetRadius)
			end
		elseif isScalable and entry.lastScaledRadius ~= targetRadius then
			entry.lastScaledRadius = targetRadius
			entry.wrapper:SetRadius(targetRadius)
		end
	else
		if newType ~= entry.lastType or (isScalable and entry.lastScaledRadius ~= effectiveRadius) then
			local sp = DynamicShapeModule.Shapes[newType]
			if sp then
				entry.lastType = newType
				if isScalable then
					entry.lastScaledRadius = effectiveRadius
				end
				inst.Image = sp.Image
				inst.SliceCenter = sp.Rect
				inst.SliceScale = math.max(effectiveRadius / sp.Radius, 0.0001)
			end
		end
	end
end

function DynamicShapeModule.SyncAll()
	local stale = nil
	for inst, entry in pairs(_autoShapes) do
		local okParent, parent = pcall(function()
			return inst and inst.Parent
		end)
		if not inst or not okParent then
			stale = stale or {}
			stale[#stale + 1] = inst
		elseif parent == nil then
			local okDead, isDead = pcall(function()
				return inst._destroyed == true
			end)
			if okDead and isDead then
				stale = stale or {}
				stale[#stale + 1] = inst
			end
		else
			pcall(_syncEntry, inst, entry)
		end
	end
	if stale then
		for i = 1, #stale do
			_autoShapes[stale[i]] = nil
		end
	end
end

function DynamicShapeModule:SetRoundness(multiplier)
	local num = tonumber(multiplier)
	if _isFiniteNumber(num) then
		DynamicShapeModule.Roundness = math.max(0, math.min(1.5, num))
	end
	DynamicShapeModule.SyncAll()
	return DynamicShapeModule.Roundness
end

DynamicShapeModule.SetCornerRadius = DynamicShapeModule.SetRoundness

function DynamicShapeModule:GetRoundness()
	return DynamicShapeModule.Roundness
end

DynamicShapeModule.GetCornerRadius = DynamicShapeModule.GetRoundness

local function _ensureViewportWatch()
	if _viewportConn or not Creator or not Creator.AddSignal then
		return
	end
	pcall(function()
		local cam = workspace and workspace.CurrentCamera
		if cam and cam.GetPropertyChangedSignal then
			_viewportConn = Creator.AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
				DynamicShapeModule.SyncAll()
			end)
		end
	end)
end

function DynamicShapeModule.RegisterAutoShape(inst, radius, suffix, wrapper, initialType)
	if not inst then
		return
	end
	_autoShapes[inst] = {
		radius = tonumber(radius) or 0,
		suffix = suffix or "",
		wrapper = wrapper,
		lastType = initialType,
	}
	_ensureViewportWatch()
	if not _flushPending then
		_flushPending = true
		if task and type(task.defer) == "function" then
			task.defer(function()
				_flushPending = false
				DynamicShapeModule.SyncAll()
			end)
		else
			_flushPending = false
			DynamicShapeModule.SyncAll()
		end
	end
end

function DynamicShapeModule.ResetViewportWatch()
	_viewportConn = nil
end

function DynamicShapeModule:New(Radius, Type, Properties, Children, IsButton, IsSlice)
	local Wrapper = {
		Radius = Radius or 0,
		Type = Type or "Circle",
		GetRadius = nil,
		GetType = nil,
		SetRadius = nil,
		SetType = nil,
	}

	local ShapeFallbacks = {
		["Glass-0.7"] = "SquircleGlass",
		["Glass-1"] = "SquircleGlass",
		["Glass-1.4"] = "SquircleGlass",
		["Squircle-Outline"] = "SquircleOutline",
	}

	local function GetShape(Type)
		return DynamicShapeModule.Shapes[ShapeFallbacks[Type] or Type] or DynamicShapeModule.Shapes.Circle
	end

	local ImageLabel = Creator.New(IsButton and "ImageButton" or "ImageLabel", {
		Image = "",
		ScaleType = IsSlice ~= false and "Slice" or nil,
		SliceCenter = Wrapper.Type ~= "Squircle" and Rect.new(512, 512, 512, 512) or nil,
		SliceScale = 1,
		ThemeTag = Properties and Properties.ThemeTag or nil,
		BackgroundTransparency = 1,
	}, Children)

	for Property, Value in next, Properties do
		if not table.find({ "ThemeTag" }, Property) then
			ImageLabel[Property] = Value
		end
	end

	function Wrapper:SetRadius(NewRadius)
		Wrapper.Radius = NewRadius
		ImageLabel.SliceScale = math.max(NewRadius / GetShape(Wrapper.Type).Radius, 0.0001)
		return Wrapper
	end

	function Wrapper:SetType(NewType, SkipRadius)
		Wrapper.Type = NewType
		local Shape = GetShape(NewType)
		ImageLabel.Image = Shape.Image
		ImageLabel.SliceCenter = Shape.Rect
		if not SkipRadius then
			Wrapper:SetRadius(Wrapper.Radius)
		end
		return Wrapper
	end

	function Wrapper:GetRadius()
		return Wrapper.Radius
	end

	function Wrapper:GetType()
		return Wrapper.Type
	end

	local initialRadius = _isScalableRadius(Radius) and (Radius * DynamicShapeModule.Roundness) or (Radius or 0)

	Wrapper:SetType(Type, true)
	Wrapper:SetRadius(initialRadius)

	local initShape = GetShape(Type)
	if initShape.AutoChange ~= false and string.find(Wrapper.Type, "Squircle", 1, true) then
		local suffix = string.find(Wrapper.Type, "Glass", 1, true) and "Glass"
			or (string.find(Wrapper.Type, "Outline", 1, true) and "Outline" or "")
		DynamicShapeModule.RegisterAutoShape(ImageLabel, Radius, suffix, Wrapper, Wrapper.Type)
	end

	return ImageLabel, Wrapper
end

return DynamicShapeModule
end

__arkxi_mods.defs["src/Icons/Main-v2.lua"] = function()
-- ArkxiUI Icon Engine (lazy-loaded & version-cached; Solar linear default, opt-in 3rd-party fallback)
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local HttpService = cloneref(game:GetService("HttpService"))
local RunService = cloneref(game:GetService("RunService"))

local PACK_URLS = {
	solar     = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/icons/Icons.lua",
	lucide    = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
	craft     = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/craft/dist/Icons.lua",
	geist     = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/geist/dist/Icons.lua",
	sfsymbols = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/sfsymbols/dist/Icons.lua",
	gravity   = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/gravity/dist/Icons.lua",
}

local THIRD_PARTY_PACKS = {
	lucide = true,
	craft = true,
	geist = true,
	sfsymbols = true,
	gravity = true,
}

local CACHE_VERSION = "v2"
local RETRY_COOLDOWN = 15

local VALID_SOLAR_STYLES = {
	linear = true,
	bold = true,
	["bold-duotone"] = true,
	["line-duotone"] = true,
	outline = true,
	broken = true,
}
local SOLAR_STYLE_ORDER = { "linear", "outline", "bold", "bold-duotone", "line-duotone", "broken" }

local SOLAR_ALIASES = {
	home      = { solar = "home-2",              lucide = "home" },
	settings  = { solar = "settings",            lucide = "settings" },
	gear      = { solar = "settings",            lucide = "settings" },
	target    = { solar = "target",              lucide = "crosshair" },
	aim       = { solar = "target",              lucide = "crosshair" },
	crosshair = { solar = "target",              lucide = "crosshair" },
	shield    = { solar = "shield",              lucide = "shield" },
	eye       = { solar = "eye",                 lucide = "eye" },
	visuals   = { solar = "eye",                 lucide = "eye" },
	user      = { solar = "user",                lucide = "user" },
	users     = { solar = "users-group-rounded", lucide = "users" },
	community = { solar = "users-group-rounded", lucide = "users" },
	discord   = { solar = "chat-round-dots",     lucide = "message-circle" },
	bolt      = { solar = "bolt",                lucide = "zap" },
	zap       = { solar = "bolt",                lucide = "zap" },
	flame     = { solar = "flame",               lucide = "flame" },
	crown     = { solar = "crown",               lucide = "crown" },
	sparkles  = { solar = "stars",               lucide = "sparkles" },
	star      = { solar = "star",                lucide = "star" },
	key       = { solar = "key",                 lucide = "key" },
	lock      = { solar = "lock",                lucide = "lock" },
	search    = { solar = "magnifer",            lucide = "search" },
	info      = { solar = "info-circle",         lucide = "info" },
	bell      = { solar = "bell",                lucide = "bell" },
	check     = { solar = "check-circle",        lucide = "check" },
	close     = { solar = "close-circle",        lucide = "x" },
	x         = { solar = "close-circle",        lucide = "x" },
	trash     = { solar = "trash-bin-trash",     lucide = "trash-2" },
	copy      = { solar = "copy",                lucide = "copy" },
	download  = { solar = "download",            lucide = "download" },
	compass   = { solar = "compass",             lucide = "compass" },
	sliders   = { solar = "tuning-2",            lucide = "sliders" },
	code      = { solar = "code",                lucide = "code" },
	terminal  = { solar = "programming",         lucide = "terminal" },
	gamepad   = { solar = "gamepad",             lucide = "gamepad-2" },
	palette   = { solar = "palette",             lucide = "palette" },
	layers    = { solar = "layers",              lucide = "layers" },
	refresh   = { solar = "refresh",             lucide = "refresh-cw" },
	heart                = { solar = "heart",                lucide = "heart" },
	swords               = { solar = "shield",               lucide = "swords" },
	minus                = { solar = "minus-circle",         lucide = "minus" },
	expand               = { solar = "full-screen",          lucide = "expand" },
	["chevron-down"]     = { solar = "alt-arrow-down",       lucide = "chevron-down" },
	["chevron-left"]     = { solar = "alt-arrow-left",       lucide = "chevron-left" },
	["chevron-right"]    = { solar = "alt-arrow-right",      lucide = "chevron-right" },
	["chevron-up"]       = { solar = "alt-arrow-up",         lucide = "chevron-up" },
	["chevrons-up-down"] = { solar = "sort-vertical",        lucide = "chevrons-up-down" },
	["eye-off"]          = { solar = "eye-closed",           lucide = "eye-off" },
	["trash-2"]          = { solar = "trash-bin-trash",      lucide = "trash-2" },
	["triangle-alert"]   = { solar = "danger-triangle",      lucide = "triangle-alert" },
	["chart-bar"]        = { solar = "chart-2",              lucide = "chart-bar" },
	["columns-2"]        = { solar = "sidebar-minimalistic", lucide = "columns-2" },
	["rows-2"]           = { solar = "hamburger-menu",       lucide = "rows-2" },
	image                = { solar = "gallery-minimalistic", lucide = "image" },
	["layout-grid"]      = { solar = "widget-2",             lucide = "layout-grid" },
	["move-vertical"]    = { solar = "transfer-vertical",    lucide = "move-vertical" },
	["sliders-horizontal"]   = { solar = "tuning-3",         lucide = "sliders-horizontal" },
	["square-mouse-pointer"] = { solar = "cursor-square",    lucide = "square-mouse-pointer" },
	["table-of-contents"]    = { solar = "list",             lucide = "table-of-contents" },
	["text-cursor-input"]    = { solar = "text-field",       lucide = "text-cursor-input" },
	["toggle-right"]         = { solar = "slider-horizontal",lucide = "toggle-right" },
	type                 = { solar = "text-square",          lucide = "type" },
	frown                = { solar = "sad-circle",           lucide = "frown" },
	panda                = { solar = "shield",               lucide = "shield" },
}

local function httpGet(url)
	local ok, body = pcall(function()
		if type(game.HttpGet) == "function" then
			return game:HttpGet(url)
		end
		return HttpService:GetAsync(url)
	end)
	if ok and type(body) == "string" and #body > 50 then
		return body
	end
	return nil
end

local IconModule = {
	IconsType = "solar",
	SolarStyle = "linear",
	CacheVersion = CACHE_VERSION,
	AllowThirdPartyFallback = false,
	New = nil,
	IconThemeTag = nil,
	Icons = {},
	_loaded = {},
	_failedAt = {},
	_rawSolar = nil,
	_sortedSolar = nil,
}

function IconModule.SetThirdPartyFallback(enabled)
	IconModule.AllowThirdPartyFallback = (enabled == true)
	return IconModule.AllowThirdPartyFallback
end

local function ensurePack(packName, allowThirdParty)
	packName = tostring(packName or ""):lower()
	if THIRD_PARTY_PACKS[packName] and not (allowThirdParty or IconModule.AllowThirdPartyFallback) then
		return nil
	end
	if IconModule._loaded[packName] or IconModule.Icons[packName] then
		return IconModule.Icons[packName]
	end
	local lastFail = IconModule._failedAt[packName]
	if lastFail and (os.clock() - lastFail) < RETRY_COOLDOWN then
		return nil
	end
	local url = PACK_URLS[packName]
	if not url then
		return nil
	end

	local cacheDir = "ArkxiUI/icons_" .. CACHE_VERSION
	local cacheFile = cacheDir .. "/" .. packName .. "_" .. CACHE_VERSION .. ".lua"
	local src = nil

	if not RunService:IsStudio() and type(isfile) == "function" and type(readfile) == "function" then
		local okC, cached = pcall(function()
			return isfile(cacheFile) and readfile(cacheFile) or nil
		end)
		if okC and type(cached) == "string" and #cached > 1000 and cached:find("rbxassetid://", 1, true) then
			src = cached
		end
	end

	if not src then
		local fetched = httpGet(url)
		if fetched and #fetched > 1000 and fetched:find("rbxassetid://", 1, true) then
			src = fetched
			if not RunService:IsStudio() and type(writefile) == "function" then
				pcall(function()
					if type(isfolder) == "function" and type(makefolder) == "function" then
						if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
						if not isfolder(cacheDir) then makefolder(cacheDir) end
					end
					writefile(cacheFile, fetched)
				end)
			end
		end
	end

	if src then
		local okLoad, fn = pcall(loadstring, src)
		if okLoad and type(fn) == "function" then
			local okRun, data = pcall(fn)
			if okRun and type(data) == "table" then
				IconModule.Icons[packName] = data
				IconModule._loaded[packName] = true
				IconModule._failedAt[packName] = nil
				if packName == "solar" and not data.Icons then
					IconModule._rawSolar = data
					IconModule._sortedSolar = nil
				end
				return data
			end
		end
	end

	IconModule._failedAt[packName] = os.clock()
	return nil
end

local function parseIconString(iconString)
	if type(iconString) == "string" then
		local splitIndex = iconString:find(":", 1, true)
		if splitIndex then
			return iconString:sub(1, splitIndex - 1):lower(), iconString:sub(splitIndex + 1)
		end
	end
	return nil, iconString
end

local function hasStyleSuffix(name)
	for st in pairs(VALID_SOLAR_STYLES) do
		local sfx = "-" .. st
		if name:sub(-#sfx) == sfx then
			return true
		end
	end
	return false
end

local function stripStyleSuffix(name)
	for _, st in ipairs(SOLAR_STYLE_ORDER) do
		local sfx = "-" .. st
		if name:sub(-#sfx) == sfx then
			return name:sub(1, #name - #sfx)
		end
	end
	return name
end

local function formatIconResult(val, defaultFormat)
	if type(val) ~= "string" then return val end
	if defaultFormat then
		return { val, { ImageRectSize = Vector2.new(0, 0), ImageRectPosition = Vector2.new(0, 0) } }
	end
	return val
end

local function lookupRawPack(packName, key, defaultFormat)
	local set = ensurePack(packName)
	if not set then return nil end
	if set.Icons and set.Icons[key] then
		local item = set.Icons[key]
		return { set.Spritesheets[tostring(item.Image)] or item.Image, item }
	elseif set[key] and type(set[key]) == "string" and set[key]:find("rbxassetid://", 1, true) then
		return formatIconResult(set[key], defaultFormat)
	end
	return nil
end

local function lookupSolar(name, style, defaultFormat)
	local set = ensurePack("solar")
	if not set then return nil, nil end
	local n = tostring(name or ""):lower()
	if n == "" then return nil, nil end

	local pref = (style and VALID_SOLAR_STYLES[style]) and style or IconModule.SolarStyle
	local hit = lookupRawPack("solar", n, defaultFormat)
	if hit then return hit, n end

	local alias = SOLAR_ALIASES[n]
	if alias then
		if alias.solar then
			local aHit = lookupRawPack("solar", alias.solar .. "-" .. pref, defaultFormat)
			if aHit then return aHit, alias.solar .. "-" .. pref end
			for _, st in ipairs(SOLAR_STYLE_ORDER) do
				local fHit = lookupRawPack("solar", alias.solar .. "-" .. st, defaultFormat)
				if fHit then return fHit, alias.solar .. "-" .. st end
			end
		end
		return nil, alias.lucide
	end

	if not hasStyleSuffix(n) then
		local pHit = lookupRawPack("solar", n .. "-" .. pref, defaultFormat)
		if pHit then return pHit, n .. "-" .. pref end
		for _, st in ipairs(SOLAR_STYLE_ORDER) do
			local fHit = lookupRawPack("solar", n .. "-" .. st, defaultFormat)
			if fHit then return fHit, n .. "-" .. st end
		end
	end
	return nil, stripStyleSuffix(n)
end

function IconModule.AddIcons(packName, iconsData)
	if type(packName) ~= "string" or type(iconsData) ~= "table" then
		error("AddIcons: packName must be string, iconsData must be table")
		return
	end
	packName = packName:lower()
	if not IconModule.Icons[packName] then
		IconModule.Icons[packName] = { Icons = {}, Spritesheets = {} }
	end
	local pack = IconModule.Icons[packName]
	if not pack.Icons then
		pack = { Icons = {}, Spritesheets = {} }
		IconModule.Icons[packName] = pack
	end
	for iconName, iconValue in pairs(iconsData) do
		if type(iconValue) == "number" or (type(iconValue) == "string" and iconValue:match("^rbxassetid://")) then
			local imageId = type(iconValue) == "number" and ("rbxassetid://" .. tostring(iconValue)) or iconValue
			pack.Icons[iconName] = {
				Image = imageId,
				ImageRectSize = Vector2.new(0, 0),
				ImageRectPosition = Vector2.new(0, 0),
				Parts = nil,
			}
			pack.Spritesheets[imageId] = imageId
		elseif type(iconValue) == "table" and iconValue.Image and iconValue.ImageRectSize and iconValue.ImageRectPosition then
			local imageId = type(iconValue.Image) == "number" and ("rbxassetid://" .. tostring(iconValue.Image)) or iconValue.Image
			pack.Icons[iconName] = {
				Image = imageId,
				ImageRectSize = iconValue.ImageRectSize,
				ImageRectPosition = iconValue.ImageRectPosition,
				Parts = iconValue.Parts,
			}
			if not pack.Spritesheets[imageId] then
				pack.Spritesheets[imageId] = imageId
			end
		end
	end
	IconModule._loaded[packName] = true
	if packName == "solar" then
		IconModule._rawSolar = iconsData
		IconModule._sortedSolar = nil
	end
end

function IconModule.SetIconsType(iconType)
	if type(iconType) == "string" and iconType ~= "" then
		IconModule.IconsType = iconType:lower()
	end
end

function IconModule.SetSolarStyle(style)
	style = tostring(style or ""):lower()
	if VALID_SOLAR_STYLES[style] then
		IconModule.SolarStyle = style
		return true
	end
	return false
end

function IconModule.LoadPack(packName, force)
	packName = tostring(packName or "solar"):lower()
	if force then
		IconModule._loaded[packName] = nil
		IconModule._failedAt[packName] = nil
		IconModule.Icons[packName] = nil
	end
	return ensurePack(packName, THIRD_PARTY_PACKS[packName] == true) ~= nil
end

function IconModule.Search(query, limit)
	query = tostring(query or ""):lower()
	limit = tonumber(limit) or 25
	local raw = IconModule._rawSolar or ensurePack("solar")
	if type(raw) ~= "table" then return {} end
	local map = raw.Icons or raw
	if not IconModule._sortedSolar then
		local keys = {}
		for k in pairs(map) do
			keys[#keys + 1] = k
		end
		table.sort(keys)
		IconModule._sortedSolar = keys
	end
	local out = {}
	local sfx = "-" .. IconModule.SolarStyle
	for i = 1, #IconModule._sortedSolar do
		local k = IconModule._sortedSolar[i]
		if query == "" or k:find(query, 1, true) then
			if query ~= "" or k:sub(-#sfx) == sfx then
				out[#out + 1] = k
				if #out >= limit then break end
			end
		end
	end
	return out
end

function IconModule.Init(New, IconThemeTag)
	IconModule.New = New
	IconModule.IconThemeTag = IconThemeTag
	return IconModule
end

function IconModule.Icon(Icon, Type, DefaultFormat)
	if type(Icon) ~= "string" or Icon == "" then return nil end
	DefaultFormat = DefaultFormat ~= false
	if Icon:match("^rbxassetid://") or Icon:match("^rbxasset://") then
		return formatIconResult(Icon, DefaultFormat)
	end

	local iconType, iconName = parseIconString(Icon)
	local targetType = iconType or (Type and not VALID_SOLAR_STYLES[Type] and Type:lower()) or IconModule.IconsType
	local styleOverride = (Type and VALID_SOLAR_STYLES[Type]) and Type or nil

	if targetType == "solar" then
		local sHit, lucideFallback = lookupSolar(iconName, styleOverride, DefaultFormat)
		if sHit then return sHit end
		if IconModule.AllowThirdPartyFallback then
			if lucideFallback then
				local lHit = lookupRawPack("lucide", lucideFallback, DefaultFormat)
				if lHit then return lHit end
			end
			return lookupRawPack("lucide", iconName, DefaultFormat)
		end
		return nil
	end

	local direct = lookupRawPack(targetType, iconName, DefaultFormat)
	if direct then return direct end
	if targetType ~= "solar" then
		local sHit = lookupSolar(iconName, styleOverride, DefaultFormat)
		if sHit then return sHit end
	end
	return nil
end

function IconModule.GetIcon(Icon, Type)
	return IconModule.Icon(Icon, Type, false)
end

function IconModule.Icon2(Icon, Type, DefaultFormat)
	return IconModule.Icon(Icon, Type, true)
end

function IconModule.Image(IconConfig)
	local Icon = {
		Icon = IconConfig.Icon or nil,
		Type = IconConfig.Type,
		Colors = IconConfig.Colors or { (IconModule.IconThemeTag or Color3.new(1, 1, 1)), Color3.new(1, 1, 1) },
		Size = IconConfig.Size or UDim2.new(0, 24, 0, 24),
		IconFrame = nil,
	}
	local Colors = {}
	for i, color in next, Icon.Colors do
		Colors[i] = {
			ThemeTag = typeof(color) == "string" and color,
			Color = typeof(color) == "Color3" and color,
		}
	end
	local IconLabel = IconModule.Icon2(Icon.Icon, Icon.Type)
	if not IconLabel then
		local empty = Instance.new("ImageLabel")
		empty.Size = Icon.Size
		empty.BackgroundTransparency = 1
		Icon.IconFrame = empty
		return Icon
	end
	local isAssetStr = typeof(IconLabel) == "string" and string.find(IconLabel, "rbxassetid://") ~= nil
	local make = IconModule.New
	local props = {
		Size = Icon.Size,
		BackgroundTransparency = 1,
		ImageColor3 = Colors[1] and Colors[1].Color or Color3.new(1, 1, 1),
		Image = isAssetStr and IconLabel or IconLabel[1],
		ImageRectSize = isAssetStr and Vector2.new(0, 0) or (IconLabel[2] and IconLabel[2].ImageRectSize or Vector2.new(0, 0)),
		ImageRectOffset = isAssetStr and Vector2.new(0, 0) or (IconLabel[2] and IconLabel[2].ImageRectPosition or Vector2.new(0, 0)),
	}
	local IconFrame
	if make then
		props.ThemeTag = (Colors[1] and Colors[1].ThemeTag) and { ImageColor3 = Colors[1].ThemeTag } or nil
		IconFrame = make("ImageLabel", props)
	else
		IconFrame = Instance.new("ImageLabel")
		for k, v in pairs(props) do
			IconFrame[k] = v
		end
	end
	if not isAssetStr and IconLabel[2] and IconLabel[2].Parts then
		for idx, part in next, IconLabel[2].Parts do
			local pData = IconModule.Icon(part, Icon.Type)
			if pData then
				local pProps = {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ImageColor3 = (Colors[1 + idx] and Colors[1 + idx].Color) or Color3.new(1, 1, 1),
					Image = pData[1],
					ImageRectSize = pData[2].ImageRectSize,
					ImageRectOffset = pData[2].ImageRectPosition,
					Parent = IconFrame,
				}
				if make then
					pProps.ThemeTag = (Colors[1 + idx] and Colors[1 + idx].ThemeTag) and { ImageColor3 = Colors[1 + idx].ThemeTag } or nil
					make("ImageLabel", pProps)
				else
					local sub = Instance.new("ImageLabel")
					for k, v in pairs(pProps) do sub[k] = v end
				end
			end
		end
	end
	Icon.IconFrame = IconFrame
	return Icon
end

return IconModule
end

__arkxi_mods.defs["src/themes/Fallbacks.lua"] = function()
return function(Creator)
	return {
		-- More soon!

		Primary = "Icon",

		White = Color3.new(1, 1, 1),
		Black = Color3.new(0, 0, 0),

		Dialog = "Accent",

		Background = "Accent",
		BackgroundTransparency = 0,
		Hover = "Text",

		PanelBackground = "White",
		PanelBackgroundTransparency = 0.95,

		WindowBackground = "Background",

		WindowShadow = "Black",
		--WindowShadowTransparency = .7,

		WindowTopbarTitle = "Text",
		WindowTopbarAuthor = "Text",
		WindowTopbarIcon = "Icon",
		WindowTopbarButtonIcon = "Icon",

		--WindowSearchBarBackground = "Background",
		WindowSearchBarBackground = "Dialog",

		TabBackground = "Hover",
		TabBackgroundHover = "Hover",
		TabBackgroundHoverTransparency = 0.97,
		TabBackgroundActive = "Hover",
		TabBackgroundActiveTransparency = 0.93,
		TabText = "Text",
		TabTextTransparency = 0.3,
		TabTextTransparencyActive = 0,
		TabTitle = "Text",
		TabIcon = "Icon",
		TabIconTransparency = 0.4,
		TabIconTransparencyActive = 0.1,
		TabBorderTransparency = 1,
		TabBorderTransparencyActive = 0.75,
		TabBorder = "White",

		ElementBackground = "Text",
		ElementBackgroundTransparency = 0.93,
		ElementBackgroundHover = Creator:AddColor("ElementBackground", "#ffffff", 1 / 10),
		ElementTitle = "Text",
		ElementDesc = "Text",
		ElementIcon = "Icon",

		PopupBackground = "Background",
		PopupBackgroundTransparency = "BackgroundTransparency",
		PopupTitle = "Text",
		PopupContent = "Text",
		PopupIcon = "Icon",

		DialogBackground = "Dialog",
		DialogBackgroundTransparency = "BackgroundTransparency",
		DialogTitle = "Text",
		DialogContent = "Text",
		DialogIcon = "Icon",

		OnAccent = "Black",
		Card = "ElementBackground",
		CardHover = "ElementBackgroundHover",
		Sidebar = "PanelBackground",
		Control = "Button",
		Border = "Outline",
		ControlBorder = Color3.fromHex("#36363D"),
		TextSecondary = "ElementDesc",
		ToggleOff = Color3.fromHex("#2E2E33"),
		ToggleThumbOff = Color3.fromHex("#A1A1AA"),
		Toggle = "Button",
		ToggleBar = "OnAccent",

		Checkbox = "Primary",
		CheckboxIcon = "OnAccent",
		CheckboxBorder = "Outline",
		CheckboxBorderTransparency = 0.25,

		SliderIcon = "Icon",

		Slider = "Primary",
		SliderTrack = Color3.fromHex("#323238"),
		SliderThumb = "White",
		SliderIconFrom = "SliderIcon",
		SliderIconTo = "SliderIcon",

		ProgressBar = "Primary",
		ProgressBarTrack = "Text",
		ProgressBarTrackTransparency = 0.9,
		ProgressBarText = "Text",

		Tooltip = Color3.fromHex("#1F1F22"),
		TooltipText = "White",
		TooltipSecondary = "Primary",
		TooltipSecondaryText = "OnAccent",

		TabSectionIcon = "Icon",

		SectionIcon = "Icon",

		SectionExpandIcon = "Icon",
		SectionExpandIconTransparency = 0.4,
		SectionBox = "Text",
		SectionBoxTransparency = 0.95,
		SectionBoxBorder = "Outline",
		SectionBoxBorderTransparency = 0.25,
		SectionBoxBackground = "Text",
		SectionBoxBackgroundTransparency = 0.97,

		SearchBarBorder = "Outline",
		SearchBarBorderTransparency = 0.25,

		Notification = "Background",
		Notification2 = "White",
		Notification2Transparency = 0.92,
		NotificationTitle = "Text",
		NotificationTitleTransparency = 0,
		NotificationContent = "TextSecondary",
		NotificationContentTransparency = 0.2,
		NotificationDuration = "Primary",
		NotificationDurationTransparency = 0.65,
		NotificationBorder = "Outline",
		NotificationBorderTransparency = 0.25,

		DropdownTabBorder = "Outline",
		DropdownTabBackground = "ElementBackground",
		DropdownBackground = "Background",

		LabelBackground = "White",
		LabelBackgroundTransparency = 0.95,

		ViewportBackground = "ElementBackground",
		ViewportBackgroundTransparency = "ElementBackgroundTransparency",
	}
end
end

__arkxi_mods.defs["src/modules/Creator.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local LocalizationService = cloneref(game:GetService("LocalizationService"))
local HttpService = cloneref(game:GetService("HttpService"))

local DynamicShapeModule = __arkxi_mods.load("src/modules/DynamicShape.lua")

local RenderStepped = RunService.Heartbeat

local Icons = __arkxi_mods.load("src/Icons/Main-v2.lua")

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
	DragStyles = { "Outline", "Brackets", "Ghost", "Frame", "Off" },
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

	Creator.ThemeFallbacks = __arkxi_mods.load("src/themes/Fallbacks.lua")(Creator)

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

local function normalizeDragStyle(style)
	if type(style) == "string" and type(Creator.DragStyles) == "table" then
		for _, valid in ipairs(Creator.DragStyles) do
			if valid == style then
				return valid
			end
		end
	end
	return "Off"
end

local function addCornerBrackets(parent, len, inset, thickness, color, transparency, zIndex)
	local corners = {
		{ name = "BracketTL", anchor = Vector2.new(0, 0), pos = UDim2.new(0, inset, 0, inset), hAnchor = Vector2.new(0, 0), hPos = UDim2.new(0, 0, 0, 0), vAnchor = Vector2.new(0, 0), vPos = UDim2.new(0, 0, 0, 0) },
		{ name = "BracketTR", anchor = Vector2.new(1, 0), pos = UDim2.new(1, -inset, 0, inset), hAnchor = Vector2.new(1, 0), hPos = UDim2.new(1, 0, 0, 0), vAnchor = Vector2.new(1, 0), vPos = UDim2.new(1, 0, 0, 0) },
		{ name = "BracketBL", anchor = Vector2.new(0, 1), pos = UDim2.new(0, inset, 1, -inset), hAnchor = Vector2.new(0, 1), hPos = UDim2.new(0, 0, 1, 0), vAnchor = Vector2.new(0, 1), vPos = UDim2.new(0, 0, 1, 0) },
		{ name = "BracketBR", anchor = Vector2.new(1, 1), pos = UDim2.new(1, -inset, 1, -inset), hAnchor = Vector2.new(1, 1), hPos = UDim2.new(1, 0, 1, 0), vAnchor = Vector2.new(1, 1), vPos = UDim2.new(1, 0, 1, 0) },
	}
	for _, cfg in ipairs(corners) do
		local holder = New("Frame", {
			Name = cfg.name,
			Size = UDim2.fromOffset(len, len),
			Position = cfg.pos,
			AnchorPoint = cfg.anchor,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = zIndex,
			Parent = parent,
		})
		New("Frame", {
			Name = "H",
			Size = UDim2.fromOffset(len, thickness),
			Position = cfg.hPos,
			AnchorPoint = cfg.hAnchor,
			BackgroundColor3 = color,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = zIndex,
			Parent = holder,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		New("Frame", {
			Name = "V",
			Size = UDim2.fromOffset(thickness, len),
			Position = cfg.vPos,
			AnchorPoint = cfg.vAnchor,
			BackgroundColor3 = color,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = zIndex,
			Parent = holder,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
	end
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
	local dragStyle = normalizeDragStyle(dragFadeOpts and dragFadeOpts.DragStyle)
	local activeDragStyle = "Off"
	local previewFrame = nil
	local fadingPreviews = {}
	local overlayGen = 0
	local lastTargetPos = nil

	local function isReducedMotion()
		return ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) or false
	end

	local function getPreviewSize()
		local sz = mainFrame and mainFrame.AbsoluteSize
		if sz and sz.X and sz.Y and sz.X > 0 and sz.Y > 0 then
			return UDim2.fromOffset(sz.X, sz.Y)
		end
		return (mainFrame and mainFrame.Size) or UDim2.fromOffset(0, 0)
	end

	local function getPreviewCornerRadius()
		local ok, corner = pcall(function()
			return mainFrame and mainFrame:FindFirstChildOfClass("UICorner")
		end)
		if ok and corner and corner.CornerRadius then
			return corner.CornerRadius
		end
		return UDim.new(0, 16)
	end

	local function cleanupFading(obj)
		if not obj then
			return
		end
		local onCancel = fadingPreviews[obj]
		fadingPreviews[obj] = nil
		if type(onCancel) == "function" then
			pcall(onCancel)
		end
		Creator.CancelTweens(obj)
		local okDesc, desc = pcall(function()
			return obj:GetDescendants()
		end)
		if okDesc and type(desc) == "table" then
			for _, d in ipairs(desc) do
				Creator.CancelTweens(d)
			end
		end
		pcall(function()
			obj:Destroy()
		end)
	end

	local function destroyPreview(immediate)
		overlayGen = overlayGen + 1
		local cur = previewFrame
		previewFrame = nil
		if cur then
			cleanupFading(cur)
		end
		if immediate then
			local toKill = {}
			for obj in pairs(fadingPreviews) do
				toKill[#toKill + 1] = obj
			end
			for _, obj in ipairs(toKill) do
				cleanupFading(obj)
			end
		end
	end

	local function fadeAndDestroyPreview()
		local target = previewFrame
		previewFrame = nil
		if not target then
			return
		end
		overlayGen = overlayGen + 1
		local myGen = overlayGen
		if isReducedMotion() then
			cleanupFading(target)
			return
		end
		local fadeDur = 0.14
		local cleaned = false
		local completedConn = nil
		local function disconnectConn()
			if completedConn then
				pcall(function()
					completedConn:Disconnect()
				end)
				completedConn = nil
			end
		end
		local function finish()
			if cleaned then
				return
			end
			cleaned = true
			disconnectConn()
			if fadingPreviews[target] then
				cleanupFading(target)
			end
		end
		fadingPreviews[target] = function()
			cleaned = true
			disconnectConn()
		end
		local okDesc, desc = pcall(function()
			return target:GetDescendants()
		end)
		if okDesc and type(desc) == "table" then
			for _, d in ipairs(desc) do
				if d:IsA("UIStroke") then
					Tween(d, fadeDur, { Transparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				elseif d:IsA("Frame") and d.BackgroundTransparency < 0.99 then
					Tween(d, fadeDur, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end
		end
		local masterTween = Tween(target, fadeDur, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		pcall(function()
			if masterTween and masterTween.Completed then
				completedConn = masterTween.Completed:Connect(finish)
			end
		end)
		masterTween:Play()
		task.delay(fadeDur + 0.04, function()
			if myGen == overlayGen or fadingPreviews[target] then
				finish()
			end
		end)
	end

	local function createPreview(pos, styleName)
		destroyPreview(true)
		if not mainFrame or not mainFrame.Parent then
			return false
		end
		local style = styleName or activeDragStyle
		if style == "Off" then
			return false
		end
		local strokeColor = (Creator.Theme and Creator.GetThemeProperty("Text", Creator.Theme)) or Color3.fromHex("#F5F5F7")
		local ghostColor = (Creator.Theme and Creator.GetThemeProperty("Card", Creator.Theme)) or Color3.fromHex("#141417")
		if typeof(strokeColor) ~= "Color3" then
			strokeColor = Color3.fromHex("#F5F5F7")
		end
		if typeof(ghostColor) ~= "Color3" then
			ghostColor = Color3.fromHex("#141417")
		end

		local overlay = New("Frame", {
			Name = "ArkxiDragPreview",
			Size = getPreviewSize(),
			Position = pos or mainFrame.Position,
			AnchorPoint = mainFrame.AnchorPoint or Vector2.new(0, 0),
			BackgroundColor3 = style == "Ghost" and ghostColor or strokeColor,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 40,
			Parent = mainFrame.Parent,
		}, {
			New("UICorner", {
				CornerRadius = getPreviewCornerRadius(),
			}),
		})

		if style == "Outline" then
			overlay.BackgroundTransparency = 0.92
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.2,
				Color = strokeColor,
				ApplyStrokeMode = "Border",
				Parent = overlay,
			})
			addCornerBrackets(overlay, 16, 6, 2, strokeColor, 0.15, 41)
		elseif style == "Brackets" then
			overlay.BackgroundTransparency = 1
			addCornerBrackets(overlay, 22, 0, 2, strokeColor, 0.1, 41)
		elseif style == "Ghost" then
			overlay.BackgroundTransparency = 0.35
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.45,
				Color = strokeColor,
				ApplyStrokeMode = "Border",
				Parent = overlay,
			})
		elseif style == "Frame" then
			overlay.BackgroundTransparency = 1
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.25,
				Color = strokeColor,
				ApplyStrokeMode = "Border",
				Parent = overlay,
			})
		end

		previewFrame = overlay
		return true
	end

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
		DragStyle = dragStyle,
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
		lastTargetPos = targetPos
		if activeDragStyle ~= "Off" and previewFrame and previewFrame.Parent then
			if isReducedMotion() then
				Creator.CancelTweens(previewFrame)
				previewFrame.Position = targetPos
			else
				Creator.Tween(previewFrame, 0.02, {
					Position = targetPos,
				}):Play()
			end
		else
			Creator.Tween(mainFrame, 0.02, {
				Position = targetPos,
			}):Play()
		end
	end

	local function cancelDrag()
		if not dragging then
			destroyPreview(true)
			return
		end
		local sessionStyle = activeDragStyle
		activeDragStyle = "Off"
		dragging = false
		activeInput = nil
		currentDragFrame = nil
		lastTargetPos = nil
		destroyPreview(true)
		if sessionStyle == "Off" then
			applyDragFade(false)
		end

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
					lastTargetPos = startPos
					activeDragStyle = dragStyle
					if activeDragStyle ~= "Off" then
						if not createPreview(startPos, activeDragStyle) then
							activeDragStyle = "Off"
							applyDragFade(true)
						end
					else
						applyDragFade(true)
					end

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
			local sessionStyle = activeDragStyle
			local targetPos = lastTargetPos
			activeDragStyle = "Off"
			lastTargetPos = nil
			dragging = false
			activeInput = nil
			currentDragFrame = nil

			if sessionStyle ~= "Off" then
				if targetPos and mainFrame then
					if isReducedMotion() then
						Creator.CancelTweens(mainFrame)
						mainFrame.Position = targetPos
					else
						Creator.Tween(mainFrame, 0.18, {
							Position = targetPos,
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
					end
				end
				fadeAndDestroyPreview()
			else
				applyDragFade(false)
			end

			if ondrag and typeof(ondrag) == "function" then
				ondrag(false, nil, targetPos)
			end
		end
	end)

	function DragModule:SetStyle(style)
		local normalized = normalizeDragStyle(style)
		local prevStyle = dragStyle
		dragStyle = normalized
		DragModule.DragStyle = normalized
		if dragging then
			if activeDragStyle ~= normalized then
				destroyPreview(true)
				if activeDragStyle == "Off" then
					applyDragFade(false)
				end
				activeDragStyle = normalized
				if normalized == "Off" then
					applyDragFade(true)
				else
					if not createPreview(lastTargetPos or mainFrame.Position, normalized) then
						activeDragStyle = "Off"
						applyDragFade(true)
					end
				end
			end
		elseif prevStyle ~= normalized then
			destroyPreview(true)
		end
		return normalized
	end

	function DragModule:Set(v)
		DragModule.CanDraggable = v
		if not v and dragging then
			cancelDrag()
		end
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
		local sessionStyle = activeDragStyle
		activeDragStyle = "Off"
		dragging = false
		activeInput = nil
		currentDragFrame = nil
		lastTargetPos = nil
		destroyPreview(true)
		if sessionStyle == "Off" then
			applyDragFade(false)
		end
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
end

__arkxi_mods.defs["src/modules/Localization.lua"] = function()
local Localization = {}



-- function Localization:Init(Creator)
    
-- end

function Localization:New(LocalizationConfig, Creator)
    local LocalizationModule = {
        Enabled = LocalizationConfig.Enabled or false,
        Translations = LocalizationConfig.Translations or {},
        Prefix = LocalizationConfig.Prefix or "loc:",
        DefaultLanguage = LocalizationConfig.DefaultLanguage or "en"
    }
    
    Creator.Localization = LocalizationModule
    
    return LocalizationModule
end



return Localization
end

__arkxi_mods.defs["src/modules/Motion.lua"] = function()
-- ArkxiUI Shared Apple Fluid Spring & Micro-Interaction Engine (Lua 5.1 / Luau)
-- Single shared PreRender loop that auto-disconnects when idle (0 idle CPU).

local cloneref = cloneref or clonereference or function(i)
	return i
end

local RunService = cloneref(game:GetService("RunService"))
local GuiService = cloneref(game:GetService("GuiService"))
local TweenService = cloneref(game:GetService("TweenService"))

local Motion = {
	_active = {},
	_activeCount = 0,
	_conn = nil,
	_ArkxiUI = nil,
	Presets = {
		Snappy = { response = 0.24, damping = 0.82 },
		Tab = { response = 0.28, damping = 0.84 },
		Bounce = { response = 0.26, damping = 0.68 },
		Smooth = { response = 0.30, damping = 1.0 },
		Pop = { response = 0.20, damping = 0.72 },
	},
}

function Motion.Init(ArkxiUI)
	Motion._ArkxiUI = ArkxiUI
end

function Motion.IsReduced()
	local ui = Motion._ArkxiUI
	if ui and (ui.ReducedMotion == true or ui.ReducedMotionEnabled == true) then
		return true
	end
	local ok, val = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return ok and val == true
end

local function readNumeric(val)
	local t = typeof(val)
	if t == "number" then
		return "number", { val }
	elseif t == "UDim2" then
		return "UDim2", { val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset }
	elseif t == "Vector2" then
		return "Vector2", { val.X, val.Y }
	elseif t == "Color3" then
		return "Color3", { val.R, val.G, val.B }
	end
	return nil, nil
end

local function buildValue(kind, c)
	if kind == "number" then
		return c[1]
	elseif kind == "UDim2" then
		return UDim2.new(c[1], c[2], c[3], c[4])
	elseif kind == "Vector2" then
		return Vector2.new(c[1], c[2])
	elseif kind == "Color3" then
		return Color3.new(
			math.clamp(c[1], 0, 1),
			math.clamp(c[2], 0, 1),
			math.clamp(c[3], 0, 1)
		)
	end
	return nil
end

local function stopLoopIfIdle()
	if Motion._activeCount <= 0 and Motion._conn then
		Motion._conn:Disconnect()
		Motion._conn = nil
		Motion._activeCount = 0
	end
end

local function stepSprings(dt)
	if type(dt) ~= "number" or dt <= 0 then
		dt = 1 / 60
	end
	if dt > 0.05 then
		dt = 0.05
	end
	local toRemove = {}
	for key, s in pairs(Motion._active) do
		if not s.obj or (typeof(s.obj) == "Instance" and s.obj.Parent == nil and not s.allowUnparented) then
			table.insert(toRemove, key)
		else
			local settled = true
			local omega = (2 * math.pi) / math.max(s.response, 0.05)
			local k = omega * omega
			local d = 2 * s.damping * omega
			for i = 1, #s.curr do
				local diff = s.curr[i] - s.target[i]
				local accel = -k * diff - d * s.vel[i]
				s.vel[i] = s.vel[i] + accel * dt
				s.curr[i] = s.curr[i] + s.vel[i] * dt
				if math.abs(s.curr[i] - s.target[i]) > s.eps or math.abs(s.vel[i]) > s.eps * 4 then
					settled = false
				else
					s.curr[i] = s.target[i]
					s.vel[i] = 0
				end
			end
			local ok = pcall(function()
				s.obj[s.prop] = buildValue(s.kind, s.curr)
			end)
			if not ok or settled then
				table.insert(toRemove, key)
				if ok and s.onComplete then
					pcall(s.onComplete)
				end
			end
		end
	end
	for _, key in ipairs(toRemove) do
		if Motion._active[key] then
			Motion._active[key] = nil
			Motion._activeCount = math.max(0, Motion._activeCount - 1)
		end
	end
	stopLoopIfIdle()
end

local function ensureLoop()
	if Motion._conn then
		return
	end
	local sig = RunService.PreRender or RunService.RenderStepped
	if sig then
		Motion._conn = sig:Connect(stepSprings)
	end
end

function Motion.Spring(obj, prop, target, opts)
	if not obj or not prop then
		return
	end
	opts = opts or Motion.Presets.Snappy
	local preset = type(opts) == "string" and (Motion.Presets[opts] or Motion.Presets.Snappy) or opts
	if Motion.IsReduced() or preset.instant then
		Motion.Cancel(obj, prop)
		pcall(function()
			obj[prop] = target
		end)
		if preset.onComplete then
			pcall(preset.onComplete)
		end
		return
	end
	local okCur, curVal = pcall(function()
		return obj[prop]
	end)
	local kind, targetArr = readNumeric(target)
	local curKind, curArr
	if okCur then
		curKind, curArr = readNumeric(curVal)
	end
	if not kind or curKind ~= kind or not curArr then
		Motion.Cancel(obj, prop)
		pcall(function()
			obj[prop] = target
		end)
		if preset.onComplete then
			pcall(preset.onComplete)
		end
		return
	end
	local key = tostring(obj) .. "::" .. tostring(prop)
	local existing = Motion._active[key]
	local vel = {}
	for i = 1, #targetArr do
		vel[i] = (existing and existing.vel[i]) or 0
	end
	if not existing then
		Motion._activeCount = Motion._activeCount + 1
	end
	Motion._active[key] = {
		obj = obj,
		prop = prop,
		kind = kind,
		curr = curArr,
		target = targetArr,
		vel = vel,
		response = preset.response or 0.24,
		damping = preset.damping or 0.82,
		eps = (kind == "UDim2" or kind == "Vector2") and 0.15 or 0.002,
		allowUnparented = preset.allowUnparented == true,
		onComplete = preset.onComplete,
	}
	ensureLoop()
end

function Motion.Cancel(obj, prop)
	if not obj then
		return
	end
	if prop then
		local key = tostring(obj) .. "::" .. tostring(prop)
		if Motion._active[key] then
			Motion._active[key] = nil
			Motion._activeCount = math.max(0, Motion._activeCount - 1)
			stopLoopIfIdle()
		end
		return
	end
	for key, s in pairs(Motion._active) do
		if s.obj == obj then
			Motion._active[key] = nil
			Motion._activeCount = math.max(0, Motion._activeCount - 1)
		end
	end
	stopLoopIfIdle()
end

-- Tactile 0.972x press compression -> spring rebound (attaches UIScale if absent)
function Motion.Press(button, scaleHost, pressScale)
	if not button then
		return nil
	end
	scaleHost = scaleHost or button
	local uiScale = scaleHost:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = scaleHost
	end
	local downScale = pressScale or 0.972
	local conns = {}
	conns[#conns + 1] = button.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			Motion.Spring(uiScale, "Scale", downScale, { response = 0.14, damping = 0.9 })
		end
	end)
	local function release()
		Motion.Spring(uiScale, "Scale", 1, Motion.Presets.Pop)
	end
	conns[#conns + 1] = button.InputEnded:Connect(release)
	conns[#conns + 1] = button.MouseLeave:Connect(release)
	return function()
		for i = #conns, 1, -1 do
			pcall(function()
				conns[i]:Disconnect()
			end)
			conns[i] = nil
		end
	end
end

-- Subtle diagonal monochrome light sheen sweep across primary CTAs
function Motion.Sheen(host)
	if not host or Motion.IsReduced() then
		return
	end
	local sheen = Instance.new("Frame")
	sheen.Name = "ArkxiSheen"
	sheen.Size = UDim2.new(0.45, 0, 1.8, 0)
	sheen.Position = UDim2.new(-0.55, 0, -0.4, 0)
	sheen.Rotation = 18
	sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sheen.BackgroundTransparency = 0.78
	sheen.BorderSizePixel = 0
	sheen.ZIndex = (host.ZIndex or 1) + 2
	sheen.Parent = host
	local grad = Instance.new("UIGradient")
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = sheen
	local tw = TweenService:Create(sheen, TweenInfo.new(0.48, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1.3, 0, -0.4, 0),
	})
	tw.Completed:Connect(function()
		pcall(function()
			sheen:Destroy()
		end)
	end)
	tw:Play()
end

function Motion.GetActiveCount()
	return Motion._activeCount + (Motion._conn and 1 or 0)
end

function Motion.DestroyAll()
	Motion._active = {}
	Motion._activeCount = 0
	if Motion._conn then
		pcall(function()
			Motion._conn:Disconnect()
		end)
		Motion._conn = nil
	end
end

return Motion
end

__arkxi_mods.defs["src/components/ui/Button.lua"] = function()
local Button = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Button.New(Title, Icon, Callback, Variant, Parent, Dialog, FullRounded, Radius)
	Variant = Variant or "Primary"
	local CornerRadius = Radius or (not FullRounded and 10 or 999)
	local destroyed = false

	local function ResolveColors()
		if Variant == "White" then
			return Color3.fromHex("#F5F5F7"), Color3.fromHex("#0A0A0B"), 0, Color3.fromHex("#FFFFFF"), 0.85
		elseif Variant == "Primary" then
			local bg = GetThemeColor("Primary", "#F5F5F7")
			local fg = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(bg) or Color3.fromHex("#0A0A0B")
			return bg, fg, 0, Color3.fromHex("#FFFFFF"), 0.82
		elseif Variant == "Secondary" then
			local bg = GetThemeColor("Control", "#222226")
			local fg = GetThemeColor("Text", "#F5F5F7")
			local border = GetThemeColor("InputOutline", "#36363D")
			return bg, fg, 0, border, 0.08
		else
			local bg = GetThemeColor("Button", "#26262A")
			local fg = GetThemeColor("Text", "#F5F5F7")
			local border = GetThemeColor("Outline", "#2C2C30")
			return bg, fg, 0.82, border, 0.45
		end
	end

	local initBg, initFg, initBgTrans, initBorder, initBorderTrans = ResolveColors()

	local IconButtonFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData then
		IconButtonFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			ImageColor3 = initFg,
			ImageTransparency = 0,
		})
	end

	local LabelObj = New("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		Text = Title or "Button",
		TextColor3 = initFg,
		AutomaticSize = "XY",
		TextSize = 13.5,
	})

	local BgRound = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		ImageColor3 = initBg,
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Squircle",
		ImageTransparency = initBgTrans,
	})

	local OutlineRound = Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
		ImageColor3 = initBorder,
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = initBorderTrans,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Outline",
	})

	local OverlayRound = Creator.NewRoundFrame(CornerRadius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = (Variant ~= "White" and Variant ~= "Primary") and "Text" or nil,
		},
		ImageColor3 = (Variant == "White" or Variant == "Primary") and Color3.fromHex("#0A0A0B") or nil,
		ImageTransparency = 1,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 8),
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
		IconButtonFrame,
		LabelObj,
	})

	local ButtonScale = New("UIScale", {
		Scale = 1,
	})

	local ButtonFrame = New("TextButton", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = "X",
		Parent = Parent,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, {
		New("UISizeConstraint", {
			MinSize = Vector2.new(44, 44),
		}),
		ButtonScale,
		BgRound,
		OutlineRound,
		OverlayRound,
	})

	local themeConn = Creator:OnThemeChange(function()
		if destroyed or not ButtonFrame.Parent then
			return
		end
		local bg, fg, bgTrans, border, borderTrans = ResolveColors()
		BgRound.ImageColor3 = bg
		BgRound.ImageTransparency = bgTrans
		OutlineRound.ImageColor3 = border
		OutlineRound.ImageTransparency = borderTrans
		LabelObj.TextColor3 = fg
		if IconButtonFrame then
			IconButtonFrame.ImageColor3 = fg
		end
	end)

	Creator.AddSignal(ButtonFrame.MouseEnter, function()
		Tween(OverlayRound, 0.08, { ImageTransparency = 0.92 }):Play()
	end)
	Creator.AddSignal(ButtonFrame.MouseLeave, function()
		Tween(OverlayRound, 0.1, { ImageTransparency = 1 }):Play()
		Motion.Spring(ButtonScale, "Scale", 1, "Pop")
	end)
	Creator.AddSignal(ButtonFrame.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			Motion.Spring(ButtonScale, "Scale", 0.968, { response = 0.14, damping = 0.9 })
			Tween(OverlayRound, 0.08, { ImageTransparency = 0.88 }):Play()
		end
	end)
	Creator.AddSignal(ButtonFrame.InputEnded, function()
		Motion.Spring(ButtonScale, "Scale", 1, "Pop")
		Tween(OverlayRound, 0.1, { ImageTransparency = 1 }):Play()
	end)
	Creator.AddSignal(ButtonFrame.MouseButton1Click, function()
		if Variant == "Primary" or Variant == "White" then
			Motion.Sheen(OverlayRound)
		end
		if Dialog then
			local closeRes = Dialog:Close()
			if type(closeRes) == "function" then
				closeRes()
			end
		end
		if Callback then
			Creator.SafeCallback(Callback)
		end
	end)
	Creator.AddSignal(ButtonFrame.Destroying, function()
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end)

	return ButtonFrame
end

return Button
end

__arkxi_mods.defs["src/components/Notification.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New

local NotificationModule = {
	Size = UDim2.new(0, 256, 1, -100 - 56),
	SizeLower = UDim2.new(0, 256, 1, -56),
	UICorner = 14,
	UIPadding = 12,
	Holder = nil,
	NotificationIndex = 0,
	Notifications = {},
}

function NotificationModule.Init(Parent)
	local NotModule = {
		Lower = false,
	}

	function NotModule.SetLower(val)
		NotModule.Lower = val
		NotModule.Frame.Size = val and NotificationModule.SizeLower or NotificationModule.Size
	end

	NotModule.Frame = New("Frame", {
		Position = UDim2.new(1, -16, 0, 56),
		AnchorPoint = Vector2.new(1, 0),
		Size = NotificationModule.Size,
		Parent = Parent,
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			HorizontalAlignment = "Center",
			SortOrder = "LayoutOrder",
			VerticalAlignment = "Bottom",
			Padding = UDim.new(0, 8),
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 16),
		}),
	})

	local function clampWidth()
		local cam = workspace.CurrentCamera
		local vpW = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
		local w = math.clamp(vpW - 32, 210, 256)
		local hOffset = NotModule.Lower and -56 or -156
		NotModule.Frame.Size = UDim2.new(0, w, 1, hOffset)
	end

	clampWidth()
	if Parent and Parent:IsA("GuiBase2d") then
		Creator.AddSignal(Parent:GetPropertyChangedSignal("AbsoluteSize"), clampWidth)
	end

	return NotModule
end

function NotificationModule.New(Config)
	local Notification = {
		Title = Config.Title or "Notification",
		Content = Config.Content or nil,
		Icon = Config.Icon or nil,
		IconThemed = Config.IconThemed,
		Background = Config.Background,
		BackgroundImageTransparency = Config.BackgroundImageTransparency or 0,
		Duration = Config.Duration or 5,
		Buttons = Config.Buttons or {},
		CanClose = Config.CanClose ~= false,
		UIElements = {},
		Closed = false,
	}

	NotificationModule.NotificationIndex = NotificationModule.NotificationIndex + 1
	local myIndex = NotificationModule.NotificationIndex
	NotificationModule.Notifications[myIndex] = Notification

	local Icon
	if Notification.Icon then
		Icon = Creator.Image(
			Notification.Icon,
			Notification.Title .. ":" .. Notification.Icon,
			0,
			(type(Config.Window) == "table" and Config.Window.Folder) or "Temp",
			"Notification",
			Notification.IconThemed ~= false,
			Notification.IconThemed ~= false,
			"Icon"
		)
		Icon.Size = UDim2.new(0, 18, 0, 18)
		Icon.Position = UDim2.new(0, NotificationModule.UIPadding, 0, NotificationModule.UIPadding + 2)
		Icon.ZIndex = 4
	end

	local CloseButton
	if Notification.CanClose then
		local CloseIconData = Creator.Icon("x")
		local hasCloseImg = CloseIconData and CloseIconData[1] and CloseIconData[1] ~= ""
		CloseButton = New("ImageButton", {
			Image = hasCloseImg and CloseIconData[1] or "",
			ImageRectSize = hasCloseImg and CloseIconData[2] and CloseIconData[2].ImageRectSize or nil,
			ImageRectOffset = hasCloseImg and CloseIconData[2] and CloseIconData[2].ImageRectPosition or nil,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 14, 0, 14),
			Position = UDim2.new(1, -NotificationModule.UIPadding, 0, NotificationModule.UIPadding + 2),
			AnchorPoint = Vector2.new(1, 0),
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageTransparency = 0.25,
			ZIndex = 6,
		}, {
			not hasCloseImg and New("Frame", {
				Size = UDim2.new(0, 10, 0, 10),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
			}, {
				New("Frame", {
					Size = UDim2.new(0, 11, 0, 1.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = 45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
				New("Frame", {
					Size = UDim2.new(0, 11, 0, 1.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = -45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			}) or nil,
			New("TextButton", {
				Size = UDim2.new(0, 44, 0, 44),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Text = "",
				ZIndex = 7,
			}),
		})
	end

	local DurationBar = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ThemeTag = {
			BackgroundTransparency = "NotificationDurationTransparency",
			BackgroundColor3 = "NotificationDuration",
		},
	})

	local DurationTrack = New("Frame", {
		Size = UDim2.new(1, -NotificationModule.UIPadding * 2, 0, 2),
		Position = UDim2.new(0.5, 0, 1, -1),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Name = "DurationFrame",
		ZIndex = 5,
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		DurationBar,
	})

	local TextContainer = New("Frame", {
		Size = UDim2.new(1, Notification.Icon and (-18 - NotificationModule.UIPadding) or 0, 0, 0),
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		ZIndex = 4,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, NotificationModule.UIPadding),
			PaddingLeft = UDim.new(0, NotificationModule.UIPadding),
			PaddingRight = UDim.new(0, NotificationModule.UIPadding),
			PaddingBottom = UDim.new(0, NotificationModule.UIPadding),
		}),
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, -24, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			TextSize = 14,
			ThemeTag = {
				TextColor3 = "NotificationTitle",
				TextTransparency = "NotificationTitleTransparency",
			},
			Text = Notification.Title,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
		}),
	})

	if Notification.Content then
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, 0, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			TextSize = 12.5,
			ThemeTag = {
				TextColor3 = "NotificationContent",
				TextTransparency = "NotificationContentTransparency",
			},
			Text = Notification.Content,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			Parent = TextContainer,
		})
	end

	if #Notification.Buttons > 0 then
		local ButtonsRow = New("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			LayoutOrder = 10,
			Parent = TextContainer,
		}, {
			New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, 8),
				VerticalAlignment = "Center",
				HorizontalAlignment = "Left",
			}),
		})

		for _, b in ipairs(Notification.Buttons) do
			local cb = b.Callback
			local btn = CreateButton(b.Title or "OK", b.Icon, function()
				if cb then
					Creator.SafeCallback(cb)
				end
				Notification:Close()
			end, b.Variant or "Secondary", ButtonsRow, nil, false, 8)
			if btn then
				btn.Size = UDim2.new(0, 0, 0, 44)
				btn.AutomaticSize = "X"
			end
		end
	end

	local BgImage = nil
	if Notification.Background and Notification.Background ~= "" then
		BgImage = New("ImageLabel", {
			Name = "Background",
			Image = Notification.Background,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ScaleType = "Crop",
			ImageTransparency = Notification.BackgroundImageTransparency,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, NotificationModule.UICorner),
			}),
		})
	end

	local Main = Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(1.3, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		AutomaticSize = "Y",
		BackgroundColor3 = Color3.fromHex("#121215"),
		BackgroundTransparency = 0,
		ImageColor3 = Color3.fromHex("#121215"),
		ImageTransparency = 0,
		ThemeTag = {
			ImageColor3 = "Notification",
			BackgroundColor3 = "Notification",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, NotificationModule.UICorner) }),
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = "Border",
			Color = Color3.fromHex("#2E2E33"),
			Transparency = 0,
			ThemeTag = { Color = "Outline" },
		}),
		DurationTrack,
		BgImage,
		TextContainer,
		Icon,
		CloseButton,
	})

	local MainContainer = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Config.Holder,
	}, {
		Main,
	})

	function Notification:Close()
		if Notification.Closed then
			return
		end
		Notification.Closed = true
		NotificationModule.Notifications[myIndex] = nil

		Tween(
			MainContainer,
			0.35,
			{ Size = UDim2.new(1, 0, 0, -8) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		Tween(
			Main,
			0.4,
			{ Position = UDim2.new(1.3, 0, 1, 0) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()

		task.delay(0.42, function()
			if MainContainer then
				MainContainer:Destroy()
			end
		end)
	end

	task.spawn(function()
		task.wait()
		if Notification.Closed then
			return
		end
		local liveScale = (typeof(Creator.UIScale) == "number" and Creator.UIScale > 0) and Creator.UIScale or 1
		local targetH = Main.AbsoluteSize.Y
		if MainContainer.Parent and MainContainer.Parent:IsA("GuiObject") and MainContainer.Parent:FindFirstChildOfClass("UIScale") then
			targetH = targetH / liveScale
		end
		Tween(
			MainContainer,
			0.35,
			{ Size = UDim2.new(1, 0, 0, targetH) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		Tween(Main, 0.35, { Position = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		if Notification.Duration and Notification.Duration > 0 then
			Tween(
				DurationBar,
				Notification.Duration,
				{ Size = UDim2.new(0, 0, 1, 0) },
				Enum.EasingStyle.Linear,
				Enum.EasingDirection.InOut
			):Play()
			task.delay(Notification.Duration, function()
				Notification:Close()
			end)
		end
	end)

	if CloseButton then
		Creator.AddSignal(CloseButton.TextButton.MouseButton1Click, function()
			Notification:Close()
		end)
	end

	return Notification
end

return NotificationModule
end

__arkxi_mods.defs["src/utils/services/Platoboost.lua"] = function()


--[[

    Platoboost API   |   https://platoboost.com/
    
]]

-------------------------------------------------------------------------------
--! json library
--! cryptography library
local a=2^32;local b=a-1;local function c(d,e)local f,g=0,1;while d~=0 or e~=0 do local h,i=d%2,e%2;local j=(h+i)%2;f=f+j*g;d=math.floor(d/2)e=math.floor(e/2)g=g*2 end;return f%a end;local function k(d,e,l,...)local m;if e then d=d%a;e=e%a;m=c(d,e)if l then m=k(m,l,...)end;return m elseif d then return d%a else return 0 end end;local function n(d,e,l,...)local m;if e then d=d%a;e=e%a;m=(d+e-c(d,e))/2;if l then m=n(m,l,...)end;return m elseif d then return d%a else return b end end;local function o(p)return b-p end;local function q(d,r)if r<0 then return lshift(d,-r)end;return math.floor(d%2^32/2^r)end;local function s(p,r)if r>31 or r<-31 then return 0 end;return q(p%a,r)end;local function lshift(d,r)if r<0 then return s(d,-r)end;return d*2^r%2^32 end;local function t(p,r)p=p%a;r=r%32;local u=n(p,2^r-1)return s(p,r)+lshift(u,32-r)end;local v={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}local function w(x)return string.gsub(x,".",function(l)return string.format("%02x",string.byte(l))end)end;local function y(z,A)local x=""for B=1,A do local C=z%256;x=string.char(C)..x;z=(z-C)/256 end;return x end;local function D(x,B)local A=0;for B=B,B+3 do A=A*256+string.byte(x,B)end;return A end;local function E(F,G)local H=64-(G+9)%64;G=y(8*G,8)F=F.."\128"..string.rep("\0",H)..G;assert(#F%64==0)return F end;local function I(J)J[1]=0x6a09e667;J[2]=0xbb67ae85;J[3]=0x3c6ef372;J[4]=0xa54ff53a;J[5]=0x510e527f;J[6]=0x9b05688c;J[7]=0x1f83d9ab;J[8]=0x5be0cd19;return J end;local function K(F,B,J)local L={}for M=1,16 do L[M]=D(F,B+(M-1)*4)end;for M=17,64 do local N=L[M-15]local O=k(t(N,7),t(N,18),s(N,3))N=L[M-2]L[M]=(L[M-16]+O+L[M-7]+k(t(N,17),t(N,19),s(N,10)))%a end;local d,e,l,P,Q,R,S,T=J[1],J[2],J[3],J[4],J[5],J[6],J[7],J[8]for B=1,64 do local O=k(t(d,2),t(d,13),t(d,22))local U=k(n(d,e),n(d,l),n(e,l))local V=(O+U)%a;local W=k(t(Q,6),t(Q,11),t(Q,25))local X=k(n(Q,R),n(o(Q),S))local Y=(T+W+X+v[B]+L[B])%a;T=S;S=R;R=Q;Q=(P+Y)%a;P=l;l=e;e=d;d=(Y+V)%a end;J[1]=(J[1]+d)%a;J[2]=(J[2]+e)%a;J[3]=(J[3]+l)%a;J[4]=(J[4]+P)%a;J[5]=(J[5]+Q)%a;J[6]=(J[6]+R)%a;J[7]=(J[7]+S)%a;J[8]=(J[8]+T)%a end;local function Z(F)F=E(F,#F)local J=I({})for B=1,#F,64 do K(F,B,J)end;return w(y(J[1],4)..y(J[2],4)..y(J[3],4)..y(J[4],4)..y(J[5],4)..y(J[6],4)..y(J[7],4)..y(J[8],4))end;local e;local l={["\\"]="\\",["\""]="\"",["\b"]="b",["\f"]="f",["\n"]="n",["\r"]="r",["\t"]="t"}local P={["/"]="/"}for Q,R in pairs(l)do P[R]=Q end;local S=function(T)return"\\"..(l[T]or string.format("u%04x",T:byte()))end;local B=function(M)return"null"end;local v=function(M,z)local _={}z=z or{}if z[M]then error("circular reference")end;z[M]=true;if rawget(M,1)~=nil or next(M)==nil then local A=0;for Q in pairs(M)do if type(Q)~="number"then error("invalid table: mixed or invalid key types")end;A=A+1 end;if A~=#M then error("invalid table: sparse array")end;for a0,R in ipairs(M)do table.insert(_,e(R,z))end;z[M]=nil;return"["..table.concat(_,",").."]"else for Q,R in pairs(M)do if type(Q)~="string"then error("invalid table: mixed or invalid key types")end;table.insert(_,e(Q,z)..":"..e(R,z))end;z[M]=nil;return"{"..table.concat(_,",").."}"end end;local g=function(M)return'"'..M:gsub('[%z\1-\31\\"]',S)..'"'end;local a1=function(M)if M~=M or M<=-math.huge or M>=math.huge then error("unexpected number value '"..tostring(M).."'")end;return string.format("%.14g",M)end;local j={["nil"]=B,["table"]=v,["string"]=g,["number"]=a1,["boolean"]=tostring}e=function(M,z)local x=type(M)local a2=j[x]if a2 then return a2(M,z)end;error("unexpected type '"..x.."'")end;local a3=function(M)return e(M)end;local a4;local N=function(...)local _={}for a0=1,select("#",...)do _[select(a0,...)]=true end;return _ end;local L=N(" ","\t","\r","\n")local p=N(" ","\t","\r","\n","]","}",",")local a5=N("\\","/",'"',"b","f","n","r","t","u")local m=N("true","false","null")local a6={["true"]=true,["false"]=false,["null"]=nil}local a7=function(a8,a9,aa,ab)for a0=a9,#a8 do if aa[a8:sub(a0,a0)]~=ab then return a0 end end;return#a8+1 end;local ac=function(a8,a9,J)local ad=1;local ae=1;for a0=1,a9-1 do ae=ae+1;if a8:sub(a0,a0)=="\n"then ad=ad+1;ae=1 end end;error(string.format("%s at line %d col %d",J,ad,ae))end;local af=function(A)local a2=math.floor;if A<=0x7f then return string.char(A)elseif A<=0x7ff then return string.char(a2(A/64)+192,A%64+128)elseif A<=0xffff then return string.char(a2(A/4096)+224,a2(A%4096/64)+128,A%64+128)elseif A<=0x10ffff then return string.char(a2(A/262144)+240,a2(A%262144/4096)+128,a2(A%4096/64)+128,A%64+128)end;error(string.format("invalid unicode codepoint '%x'",A))end;local ag=function(ah)local ai=tonumber(ah:sub(1,4),16)local aj=tonumber(ah:sub(7,10),16)if aj then return af((ai-0xd800)*0x400+aj-0xdc00+0x10000)else return af(ai)end end;local ak=function(a8,a0)local _=""local al=a0+1;local Q=al;while al<=#a8 do local am=a8:byte(al)if am<32 then ac(a8,al,"control character in string")elseif am==92 then _=_..a8:sub(Q,al-1)al=al+1;local T=a8:sub(al,al)if T=="u"then local an=a8:match("^[dD][89aAbB]%x%x\\u%x%x%x%x",al+1)or a8:match("^%x%x%x%x",al+1)or ac(a8,al-1,"invalid unicode escape in string")_=_..ag(an)al=al+#an else if not a5[T]then ac(a8,al-1,"invalid escape char '"..T.."' in string")end;_=_..P[T]end;Q=al+1 elseif am==34 then _=_..a8:sub(Q,al-1)return _,al+1 end;al=al+1 end;ac(a8,a0,"expected closing quote for string")end;local ao=function(a8,a0)local am=a7(a8,a0,p)local ah=a8:sub(a0,am-1)local A=tonumber(ah)if not A then ac(a8,a0,"invalid number '"..ah.."'")end;return A,am end;local ap=function(a8,a0)local am=a7(a8,a0,p)local aq=a8:sub(a0,am-1)if not m[aq]then ac(a8,a0,"invalid literal '"..aq.."'")end;return a6[aq],am end;local ar=function(a8,a0)local _={}local A=1;a0=a0+1;while 1 do local am;a0=a7(a8,a0,L,true)if a8:sub(a0,a0)=="]"then a0=a0+1;break end;am,a0=a4(a8,a0)_[A]=am;A=A+1;a0=a7(a8,a0,L,true)local as=a8:sub(a0,a0)a0=a0+1;if as=="]"then break end;if as~=","then ac(a8,a0,"expected ']' or ','")end end;return _,a0 end;local at=function(a8,a0)local _={}a0=a0+1;while 1 do local au,M;a0=a7(a8,a0,L,true)if a8:sub(a0,a0)=="}"then a0=a0+1;break end;if a8:sub(a0,a0)~='"'then ac(a8,a0,"expected string for key")end;au,a0=a4(a8,a0)a0=a7(a8,a0,L,true)if a8:sub(a0,a0)~=":"then ac(a8,a0,"expected ':' after key")end;a0=a7(a8,a0+1,L,true)M,a0=a4(a8,a0)_[au]=M;a0=a7(a8,a0,L,true)local as=a8:sub(a0,a0)a0=a0+1;if as=="}"then break end;if as~=","then ac(a8,a0,"expected '}' or ','")end end;return _,a0 end;local av={['"']=ak,["0"]=ao,["1"]=ao,["2"]=ao,["3"]=ao,["4"]=ao,["5"]=ao,["6"]=ao,["7"]=ao,["8"]=ao,["9"]=ao,["-"]=ao,["t"]=ap,["f"]=ap,["n"]=ap,["["]=ar,["{"]=at}a4=function(a8,a9)local as=a8:sub(a9,a9)local a2=av[as]if a2 then return a2(a8,a9)end;ac(a8,a9,"unexpected character '"..as.."'")end;local aw=function(a8)if type(a8)~="string"then error("expected argument of type string, got "..type(a8))end;local _,a9=a4(a8,a7(a8,1,L,true))a9=a7(a8,a9,L,true)if a9<=#a8 then ac(a8,a9,"trailing garbage")end;return _ end;
local lEncode, lDecode, lDigest = a3, aw, Z;
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
--! platoboost library

local Platoboost = {}

local cloneref = (cloneref or clonereference or function(instance) return instance end)


function Platoboost.New(Service, Secret)
    --! configuration
    local service = Service;  -- your service id, this is used to identify your service.
    local secret = Secret;  -- make sure to obfuscate this if you want to ensure security.
    local useNonce = true;  -- use a nonce to prevent replay attacks and request tampering.
    
    --! callbacks
    local onMessage = function(message) end;
    
    --! wait for game to load
    repeat task.wait(1) until game:IsLoaded();
    
    --! functions
    local requestSending = false;
    local fSetClipboard, fRequest, fStringChar, fToString, fStringSub, fOsTime, fMathRandom, fMathFloor, fGetHwid = setclipboard or toclipboard, request or http_request or syn_request, string.char, tostring, string.sub, os.time, math.random, math.floor, gethwid or function() return cloneref(game:GetService("Players")).LocalPlayer.UserId end
    local cachedLink, cachedTime = "", 0;
    
    --! pick host
    local host = "https://api.platoboost.app";
    local hostResponse = fRequest({
        Url = host .. "/public/connectivity",
        Method = "GET"
    });
    if hostResponse.StatusCode ~= 200 and hostResponse.StatusCode ~= 429 then
        host = "https://api.platoboost.net";
    end
    
    --!optimize 2
    function cacheLink()
        if cachedTime + (10*60) < fOsTime() then
            local response = fRequest({
                Url = host .. "/public/start",
                Method = "POST",
                Body = lEncode({
                    service = service,
                    identifier = lDigest(fGetHwid())
                }),
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["User-Agent"] = "Roblox/Exploit"
                }
            });
    
            if response.StatusCode == 200 then
                local decoded = lDecode(response.Body);
    
                if decoded.success == true then
                    cachedLink = decoded.data.url;
                    cachedTime = fOsTime();
                    return true, cachedLink;
                else
                    onMessage(decoded.message);
                    return false, decoded.message;
                end
            elseif response.StatusCode == 429 then
                local msg = "you are being rate limited, please wait 20 seconds and try again.";
                onMessage(msg);
                return false, msg;
            end
    
            local msg = "Failed to cache link.";
            onMessage(msg);
            return false, msg;
        else
            return true, cachedLink;
        end
    end
    
    cacheLink();
    
    --!optimize 2
    local generateNonce = function()
        local str = ""
        for _ = 1, 16 do
            str = str .. fStringChar(fMathFloor(fMathRandom() * (122 - 97 + 1)) + 97)
        end
        return str
    end
    
    --!optimize 1
    for _ = 1, 5 do
        local oNonce = generateNonce();
        task.wait(0.2)
        if generateNonce() == oNonce then
            local msg = "platoboost nonce error.";
            onMessage(msg);
            error(msg);
        end
    end
    
    --!optimize 2
    local copyLink = function()
        local success, link = cacheLink();
        
        if success then
            fSetClipboard(link);
        end
    end
    
    --!optimize 2
    local redeemKey = function(key)
        local nonce = generateNonce();
        local endpoint = host .. "/public/redeem/" .. fToString(service);
    
        local body = {
            identifier = lDigest(fGetHwid()),
            key = key
        }
    
        if useNonce then
            body.nonce = nonce;
        end
    
        local response = fRequest({
            Url = endpoint,
            Method = "POST",
            Body = lEncode(body),
            Headers = {
                ["Content-Type"] = "application/json"
            }
        });
    
        if response.StatusCode == 200 then
            local decoded = lDecode(response.Body);
    
            if decoded.success == true then
                if decoded.data.valid == true then
                    if useNonce then
                        if decoded.data.hash == lDigest("true" .. "-" .. nonce .. "-" .. secret) then
                            return true;
                        else
                            onMessage("failed to verify integrity.");
                            return false;
                        end    
                    else
                        return true;
                    end
                else
                    onMessage("key is invalid.");
                    return false;
                end
            else
                if fStringSub(decoded.message, 1, 27) == "unique constraint violation" then
                    onMessage("you already have an active key, please wait for it to expire before redeeming it.");
                    return false;
                else
                    onMessage(decoded.message);
                    return false;
                end
            end
        elseif response.StatusCode == 429 then
            onMessage("you are being rate limited, please wait 20 seconds and try again.");
            return false;
        else
            onMessage("server returned an invalid status code, please try again later.");
            return false; 
        end
    end
    
    --!optimize 2
    local verifyKey = function(key)
        if requestSending == true then
            return false, ("A request is already being sent, please slow down.");
        else
            requestSending = true;
        end
    
        local nonce = generateNonce();
        local endpoint = host .. "/public/whitelist/" .. fToString(service) .. "?identifier=" .. lDigest(fGetHwid()) .. "&key=" .. key;
    
        if useNonce then
            endpoint = endpoint .. "&nonce=" .. nonce;
        end
    
        local response = fRequest({
            Url = endpoint,
            Method = "GET",
        });
    
        requestSending = false;
    
        if response.StatusCode == 200 then
            local decoded = lDecode(response.Body);
    
            if decoded.success == true then
                if decoded.data.valid == true then
                    if useNonce then
                        if decoded.data.hash == lDigest("true" .. "-" .. nonce .. "-" .. secret) then
                            return true, "";
                        else
                            return false, ("failed to verify integrity.");
                        end
                    else
                        return true;
                    end
                else
                    if fStringSub(key, 1, 4) == "KEY_" then
                        return true, redeemKey(key);
                    else
                        return false, ("Key is invalid.");
                    end
                end
            else
                return false, (decoded.message);
            end
        elseif response.StatusCode == 429 then
            return false, ("You are being rate limited, please wait 20 seconds and try again.");
        else
            return false, ("Server returned an invalid status code, please try again later.");
        end
    end
    
    --!optimize 2
    local getFlag = function(name)
        local nonce = generateNonce();
        local endpoint = host .. "/public/flag/" .. fToString(service) .. "?name=" .. name;
    
        if useNonce then
            endpoint = endpoint .. "&nonce=" .. nonce;
        end
    
        local response = fRequest({
            Url = endpoint,
            Method = "GET",
        });
    
        if response.StatusCode == 200 then
            local decoded = lDecode(response.Body);
    
            if decoded.success == true then
                if useNonce then
                    if decoded.data.hash == lDigest(fToString(decoded.data.value) .. "-" .. nonce .. "-" .. secret) then
                        return decoded.data.value;
                    else
                        onMessage("failed to verify integrity.");
                        return nil;
                    end
                else
                    return decoded.data.value;
                end
            else
                onMessage(decoded.message);
                return nil;
            end
        else
            return nil;
        end
    end
    
    
    return {
        Verify = verifyKey,
        GetFlag = getFlag,
        Copy = copyLink,
    }
end


return Platoboost
end

__arkxi_mods.defs["src/utils/services/PandaDevelopment.lua"] = function()
--[[

    Panda Development API   |   https://pandadevelopment.net/
    
]]

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local HttpService = cloneref(game:GetService("HttpService"))
local PandaDevelopment = {}

function PandaDevelopment.New(serviceId)
	local hwid = gethwid or function()
		return cloneref(game:GetService("Players")).LocalPlayer.UserId
	end
	local frequest, fsetclipboard = request or http_request or syn_request, setclipboard or toclipboard

	function ValidateKey(key)
		local validationUrl = "https://api.pandauth.com/api/v1/keys/validate"

		local payload = {
			ServiceID = serviceId,
			HWID = tostring(hwid()),
			Key = tostring(key),
		}

		local jsonData = HttpService:JSONEncode(payload)
		local success, response = pcall(function()
			return frequest({
				Url = validationUrl,
				Method = "POST",
				Headers = {
					["User-Agent"] = "Roblox/Exploit",
					["Content-Type"] = "application/json",
				},
				Body = jsonData,
			})
		end)

		if success and response then
			if response.Success then
				local decodeSuccess, jsonData = pcall(function()
					return HttpService:JSONDecode(response.Body)
				end)

				if decodeSuccess and jsonData then
					if jsonData.Authenticated_Status and jsonData.Authenticated_Status == "Success" then
						return true, "Authenticated"
					else
						local reason = jsonData.Note or "Unknown reason"
						return false, "Authentication failed: " .. reason
					end
				else
					return false, "JSON decode error"
				end
			else
				warn(
					" HTTP request was not successful. Code: "
						.. tostring(response.StatusCode)
						.. " Message: "
						.. response.StatusMessage
				)
				return false, "HTTP request failed: " .. response.StatusMessage
			end
		else
			return false, "Request pcall error"
		end
	end

	function GetKeyLink()
		return "https://new.pandadevelopment.net/getkey/" .. tostring(serviceId) .. "?hwid=" .. tostring(hwid())
	end

	function CopyLink()
		return fsetclipboard(GetKeyLink())
	end

	return {
		Verify = ValidateKey,
		Copy = CopyLink,
	}
end

return PandaDevelopment
end

__arkxi_mods.defs["src/utils/services/Luarmor.lua"] = function()
--[[

    Luarmor API   |   https://luarmor.net
    
]]

local Luarmor = {}

function Luarmor.New(scriptId, discord)
	local APIURL = "https://sdkapi-public.luarmor.net/library.lua"

	local API = loadstring(game.HttpGet and game:HttpGet(APIURL) or HttpService:GetAsync(APIURL))()
	local fsetclipboard = setclipboard or toclipboard

	API.script_id = scriptId

	function ValidateKey(key)
		local status = API.check_key(key)
		--print(status)

		if status.code == "KEY_VALID" then
			return true, "Whitelisted!"
		elseif status.code == "KEY_HWID_LOCKED" then
			return false, "Key linked to a different HWID. Please reset it using our bot"
		elseif status.code == "KEY_INCORRECT" then
			return false, "Key is wrong or deleted!"
		else
			return false, "Key check failed:" .. status.message .. " Code: " .. status.code
		end
	end

	function CopyLink()
		fsetclipboard(tostring(discord))
	end

	return {
		Verify = ValidateKey,
		Copy = CopyLink,
	}
end

return Luarmor
end

__arkxi_mods.defs["src/utils/services/JunkieDevelopment.lua"] = function()


--[[

    Junkie Development API   |   

]]

local JunkieDevelopment = {}

function JunkieDevelopment.New(ServiceId, ApiKey, Provider)
    JunkieProtected.API_KEY = ApiKey
    JunkieProtected.PROVIDER = Provider
    JunkieProtected.SERVICE_ID = ServiceId

    local function ValidateKey(key)
        if not key or key == "" then
            print("No key provided!")
            --game.Players.LocalPlayer:Kick("No key provided. Please get a key.")
            return false, "No key provided. Please get a key."
        end

        local keylessCheck = JunkieProtected.IsKeylessMode()
        if keylessCheck and keylessCheck.keyless_mode then
            print("Keyless mode enabled. Starting script...")
            return true, "Keyless mode enabled. Starting script..."
        end

        local result = JunkieProtected.ValidateKey({ Key = key })
        if result == "valid" then
            print("Key is valid! Starting script...")
            load()                                                                                                               
            if _G.JD_IsPremium then                       
                print("Premium user detected!")
            else
                print("Standard user")
            end

            return true, "Key is valid!"
        else
            local keyLink = JunkieProtected.GetKeyLink()
            print("Invalid key!")
            --game.Players.LocalPlayer:Kick("Invalid key. Get one from: " .. keyLink)
            return false, "Invalid key. Get one from:" .. keyLink
        end                                                                                                            
    end

    local function copyLink()
        local link = JunkieProtected.GetKeyLink()                                                                                        
        --print("Get your key: " .. link)                                                                                                
        if setclipboard then
            setclipboard(link)
        end
    end                                                                                                                                                                                                                                                                       
    return {
        Verify = ValidateKey,
        Copy = copyLink
    }
end

return JunkieDevelopment
end

__arkxi_mods.defs["src/utils/services/Init.lua"] = function()
return {
    platoboost = {
        Name = "Platoboost",
        Icon = "rbxassetid://75920162824531",
        Args = {"ServiceId", "Secret"},
        
        New = __arkxi_mods.load("src/utils/services/Platoboost.lua").New
    },
    pandadevelopment = {
        Name = "Panda Development",
        Icon = "panda",
        Args = {"ServiceId"},
        
        New = __arkxi_mods.load("src/utils/services/PandaDevelopment.lua").New
    },
    luarmor = {
        Name = "Luarmor",
        Icon = "rbxassetid://130918283130165",
        Args = {"ScriptId", "Discord"},
        
        New = __arkxi_mods.load("src/utils/services/Luarmor.lua").New
    },
    junkiedevelopment = {
        Name = "Junkie Development",
        Icon = "rbxassetid://106310347705078",
        Args = {"ServiceId", "ApiKey", "Provider"},

        New = __arkxi_mods.load("src/utils/services/JunkieDevelopment.lua").New
    },

    -- other services soon...
}
end

__arkxi_mods.defs["build/package.lua"] = function()
-- Generated from package.json | build/bundle.py

return [[
{
  "name": "arkxiui",
  "version": "2.1.0-Arkxi",
  "main": "./ArkxiUI.lua",
  "repository": "https://github.com/OwingOP/ArkxiUI",
  "discord": "https://discord.gg/sMCHwCjEnp",
  "author": "Arkxi-Hub",
  "description": "ArkxiUI \u2014 Monochrome AMOLED Glass Roblox UI Library (Apple G\u00b2 Squircles, ArkxiAcrylic, Solar Icons, Koi-A Crest)",
  "license": "MIT",
  "scripts": {
    "build": "python3 build/bundle.py"
  }
}
]]
end

__arkxi_mods.defs["src/components/ui/Input.lua"] = function()
local Input = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Input.New(Placeholder, Icon, Parent, Type, Callback, OnChange, Radius, ClearTextOnFocus, RemoveGlass)
	Type = Type or "Input"
	local CornerRadius = Radius or 9
	local IconInputFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData and IconData[1] and IconData[1] ~= "" then
		IconInputFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageColor3 = GetThemeColor("Icon", "#A1A1AA"),
			ZIndex = 3,
		})
	end

	local isMulti = Type == "Textarea"

	local TextBox = New("TextBox", {
		BackgroundTransparency = 1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Size = UDim2.new(1, IconInputFrame and -24 or 0, 1, 0),
		PlaceholderText = Placeholder or "",
		Text = "",
		ClearTextOnFocus = ClearTextOnFocus or false,
		ClipsDescendants = true,
		TextWrapped = isMulti,
		MultiLine = isMulti,
		TextXAlignment = "Left",
		TextYAlignment = isMulti and "Top" or "Center",
		ThemeTag = {
			PlaceholderColor3 = "Placeholder",
			TextColor3 = "Text",
		},
		PlaceholderColor3 = GetThemeColor("Placeholder", "#8A8A93"),
		TextColor3 = GetThemeColor("Text", "#F5F5F7"),
		ZIndex = 3,
	})

	-- Clean native Frame + UICorner + single UIStroke (fixes 9-slice Squircle + UICorner corner-circle blobs!)
	local BorderStroke = New("UIStroke", {
		Thickness = 1,
		Transparency = RemoveGlass and 1 or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		ThemeTag = {
			Color = "InputOutline",
		},
		Color = GetThemeColor("InputOutline", "#36363D"),
		Name = "Outline",
	})

	local Surface = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Frame",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ThemeTag = {
			BackgroundColor3 = "Control",
		},
		BackgroundColor3 = GetThemeColor("Control", "#222226"),
		BackgroundTransparency = 0,
		ZIndex = 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, CornerRadius),
		}),
		BorderStroke,
		New("UIPadding", {
			PaddingTop = UDim.new(0, isMulti and 12 or 0),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, isMulti and 12 or 0),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 8),
			VerticalAlignment = isMulti and "Top" or "Center",
			HorizontalAlignment = "Left",
		}),
		IconInputFrame,
		TextBox,
	})

	local InputFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Parent,
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Frame",
		}, {
			Surface,
		}),
	})

	Creator.AddSignal(TextBox.Focused, function()
		Motion.Spring(BorderStroke, "Color", GetThemeColor("Accent", "#F5F5F7"), "Snappy")
		Motion.Spring(BorderStroke, "Thickness", 1.5, "Snappy")
	end)
	Creator.AddSignal(TextBox.FocusLost, function()
		Motion.Spring(BorderStroke, "Color", GetThemeColor("InputOutline", "#36363D"), "Snappy")
		Motion.Spring(BorderStroke, "Thickness", 1, "Snappy")
		if not OnChange and Callback then
			Creator.SafeCallback(Callback, TextBox.Text)
		end
	end)

	if OnChange then
		Creator.AddSignal(TextBox:GetPropertyChangedSignal("Text"), function()
			if Callback then
				Creator.SafeCallback(Callback, TextBox.Text)
			end
		end)
	end

	return InputFrame
end

return Input
end

__arkxi_mods.defs["src/components/window/Dialog.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local DialogModule = {
	Holder = nil,
	Parent = nil,
}

local function GetViewportSize()
	local vp = Vector2.new(1280, 720)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
			vp = cam.ViewportSize
		end
	end)
	return vp
end

local function GetGuiInsetTop()
	local top = 0
	pcall(function()
		local inset = GuiService:GetGuiInset()
		if inset and typeof(inset.Y) == "number" then
			top = inset.Y
		end
	end)
	return top
end

function DialogModule.Create(Key, Type, Window, ArkxiUI, Parent)
	local Dialog = {
		UICorner = Key and 24 or 22,
		UIPadding = Key and 0 or 14,

		Window = Window,
		ArkxiUI = ArkxiUI,
		Closed = false,
		OnCloseCallback = nil,

		UIElements = {},
	}

	Type = Type or "Dialog"

	local function getDur(base)
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return 0
		end
		return base
	end

	local dismissConns = {}
	local function cleanupDismiss()
		for i = #dismissConns, 1, -1 do
			local conn = dismissConns[i]
			dismissConns[i] = nil
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
	end

	local cornerRadius = (Window and Window.UICorner) or 20
	if not Key then
		Dialog.UIElements.FullScreen = New("TextButton", {
			ZIndex = 999,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 1, 0),
			Active = false,
			Visible = false,
			ThemeTag = {
				BackgroundColor3 = "WindowShadow",
			},
			Parent = DialogModule.Parent
				or (Window and Window.UIElements and Window.UIElements.Main and Window.UIElements.Main.Main)
				or Parent,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, cornerRadius),
			}),
		})
	end

	Dialog.UIElements.Main = New("Frame", {
		Size = UDim2.new(0, 280, 0, 0),
		ThemeTag = {
			BackgroundColor3 = Type .. "Background",
		},
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Visible = false,
		Active = true,
		ZIndex = 99999,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, Dialog.UIPadding),
			PaddingLeft = UDim.new(0, Dialog.UIPadding),
			PaddingRight = UDim.new(0, Dialog.UIPadding),
			PaddingBottom = UDim.new(0, Dialog.UIPadding),
		}),
	})

	local DialogScale = New("UIScale", {
		Scale = 0.96,
	})
	Dialog.UIElements.Scale = DialogScale

	local targetScale = 1

	Dialog.UIElements.MainContainer = Creator.NewRoundFrame(Dialog.UICorner, "Squircle", {
		Visible = false,
		ImageTransparency = Key and 0 or 1,
		Parent = (not Key and Dialog.UIElements.FullScreen) or Parent,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = "XY",
		ThemeTag = {
			ImageColor3 = Type .. "Background",
			ImageTransparency = Type .. "BackgroundTransparency",
		},
		ZIndex = 9999,
	}, {
		DialogScale,
		Creator.NewRoundFrame(Dialog.UICorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.15,
			Active = false,
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ZIndex = 10000,
		}),
		Dialog.UIElements.Main,
	})

	local function getHostScale()
		local winMain = Window and Window.UIElements and Window.UIElements.Main and Window.UIElements.Main.Main
		local host = (not Key and Dialog.UIElements.FullScreen and Dialog.UIElements.FullScreen.Parent)
			or (Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Parent)
		if winMain and host == winMain and Window.GetUIScale then
			local ok, s = pcall(function()
				return Window:GetUIScale()
			end)
			if ok and typeof(s) == "number" and s > 0 then
				return s
			end
		end
		return 1
	end

	local function guardAutoSizeFeedback()
		local m = Dialog.UIElements.Main
		local mc = Dialog.UIElements.MainContainer
		if not (m and mc and m.Size) then
			return
		end
		local mcAuto = mc.AutomaticSize
		if m.Size.X.Scale > 0 and (mcAuto == Enum.AutomaticSize.XY or mcAuto == "XY" or mcAuto == Enum.AutomaticSize.X or mcAuto == "X") then
			local vp = GetViewportSize()
			local fallbackW = math.min(math.max(vp.X - 48, 260), 380)
			m.Size = UDim2.new(0, fallbackW, 0, m.Size.Y.Offset)
		end
	end

	local function computeFitScale()
		guardAutoSizeFeedback()
		local vp = GetViewportSize()
		local insetTop = GetGuiInsetTop()
		local maxW = math.max(vp.X - 32, 200)
		local maxH = math.max(vp.Y - insetTop - 24, 180)
		local mc = Dialog.UIElements.MainContainer
		local m = Dialog.UIElements.Main
		local dw, dh = 0, 0

		if mc and mc.Size and mc.Size.X.Scale == 0 and mc.Size.Y.Scale == 0 and mc.Size.X.Offset > 0 and mc.Size.Y.Offset > 0 then
			dw, dh = mc.Size.X.Offset, mc.Size.Y.Offset
		elseif m and m.Size and m.Size.X.Scale == 0 and m.Size.Y.Scale == 0 and m.Size.X.Offset > 0 and m.Size.Y.Offset > 0 then
			dw, dh = m.Size.X.Offset, m.Size.Y.Offset
		else
			local curScale = (DialogScale and DialogScale.Scale and DialogScale.Scale > 0.05) and DialogScale.Scale or 1
			if mc and mc.AbsoluteSize and mc.AbsoluteSize.X > 0 and mc.AbsoluteSize.Y > 0 then
				dw, dh = mc.AbsoluteSize.X / curScale, mc.AbsoluteSize.Y / curScale
			elseif m and m.AbsoluteSize and m.AbsoluteSize.X > 0 and m.AbsoluteSize.Y > 0 then
				dw, dh = m.AbsoluteSize.X / curScale, m.AbsoluteSize.Y / curScale
			end
		end

		if dw > 0 and dh > 0 then
			local hostScale = getHostScale()
			targetScale = math.clamp(math.min(1, maxW / math.max(dw * hostScale, 1), maxH / math.max(dh * hostScale, 1)), 0.45, 1)
		else
			targetScale = 1
		end
		return targetScale
	end

	function Dialog:FitToViewport()
		local s = computeFitScale()
		if DialogScale and not Dialog.Closed then
			DialogScale.Scale = s
		end
		return s
	end

	function Dialog:GetTargetScale()
		return targetScale
	end

	function Dialog:OnClose(fn)
		Dialog.OnCloseCallback = fn
	end

	function Dialog:Open()
		Dialog.Closed = false
		computeFitScale()
		if DialogScale then
			DialogScale.Scale = targetScale * 0.96
		end
		if not Key and Dialog.UIElements.FullScreen then
			Dialog.UIElements.FullScreen.Visible = true
			Dialog.UIElements.FullScreen.Active = true
		end

		cleanupDismiss()
		if not Key then
			if Dialog.UIElements.FullScreen then
				table.insert(dismissConns, Creator.AddSignal(Dialog.UIElements.FullScreen.MouseButton1Click, function()
					if not Dialog.Closed then
						Dialog:Close()
					end
				end))
			end
			table.insert(dismissConns, Creator.AddSignal(UserInputService.InputBegan, function(input, gpe)
				if not gpe and input.KeyCode == Enum.KeyCode.Escape and not Dialog.Closed then
					Dialog:Close()
				end
			end))
		end
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam and cam.GetPropertyChangedSignal then
				table.insert(dismissConns, Creator.AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
					if not Dialog.Closed then
						Dialog:FitToViewport()
					end
				end))
			end
		end)
		if Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Destroying then
			table.insert(dismissConns, Creator.AddSignal(Dialog.UIElements.MainContainer.Destroying, cleanupDismiss))
		end

		local openDur = getDur(0.14)
		task.spawn(function()
			if Dialog.Closed then
				return
			end
			Dialog.UIElements.MainContainer.Visible = true
			if not Key and Dialog.UIElements.FullScreen then
				Tween(Dialog.UIElements.FullScreen, openDur, { BackgroundTransparency = 0.55 }):Play()
			end
			local targetAlpha = Creator.GetThemeProperty(Type .. "BackgroundTransparency", Creator.Theme)
			if typeof(targetAlpha) ~= "number" then
				targetAlpha = 0
			end
			Tween(Dialog.UIElements.MainContainer, openDur, { ImageTransparency = targetAlpha }):Play()
			Tween(DialogScale, openDur, { Scale = targetScale }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			task.delay(getDur(0.03), function()
				if not Dialog.Closed and Dialog.UIElements.Main then
					Dialog.UIElements.Main.Visible = true
					task.defer(function()
						if not Dialog.Closed then
							local prev = targetScale
							local updated = computeFitScale()
							if math.abs(updated - prev) > 0.005 then
								Tween(DialogScale, getDur(0.12), { Scale = updated }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
							end
						end
					end)
				end
			end)
		end)
	end

	function Dialog:Close()
		if Dialog.Closed then
			return function() end
		end
		Dialog.Closed = true
		cleanupDismiss()

		if Dialog.OnCloseCallback then
			task.spawn(function()
				Creator.SafeCallback(Dialog.OnCloseCallback)
			end)
		end

		local closeDur = getDur(0.12)
		if not Key and Dialog.UIElements.FullScreen then
			Tween(Dialog.UIElements.FullScreen, closeDur, { BackgroundTransparency = 1 }):Play()
			Dialog.UIElements.FullScreen.Active = false
		end
		if Dialog.UIElements.Main then
			Dialog.UIElements.Main.Visible = false
		end
		if Dialog.UIElements.MainContainer then
			Tween(Dialog.UIElements.MainContainer, closeDur, { ImageTransparency = 1 }):Play()
			Tween(DialogScale, closeDur, { Scale = targetScale * 0.96 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end

		task.delay(closeDur + 0.02, function()
			if not Key then
				if Dialog.UIElements.FullScreen then
					Dialog.UIElements.FullScreen:Destroy()
				end
				if Dialog.UIElements.MainContainer and Dialog.UIElements.MainContainer.Parent then
					Dialog.UIElements.MainContainer:Destroy()
				end
			else
				if Dialog.UIElements.MainContainer then
					Dialog.UIElements.MainContainer:Destroy()
				end
			end
		end)

		return function() end
	end

	return Dialog
end

return DialogModule
end

__arkxi_mods.defs["src/components/KeySystem.lua"] = function()
local KeySystem = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New
local CreateInput = __arkxi_mods.load("src/components/ui/Input.lua").New

local DEFAULT_SERVICE_ICONS = {
	platoboost = "shield-check",
	pandadevelopment = "key",
}

local function safeCopy(text)
	if type(setclipboard) == "function" then
		return pcall(setclipboard, text)
	elseif type(toclipboard) == "function" then
		return pcall(toclipboard, text)
	end
	return false
end

local function safeWriteFile(path, content)
	if type(writefile) == "function" then
		return pcall(writefile, path, content)
	end
	return false
end

function KeySystem.new(Config, Filename, func, keyValidator)
	local KeyDialogInit = __arkxi_mods.load("src/components/window/Dialog.lua")
	local KeyDialog = KeyDialogInit.Create(true, "Popup", Config.Window, Config.ArkxiUI, Config.ArkxiUI.ScreenGui.KeySystem)

	local Services = {}
	local EnteredKey

	local ThumbnailSize = (Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Width) or 180
	local UISize = 420
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		UISize = 420 + math.floor(ThumbnailSize * 0.5)
	end

	local cam = workspace.CurrentCamera
	local vpW = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
	local scale = (Config.ArkxiUI and Config.ArkxiUI.UIScale) or 1
	if scale <= 0 then
		scale = 1
	end
	UISize = math.min(UISize, math.max(260, math.floor((vpW - 32) / scale)))

	KeyDialog.UIElements.Main.AutomaticSize = "Y"
	KeyDialog.UIElements.Main.Size = UDim2.new(0, UISize, 0, 0)

	local IconFrame
	if Config.Icon then
		IconFrame = Creator.Image(Config.Icon, (Config.Title or "ArkxiUI") .. ":" .. Config.Icon, 0, Config.Folder or "Temp", "KeySystem", true, Config.IconThemed)
		IconFrame.Size = UDim2.new(0, 22, 0, 22)
		IconFrame.LayoutOrder = -1
	end

	local Title = New("TextLabel", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Text = Config.KeySystem.Title or Config.Title or "Key Verification",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		ThemeTag = {
			TextColor3 = "PopupTitle",
		},
		TextSize = 18,
	})

	local IconAndTitleContainer = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		IconFrame,
		Title,
	})

	local InputFrame = CreateInput("Enter Key", "key", nil, "Input", function(k)
		EnteredKey = k
	end)
	InputFrame.Size = UDim2.new(1, 0, 0, 44)

	local NoteText
	if Config.KeySystem.Note and Config.KeySystem.Note ~= "" then
		NoteText = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			TextXAlignment = "Left",
			Text = Config.KeySystem.Note,
			TextSize = 13.5,
			TextTransparency = 0.25,
			ThemeTag = {
				TextColor3 = "PopupContent",
			},
			BackgroundTransparency = 1,
			RichText = true,
			TextWrapped = true,
		})
	end

	local ButtonsContainer = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = "X",
			Size = UDim2.new(0, 0, 1, 0),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
			}),
		}),
	})

	local ThumbnailFrame
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		local ThumbnailTitle
		if Config.KeySystem.Thumbnail.Title then
			ThumbnailTitle = New("TextLabel", {
				Text = Config.KeySystem.Thumbnail.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 16,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1,
				AutomaticSize = "XY",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			})
		end
		ThumbnailFrame = New("ImageLabel", {
			Image = Config.KeySystem.Thumbnail.Image,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ThumbnailSize, 1, -12),
			Position = UDim2.new(0, 6, 0, 6),
			Parent = KeyDialog.UIElements.Main,
			ScaleType = "Crop",
		}, {
			ThumbnailTitle,
			New("UICorner", {
				CornerRadius = UDim.new(0, 18),
			}),
		})
	end

	New("Frame", {
		Size = UDim2.new(1, ThumbnailFrame and -ThumbnailSize or 0, 1, 0),
		Position = UDim2.new(0, ThumbnailFrame and ThumbnailSize or 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = KeyDialog.UIElements.Main,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = "Vertical",
			}),
			IconAndTitleContainer,
			NoteText,
			InputFrame,
			ButtonsContainer,
			New("UIPadding", {
				PaddingTop = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingBottom = UDim.new(0, 16),
			}),
		}),
	})

	local ExitButton = CreateButton("Exit", "log-out", function()
		KeyDialog:Close()
	end, "Tertiary", ButtonsContainer.Frame)
	if ExitButton then
		ExitButton.Size = UDim2.new(0, 0, 0, 44)
		ExitButton.AutomaticSize = "X"
	end

	if ThumbnailFrame and ExitButton then
		ExitButton.Parent = ThumbnailFrame
		ExitButton.Position = UDim2.new(0, 10, 1, -10)
		ExitButton.AnchorPoint = Vector2.new(0, 1)
	end

	if Config.KeySystem.URL then
		local getBtn = CreateButton("Get Key", "key", function()
			local ok = safeCopy(Config.KeySystem.URL)
			Config.ArkxiUI:Notify({
				Title = "Key System",
				Content = ok and "Key link copied to clipboard." or "Clipboard API unavailable in this executor.",
				Icon = ok and "check" or "triangle-alert",
			})
		end, "Secondary", ButtonsContainer.Frame)
		if getBtn then
			getBtn.Size = UDim2.new(0, 0, 0, 44)
			getBtn.AutomaticSize = "X"
		end
	end

	if Config.KeySystem.API then
		local Width = 240
		local Opened = false
		local ButtonFrame = CreateButton("Get Key", "key", nil, "Secondary", ButtonsContainer.Frame)
		if ButtonFrame then
			ButtonFrame.Size = UDim2.new(0, 0, 0, 44)
			ButtonFrame.AutomaticSize = "X"
		end

		local Divider = Creator.NewRoundFrame(99, "Squircle", {
			Size = UDim2.new(0, 1, 0, 18),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.7,
		})

		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			Parent = ButtonFrame.Frame,
		}, {
			Divider,
			New("UIListLayout", {
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
			}),
		})

		local ChevronDown = Creator.Image("chevron-down", "chevron-down", 0, Config.Folder or "Temp", "KeySystem", true)
		ChevronDown.Size = UDim2.new(0, 18, 0, 18)

		New("Frame", {
			Size = UDim2.new(0, 18, 0, 18),
			Parent = ButtonFrame.Frame,
			BackgroundTransparency = 1,
		}, {
			ChevronDown,
		})

		local DropdownFrame = Creator.NewRoundFrame(14, "Squircle", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				ImageColor3 = "DropdownBackground",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 4),
			}),
		})

		local DropdownContainer = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, Width, 0, 0),
			ClipsDescendants = true,
			AnchorPoint = Vector2.new(1, 0),
			Parent = ButtonFrame,
			Position = UDim2.new(1, 0, 1, 10),
		}, {
			DropdownFrame,
		})

		New("TextLabel", {
			Text = "Select Service",
			BackgroundTransparency = 1,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			ThemeTag = { TextColor3 = "Text" },
			TextTransparency = 0.25,
			TextSize = 13.5,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			TextWrapped = true,
			TextXAlignment = "Left",
			Parent = DropdownFrame,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 6),
			}),
		})

		for _, i in next, Config.KeySystem.API do
			local serviceDef = Config.ArkxiUI.Services and Config.ArkxiUI.Services[i.Type]
			if serviceDef then
				local args = {}
				for _, argName in next, serviceDef.Args or {} do
					table.insert(args, i[argName])
				end

				local serviceInstance = serviceDef.New(table.unpack(args))
				serviceInstance.Type = i.Type
				table.insert(Services, serviceInstance)

				local fallbackIcon = DEFAULT_SERVICE_ICONS[i.Type] or "key"
				local chosenIcon = i.Icon or serviceDef.Icon or fallbackIcon
				local IconFrameSvc = Creator.Image(chosenIcon, chosenIcon, 0, Config.Folder or "Temp", "KeySystem", true)
				IconFrameSvc.Size = UDim2.new(0, 20, 0, 20)

				local APIFrame = Creator.NewRoundFrame(10, "Squircle", {
					Size = UDim2.new(1, 0, 0, 44),
					ThemeTag = { ImageColor3 = "Text" },
					ImageTransparency = 1,
					Parent = DropdownFrame,
					AutomaticSize = "Y",
				}, {
					New("UISizeConstraint", {
						MinSize = Vector2.new(0, 44),
					}),
					New("UIListLayout", {
						FillDirection = "Horizontal",
						Padding = UDim.new(0, 10),
						VerticalAlignment = "Center",
					}),
					IconFrameSvc,
					New("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 8),
					}),
					New("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -30, 0, 0),
						AutomaticSize = "Y",
					}, {
						New("UIListLayout", {
							FillDirection = "Vertical",
							Padding = UDim.new(0, 2),
						}),
						New("TextLabel", {
							Text = i.Title or serviceDef.Name or tostring(i.Type),
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.05,
							TextSize = 14,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							TextXAlignment = "Left",
						}),
						New("TextLabel", {
							Text = i.Desc or "",
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.35,
							TextSize = 12.5,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							Visible = (i.Desc ~= nil and i.Desc ~= ""),
							TextXAlignment = "Left",
						}),
					}),
				}, true)

				Creator.AddSignal(APIFrame.MouseEnter, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 0.92 }):Play()
				end)
				Creator.AddSignal(APIFrame.MouseLeave, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 1 }):Play()
				end)
				Creator.AddSignal(APIFrame.MouseButton1Click, function()
					if serviceInstance.Copy then
						pcall(serviceInstance.Copy)
					end
					Config.ArkxiUI:Notify({
						Title = "Key System",
						Content = "Key link copied to clipboard.",
						Icon = "key",
					})
				end)
			end
		end

		Creator.AddSignal(ButtonFrame.MouseButton1Click, function()
			if not Opened then
				Tween(
					DropdownContainer,
					0.24,
					{ Size = UDim2.new(0, Width, 0, DropdownFrame.AbsoluteSize.Y + 2) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.24, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				Tween(
					DropdownContainer,
					0.2,
					{ Size = UDim2.new(0, Width, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			Opened = not Opened
		end)
	end

	local function handleSuccess(key)
		KeyDialog:Close()
		safeWriteFile((Config.Folder or "Temp") .. "/" .. tostring(Filename) .. ".key", tostring(key))
		task.wait(0.25)
		func(true)
	end

	local SubmitButton = CreateButton("Submit", "arrow-right", function()
		local key = tostring(EnteredKey or "")

		if Config.KeySystem.KeyValidator then
			local ok, isValid = pcall(Config.KeySystem.KeyValidator, key)
			if ok and isValid then
				if Config.KeySystem.SaveKey then
					handleSuccess(key)
				else
					KeyDialog:Close()
					task.wait(0.25)
					func(true)
				end
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = "Invalid key. Please verify and try again.",
					Icon = "triangle-alert",
				})
			end
		elseif not Config.KeySystem.API then
			local isKey = (type(Config.KeySystem.Key) == "table" and table.find(Config.KeySystem.Key, key) ~= nil)
				or (Config.KeySystem.Key == key)

			if isKey then
				if Config.KeySystem.SaveKey then
					handleSuccess(key)
				else
					KeyDialog:Close()
					task.wait(0.25)
					func(true)
				end
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = "Invalid key. Please check your key and try again.",
					Icon = "triangle-alert",
				})
			end
		else
			local isSuccess, result
			for _, service in next, Services do
				local success, res = pcall(service.Verify, key)
				if success and res then
					isSuccess, result = true, res
					break
				end
				result = res
			end

			if isSuccess then
				handleSuccess(key)
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = tostring(result or "Verification failed."),
					Icon = "triangle-alert",
				})
			end
		end
	end, "Primary", ButtonsContainer)

	if SubmitButton then
		SubmitButton.Size = UDim2.new(0, 0, 0, 44)
		SubmitButton.AutomaticSize = "X"
		SubmitButton.AnchorPoint = Vector2.new(1, 0.5)
		SubmitButton.Position = UDim2.new(1, 0, 0.5, 0)
	end

	KeyDialog:Open()
end

return KeySystem
end

__arkxi_mods.defs["src/utils/Acrylic/Utils.lua"] = function()
-- ArkxiAcrylic Geometry Utils (ViewportPointToRay fix for IgnoreGuiInset = true)
local cloneref = (cloneref or clonereference or function(instance) return instance end)

local function map(value, inMin, inMax, outMin, outMax)
	return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end

local function viewportPointToWorld(location, distance)
	local cam = cloneref(game:GetService("Workspace")).CurrentCamera
	if not cam then return Vector3.new(0, 0, 0) end
	local unitRay = cam:ViewportPointToRay(location.X, location.Y)
	return unitRay.Origin + unitRay.Direction * distance
end

local function getOffset()
	local cam = cloneref(game:GetService("Workspace")).CurrentCamera
	local viewportSizeY = cam and cam.ViewportSize.Y or 720
	return map(viewportSizeY, 0, 2560, 8, 56)
end

return { viewportPointToWorld, getOffset }
end

__arkxi_mods.defs["src/utils/Acrylic/Blur.lua"] = function()
-- Credits: Fluent - Dawid

local cloneref = (cloneref or clonereference or function(instance) return instance end)


local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New


local viewportPointToWorld, getOffset = unpack(__arkxi_mods.load("src/utils/Acrylic/Utils.lua"))
local BlurFolder = Instance.new("Folder", cloneref(game:GetService("Workspace")).CurrentCamera)


local function createAcrylic()
	local Part = New("Part", {
		Name = "Body",
		Color = Color3.new(0, 0, 0),
		Material = Enum.Material.Glass,
		Size = Vector3.new(1, 1, 0),
		Anchored = true,
		CanCollide = false,
		Locked = true,
		CastShadow = false,
		Transparency = 0.98,
	}, {
		New("SpecialMesh", {
			MeshType = Enum.MeshType.Brick,
			Offset = Vector3.new(0, 0, -0.000001),
		}),
	})

	return Part
end


local function createAcrylicBlur(distance)
	local cleanups = {}

	distance = distance or 0.001
	local positions = {
		topLeft = Vector2.new(),
		topRight = Vector2.new(),
		bottomRight = Vector2.new(),
	}
	local model = createAcrylic()
	model.Parent = BlurFolder

	local function updatePositions(size, position)
		positions.topLeft = position
		positions.topRight = position + Vector2.new(size.X, 0)
		positions.bottomRight = position + size
	end

	local function render()
		local res = cloneref(game:GetService("Workspace")).CurrentCamera
		if res then
			res = res.CFrame
		end
		local cond = res
		if not cond then
			cond = CFrame.new()
		end

		local camera = cond
		local topLeft = positions.topLeft
		local topRight = positions.topRight
		local bottomRight = positions.bottomRight

		local topLeft3D = viewportPointToWorld(topLeft, distance)
		local topRight3D = viewportPointToWorld(topRight, distance)
		local bottomRight3D = viewportPointToWorld(bottomRight, distance)

		local width = (topRight3D - topLeft3D).Magnitude
		local height = (topRight3D - bottomRight3D).Magnitude

		model.CFrame =
			CFrame.fromMatrix((topLeft3D + bottomRight3D) / 2, camera.XVector, camera.YVector, camera.ZVector)
		model.Mesh.Scale = Vector3.new(width, height, 0)
	end

	local function onChange(rbx)
		local offset = getOffset()
		local size = rbx.AbsoluteSize - Vector2.new(offset, offset)
		local position = rbx.AbsolutePosition + Vector2.new(offset / 2, offset / 2)

		updatePositions(size, position)
		task.spawn(render)
	end

	local function renderOnChange()
		local camera = cloneref(game:GetService("Workspace")).CurrentCamera
		if not camera then
			return
		end

		table.insert(cleanups, camera:GetPropertyChangedSignal("CFrame"):Connect(render))
		table.insert(cleanups, camera:GetPropertyChangedSignal("ViewportSize"):Connect(render))
		table.insert(cleanups, camera:GetPropertyChangedSignal("FieldOfView"):Connect(render))
		task.spawn(render)
	end

	model.Destroying:Connect(function()
		for _, item in cleanups do
			pcall(function()
				item:Disconnect()
			end)
		end
	end)

	renderOnChange()

	return onChange, model
end

return function(distance)
	local Blur = {}
	local onChange, model = createAcrylicBlur(distance)

	local comp = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})

	Creator.AddSignal(comp:GetPropertyChangedSignal("AbsolutePosition"), function()
		onChange(comp)
	end)

	Creator.AddSignal(comp:GetPropertyChangedSignal("AbsoluteSize"), function()
		onChange(comp)
	end)

	Blur.AddParent = function(Parent)
		Creator.AddSignal(Parent:GetPropertyChangedSignal("Visible"), function()
			--Blur.SetVisibility(Parent.Visible)
		end)
	end

	Blur.SetVisibility = function(Value)
		model.Transparency = Value and 0.98 or 1
	end

	Blur.Frame = comp
	Blur.Model = model

	return Blur
end
end

__arkxi_mods.defs["src/utils/Acrylic/Paint.lua"] = function()
-- Credits: Fluent - Dawid

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local AcrylicBlur = __arkxi_mods.load("src/utils/Acrylic/Blur.lua")

local New = Creator.New

return function(props)
	local AcrylicPaint = {}

  	AcrylicPaint.Frame = New("Frame", {
  		Size = UDim2.fromScale(1, 1),
  		BackgroundTransparency = 1,
  		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
  		BorderSizePixel = 0,
  	}, {
--		New("ImageLabel", {
--			Image = "rbxassetid://8992230677",
--			ScaleType = "Slice",
--			SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)),
--			AnchorPoint = Vector2.new(0.5, 0.5),
--			Size = UDim2.new(1, 120, 1, 116),
--			Position = UDim2.new(0.5, 0, 0.5, 0),
--			BackgroundTransparency = 1,
--			ImageColor3 = Color3.fromRGB(0, 0, 0),
--			ImageTransparency = 0.7,
--		}),

		New("UICorner", {
			CornerRadius = UDim.new(0, 18),
		}),

		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Name = "Background",
			ThemeTag = {
				BackgroundColor3 = "AcrylicMain",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 18),
			}),
		}),

  		New("Frame", {
  			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
  			BackgroundTransparency = 1,
  			Size = UDim2.fromScale(1, 1),
  		}, {
--			New("UICorner", {
--				CornerRadius = UDim.new(0, 18),
--			}),

--			New("UIGradient", {
--				Rotation = 90,
--				ThemeTag = {
--					Color = "AcrylicGradient",
--				},
--			}),
  		}),

		New("ImageLabel", {
			Image = "rbxassetid://9968344105",
			ImageTransparency = 0.98,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 18),
			}),
		}),

		New("ImageLabel", {
			Image = "rbxassetid://9968344227",
			ImageTransparency = 0.9,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageTransparency = "AcrylicNoise",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 18),
			}),
		}),

  		New("Frame", {
  			BackgroundTransparency = 1,
  			Size = UDim2.fromScale(1, 1),
  			ZIndex = 2,
  		}, {
--			New("UICorner", {
--				CornerRadius = UDim.new(0, 18),
--			}),
--			New("UIStroke", {
--				Transparency = 0.5,
--				Thickness = 1,
--				ThemeTag = {
--					Color = "AcrylicBorder",
--				},
--			}),
  		}),
  	})

    
    local Blur
    
    task.wait()
	if props.UseAcrylic then
		Blur = AcrylicBlur()
		
		Blur.Frame.Parent = AcrylicPaint.Frame
		AcrylicPaint.Model = Blur.Model
		AcrylicPaint.AddParent = Blur.AddParent
		AcrylicPaint.SetVisibility = Blur.SetVisibility
	end

	return AcrylicPaint, Blur
end
end

__arkxi_mods.defs["src/utils/Acrylic/Init.lua"] = function()
-- Credits: Fluent - Dawid

local cloneref = (cloneref or clonereference or function(instance) return instance end)


local Acrylic = {
	AcrylicBlur = __arkxi_mods.load("src/utils/Acrylic/Blur.lua"),
	--CreateAcrylic = require("./"),
	AcrylicPaint = __arkxi_mods.load("src/utils/Acrylic/Paint.lua"),
}

function Acrylic.init()
	local baseEffect = Instance.new("DepthOfFieldEffect")
	baseEffect.FarIntensity = 0
	baseEffect.InFocusRadius = 0.1
	baseEffect.NearIntensity = 1

	local depthOfFieldDefaults = {}

	function Acrylic.Enable()
		for _, effect in pairs(depthOfFieldDefaults) do
			effect.Enabled = false
		end
		baseEffect.Parent = cloneref(game:GetService("Lighting"))
	end

	function Acrylic.Disable()
		for effect, data in pairs(depthOfFieldDefaults) do
			if effect and data then
				pcall(function()
					effect.Enabled = data.enabled
				end)
			end
		end
		baseEffect.Parent = nil
	end

	local function registerDefaults()
		local function register(object)
			if object:IsA("DepthOfFieldEffect") then
				depthOfFieldDefaults[object] = { enabled = object.Enabled }
			end
		end

		for _, child in pairs(cloneref(game:GetService("Lighting")):GetChildren()) do
			register(child)
		end

		if cloneref(game:GetService("Workspace")).CurrentCamera then
			for _, child in pairs(cloneref(game:GetService("Workspace")).CurrentCamera:GetChildren()) do
				register(child)
			end
		end
	end

	registerDefaults()
	Acrylic.Enable()
end

return Acrylic
end

__arkxi_mods.defs["src/components/popup/Init.lua"] = function()
local PopupModule = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

function PopupModule.new(PopupConfig, Parent)
	local Popup = {
		Title = PopupConfig.Title or "Dialog",
		Content = PopupConfig.Content,
		Icon = PopupConfig.Icon,
		IconThemed = PopupConfig.IconThemed,
		Thumbnail = PopupConfig.Thumbnail,
		Buttons = PopupConfig.Buttons or {},

		IconSize = 22,
	}

	local ArkxiUI = PopupConfig.ArkxiUI
	local Window = ArkxiUI and ArkxiUI.Window
	local Folder = (Window and Window.Folder) or "Temp"

	local DialogInit = __arkxi_mods.load("src/components/window/Dialog.lua")
	local Dialog = DialogInit.Create(true, "Popup", Window, ArkxiUI, Parent)

	local ThumbnailSize = 180
	local UISize = 400
	if Popup.Thumbnail and Popup.Thumbnail.Image then
		UISize = 400 + math.floor(ThumbnailSize * 0.5)
	end

	local vpW = 720
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize and cam.ViewportSize.X > 0 then
		vpW = cam.ViewportSize.X
	end
	local scale = (ArkxiUI and ArkxiUI.UIScale) or 1
	if scale <= 0 then
		scale = 1
	end
	UISize = math.min(UISize, math.max(240, math.floor((vpW - 32) / scale)))

	Dialog.UIElements.Main.AutomaticSize = "Y"
	Dialog.UIElements.Main.Size = UDim2.new(0, UISize, 0, 0)

	local IconFrame
	if Popup.Icon then
		IconFrame = Creator.Image(
			Popup.Icon,
			Popup.Title .. ":" .. Popup.Icon,
			0,
			Folder,
			"Popup",
			true,
			Popup.IconThemed,
			"PopupIcon"
		)
		IconFrame.Size = UDim2.new(0, Popup.IconSize, 0, Popup.IconSize)
		IconFrame.LayoutOrder = -1
	end

	local Title = New("TextLabel", {
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = Popup.Title,
		TextXAlignment = "Left",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		ThemeTag = {
			TextColor3 = "PopupTitle",
		},
		TextSize = 18,
		TextWrapped = true,
		Size = UDim2.new(1, IconFrame and (-Popup.IconSize - 12) or 0, 0, 0),
	})

	local IconAndTitleContainer = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		IconFrame,
		Title,
	})

	local NoteText
	if Popup.Content and Popup.Content ~= "" then
		NoteText = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			TextXAlignment = "Left",
			Text = Popup.Content,
			TextSize = 14,
			TextTransparency = 0.25,
			ThemeTag = {
				TextColor3 = "PopupContent",
			},
			BackgroundTransparency = 1,
			RichText = true,
			TextWrapped = true,
		})
	end

	local ButtonsContainer = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Visible = #Popup.Buttons > 0,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Right",
			VerticalAlignment = "Center",
		}),
	})

	local ThumbnailFrame
	if Popup.Thumbnail and Popup.Thumbnail.Image then
		local ThumbnailTitle
		if Popup.Thumbnail.Title then
			ThumbnailTitle = New("TextLabel", {
				Text = Popup.Thumbnail.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 16,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1,
				AutomaticSize = "XY",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			})
		end
		ThumbnailFrame = New("ImageLabel", {
			Image = Popup.Thumbnail.Image,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ThumbnailSize, 1, 0),
			Parent = Dialog.UIElements.Main,
			ScaleType = "Crop",
		}, {
			ThumbnailTitle,
			New("UICorner", {
				CornerRadius = UDim.new(0, 20),
			}),
		})
	end

	New("Frame", {
		Size = UDim2.new(1, ThumbnailFrame and -ThumbnailSize or 0, 1, 0),
		Position = UDim2.new(0, ThumbnailFrame and ThumbnailSize or 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = Dialog.UIElements.Main,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = "Vertical",
			}),
			IconAndTitleContainer,
			NoteText,
			ButtonsContainer,
			New("UIPadding", {
				PaddingTop = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingBottom = UDim.new(0, 16),
			}),
		}),
	})

	local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New
	for _, values in ipairs(Popup.Buttons) do
		local btn = CreateButton(values.Title, values.Icon, values.Callback, values.Variant, ButtonsContainer, Dialog)
		if btn then
			btn.Size = UDim2.new(0, 0, 0, 44)
			btn.AutomaticSize = "X"
		end
	end

	function Popup:Close()
		Dialog:Close()
	end

	Dialog:Open()

	return Popup
end

return PopupModule
end

__arkxi_mods.defs["src/themes/Init.lua"] = function()
return function(ArkxiUI, Creator)
	return {
		["Arkxi-Theme"] = {
			Name = "Arkxi-Theme",
			Accent = Color3.fromHex("#F5F5F7"),
			Primary = Color3.fromHex("#F5F5F7"),
			OnAccent = Color3.fromHex("#0A0A0B"),
			Success = Color3.fromHex("#6BBF86"),
			Warning = Color3.fromHex("#D4B46A"),
			Danger = Color3.fromHex("#CF6B6B"),
			Background = Color3.fromHex("#0C0C0E"),
			BackgroundTransparency = 0,
			Outline = Color3.fromHex("#2E2E33"),
			Border = Color3.fromHex("#2E2E33"),
			ControlBorder = Color3.fromHex("#36363D"),
			Text = Color3.fromHex("#F5F5F7"),
			TextSecondary = Color3.fromHex("#A1A1AA"),
			Placeholder = Color3.fromHex("#8A8A93"),
			PlaceholderText = Color3.fromHex("#8A8A93"),
			Button = Color3.fromHex("#222226"),
			Control = Color3.fromHex("#222226"),
			Icon = Color3.fromHex("#D4D4D8"),
			Hover = Color3.fromHex("#1C1C20"),
			Dialog = Color3.fromHex("#101013"),
			WindowBackground = Color3.fromHex("#0C0C0E"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#F5F5F7"),
			WindowTopbarAuthor = Color3.fromHex("#A1A1AA"),
			WindowTopbarIcon = Color3.fromHex("#F5F5F7"),
			WindowTopbarButtonIcon = Color3.fromHex("#D4D4D8"),
			PanelBackground = Color3.fromHex("#08080A"),
			Sidebar = Color3.fromHex("#08080A"),
			PanelBackgroundTransparency = 0,
			TabBackground = Color3.fromHex("#141417"),
			TabBackgroundHover = Color3.fromHex("#1C1C20"),
			TabBackgroundHoverTransparency = 0,
			TabBackgroundActive = Color3.fromHex("#222226"),
			TabBackgroundActiveTransparency = 0,
			TabBorder = Color3.fromHex("#36363D"),
			TabTitle = Color3.fromHex("#F5F5F7"),
			TabIcon = Color3.fromHex("#D4D4D8"),
			Card = Color3.fromHex("#141417"),
			CardHover = Color3.fromHex("#1C1C20"),
			ElementBackground = Color3.fromHex("#141417"),
			ElementBackgroundHover = Color3.fromHex("#1C1C20"),
			ElementBackgroundTransparency = 0,
			ElementTitle = Color3.fromHex("#F5F5F7"),
			ElementDesc = Color3.fromHex("#A1A1AA"),
			ElementIcon = Color3.fromHex("#D4D4D8"),
			LabelBackground = Color3.fromHex("#141417"),
			LabelBackgroundTransparency = 0,
			SectionBackground = Color3.fromHex("#0E0E11"),
			Toggle = Color3.fromHex("#F5F5F7"),
			ToggleOff = Color3.fromHex("#2E2E33"),
			ToggleThumbOff = Color3.fromHex("#A1A1AA"),
			ToggleBar = Color3.fromHex("#0A0A0B"),
			Checkbox = Color3.fromHex("#F5F5F7"),
			CheckboxIcon = Color3.fromHex("#0A0A0B"),
			Slider = Color3.fromHex("#F5F5F7"),
			SliderTrack = Color3.fromHex("#323238"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			SliderIcon = Color3.fromHex("#A1A1AA"),
			Input = Color3.fromHex("#222226"),
			InputBackground = Color3.fromHex("#222226"),
			InputOutline = Color3.fromHex("#36363D"),
			DropdownBackground = Color3.fromHex("#141417"),
			DropdownTabBackground = Color3.fromHex("#222226"),
			PopupBackground = Color3.fromHex("#101013"),
			PopupBackgroundTransparency = 0,
			PopupTitle = Color3.fromHex("#F5F5F7"),
			PopupContent = Color3.fromHex("#A1A1AA"),
			PopupIcon = Color3.fromHex("#F5F5F7"),
			DialogBackground = Color3.fromHex("#101013"),
			DialogBackgroundTransparency = 0,
			DialogTitle = Color3.fromHex("#F5F5F7"),
			DialogContent = Color3.fromHex("#A1A1AA"),
			DialogIcon = Color3.fromHex("#F5F5F7"),
			Notification = Color3.fromHex("#121215"),
			NotificationBorder = Color3.fromHex("#2E2E33"),
			NotificationDuration = Color3.fromHex("#F5F5F7"),
			Tooltip = Color3.fromHex("#1C1C20"),
			TooltipText = Color3.fromHex("#F5F5F7"),
			AcrylicMain = Color3.fromHex("#0C0C0E"),
			AcrylicNoise = 1,
		},

		["Arkxi-Sapphire"] = {
			Name = "Arkxi-Sapphire",
			Accent = Color3.fromHex("#0A84FF"),
			Primary = Color3.fromHex("#0A84FF"),
			Success = Color3.fromHex("#30D158"),
			Warning = Color3.fromHex("#FFD60A"),
			Danger = Color3.fromHex("#FF453A"),
			Background = Color3.fromHex("#0C0F16"),
			BackgroundTransparency = 0.16,
			Outline = Color3.fromHex("#2C3546"),
			Text = Color3.fromHex("#F5F7FA"),
			Placeholder = Color3.fromHex("#8E96A8"),
			PlaceholderText = Color3.fromHex("#8E96A8"),
			Button = Color3.fromHex("#1F2635"),
			Icon = Color3.fromHex("#C8D0E0"),
			Hover = Color3.fromHex("#3B9CFF"),
			Dialog = Color3.fromHex("#141923"),
			WindowBackground = Color3.fromHex("#0B0E14"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#FFFFFF"),
			WindowTopbarAuthor = Color3.fromHex("#94A0B8"),
			WindowTopbarIcon = Color3.fromHex("#FFFFFF"),
			WindowTopbarButtonIcon = Color3.fromHex("#C2CBD9"),
			PanelBackground = Color3.fromHex("#10141D"),
			PanelBackgroundTransparency = 0.52,
			TabBackgroundActive = Color3.fromHex("#0A84FF"),
			TabBackgroundActiveTransparency = 0.80,
			TabBorder = Color3.fromHex("#0A84FF"),
			ElementBackground = Color3.fromHex("#171C26"),
			ElementBackgroundTransparency = 0.06,
			ElementTitle = Color3.fromHex("#F8FAFC"),
			ElementDesc = Color3.fromHex("#9BA6BC"),
			ElementIcon = Color3.fromHex("#0A84FF"),
			LabelBackground = Color3.fromHex("#161B26"),
			LabelBackgroundTransparency = 0.12,
			Toggle = Color3.fromHex("#30D158"),
			ToggleBar = Color3.fromHex("#FFFFFF"),
			Checkbox = Color3.fromHex("#0A84FF"),
			CheckboxIcon = Color3.fromHex("#FFFFFF"),
			Slider = Color3.fromHex("#0A84FF"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			DropdownBackground = Color3.fromHex("#121721"),
			AcrylicMain = Color3.fromHex("#0B0E14"),
			AcrylicNoise = 0.94,
		},

		["Arkxi-Indigo"] = {
			Name = "Arkxi-Indigo",
			Accent = Color3.fromHex("#6366F1"),
			Primary = Color3.fromHex("#6366F1"),
			Success = Color3.fromHex("#22C55E"),
			Warning = Color3.fromHex("#F59E0B"),
			Danger = Color3.fromHex("#EF4444"),
			Background = Color3.fromHex("#0D0D18"),
			BackgroundTransparency = 0.16,
			Outline = Color3.fromHex("#2F2E48"),
			Text = Color3.fromHex("#F5F6FF"),
			Placeholder = Color3.fromHex("#8F8FB0"),
			PlaceholderText = Color3.fromHex("#8F8FB0"),
			Button = Color3.fromHex("#212036"),
			Icon = Color3.fromHex("#C7C7E8"),
			Hover = Color3.fromHex("#818CF8"),
			Dialog = Color3.fromHex("#161626"),
			WindowBackground = Color3.fromHex("#0C0C15"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#FFFFFF"),
			WindowTopbarAuthor = Color3.fromHex("#9D9DC2"),
			WindowTopbarIcon = Color3.fromHex("#FFFFFF"),
			WindowTopbarButtonIcon = Color3.fromHex("#C8C8E6"),
			PanelBackground = Color3.fromHex("#111120"),
			PanelBackgroundTransparency = 0.52,
			TabBackgroundActive = Color3.fromHex("#6366F1"),
			TabBackgroundActiveTransparency = 0.78,
			TabBorder = Color3.fromHex("#818CF8"),
			ElementBackground = Color3.fromHex("#18182A"),
			ElementBackgroundTransparency = 0.06,
			ElementTitle = Color3.fromHex("#F8FAFF"),
			ElementDesc = Color3.fromHex("#A5A5C8"),
			ElementIcon = Color3.fromHex("#818CF8"),
			LabelBackground = Color3.fromHex("#171728"),
			LabelBackgroundTransparency = 0.12,
			Toggle = Color3.fromHex("#6366F1"),
			ToggleBar = Color3.fromHex("#FFFFFF"),
			Checkbox = Color3.fromHex("#6366F1"),
			CheckboxIcon = Color3.fromHex("#FFFFFF"),
			Slider = Color3.fromHex("#6366F1"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			DropdownBackground = Color3.fromHex("#141422"),
			AcrylicMain = Color3.fromHex("#0C0C15"),
			AcrylicNoise = 0.94,
		},

		["Arkxi-Crimson"] = {
			Name = "Arkxi-Crimson",
			Accent = Color3.fromHex("#FF3B5C"),
			Primary = Color3.fromHex("#FF3B5C"),
			Success = Color3.fromHex("#30D158"),
			Warning = Color3.fromHex("#FFD60A"),
			Danger = Color3.fromHex("#FF453A"),
			Background = Color3.fromHex("#120A0E"),
			BackgroundTransparency = 0.16,
			Outline = Color3.fromHex("#3D242E"),
			Text = Color3.fromHex("#FFF5F7"),
			Placeholder = Color3.fromHex("#A88490"),
			PlaceholderText = Color3.fromHex("#A88490"),
			Button = Color3.fromHex("#2A1820"),
			Icon = Color3.fromHex("#E0C4CE"),
			Hover = Color3.fromHex("#FF6B81"),
			Dialog = Color3.fromHex("#1C1016"),
			WindowBackground = Color3.fromHex("#10080C"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#FFFFFF"),
			WindowTopbarAuthor = Color3.fromHex("#B894A0"),
			WindowTopbarIcon = Color3.fromHex("#FFFFFF"),
			WindowTopbarButtonIcon = Color3.fromHex("#DFC0CC"),
			PanelBackground = Color3.fromHex("#160C11"),
			PanelBackgroundTransparency = 0.52,
			TabBackgroundActive = Color3.fromHex("#FF3B5C"),
			TabBackgroundActiveTransparency = 0.80,
			TabBorder = Color3.fromHex("#FF6B81"),
			ElementBackground = Color3.fromHex("#1E1218"),
			ElementBackgroundTransparency = 0.06,
			ElementTitle = Color3.fromHex("#FFF8F9"),
			ElementDesc = Color3.fromHex("#BC99A6"),
			ElementIcon = Color3.fromHex("#FF4D6D"),
			LabelBackground = Color3.fromHex("#1C1016"),
			LabelBackgroundTransparency = 0.12,
			Toggle = Color3.fromHex("#FF3B5C"),
			ToggleBar = Color3.fromHex("#FFFFFF"),
			Checkbox = Color3.fromHex("#FF3B5C"),
			CheckboxIcon = Color3.fromHex("#FFFFFF"),
			Slider = Color3.fromHex("#FF3B5C"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			DropdownBackground = Color3.fromHex("#180D13"),
			AcrylicMain = Color3.fromHex("#10080C"),
			AcrylicNoise = 0.94,
		},

		["Arkxi-Emerald"] = {
			Name = "Arkxi-Emerald",
			Accent = Color3.fromHex("#10B981"),
			Primary = Color3.fromHex("#10B981"),
			Success = Color3.fromHex("#34D399"),
			Warning = Color3.fromHex("#F59E0B"),
			Danger = Color3.fromHex("#EF4444"),
			Background = Color3.fromHex("#08110F"),
			BackgroundTransparency = 0.16,
			Outline = Color3.fromHex("#1E3A32"),
			Text = Color3.fromHex("#F0FDF8"),
			Placeholder = Color3.fromHex("#7BA396"),
			PlaceholderText = Color3.fromHex("#7BA396"),
			Button = Color3.fromHex("#142923"),
			Icon = Color3.fromHex("#B8E0D4"),
			Hover = Color3.fromHex("#34D399"),
			Dialog = Color3.fromHex("#0E1D19"),
			WindowBackground = Color3.fromHex("#070F0D"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#FFFFFF"),
			WindowTopbarAuthor = Color3.fromHex("#88B4A6"),
			WindowTopbarIcon = Color3.fromHex("#FFFFFF"),
			WindowTopbarButtonIcon = Color3.fromHex("#B8DFD2"),
			PanelBackground = Color3.fromHex("#0C1915"),
			PanelBackgroundTransparency = 0.52,
			TabBackgroundActive = Color3.fromHex("#10B981"),
			TabBackgroundActiveTransparency = 0.80,
			TabBorder = Color3.fromHex("#34D399"),
			ElementBackground = Color3.fromHex("#11211D"),
			ElementBackgroundTransparency = 0.06,
			ElementTitle = Color3.fromHex("#F2FFF9"),
			ElementDesc = Color3.fromHex("#92BCAE"),
			ElementIcon = Color3.fromHex("#34D399"),
			LabelBackground = Color3.fromHex("#101F1B"),
			LabelBackgroundTransparency = 0.12,
			Toggle = Color3.fromHex("#10B981"),
			ToggleBar = Color3.fromHex("#FFFFFF"),
			Checkbox = Color3.fromHex("#10B981"),
			CheckboxIcon = Color3.fromHex("#FFFFFF"),
			Slider = Color3.fromHex("#10B981"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			DropdownBackground = Color3.fromHex("#0D1A16"),
			AcrylicMain = Color3.fromHex("#070F0D"),
			AcrylicNoise = 0.94,
		},

		["AMOLED Dark"] = {
			Name = "AMOLED Dark",
			Accent = Color3.fromHex("#F5F5F7"),
			Primary = Color3.fromHex("#F5F5F7"),
			OnAccent = Color3.fromHex("#0A0A0B"),
			Success = Color3.fromHex("#6BBF86"),
			Warning = Color3.fromHex("#D4B46A"),
			Danger = Color3.fromHex("#CF6B6B"),
			Background = Color3.fromHex("#09090B"),
			BackgroundTransparency = 0,
			Outline = Color3.fromHex("#2E2E33"),
			Border = Color3.fromHex("#2E2E33"),
			ControlBorder = Color3.fromHex("#36363D"),
			Text = Color3.fromHex("#F5F5F7"),
			TextSecondary = Color3.fromHex("#A1A1AA"),
			Placeholder = Color3.fromHex("#8A8A93"),
			PlaceholderText = Color3.fromHex("#8A8A93"),
			Button = Color3.fromHex("#222226"),
			Control = Color3.fromHex("#222226"),
			Icon = Color3.fromHex("#D4D4D8"),
			Hover = Color3.fromHex("#1C1C20"),
			Dialog = Color3.fromHex("#101013"),
			WindowBackground = Color3.fromHex("#09090B"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#F5F5F7"),
			WindowTopbarAuthor = Color3.fromHex("#A1A1AA"),
			WindowTopbarIcon = Color3.fromHex("#F5F5F7"),
			WindowTopbarButtonIcon = Color3.fromHex("#D4D4D8"),
			PanelBackground = Color3.fromHex("#060608"),
			Sidebar = Color3.fromHex("#060608"),
			PanelBackgroundTransparency = 0,
			TabBackground = Color3.fromHex("#141417"),
			TabBackgroundHover = Color3.fromHex("#1C1C20"),
			TabBackgroundHoverTransparency = 0,
			TabBackgroundActive = Color3.fromHex("#222226"),
			TabBackgroundActiveTransparency = 0,
			TabBorder = Color3.fromHex("#36363D"),
			Card = Color3.fromHex("#141417"),
			CardHover = Color3.fromHex("#1C1C20"),
			ElementBackground = Color3.fromHex("#141417"),
			ElementBackgroundHover = Color3.fromHex("#1C1C20"),
			ElementBackgroundTransparency = 0,
			ElementTitle = Color3.fromHex("#F5F5F7"),
			ElementDesc = Color3.fromHex("#A1A1AA"),
			ElementIcon = Color3.fromHex("#D4D4D8"),
			Toggle = Color3.fromHex("#F5F5F7"),
			ToggleOff = Color3.fromHex("#2E2E33"),
			ToggleThumbOff = Color3.fromHex("#A1A1AA"),
			ToggleBar = Color3.fromHex("#0A0A0B"),
			Checkbox = Color3.fromHex("#F5F5F7"),
			CheckboxIcon = Color3.fromHex("#0A0A0B"),
			Slider = Color3.fromHex("#F5F5F7"),
			SliderTrack = Color3.fromHex("#323238"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			Input = Color3.fromHex("#222226"),
			InputBackground = Color3.fromHex("#222226"),
			InputOutline = Color3.fromHex("#36363D"),
			DropdownBackground = Color3.fromHex("#141417"),
			DropdownTabBackground = Color3.fromHex("#222226"),
			PopupBackground = Color3.fromHex("#101013"),
			PopupBackgroundTransparency = 0,
			DialogBackground = Color3.fromHex("#101013"),
			DialogBackgroundTransparency = 0,
			Notification = Color3.fromHex("#121215"),
			NotificationBorder = Color3.fromHex("#2E2E33"),
			AcrylicMain = Color3.fromHex("#09090B"),
			AcrylicNoise = 1,
		},

		["Arkxi-PureBlack"] = {
			Name = "Arkxi-PureBlack",
			Accent = Color3.fromHex("#F5F5F7"),
			Primary = Color3.fromHex("#F5F5F7"),
			OnAccent = Color3.fromHex("#0A0A0B"),
			Success = Color3.fromHex("#6BBF86"),
			Warning = Color3.fromHex("#D4B46A"),
			Danger = Color3.fromHex("#CF6B6B"),
			Background = Color3.fromHex("#000000"),
			BackgroundTransparency = 0,
			Outline = Color3.fromHex("#2E2E33"),
			Border = Color3.fromHex("#2E2E33"),
			ControlBorder = Color3.fromHex("#36363D"),
			Text = Color3.fromHex("#F5F5F7"),
			TextSecondary = Color3.fromHex("#A1A1AA"),
			Placeholder = Color3.fromHex("#8A8A93"),
			PlaceholderText = Color3.fromHex("#8A8A93"),
			Button = Color3.fromHex("#222226"),
			Control = Color3.fromHex("#222226"),
			Icon = Color3.fromHex("#D4D4D8"),
			Hover = Color3.fromHex("#1C1C20"),
			Dialog = Color3.fromHex("#08080A"),
			WindowBackground = Color3.fromHex("#000000"),
			WindowShadow = Color3.fromHex("#000000"),
			WindowTopbarTitle = Color3.fromHex("#F5F5F7"),
			WindowTopbarAuthor = Color3.fromHex("#A1A1AA"),
			WindowTopbarIcon = Color3.fromHex("#F5F5F7"),
			WindowTopbarButtonIcon = Color3.fromHex("#D4D4D8"),
			PanelBackground = Color3.fromHex("#050506"),
			Sidebar = Color3.fromHex("#050506"),
			PanelBackgroundTransparency = 0,
			TabBackground = Color3.fromHex("#141417"),
			TabBackgroundHover = Color3.fromHex("#1C1C20"),
			TabBackgroundHoverTransparency = 0,
			TabBackgroundActive = Color3.fromHex("#222226"),
			TabBackgroundActiveTransparency = 0,
			TabBorder = Color3.fromHex("#36363D"),
			Card = Color3.fromHex("#141417"),
			CardHover = Color3.fromHex("#1C1C20"),
			ElementBackground = Color3.fromHex("#141417"),
			ElementBackgroundHover = Color3.fromHex("#1C1C20"),
			ElementBackgroundTransparency = 0,
			ElementTitle = Color3.fromHex("#F5F5F7"),
			ElementDesc = Color3.fromHex("#A1A1AA"),
			ElementIcon = Color3.fromHex("#D4D4D8"),
			Toggle = Color3.fromHex("#F5F5F7"),
			ToggleOff = Color3.fromHex("#2E2E33"),
			ToggleThumbOff = Color3.fromHex("#A1A1AA"),
			ToggleBar = Color3.fromHex("#0A0A0B"),
			Checkbox = Color3.fromHex("#F5F5F7"),
			CheckboxIcon = Color3.fromHex("#0A0A0B"),
			Slider = Color3.fromHex("#F5F5F7"),
			SliderTrack = Color3.fromHex("#323238"),
			SliderThumb = Color3.fromHex("#FFFFFF"),
			Input = Color3.fromHex("#222226"),
			InputBackground = Color3.fromHex("#222226"),
			InputOutline = Color3.fromHex("#36363D"),
			DropdownBackground = Color3.fromHex("#141417"),
			DropdownTabBackground = Color3.fromHex("#222226"),
			PopupBackground = Color3.fromHex("#08080A"),
			PopupBackgroundTransparency = 0,
			DialogBackground = Color3.fromHex("#08080A"),
			DialogBackgroundTransparency = 0,
			Notification = Color3.fromHex("#0C0C0E"),
			NotificationBorder = Color3.fromHex("#2E2E33"),
			AcrylicMain = Color3.fromHex("#000000"),
			AcrylicNoise = 1,
		},

		Dark = {
			Name = "Dark",

			Accent = Color3.fromHex("#18181b"),
			Dialog = Color3.fromHex("#1a1a1a"),
			Outline = Color3.fromHex("#FFFFFF"),
			Text = Color3.fromHex("#FFFFFF"),
			Placeholder = Color3.fromHex("#a1a1a1"),
			Background = Color3.fromHex("#101010"),
			Button = Color3.fromHex("#52525b"),
			Icon = Color3.fromHex("#a1a1aa"),
			Toggle = Color3.fromHex("#33C759"),
			Slider = Color3.fromHex("#0091FF"),
			Checkbox = Color3.fromHex("#0091FF"),

			PanelBackground = Color3.fromHex("#FFFFFF"),
			PanelBackgroundTransparency = 0.95,

			SliderIcon = Color3.fromHex("#908F95"),
			Primary = Color3.fromHex("#0091FF"),

			--WindowTopbarButtonIcon = Color3.fromHex("#ffffff"),
			LabelBackground = Color3.fromHex("#000000"),
			LabelBackgroundTransparency = 0.83,

			ElementBackground = Color3.fromHex("#2A2A2C"),
			ElementBackgroundTransparency = 0,
		},

		Light = {
			Name = "Light",

			Accent = Color3.fromHex("#efefef"),
			Dialog = Color3.fromHex("#f4f4f5"),
			Outline = Color3.fromHex("#ffffff"),
			Text = Color3.fromHex("#000000"),
			Placeholder = Color3.fromHex("#555555"),
			Background = Color3.fromHex("#FFFFFF"),
			Button = Color3.fromHex("#18181b"),
			Icon = Color3.fromHex("#52525b"),
			Toggle = Color3.fromHex("#33C759"),
			Slider = Color3.fromHex("#0091FF"),
			Checkbox = Color3.fromHex("#0091FF"),

			DropdownTabBackground = Color3.fromHex("#bebebe"),
			DropdownBackground = Color3.fromHex("#ffffff"),

			TabBackground = Color3.fromHex("#ffffff"),
			TabBackgroundHover = Color3.fromHex("#f3f3f3"),
			TabBackgroundHoverTransparency = 0,
			TabBackgroundActive = Color3.fromHex("#efefef"),
			TabBackgroundActiveTransparency = 0,

			PanelBackground = Color3.fromHex("#efefef"),
			PanelBackgroundTransparency = 0,

			LabelBackground = Color3.fromHex("#efefef"),
			LabelBackgroundTransparency = 0,

			ElementBackground = Color3.fromHex("#ffffff"),
			ElementBackgroundTransparency = 0,
		},

		Rose = {
			Name = "Rose",

			Accent = Color3.fromHex("#be185d"),
			Dialog = Color3.fromHex("#4c0519"),
			--Outline = Color3.fromHex("#fecdd3"),
			Text = Color3.fromHex("#fdf2f8"),
			Placeholder = Color3.fromHex("#d67aa6"),
			Background = Color3.fromHex("#1f0308"),
			Button = Color3.fromHex("#e95f74"),
			Icon = Color3.fromHex("#fb7185"),

			ElementBackground = Color3.fromHex("#381E23"),
			ElementBackgroundTransparency = 0,
		},

		Plant = {
			Name = "Plant",

			Accent = Color3.fromHex("#166534"),
			Dialog = Color3.fromHex("#052e16"),
			--Outline = Color3.fromHex("#bbf7d0"),
			Text = Color3.fromHex("#f0fdf4"),
			Placeholder = Color3.fromHex("#4fbf7a"),
			Background = Color3.fromHex("#0a1b0f"),
			Button = Color3.fromHex("#16a34a"),
			Icon = Color3.fromHex("#4ade80"),

			ElementBackground = Color3.fromHex("#28342A"),
			ElementBackgroundTransparency = 0,
		},

		Red = {
			Name = "Red",

			Accent = Color3.fromHex("#991b1b"),
			Dialog = Color3.fromHex("#450a0a"),
			--Outline = Color3.fromHex("#fecaca"),
			Text = Color3.fromHex("#fef2f2"),
			Placeholder = Color3.fromHex("#d95353"),
			Background = Color3.fromHex("#1c0606"),
			Button = Color3.fromHex("#dc2626"),
			Icon = Color3.fromHex("#ef4444"),

			ElementBackground = Color3.fromHex("#322221"),
			ElementBackgroundTransparency = 0,
		},

		Indigo = {
			Name = "Indigo",

			Accent = Color3.fromHex("#3730a3"),
			Dialog = Color3.fromHex("#1e1b4b"),
			--Outline = Color3.fromHex("#c7d2fe"),
			Text = Color3.fromHex("#f1f5f9"),
			Placeholder = Color3.fromHex("#7078d9"),
			Background = Color3.fromHex("#0f0a2e"),
			Button = Color3.fromHex("#4f46e5"),
			Icon = Color3.fromHex("#6366f1"),

			ElementBackground = Color3.fromHex("#282543"),
			ElementBackgroundTransparency = 0,
		},

		Sky = {
			Name = "Sky",

			Accent = Color3.fromHex("#00d4ff"),
			Dialog = Color3.fromHex("#0a4d66"),
			--Outline = Color3.fromHex("#4dd9ff"),
			Text = Color3.fromHex("#e6f7ff"),
			Placeholder = Color3.fromHex("#66b3cc"),
			Background = Color3.fromHex("#051a26"),
			Button = Color3.fromHex("#00a8cc"),
			Icon = Color3.fromHex("#2db8d9"),

			Toggle = Color3.fromHex("#00d9d9"),
			Slider = Color3.fromHex("#00d4ff"),
			Checkbox = Color3.fromHex("#00d4ff"),

			PanelBackground = Color3.fromHex("#0d3a47"),
			PanelBackgroundTransparency = 0.8,

			ElementBackground = Color3.fromHex("#172E3B"),
			ElementBackgroundTransparency = 0,
		},

		Violet = {
			Name = "Violet",

			Accent = Color3.fromHex("#6d28d9"),
			Dialog = Color3.fromHex("#3c1361"),
			--Outline = Color3.fromHex("#ddd6fe"),
			Text = Color3.fromHex("#faf5ff"),
			Placeholder = Color3.fromHex("#8f7ee0"),
			Background = Color3.fromHex("#1e0a3e"),
			Button = Color3.fromHex("#7c3aed"),
			Icon = Color3.fromHex("#8b5cf6"),

			ElementBackground = Color3.fromHex("#342650"),
			ElementBackgroundTransparency = 0,
		},

		Amber = {
			Name = "Amber",

			Accent = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#b45309"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#d97706"), Transparency = 0 },
			}, { Rotation = 45 }),

			Dialog = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#451a03"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#6b2e05"), Transparency = 0 },
			}, { Rotation = 90 }),

			--Outline = ArkxiUI:Gradient({
			--	["0"] = { Color = Color3.fromHex("#fde68a"), Transparency = 0 },
			--	["100"] = { Color = Color3.fromHex("#fcd34d"), Transparency = 0 },
			--}, { Rotation = 45 }),

			Text = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#fffbeb"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#fff7ed"), Transparency = 0 },
			}, { Rotation = 45 }),

			Placeholder = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#d1a326"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#fbbf24"), Transparency = 0 },
			}, { Rotation = 45 }),

			Background = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#1c1003"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#3f210d"), Transparency = 0 },
			}, { Rotation = 90 }),

			Button = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#d97706"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#f59e0b"), Transparency = 0 },
			}, { Rotation = 45 }),

			Icon = Color3.fromHex("#f59e0b"),

			Toggle = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#d97706"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#f59e0b"), Transparency = 0 },
			}, { Rotation = 45 }),

			Slider = Color3.fromHex("#d97706"),

			Checkbox = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#d97706"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#fbbf24"), Transparency = 0 },
			}, { Rotation = 45 }),

			PanelBackground = Color3.fromHex("#FFFFFF"),
			PanelBackgroundTransparency = 0.95,

			ElementBackground = Color3.fromHex("#3A2E22"),
			ElementBackgroundTransparency = 0,
		},

		Emerald = {
			Name = "Emerald",

			Accent = Color3.fromHex("#047857"),
			Dialog = Color3.fromHex("#022c22"),
			--Outline = Color3.fromHex("#a7f3d0"),
			Text = Color3.fromHex("#ecfdf5"),
			Placeholder = Color3.fromHex("#3fbf8f"),
			Background = Color3.fromHex("#011411"),
			Button = Color3.fromHex("#059669"),
			Icon = Color3.fromHex("#10b981"),

			ElementBackground = Color3.fromHex("#202E2A"),
			ElementBackgroundTransparency = 0,
		},

		Midnight = {
			Name = "Midnight",

			Accent = Color3.fromHex("#1e3a8a"),
			Dialog = Color3.fromHex("#0c1e42"),
			--Outline = Color3.fromHex("#bfdbfe"),
			Text = Color3.fromHex("#dbeafe"),
			Placeholder = Color3.fromHex("#2f74d1"),
			Background = Color3.fromHex("#0a0f1e"),
			Button = Color3.fromHex("#2563eb"),
			Primary = Color3.fromHex("#2563eb"),
			Icon = Color3.fromHex("#5591f4"),

			ElementBackground = Color3.fromHex("#242836"),
			ElementBackgroundTransparency = 0,
		},

		Crimson = {
			Name = "Crimson",

			Accent = Color3.fromHex("#b91c1c"),
			Dialog = Color3.fromHex("#450a0a"),
			--Outline = Color3.fromHex("#fca5a5"),
			Text = Color3.fromHex("#fef2f2"),
			Placeholder = Color3.fromHex("#6f757b"),
			Background = Color3.fromHex("#0c0404"),
			Button = Color3.fromHex("#991b1b"),
			Icon = Color3.fromHex("#dc2626"),

			ElementBackground = Color3.fromHex("#251F1F"),
			ElementBackgroundTransparency = 0,
		},

		MonokaiPro = {
			Name = "Monokai Pro",

			Accent = Color3.fromHex("#fc9867"),
			Dialog = Color3.fromHex("#1e1e1e"),
			--Outline = Color3.fromHex("#78dce8"),
			Text = Color3.fromHex("#fcfcfa"),
			Placeholder = Color3.fromHex("#afafaf"),
			Background = Color3.fromHex("#191622"),
			Button = Color3.fromHex("#ab9df2"),
			Icon = Color3.fromHex("#a9dc76"),

			ElementBackground = Color3.fromHex("#323039"),
			ElementBackgroundTransparency = 0,

			Metadata = {
				PullRequest = 23,
			},
		},

		CottonCandy = {
			Name = "Cotton Candy",

			Accent = Color3.fromHex("#ec4899"),
			Dialog = Color3.fromHex("#2d1b3d"),
			--Outline = Color3.fromHex("#f9a8d4"),
			Text = Color3.fromHex("#fdf2f8"),
			Placeholder = Color3.fromHex("#8a5fd3"),
			Background = Color3.fromHex("#1a0b2e"),
			Button = Color3.fromHex("#d946ef"),
			Slider = Color3.fromHex("#d946ef"),
			Icon = Color3.fromHex("#06b6d4"),

			ElementBackground = Color3.fromHex("#312643"),
			ElementBackgroundTransparency = 0,
		},

		Mellowsi = {
			Name = "Mellowsi",

			Accent = Color3.fromHex("#342A1E"),
			Dialog = Color3.fromHex("#291C13"),
			--Outline = Color3.fromHex("#6B5A45"),
			Text = Color3.fromHex("#F5EBDD"),
			Placeholder = Color3.fromHex("#9C8A73"),
			Background = Color3.fromHex("#1C1002"),
			Button = Color3.fromHex("#342A1E"),
			Icon = Color3.fromHex("#C9B79C"),

			Toggle = Color3.fromHex("#a9873f"),
			Slider = Color3.fromHex("#C9A24D"),
			Checkbox = Color3.fromHex("#C9A24D"),

			ElementBackground = Color3.fromHex("#33291E"),
			ElementBackgroundTransparency = 0,

			Metadata = {
				PullRequest = 52,
			},
		},

		Rainbow = {
			Name = "Rainbow",

			Accent = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#00ff41"), Transparency = 0 },
				["33"] = { Color = Color3.fromHex("#00ffff"), Transparency = 0 },
				["66"] = { Color = Color3.fromHex("#0080ff"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#8000ff"), Transparency = 0 },
			}, { Rotation = 45 }),

			Dialog = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#ff0080"), Transparency = 0 },
				["25"] = { Color = Color3.fromHex("#8000ff"), Transparency = 0 },
				["50"] = { Color = Color3.fromHex("#0080ff"), Transparency = 0 },
				["75"] = { Color = Color3.fromHex("#00ff80"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#ff8000"), Transparency = 0 },
			}, { Rotation = 135 }),

			--Outline = Color3.fromHex("#ffffff"),
			Text = Color3.fromHex("#ffffff"),
			Placeholder = Color3.fromHex("#00ff80"),

			Background = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#ff0040"), Transparency = 0 },
				["20"] = { Color = Color3.fromHex("#ff4000"), Transparency = 0 },
				["40"] = { Color = Color3.fromHex("#ffff00"), Transparency = 0 },
				["60"] = { Color = Color3.fromHex("#00ff40"), Transparency = 0 },
				["80"] = { Color = Color3.fromHex("#0040ff"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#4000ff"), Transparency = 0 },
			}, { Rotation = 90 }),

			Button = ArkxiUI:Gradient({
				["0"] = { Color = Color3.fromHex("#ff0080"), Transparency = 0 },
				["25"] = { Color = Color3.fromHex("#ff8000"), Transparency = 0 },
				["50"] = { Color = Color3.fromHex("#ffff00"), Transparency = 0 },
				["75"] = { Color = Color3.fromHex("#80ff00"), Transparency = 0 },
				["100"] = { Color = Color3.fromHex("#00ffff"), Transparency = 0 },
			}, { Rotation = 60 }),

			Icon = Color3.fromHex("#ffffff"),
		},
	}
end
end

__arkxi_mods.defs["src/components/ui/Label.lua"] = function()
local Label = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Label.New(Text, Icon, Parent, IsPlaceholder, Radius, RemoveGlass)
	local CornerRadius = Radius or 10
	local IconLabelFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData and IconData[1] and IconData[1] ~= "" then
		IconLabelFrame = New("ImageLabel", {
			Image = IconData[1],
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			Size = UDim2.new(0, 15, 0, 15),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageColor3 = GetThemeColor("Icon", "#A1A1AA"),
			ZIndex = 3,
		})
	end

	local TextLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Size = UDim2.new(1, IconLabelFrame and -23 or 0, 1, 0),
		TextXAlignment = "Left",
		ThemeTag = {
			TextColor3 = IsPlaceholder and "Placeholder" or "Text",
		},
		TextColor3 = GetThemeColor(IsPlaceholder and "Placeholder" or "Text", IsPlaceholder and "#8A8A93" or "#F5F5F7"),
		Text = Text or "",
		ZIndex = 3,
	})

	local LabelFrame = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Parent,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Frame",
		}, {
			Creator.NewRoundFrame(CornerRadius, "Squircle", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Frame",
				ThemeTag = {
					ImageColor3 = "Control",
				},
				ImageColor3 = GetThemeColor("Control", "#222226"),
				ImageTransparency = 0,
				ZIndex = 1,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 7),
					VerticalAlignment = "Center",
					HorizontalAlignment = "Left",
				}),
				IconLabelFrame,
				TextLabel,
			}),
			not RemoveGlass and Creator.NewRoundFrame(CornerRadius, "SquircleOutline", {
				ThemeTag = {
					ImageColor3 = "InputOutline",
				},
				ImageColor3 = GetThemeColor("InputOutline", "#36363D"),
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0.08,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Name = "Outline",
				ZIndex = 2,
			}) or nil,
		}),
	})

	return LabelFrame
end

return Label
end

__arkxi_mods.defs["src/components/ui/ScrollSlider.lua"] = function()
local ScrollSlider = {}

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

function ScrollSlider.New(ScrollingFrame, Parent, Window, Thickness, ArkxiUI)
	local thumbThickness = math.max(tonumber(Thickness) or 4, 3)

	local Slider = New("Frame", {
		Size = UDim2.new(0, thumbThickness, 1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		Parent = Parent,
		ZIndex = 999,
		Active = false,
	})

	local Thumb = Creator.NewRoundFrame(thumbThickness / 2, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		ImageTransparency = 0.78,
		ThemeTag = { ImageColor3 = "Text" },
		Parent = Slider,
	})

	local Hitbox = New("Frame", {
		Size = UDim2.new(0, 44, 1, 16),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 999,
		Parent = Thumb,
	})

	local ScrollSliderActionId = Creator:GenerateUniqueID()
	local isDragging = false
	local destroyed = false
	local activeInput
	local connectionMove, connectionEnd

	local function UpdateVisuals()
		if destroyed or not ScrollingFrame or not Thumb then
			return
		end
		local canvasY = ScrollingFrame.AbsoluteCanvasSize.Y
		local windowY = ScrollingFrame.AbsoluteWindowSize.Y

		if canvasY <= windowY or windowY <= 0 then
			Thumb.Visible = false
			return
		end

		Thumb.Visible = true

		local sizeRatio = math.clamp(windowY / canvasY, 0.08, 1)
		Thumb.Size = UDim2.new(1, 0, sizeRatio, 0)

		local maxScroll = canvasY - windowY
		local maxThumbScale = 1 - sizeRatio

		if maxScroll > 0 then
			local scrollRatio = ScrollingFrame.CanvasPosition.Y / maxScroll
			Thumb.Position = UDim2.new(0, 0, math.clamp(scrollRatio * maxThumbScale, 0, maxThumbScale), 0)
		else
			Thumb.Position = UDim2.new(0, 0, 0, 0)
		end
	end

	local function StopDrag()
		if connectionMove then
			connectionMove:Disconnect()
			connectionMove = nil
		end
		if connectionEnd then
			connectionEnd:Disconnect()
			connectionEnd = nil
		end
		activeInput = nil
		if isDragging then
			isDragging = false
			if ArkxiUI and ArkxiUI.CurrentInput == ScrollSliderActionId then
				ArkxiUI.CurrentInput = nil
			end
			if ScrollingFrame and ScrollingFrame.Parent then
				ScrollingFrame.ScrollingEnabled = true
			end
			if Thumb and Thumb.Parent then
				Tween(Thumb, 0.12, { ImageTransparency = 0.78 }):Play()
			end
		end
	end

	Creator.AddSignal(Hitbox.InputBegan, function(input)
		if destroyed then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if isDragging then
			return
		end
		if ArkxiUI and ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= ScrollSliderActionId then
			return
		end

		if ArkxiUI then
			ArkxiUI.CurrentInput = ScrollSliderActionId
		end

		isDragging = true
		activeInput = input
		ScrollingFrame.ScrollingEnabled = false
		Tween(Thumb, 0.08, { ImageTransparency = 0.45 }):Play()

		local startY = input.Position.Y
		local startCanvasY = ScrollingFrame.CanvasPosition.Y
		local isTouch = input.UserInputType == Enum.UserInputType.Touch

		if connectionMove then
			connectionMove:Disconnect()
		end
		connectionMove = UserInputService.InputChanged:Connect(function(moveInput)
			if destroyed or not isDragging then
				return
			end
			if isTouch then
				if moveInput.UserInputType ~= Enum.UserInputType.Touch or moveInput ~= activeInput then
					return
				end
			else
				if moveInput.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
			end

			local deltaY = moveInput.Position.Y - startY
			local canvasY = ScrollingFrame.AbsoluteCanvasSize.Y
			local windowY = ScrollingFrame.AbsoluteWindowSize.Y
			local maxScroll = math.max(canvasY - windowY, 0)

			local sliderPx = Slider.AbsoluteSize.Y
			local thumbPx = Thumb.AbsoluteSize.Y
			local maxThumbPx = math.max(sliderPx - thumbPx, 1)

			local scrollDelta = deltaY * (maxScroll / maxThumbPx)
			ScrollingFrame.CanvasPosition =
				Vector2.new(ScrollingFrame.CanvasPosition.X, math.clamp(startCanvasY + scrollDelta, 0, maxScroll))
		end)

		if connectionEnd then
			connectionEnd:Disconnect()
		end
		connectionEnd = UserInputService.InputEnded:Connect(function(endInput)
			if isTouch then
				if endInput.UserInputType ~= Enum.UserInputType.Touch or endInput ~= activeInput then
					return
				end
			else
				if endInput.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end
			end
			StopDrag()
		end)
	end)

	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"), UpdateVisuals)
	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"), UpdateVisuals)
	Creator.AddSignal(ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"), UpdateVisuals)
	Creator.AddSignal(Slider.Destroying, function()
		destroyed = true
		StopDrag()
	end)
	Creator.AddSignal(ScrollingFrame.Destroying, function()
		destroyed = true
		StopDrag()
	end)

	UpdateVisuals()

	return Slider
end

return ScrollSlider
end

__arkxi_mods.defs["src/components/ui/Tag.lua"] = function()
local Tag = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local function ComputeAverageColor(colorData)
	if typeof(colorData) == "Instance" then
		return Creator.GetAverageColor(colorData)
	end
	if typeof(colorData) == "table" and colorData.Color and colorData.Color.Keypoints then
		local keypoints = colorData.Color.Keypoints
		if #keypoints > 0 then
			local r, g, b = 0, 0, 0
			for _, k in ipairs(keypoints) do
				r = r + k.Value.R
				g = g + k.Value.G
				b = b + k.Value.B
			end
			local n = #keypoints
			return Color3.new(r / n, g / n, b / n)
		end
	end
	return Color3.fromHex("#F5F5F7")
end

function Tag:New(TagConfig, Parent)
	TagConfig = TagConfig or {}
	local TagModule = {
		Title = TagConfig.Title or "Tag",
		Icon = TagConfig.Icon,
		Color = TagConfig.Color or "Accent",
		Radius = TagConfig.Radius or 999,
		Border = TagConfig.Border or false,

		TagFrame = nil,
		Height = 26,
		Padding = 10,
		TextSize = 13,
		IconSize = 15,
	}

	local BackgroundGradient
	local TagIcon
	local destroyed = false

	local function ResolveTextColor(colorSpec)
		if typeof(colorSpec) == "Color3" then
			return Creator.GetTextColorForHSB(colorSpec)
		elseif typeof(colorSpec) == "string" then
			local resolved = Creator.GetThemeProperty and Creator.GetThemeProperty(colorSpec, Creator.Theme)
			if typeof(resolved) == "Color3" then
				return Creator.GetTextColorForHSB(resolved)
			end
			return Color3.fromHex("#F5F5F7")
		elseif typeof(colorSpec) == "table" then
			return Creator.GetTextColorForHSB(ComputeAverageColor(BackgroundGradient or colorSpec))
		end
		return Color3.fromHex("#F5F5F7")
	end

	if typeof(TagModule.Color) == "table" then
		BackgroundGradient = New("UIGradient")
		for key, value in next, TagModule.Color do
			BackgroundGradient[key] = value
		end
	end

	local initialTextColor = ResolveTextColor(TagModule.Color)

	if TagModule.Icon then
		TagIcon = Creator.Image(TagModule.Icon, TagModule.Icon, 0, TagConfig.Window, "Tag", false)
		TagIcon.Size = UDim2.new(0, TagModule.IconSize, 0, TagModule.IconSize)
		if TagIcon:FindFirstChild("ImageLabel") then
			TagIcon.ImageLabel.ImageColor3 = initialTextColor
		end
	end

	local TagTitle = New("TextLabel", {
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		TextSize = TagModule.TextSize,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		Text = TagModule.Title,
		TextColor3 = initialTextColor,
		LayoutOrder = 9999,
	})

	local TagFrame = Creator.NewRoundFrame(TagModule.Radius, "Squircle", {
		AutomaticSize = "X",
		Size = UDim2.new(0, 0, 0, TagModule.Height),
		Parent = Parent,
		ImageColor3 = typeof(TagModule.Color) == "Color3" and TagModule.Color
			or typeof(TagModule.Color) == "table" and Color3.new(1, 1, 1)
			or nil,
		ThemeTag = typeof(TagModule.Color) == "string" and {
			ImageColor3 = TagModule.Color,
		} or nil,
	}, {
		BackgroundGradient,
		Creator.NewRoundFrame(TagModule.Radius + 1, "SquircleGlass", {
			Size = UDim2.new(1, 1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ThemeTag = {
				ImageColor3 = "White",
			},
			ImageTransparency = 0.8,
		}),
		New("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			Name = "Content",
			BackgroundTransparency = 1,
		}, {
			TagIcon,
			TagTitle,
			New("UIPadding", {
				PaddingLeft = UDim.new(0, TagModule.Padding),
				PaddingRight = UDim2.new(0, TagModule.Padding),
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, TagModule.Padding / 1.5),
			}),
		}),
	})

	TagModule.TagFrame = TagFrame

	local themeConn

	local function Cleanup()
		if destroyed then
			return
		end
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end

	function TagModule:SetTitle(text)
		TagModule.Title = text
		TagTitle.Text = text
		return TagModule
	end

	function TagModule:SetColor(color)
		TagModule.Color = color
		if typeof(color) == "table" then
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, {})
			end
			local gradient = TagFrame:FindFirstChildOfClass("UIGradient")
			if not gradient then
				gradient = New("UIGradient", { Parent = TagFrame })
			end
			BackgroundGradient = gradient
			for k, v in next, color do
				gradient[k] = v
			end
			local txtColor = Creator.GetTextColorForHSB(ComputeAverageColor(gradient))
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
			Tween(TagFrame, 0.08, { ImageColor3 = Color3.new(1, 1, 1) }):Play()
		elseif typeof(color) == "string" then
			if BackgroundGradient then
				BackgroundGradient:Destroy()
				BackgroundGradient = nil
			end
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, { ImageColor3 = color }, 0.08)
			end
			local txtColor = ResolveTextColor(color)
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
		elseif typeof(color) == "Color3" then
			if BackgroundGradient then
				BackgroundGradient:Destroy()
				BackgroundGradient = nil
			end
			if Creator.SetThemeTag then
				Creator.SetThemeTag(TagFrame, {})
			end
			local txtColor = Creator.GetTextColorForHSB(color)
			Tween(TagTitle, 0.08, { TextColor3 = txtColor }):Play()
			if TagIcon and TagIcon:FindFirstChild("ImageLabel") then
				Tween(TagIcon.ImageLabel, 0.08, { ImageColor3 = txtColor }):Play()
			end
			Tween(TagFrame, 0.08, { ImageColor3 = color }):Play()
		end

		return TagModule
	end

	function TagModule:SetIcon(icon)
		TagModule.Icon = icon

		if TagIcon then
			TagIcon:Destroy()
			TagIcon = nil
		end

		if icon then
			TagIcon = Creator.Image(icon, icon, 0, TagConfig.Window, "Tag", false)
			TagIcon.Size = UDim2.new(0, TagModule.IconSize, 0, TagModule.IconSize)
			TagIcon.Parent = TagFrame:FindFirstChild("Content")
			if TagIcon:FindFirstChild("ImageLabel") then
				TagIcon.ImageLabel.ImageColor3 = ResolveTextColor(TagModule.Color)
			end
		end
		return TagModule
	end

	function TagModule:Destroy()
		Cleanup()
		if TagFrame then
			TagFrame:Destroy()
		end
		return TagModule
	end

	themeConn = Creator:OnThemeChange(function()
		if destroyed or not TagFrame or not TagFrame.Parent then
			Cleanup()
			return
		end
		local txtColor = ResolveTextColor(TagModule.Color)
		TagTitle.TextColor3 = txtColor
		if TagIcon and TagIcon.Parent and TagIcon:FindFirstChild("ImageLabel") then
			TagIcon.ImageLabel.ImageColor3 = txtColor
		end
	end)

	Creator.AddSignal(TagFrame.Destroying, Cleanup)

	return TagModule
end

return Tag
end

__arkxi_mods.defs["src/config/Init.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance) return instance end)


local RunService = cloneref(game:GetService("RunService"))
local HttpService = cloneref(game:GetService("HttpService"))

local Window

local function sanitizeConfigName(name)
    if type(name) ~= "string" then
        return nil, "Invalid config name"
    end
    local trimmed = name:match("^%s*(.-)%s*$")
    if not trimmed or trimmed == "" or #trimmed > 64 then
        return nil, "Invalid config name"
    end
    if trimmed == "." or trimmed:find("/", 1, true) or trimmed:find("\\", 1, true) or trimmed:find("..", 1, true) or trimmed:find("[%c]") then
        return nil, "Invalid config name"
    end
    return trimmed
end

local ConfigManager
ConfigManager = {
    Folder = nil,
    Path = nil,
    Configs = {},
    Parser = {
        Colorpicker = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Default:ToHex(),
                    transparency = obj.Transparency or nil,
                }
            end,
            Load = function(element, data)
                if element and element.Update then
                    element:Update(Color3.fromHex(data.value), data.transparency or nil)
                end
            end
        },
        Dropdown = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Select then
                    element:Select(data.value)
                end
            end
        },
        Input = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
        Keybind = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
        Slider = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value.Default,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(tonumber(data.value))
                end
            end
        },
        Toggle = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
    }
}

function ConfigManager:Init(WindowTable)
    if not WindowTable.Folder then
        warn("[ ArkxiUI.ConfigManager ] Window.Folder is not specified.")
        return false
    end
    if RunService:IsStudio() or not writefile then
        warn("[ ArkxiUI.ConfigManager ] The config system doesn't work in the studio.")
        return false
    end
    
    Window = WindowTable
    ConfigManager.Folder = Window.Folder
    ConfigManager.Path = "ArkxiUI/" .. tostring(ConfigManager.Folder) .. "/config/"
    
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
    end
    
    local files = ConfigManager:AllConfigs()
    
    for _, f in next, files do
        if type(ConfigManager.Configs[f]) ~= "table" then
            local fullPath = ConfigManager.Path .. f .. ".json"
            if type(isfile) == "function" and type(readfile) == "function" then
                local okEx, exists = pcall(isfile, fullPath)
                if okEx and exists then
                    local okRead, raw = pcall(readfile, fullPath)
                    if okRead and type(raw) == "string" then
                        local parsedOk, parsed = pcall(function()
                            return HttpService:JSONDecode(raw)
                        end)
                        ConfigManager.Configs[f] = {
                            Name = f,
                            Path = fullPath,
                            AutoLoad = (parsedOk and type(parsed) == "table" and parsed.__autoload == true),
                            Elements = {},
                            CustomData = (parsedOk and type(parsed) == "table" and type(parsed.__custom) == "table" and parsed.__custom) or {},
                        }
                    end
                end
            end
        end
    end
    
    return ConfigManager
end

function ConfigManager:SetPath(customPath)
    if not customPath then
        warn("[ ArkxiUI.ConfigManager ] Custom path is not specified.")
        return false
    end
    
    ConfigManager.Path = customPath
    if not customPath:match("/$") then
        ConfigManager.Path = customPath .. "/"
    end
    
    if not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
    end
    
    return true
end

function ConfigManager:CreateConfig(configFilename, autoload)
    if not configFilename then
        return false, "No config file is selected"
    end
    local cleanName, nameErr = sanitizeConfigName(configFilename)
    if not cleanName then
        return false, nameErr
    end
    if not ConfigManager.Path then
        return false, "Config manager is not initialized"
    end
    local currentName = cleanName
    local ConfigModule = {
        Name = currentName,
        Path = ConfigManager.Path .. currentName .. ".json",
        Elements = {},
        CustomData = {},
        AutoLoad = autoload or false,
        Version = 1.2,
    }
    
    function ConfigModule:SetAsCurrent()
        Window:SetCurrentConfig(ConfigModule)
    end
    
    function ConfigModule:Register(Name, Element)
        ConfigModule.Elements[Name] = Element
    end
    
    function ConfigModule:Set(key, value)
        ConfigModule.CustomData[key] = value
    end
    
    function ConfigModule:Get(key)
        return ConfigModule.CustomData[key]
    end
    
    function ConfigModule:SetAutoLoad(Value)
        ConfigModule.AutoLoad = Value
    end
    
    function ConfigModule:Save()
        if Window.PendingFlags then
            for flag, element in next, Window.PendingFlags do
                ConfigModule:Register(flag, element)
            end
        end
        
        local saveData = {
            __version = ConfigModule.Version,
            __elements = {},
            __autoload = ConfigModule.AutoLoad,
            __custom = ConfigModule.CustomData
        }
        
        for name, element in next, ConfigModule.Elements do
            if ConfigManager.Parser[element.__type] then
                saveData.__elements[tostring(name)] = ConfigManager.Parser[element.__type].Save(element)
            end
        end
        
        local jsonData = HttpService:JSONEncode(saveData)
        if writefile then 
            writefile(ConfigModule.Path, jsonData)
        end
        
        return saveData
    end
    
    function ConfigModule:Load()
        if isfile and not isfile(ConfigModule.Path) then 
            return false, "Config file does not exist" 
        end
        
        local success, loadData = pcall(function()
            local readfile = readfile or function() 
                warn("[ ArkxiUI.ConfigManager ] The config system doesn't work in the studio.") 
                return nil 
            end
            return HttpService:JSONDecode(readfile(ConfigModule.Path))
        end)
        
        if not success then
            return false, "Failed to parse config file"
        end
        
        if not loadData.__version then
            local migratedData = {
                __version = ConfigModule.Version,
                __elements = loadData,
                __custom = {}
            }
            loadData = migratedData
        end
        
        if Window.PendingFlags then
            for flag, element in next, Window.PendingFlags do
                ConfigModule:Register(flag, element)
            end
        end
        
        for name, data in next, (loadData.__elements or {}) do
            if ConfigModule.Elements[name] and ConfigManager.Parser[data.__type] then
                task.spawn(function()
                    ConfigManager.Parser[data.__type].Load(ConfigModule.Elements[name], data)
                end)
            end
        end
        
        ConfigModule.CustomData = loadData.__custom or {}
        
        return ConfigModule.CustomData
    end
    
    function ConfigModule:Delete()
        if not delfile then
            return false, "delfile function is not available"
        end
        
        if not isfile(ConfigModule.Path) then
            return false, "Config file does not exist"
        end
        
        local success, err = pcall(function()
            delfile(ConfigModule.Path)
        end)
        
        if not success then
            return false, "Failed to delete config file: " .. tostring(err)
        end
        
        ConfigManager.Configs[ConfigModule.Name or currentName] = nil
        
        if Window and Window.CurrentConfig == ConfigModule then
            Window.CurrentConfig = nil
        end
        
        return true, "Config deleted successfully"
    end
    
    function ConfigModule:Rename(newName)
        local ok, msg = ConfigManager:RenameConfig(ConfigModule.Name or currentName, newName)
        if ok then
            currentName = ConfigModule.Name or currentName
        end
        return ok, msg
    end
    
    function ConfigModule:GetData()
        return {
            elements = ConfigModule.Elements,
            custom = ConfigModule.CustomData,
            autoload = ConfigModule.AutoLoad
        }
    end
    
    
    if type(isfile) == "function" and isfile(ConfigModule.Path) then
        local success, configData = pcall(function()
            return HttpService:JSONDecode(readfile(ConfigModule.Path))
        end)
        
        if success and configData and configData.__autoload then
            ConfigModule.AutoLoad = true
            
            task.spawn(function()
                task.wait(0.5)
                local success, result = pcall(function()
                    return ConfigModule:Load()
                end)
                if success then
                    if Window and Window.Debug then print("[ ArkxiUI.ConfigManager ] AutoLoaded config: " .. (ConfigModule.Name or currentName)) end
                else
                    warn("[ ArkxiUI.ConfigManager ] Failed to AutoLoad config: " .. (ConfigModule.Name or currentName) .. " - " .. tostring(result))
                end
            end)
        end
    end
    
    
    ConfigModule:SetAsCurrent()
    ConfigManager.Configs[currentName] = ConfigModule
    return ConfigModule
end

function ConfigManager:Config(configFilename, autoload)
    return ConfigManager:CreateConfig(configFilename, autoload)
end

function ConfigManager:GetAutoLoadConfigs()
    local autoloadConfigs = {}
    
    for configName, configModule in pairs(ConfigManager.Configs) do
        if type(configModule) == "table" and configModule.AutoLoad then
            table.insert(autoloadConfigs, configName)
        end
    end
    
    return autoloadConfigs
end

function ConfigManager:RenameConfig(oldName, newName)
    local cleanOld, oldErr = sanitizeConfigName(oldName)
    if not cleanOld then
        return false, oldErr
    end
    local cleanNew, newErr = sanitizeConfigName(newName)
    if not cleanNew then
        return false, newErr
    end
    if cleanOld == cleanNew then
        return false, "New config name must be different"
    end
    if not ConfigManager.Path then
        return false, "Config manager is not initialized"
    end

    local oldPath = ConfigManager.Path .. cleanOld .. ".json"
    local newPath = ConfigManager.Path .. cleanNew .. ".json"

    local diskExists = false
    if type(isfile) == "function" then
        local okEx, exists = pcall(isfile, oldPath)
        diskExists = (okEx and exists == true)
    end

    local mod = ConfigManager.Configs[cleanOld]
    if not diskExists and mod == nil then
        return false, "Config file does not exist"
    end

    local targetDiskExists = false
    if type(isfile) == "function" then
        local okEx, exists = pcall(isfile, newPath)
        targetDiskExists = (okEx and exists == true)
    end
    if targetDiskExists or ConfigManager.Configs[cleanNew] ~= nil then
        return false, "Target config already exists"
    end

    if diskExists then
        if type(readfile) ~= "function" or type(writefile) ~= "function" then
            return false, "Filesystem functions are not available"
        end
        local readOk, raw = pcall(readfile, oldPath)
        if not readOk or type(raw) ~= "string" then
            return false, "Failed to read config file: " .. tostring(raw)
        end
        local writeOk, writeErr = pcall(writefile, newPath, raw)
        if not writeOk then
            return false, "Failed to write target config file: " .. tostring(writeErr)
        end
        if type(delfile) == "function" then
            local delOk, delErr = pcall(delfile, oldPath)
            if not delOk then
                return false, "Failed to delete old config file: " .. tostring(delErr)
            end
        end
    end

    if type(mod) == "table" then
        mod.Path = newPath
        mod.Name = cleanNew
        ConfigManager.Configs[cleanNew] = mod
    elseif diskExists then
        ConfigManager.Configs[cleanNew] = {
            Name = cleanNew,
            Path = newPath,
            AutoLoad = false,
            Elements = {},
            CustomData = {},
        }
    end
    ConfigManager.Configs[cleanOld] = nil

    return true, "Config renamed successfully"
end

function ConfigManager:DeleteConfig(configName)
    if not delfile then
        return false, "delfile function is not available"
    end
    
    local configPath = ConfigManager.Path .. configName .. ".json"
    
    if not isfile(configPath) then
        return false, "Config file does not exist"
    end
    
    local success, err = pcall(function()
        delfile(configPath)
    end)
    
    if not success then
        return false, "Failed to delete config file: " .. tostring(err)
    end
    
    ConfigManager.Configs[configName] = nil
    
    if Window.CurrentConfig and Window.CurrentConfig.Path == configPath then
        Window.CurrentConfig = nil
    end
    
    return true, "Config deleted successfully"
end

function ConfigManager:AllConfigs()
    if not listfiles then return {} end
    
    local files = {}
    if not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
        return files
    end
    
    for _, file in next, listfiles(ConfigManager.Path) do
        local name = file:match("([^\\/]+)%.json$")
        if name then
            table.insert(files, name)
        end
    end
    
    return files
end

function ConfigManager:GetConfig(configName)
    return ConfigManager.Configs[configName]
end

return ConfigManager
end

__arkxi_mods.defs["src/components/window/Openbutton.lua"] = function()
-- ArkxiUI Adaptive Floating OpenPill (Monochrome AMOLED)
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local GuiService = cloneref(game:GetService("GuiService"))

local OpenButton = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local function GetSafeTopY()
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	local topInset = (ok and typeof(inset) == "Vector2" and inset.Y) or 0
	return math.max(topInset + 28, 36)
end

function OpenButton.New(Window)
	local OpenButtonMain = {
		Button = nil,
		Compact = false,
		OnlyIcon = false,
		IslandMode = true,
		Destroyed = false,
	}

	local islandGen = 0
	local userScale = 1
	local restingPos = nil

	local function getRestScale()
		return OpenButtonMain.Compact and (userScale * 0.94) or userScale
	end

	local function isReducedMotion()
		if Motion.IsReduced then
			return Motion.IsReduced()
		end
		return false
	end

	local Conns = {}
	local function track(sig, fn)
		local c = Creator.AddSignal(sig, fn)
		table.insert(Conns, c)
		return c
	end

	local Icon
	local Title = New("TextLabel", {
		Text = Window.Title or "ArkxiUI",
		TextSize = 14,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		LayoutOrder = 2,
		ThemeTag = {
			TextColor3 = "WindowTopbarTitle",
		},
	})

	local dotChildren = {}
	local dotFrames = {}
	for row = 0, 2 do
		for col = 0, 1 do
			local dot = New("Frame", {
				Size = UDim2.fromOffset(3, 3),
				Position = UDim2.new(0.5, col == 0 and -4 or 1, 0.5, (row - 1) * 5 - 1),
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ThemeTag = {
					BackgroundColor3 = "Icon",
				},
			}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			table.insert(dotChildren, dot)
			table.insert(dotFrames, dot)
		end
	end
	local Drag = New("Frame", {
		Size = UDim2.new(0, 24, 0, 44),
		BackgroundTransparency = 1,
		Name = "Drag",
		LayoutOrder = 0,
	}, dotChildren)

	local Divider = New("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		BackgroundTransparency = 0.84,
		LayoutOrder = 1,
		ThemeTag = {
			BackgroundColor3 = "Outline",
		},
	})

	local Container = New("Frame", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(0.5, 0, 0, GetSafeTopY()),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = Window.Parent,
		BackgroundTransparency = 1,
		Active = true,
		Visible = false,
	})

	local UIScale = New("UIScale", { Scale = 1 })

	local PillButton = New("TextButton", {
		AutomaticSize = "X",
		Active = true,
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 44, 0, 44),
		LayoutOrder = 2,
		ThemeTag = {
			BackgroundColor3 = "Text",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
		Title,
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 14),
		}),
	})

	local ButtonStroke = New("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = "Border",
		Transparency = 0,
		ThemeTag = {
			Color = "Outline",
		},
	})

	local Button = New("Frame", {
		Size = UDim2.new(0, 0, 0, 44),
		AutomaticSize = "X",
		Parent = Container,
		Active = false,
		BackgroundTransparency = 0,
		ZIndex = 99,
		ThemeTag = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		UIScale,
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		ButtonStroke,
		Drag,
		Divider,
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		PillButton,
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 6),
		}),
	})

	OpenButtonMain.Button = Button
	OpenButtonMain.Container = Container
	restingPos = Container.Position

	local function cancelIslandTweens()
		if Motion.Cancel then
			Motion.Cancel(UIScale, "Scale")
			Motion.Cancel(Container, "Position")
		end
		if Creator.CancelTweens then
			Creator.CancelTweens(UIScale)
			Creator.CancelTweens(Container)
			Creator.CancelTweens(Button)
			Creator.CancelTweens(ButtonStroke)
			Creator.CancelTweens(Title)
			Creator.CancelTweens(Divider)
			for _, dot in ipairs(dotFrames) do
				Creator.CancelTweens(dot)
			end
			if Icon then
				Creator.CancelTweens(Icon)
				local img = Icon:FindFirstChild("ImageLabel")
				if img then
					Creator.CancelTweens(img)
				end
			end
		end
	end

	local function setIslandAlpha(alpha)
		Button.BackgroundTransparency = alpha
		if ButtonStroke then
			ButtonStroke.Transparency = alpha
		end
		Title.TextTransparency = alpha
		Divider.BackgroundTransparency = 0.84 + (1 - 0.84) * alpha
		for _, dot in ipairs(dotFrames) do
			dot.BackgroundTransparency = 0.55 + (1 - 0.55) * alpha
		end
		if Icon then
			local img = Icon:FindFirstChild("ImageLabel")
			if img then
				img.ImageTransparency = alpha
			end
		end
	end

	local function tweenIslandAlpha(dur, targetAlpha)
		Tween(Button, dur, { BackgroundTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		if ButtonStroke then
			Tween(ButtonStroke, dur, { Transparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		Tween(Title, dur, { TextTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(Divider, dur, { BackgroundTransparency = 0.84 + (1 - 0.84) * targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		for _, dot in ipairs(dotFrames) do
			Tween(dot, dur, { BackgroundTransparency = 0.55 + (1 - 0.55) * targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		if Icon then
			local img = Icon:FindFirstChild("ImageLabel")
			if img then
				Tween(img, dur, { ImageTransparency = targetAlpha }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
	end

	local function applyCompactVisuals()
		local hideTitle = OpenButtonMain.OnlyIcon or OpenButtonMain.Compact
		Title.Visible = not hideTitle
		local pad = PillButton:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingLeft = UDim.new(0, hideTitle and 10 or 10)
			pad.PaddingRight = UDim.new(0, hideTitle and 10 or 14)
		end
	end

	function OpenButtonMain:SetCompact(compact)
		OpenButtonMain.Compact = (compact == true)
		Tween(UIScale, 0.16, { Scale = getRestScale() }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		applyCompactVisuals()
	end

	function OpenButtonMain:SetIcon(newIcon)
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if newIcon then
			Icon = Creator.Image(newIcon, Window.Title or "ArkxiUI", 0, Window.Folder, "OpenButton", true, false, "WindowTopbarIcon")
			Icon.Size = UDim2.new(0, 20, 0, 20)
			Icon.LayoutOrder = 0
			if Icon:FindFirstChild("ImageLabel") then
				Icon.ImageLabel.ScaleType = Enum.ScaleType.Fit
			end
			Icon.Parent = PillButton
		end
	end

	if Window.Icon then
		OpenButtonMain:SetIcon(Window.Icon)
	end

	local function getViewportSize()
		local parent = Container.Parent
		if parent and parent:IsA("GuiBase2d") and parent.AbsoluteSize and parent.AbsoluteSize.X > 0 and parent.AbsoluteSize.Y > 0 then
			return parent.AbsoluteSize
		end
		local cam = workspace and workspace.CurrentCamera
		local vp = cam and cam.ViewportSize
		if vp and vp.X > 0 and vp.Y > 0 then
			return vp
		end
		return nil
	end

	local function getClampedPosition(pos)
		local vp = getViewportSize()
		if not vp then
			return pos
		end
		local halfW = math.max(Container.AbsoluteSize.X, 44) * 0.5
		local halfH = math.max(Container.AbsoluteSize.Y, 44) * 0.5
		local topMin = GetSafeTopY() - 28 + halfH
		local absX = pos.X.Scale * vp.X + pos.X.Offset
		local absY = pos.Y.Scale * vp.Y + pos.Y.Offset
		local clampedX = math.clamp(absX, halfW + 8, math.max(halfW + 8, vp.X - halfW - 8))
		local clampedY = math.clamp(absY, topMin + 8, math.max(topMin + 8, vp.Y - halfH - 8))
		if clampedX ~= absX or clampedY ~= absY then
			return UDim2.new(0, clampedX, 0, clampedY)
		end
		return pos
	end

	local function clampToViewport()
		local clamped = getClampedPosition(Container.Position)
		if clamped ~= Container.Position then
			Container.Position = clamped
			restingPos = clamped
		end
	end

	track(Button:GetPropertyChangedSignal("AbsoluteSize"), function()
		Container.Size = UDim2.new(0, math.max(Button.AbsoluteSize.X, 44), 0, math.max(Button.AbsoluteSize.Y, 44))
	end)

	track(PillButton.MouseEnter, function()
		Tween(PillButton, 0.12, { BackgroundTransparency = 0.92 }):Play()
		if OpenButtonMain.Compact and not OpenButtonMain.OnlyIcon then
			Title.Visible = true
		end
	end)
	track(PillButton.MouseLeave, function()
		Tween(PillButton, 0.12, { BackgroundTransparency = 1 }):Play()
		if OpenButtonMain.Compact then
			Title.Visible = false
		end
	end)

	local DragModule = Creator.Drag(Container, { Drag, Container }, function(dragging, _, targetPos)
		if not dragging then
			restingPos = getClampedPosition(targetPos or Container.Position)
		end
	end)

	function OpenButtonMain:SetIslandMode(enabled)
		OpenButtonMain.IslandMode = (enabled ~= false)
		return OpenButtonMain.IslandMode
	end

	function OpenButtonMain:Visible(v)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		cancelIslandTweens()
		Container.Visible = (v == true)
		UIScale.Scale = getRestScale()
		setIslandAlpha(0)
		if v then
			local target = getClampedPosition(restingPos or Container.Position)
			Container.Position = target
			restingPos = target
		end
	end

	function OpenButtonMain:MorphMinimize(fromPos, fromSize)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		cancelIslandTweens()

		local restPos = getClampedPosition(restingPos or Container.Position)
		restingPos = restPos
		local restScale = getRestScale()

		if not OpenButtonMain.IslandMode or isReducedMotion() then
			Container.Position = restPos
			UIScale.Scale = restScale
			setIslandAlpha(0)
			Container.Visible = true
			return
		end

		local startPos = restPos
		if typeof(fromPos) == "UDim2" then
			startPos = getClampedPosition(fromPos)
		end
		local startScale = math.max(0.5, restScale * 0.68)
		if typeof(fromSize) == "Vector2" and fromSize.X > 0 and fromSize.Y > 0 then
			startScale = math.clamp(restScale * 0.66, 0.5, restScale * 0.85)
		end

		Container.Position = startPos
		UIScale.Scale = startScale
		setIslandAlpha(1)
		Container.Visible = true

		tweenIslandAlpha(0.22, 0)
		Motion.Spring(UIScale, "Scale", restScale, "Pop")
		if startPos ~= restPos then
			Motion.Spring(Container, "Position", restPos, { response = 0.28, damping = 0.84 })
		end
	end

	function OpenButtonMain:MorphRestore(onDone)
		if OpenButtonMain.Destroyed then
			return
		end
		islandGen = islandGen + 1
		local myGen = islandGen
		cancelIslandTweens()

		local doneCalled = false
		local function fireDone()
			if doneCalled or OpenButtonMain.Destroyed or islandGen ~= myGen then
				return
			end
			doneCalled = true
			if type(onDone) == "function" then
				pcall(onDone)
			end
		end

		if not OpenButtonMain.IslandMode or isReducedMotion() or not Container.Visible then
			Container.Visible = false
			UIScale.Scale = getRestScale()
			setIslandAlpha(0)
			fireDone()
			return
		end

		local dur = 0.16
		tweenIslandAlpha(dur, 1)
		Motion.Spring(UIScale, "Scale", math.max(0.45, getRestScale() * 0.72), {
			response = 0.18,
			damping = 0.9,
			onComplete = function()
				if OpenButtonMain.Destroyed or islandGen ~= myGen then
					return
				end
				Container.Visible = false
				UIScale.Scale = getRestScale()
				setIslandAlpha(0)
				fireDone()
			end,
		})
		task.delay(dur + 0.06, function()
			if OpenButtonMain.Destroyed or islandGen ~= myGen then
				return
			end
			Container.Visible = false
			UIScale.Scale = getRestScale()
			setIslandAlpha(0)
			fireDone()
		end)
	end

	function OpenButtonMain:SetScale(scale)
		if typeof(scale) == "number" then
			userScale = math.clamp(scale, 0.5, 2)
			UIScale.Scale = userScale
		end
	end

	function OpenButtonMain:Edit(cfg)
		cfg = cfg or {}
		if cfg.Enabled ~= nil then
			Window.IsOpenButtonEnabled = (cfg.Enabled ~= false)
		end
		if cfg.OnlyMobile ~= nil then
			OpenButtonMain.OnlyMobile = (cfg.OnlyMobile == true)
		end
		if cfg.Draggable ~= nil then
			local canDrag = (cfg.Draggable ~= false)
			Drag.Visible = canDrag
			Divider.Visible = canDrag
			if DragModule and DragModule.Set then
				DragModule:Set(canDrag)
			end
		end
		if cfg.Position and Container then
			Container.Position = cfg.Position
			restingPos = getClampedPosition(cfg.Position)
		end
		if cfg.OnlyIcon ~= nil then
			OpenButtonMain.OnlyIcon = (cfg.OnlyIcon == true)
			applyCompactVisuals()
		end
		if cfg.Compact ~= nil then
			OpenButtonMain:SetCompact(cfg.Compact)
		end
		if Title and cfg.Title then
			Title.Text = cfg.Title
			if Creator.ChangeTranslationKey then
				Creator:ChangeTranslationKey(Title, cfg.Title)
			end
		end
		if cfg.Icon ~= nil then
			OpenButtonMain:SetIcon(cfg.Icon)
		end
		if cfg.Scale then
			OpenButtonMain:SetScale(cfg.Scale)
		end
		-- Maintain monochrome pill geometry + hairline border
		Button.UICorner.CornerRadius = UDim.new(1, 0)
		PillButton.UICorner.CornerRadius = UDim.new(1, 0)
		Button.UIStroke.Thickness = 1
		Button.UIStroke.Transparency = 0
		return OpenButtonMain
	end

	local flashSeq = 0
	local savedTitle = nil
	function OpenButtonMain:Flash(text, duration)
		if OpenButtonMain.Destroyed or not Title then
			return
		end
		flashSeq = flashSeq + 1
		local mySeq = flashSeq
		if savedTitle == nil then
			savedTitle = Title.Text
		end
		Title.Text = tostring(text or savedTitle)
		Title.Visible = true
		Motion.Spring(UIScale, "Scale", 1.07, "Pop")
		task.delay(math.clamp(tonumber(duration) or 1.6, 0.5, 4), function()
			if OpenButtonMain.Destroyed or flashSeq ~= mySeq then
				return
			end
			if savedTitle ~= nil then
				Title.Text = savedTitle
				savedTitle = nil
			end
			applyCompactVisuals()
			Motion.Spring(UIScale, "Scale", getRestScale(), "Snappy")
		end)
	end

	function OpenButtonMain:Destroy()
		if OpenButtonMain.Destroyed then
			return
		end
		OpenButtonMain.Destroyed = true
		islandGen = islandGen + 1
		cancelIslandTweens()
		if DragModule and DragModule.Destroy then
			pcall(function()
				DragModule:Destroy()
			end)
		end
		for i = #Conns, 1, -1 do
			local c = Conns[i]
			Conns[i] = nil
			if c then
				pcall(function()
					c:Disconnect()
				end)
			end
		end
		if Container then
			Container:Destroy()
		end
	end

	if Window.Parent and Window.Parent:IsA("GuiBase2d") then
		track(Window.Parent:GetPropertyChangedSignal("AbsoluteSize"), clampToViewport)
	end

	return OpenButtonMain
end

return OpenButton
end

__arkxi_mods.defs["src/components/ui/Tooltip.lua"] = function()
local Tooltip = {}

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

function Tooltip.New(Title, Parent, IsArrow, ColorType, Size, IsTextWrap)
	local TooltipModule = {
		Container = nil,
		TooltipSize = 16,
		TooltipArrowSizeX = Size == "Small" and 16 or 24,
		TooltipArrowSizeY = Size == "Small" and 6 or 9,
		PaddingX = Size == "Small" and 12 or 14,
		PaddingY = Size == "Small" and 7 or 9,
		Radius = 999,
		TitleFrame = nil,
	}

	ColorType = ColorType or ""
	IsTextWrap = IsTextWrap ~= false
	local stateSeq = 0
	local destroyed = false
	local touchDismissConn

	local TooltipTitle = New("TextLabel", {
		AutomaticSize = "XY",
		TextWrapped = IsTextWrap,
		BackgroundTransparency = 1,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		Text = Title,
		TextSize = Size == "Small" and 13 or 15,
		TextTransparency = 1,
		ThemeTag = {
			TextColor3 = "Tooltip" .. ColorType .. "Text",
		},
		ZIndex = 102,
	})

	TooltipModule.TitleFrame = TooltipTitle

	local UIScaleObj = New("UIScale", {
		Scale = 0.92,
	})

	local ArrowImg = New("ImageLabel", {
		Size = UDim2.new(0, TooltipModule.TooltipArrowSizeX, 0, TooltipModule.TooltipArrowSizeY),
		BackgroundTransparency = 1,
		Image = "rbxassetid://105854070513330",
		ImageTransparency = 1,
		ThemeTag = {
			ImageColor3 = "Tooltip" .. ColorType,
		},
	})

	local Container = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Parent = Parent,
		Visible = false,
		ZIndex = 100,
	}, {
		New("UISizeConstraint", {
			MaxSize = Vector2.new(360, math.huge),
		}),
		New("Frame", {
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			LayoutOrder = 99,
			Visible = IsArrow and true or false,
			Name = "Arrow",
		}, {
			ArrowImg,
		}),
		Creator.NewRoundFrame(TooltipModule.Radius, "Squircle", {
			AutomaticSize = "XY",
			ThemeTag = {
				ImageColor3 = "Tooltip" .. ColorType,
			},
			ImageTransparency = 1,
			Name = "Background",
			ZIndex = 101,
		}, {
			Creator.NewRoundFrame(TooltipModule.Radius, "SquircleOutline", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Outline",
				},
				ImageTransparency = 0.2,
				Name = "Stroke",
				ZIndex = 103,
			}),
			New("Frame", {
				AutomaticSize = "XY",
				BackgroundTransparency = 1,
				ZIndex = 102,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 14),
				}),
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				TooltipTitle,
				New("UIPadding", {
					PaddingTop = UDim.new(0, TooltipModule.PaddingY),
					PaddingLeft = UDim.new(0, TooltipModule.PaddingX),
					PaddingRight = UDim.new(0, TooltipModule.PaddingX),
					PaddingBottom = UDim.new(0, TooltipModule.PaddingY),
				}),
			}),
		}),
		UIScaleObj,
		New("UIListLayout", {
			Padding = UDim.new(0, 0),
			FillDirection = "Vertical",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
	})
	TooltipModule.Container = Container

	local function DisconnectDismiss()
		if touchDismissConn then
			touchDismissConn:Disconnect()
			touchDismissConn = nil
		end
	end

	local function ClampToViewport()
		if destroyed or not Container or not Container.Parent then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		if vp.X <= 0 or vp.Y <= 0 then
			return
		end
		local margin = 8
		local topInset = 0
		pcall(function()
			local inset = GuiService:GetGuiInset()
			topInset = inset and inset.Y or 0
		end)
		local absPos = Container.AbsolutePosition
		local absSize = Container.AbsoluteSize
		if absSize.X <= 0 or absSize.Y <= 0 then
			return
		end
		local dx, dy = 0, 0
		if absPos.X < margin then
			dx = margin - absPos.X
		elseif absPos.X + absSize.X > vp.X - margin then
			dx = (vp.X - margin) - (absPos.X + absSize.X)
		end
		if absPos.Y < topInset + margin then
			dy = (topInset + margin) - absPos.Y
		elseif absPos.Y + absSize.Y > vp.Y - margin then
			dy = (vp.Y - margin) - (absPos.Y + absSize.Y)
		end
		if dx ~= 0 or dy ~= 0 then
			local cur = Container.Position
			Container.Position = UDim2.new(cur.X.Scale, cur.X.Offset + dx, cur.Y.Scale, cur.Y.Offset + dy)
		end
	end

	function TooltipModule:Clamp()
		ClampToViewport()
	end

	function TooltipModule:Open()
		if destroyed then
			return
		end
		stateSeq = stateSeq + 1
		Container.Visible = true
		task.defer(ClampToViewport)

		Tween(Container.Background, 0.18, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(ArrowImg, 0.18, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(TooltipTitle, 0.18, { TextTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(UIScaleObj, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		DisconnectDismiss()
		touchDismissConn = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				if destroyed or not Container.Visible then
					DisconnectDismiss()
					return
				end
				local pos = input.Position
				local absPos = Container.AbsolutePosition
				local absSize = Container.AbsoluteSize
				local inside = pos.X >= absPos.X
					and pos.X <= absPos.X + absSize.X
					and pos.Y >= absPos.Y
					and pos.Y <= absPos.Y + absSize.Y
				if not inside then
					TooltipModule:Close(false)
				end
			end
		end)
	end

	function TooltipModule:Close(IsDestroy)
		if destroyed then
			return
		end
		stateSeq = stateSeq + 1
		local mySeq = stateSeq
		DisconnectDismiss()

		Tween(Container.Background, 0.2, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(ArrowImg, 0.16, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(TooltipTitle, 0.2, { TextTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		Tween(UIScaleObj, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In):Play()

		local shouldDestroy = IsDestroy ~= false
		task.delay(0.22, function()
			if destroyed or stateSeq ~= mySeq then
				return
			end
			if Container then
				Container.Visible = false
				if shouldDestroy then
					destroyed = true
					Container:Destroy()
				end
			end
		end)
	end

	Creator.AddSignal(Container.Destroying, function()
		destroyed = true
		DisconnectDismiss()
	end)

	return TooltipModule
end

return Tooltip
end

__arkxi_mods.defs["src/components/window/Element.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local TagModule = __arkxi_mods.load("src/components/ui/Tag.lua")

local function Color3ToHSB(color)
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
	end

	local s = (max == 0) and 0 or (delta / max)
	return {
		h = math.floor(h + 0.5),
		s = s,
		b = max,
	}
end

local function GetPerceivedBrightness(color)
	return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
end

local function GetTextColorForHSB(color)
	local hsb = Color3ToHSB(color)
	if GetPerceivedBrightness(color) > 0.5 then
		return Color3.fromHSV(hsb.h / 360, 0, 0.05)
	end
	return Color3.fromHSV(hsb.h / 360, 0, 0.96)
end

local function getOutlineShape(fillShape)
	if fillShape == "Squircle-TL-TR" then
		return "Squircle-TL-TR-Outline"
	elseif fillShape == "Squircle-BL-BR" then
		return "Squircle-BL-BR-Outline"
	elseif fillShape == "Square" then
		return "Square-Outline"
	elseif fillShape == "SquircleH-TL-TR" or fillShape == "SquircleH-BL-BR" then
		return "Square-Outline"
	end
	return "SquircleOutline"
end

return function(Config)
	local initPreset = nil
	if Config.Window and Config.Window.DensityPresets then
		local densityMode = Config.Window.Density or "Default"
		initPreset = Config.Window.DensityPresets[densityMode] or Config.Window.DensityPresets.Default
	end
	local initElementPadding = (initPreset and initPreset.ElementPadding) or Config.Window.ElementConfig.UIPadding
	local initElementInnerY = initPreset and initPreset.ElementInnerY or (Config.Window.NewElements and (initElementPadding / 2) or 0)
	local initMinRowHeight = initPreset
		and ((Config.Window.IsPC == false) and initPreset.MinRowHeightTouch or initPreset.MinRowHeightPC)
		or ((Config.Window.IsPC == false) and 44 or 42)

	local Element = {
		Title = Config.Title,
		Desc = Config.Desc or nil,
		Hover = Config.Hover,
		Thumbnail = Config.Thumbnail,
		ThumbnailSize = Config.ThumbnailSize or 80,
		Image = Config.Image,
		IconThemed = Config.IconThemed or false,
		ImageSize = Config.ImageSize or 30,
		Color = Config.Color,
		Scalable = Config.Scalable,
		Parent = Config.Parent,
		Justify = Config.Justify or "Between",
		UIPadding = initElementPadding,
		UICorner = Config.Window.ElementConfig.UICorner,
		Size = Config.Size or "Default",
		Tags = Config.Tags or {},
		UIElements = {},

		Index = Config.Index,
	}

	local function getLiveScale()
		if Config.Window and Config.Window.GetUIScale then
			local s = Config.Window:GetUIScale()
			if typeof(s) == "number" and s > 0 then
				return s
			end
		end
		if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
			return Creator.UIScale
		end
		return 1
	end

	local AddPaddingX = Element.Size == "Small" and -4 or Element.Size == "Large" and 4 or 0
	local AddPaddingY = Element.Size == "Small" and -4 or Element.Size == "Large" and 4 or 0

	local ImageSize = Element.ImageSize
	local ThumbnailSize = Element.ThumbnailSize
	local CanHover = true
	local IconOffset = 0

	local ThumbnailFrame
	local ImageFrame
	if Element.Thumbnail then
		ThumbnailFrame = Creator.Image(
			Element.Thumbnail,
			Element.Title or "Thumbnail",
			Config.Window.NewElements and (Element.UICorner - 11) or (Element.UICorner - 4),
			Config.Window.Folder,
			"Thumbnail",
			false,
			Element.IconThemed
		)
		ThumbnailFrame.Size = UDim2.new(1, 0, 0, ThumbnailSize)
	end
	if Element.Image then
		ImageFrame = Creator.Image(
			Element.Image,
			Element.Title or "Image",
			Config.Window.NewElements and (Element.UICorner - 11) or (Element.UICorner - 4),
			Config.Window.Folder,
			"Image",
			Element.IconThemed,
			not Element.Color and true or false,
			"ElementIcon"
		)
		if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and not string.find(Element.Image, "rbxthumb") then
			ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
		elseif typeof(Element.Color) == "Color3" and not string.find(Element.Image, "rbxthumb") then
			ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Element.Color)
		end
		ImageFrame.Size = UDim2.new(0, ImageSize, 0, ImageSize)
		IconOffset = ImageSize
	end

	local function CreateText(text, kind)
		local resolvedColor
		if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] then
			resolvedColor = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
		elseif typeof(Element.Color) == "Color3" then
			resolvedColor = GetTextColorForHSB(Element.Color)
		end

		return New("TextLabel", {
			BackgroundTransparency = 1,
			Text = text or "",
			TextSize = kind == "Desc" and 12.5 or 14,
			TextXAlignment = "Left",
			ThemeTag = {
				TextColor3 = not Element.Color and ("Element" .. kind) or nil,
			},
			TextColor3 = Element.Color and resolvedColor or nil,
			TextTransparency = kind == "Desc" and 0.25 or 0,
			TextWrapped = true,
			Size = UDim2.new(Element.Justify == "Between" and 1 or 0, 0, 0, 0),
			AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
			FontFace = Font.new(Creator.Font, kind == "Desc" and Enum.FontWeight.Medium or Enum.FontWeight.SemiBold),
		})
	end

	local Title = CreateText(Element.Title, "Title")
	local Desc = CreateText(Element.Desc, "Desc")
	if not Element.Title or Element.Title == "" then
		Title.Visible = false
	end
	if not Element.Desc or Element.Desc == "" then
		Desc.Visible = false
	end

	Element.UIElements.Title = Title
	Element.UIElements.Desc = Desc

	local TagsScrollListLayout = New("UIListLayout", {
		FillDirection = "Horizontal",
		VerticalAlignment = "Center",
		HorizontalAlignment = "Left",
		Padding = UDim.new(0, Config.Window.UIPadding / 2),
	})

	local TagsScroll = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		LayoutOrder = -99,
		BackgroundTransparency = 1,
		ScrollingDirection = "X",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 0,
		Visible = false,
	}, {
		TagsScrollListLayout,
	})

	local TagsSpace = New("Frame", {
		Name = "Space",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
	})

	local ContainerListLayout = New("UIListLayout", {
		Padding = UDim.new(0, Element.UIPadding),
		FillDirection = "Vertical",
		VerticalAlignment = "Center",
		HorizontalAlignment = Element.Justify == "Between" and "Left" or "Center",
	})
	local TitleRowListLayout = New("UIListLayout", {
		Padding = UDim.new(0, Element.UIPadding),
		FillDirection = "Horizontal",
		VerticalAlignment = Config.Window.NewElements and (Element.Justify == "Between" and "Top" or "Center")
			or "Center",
		HorizontalAlignment = Element.Justify ~= "Between" and Element.Justify or "Center",
	})
	local TitleInnerPadding = New("UIPadding", {
		PaddingTop = UDim.new(0, math.max(0, initElementInnerY + AddPaddingY)),
		PaddingLeft = UDim.new(0, math.max(0, (Config.Window.NewElements and Element.UIPadding / 2 or 0) + AddPaddingX)),
		PaddingRight = UDim.new(0, math.max(0, (Config.Window.NewElements and Element.UIPadding / 2 or 0) + AddPaddingX)),
		PaddingBottom = UDim.new(0, math.max(0, initElementInnerY + AddPaddingY)),
	})
	local TitleTextHolder = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
		Size = UDim2.new(
			Element.Justify == "Between" and 1 or 0,
			Element.Justify == "Between" and (ImageFrame and -IconOffset - Element.UIPadding or -IconOffset)
				or 0,
			1,
			0
		),
		Name = "TitleFrame",
	}, {
		TitleInnerPadding,
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Vertical",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Left",
		}),
		TagsScroll,
		TagsSpace,
		Title,
		Desc,
	})

	Element.UIElements.Container = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
	}, {
		ContainerListLayout,
		ThumbnailFrame,
		New("Frame", {
			Size = UDim2.new(
				Element.Justify == "Between" and 1 or 0,
				Element.Justify == "Between" and -Config.TextOffset or 0,
				0,
				0
			),
			AutomaticSize = Element.Justify == "Between" and "Y" or "XY",
			BackgroundTransparency = 1,
			Name = "TitleFrame",
		}, {
			TitleRowListLayout,
			ImageFrame,
			TitleTextHolder,
		}),
	})

	for _, TagConfig in next, Config.Tags or {} do
		if not TagsScroll.Visible then
			TagsScroll.Visible = true
			TagsSpace.Visible = true
		end
		TagModule:New(TagConfig, TagsScroll)
	end

	Creator.AddSignal(
		TagsScroll.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
		function()
			TagsScroll.Size = UDim2.new(1, 0, 0, TagsScroll.UIListLayout.AbsoluteContentSize.Y / getLiveScale())
		end
	)

	local LockedIcon = Creator.Image("lock", "lock", 0, Config.Window.Folder, "Lock", true, false, "Text")
	LockedIcon.Size = UDim2.new(0, 18, 0, 18)
	if LockedIcon:FindFirstChild("ImageLabel") then
		LockedIcon.ImageLabel.ImageTransparency = 0.35
	end

	local LockedTitle = New("TextLabel", {
		Text = "Locked",
		TextSize = 15,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextTransparency = 0.1,
	})

	local ElementFullFrame = New("Frame", {
		Size = UDim2.new(1, Element.UIPadding * 2, 1, Element.UIPadding * 2),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ZIndex = 9999999,
	})

	local Locked, LockedTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 0.2,
		ThemeTag = {
			ImageColor3 = "WindowBackground",
		},
		Visible = false,
		Active = false,
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
		LockedIcon,
		LockedTitle,
	}, nil, true)

	local HighlightOutline, HighlightOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local Highlight, HighlightTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local HoverOutline, HoverOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Visible = true,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
		New("UIGradient", {
			Name = "HoverGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.75, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	}, nil, true)

	local Hover, HoverTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		Active = false,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ElementFullFrame,
	}, {
		New("UIGradient", {
			Name = "HoverGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.5),
				NumberSequenceKeypoint.new(0.75, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
		New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 8),
		}),
	}, nil, true)

	local CardOutline, CardOutlineTable = NewRoundFrame(Element.UICorner, "SquircleOutline", {
		Size = UDim2.new(1, Element.UIPadding * 2, 1, Element.UIPadding * 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageTransparency = 0.15,
		Active = false,
		ZIndex = 2,
	}, nil, nil, true)

	local MainSizeConstraint = New("UISizeConstraint", {
		MinSize = Vector2.new(0, initMinRowHeight),
	})
	local MainPadding = New("UIPadding", {
		PaddingTop = UDim.new(0, Element.UIPadding),
		PaddingLeft = UDim.new(0, Element.UIPadding),
		PaddingRight = UDim.new(0, Element.UIPadding),
		PaddingBottom = UDim.new(0, Element.UIPadding),
	})
	local Main, MainTable = NewRoundFrame(Element.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		ImageTransparency = Element.Color and 0.05 or (not Config.Window.NewElements and 0.93 or nil),
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = not Element.Color and (Config.Window.NewElements and "ElementBackground" or "Text") or nil,
			ImageTransparency = not Element.Color
					and (Config.Window.NewElements and "ElementBackgroundTransparency" or nil)
				or nil,
		},
		ImageColor3 = Element.Color and (typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and Color3.fromHex(
			Creator.Colors[Element.Color]
		) or typeof(Element.Color) == "Color3" and Element.Color) or nil,
	}, {
		MainSizeConstraint,
		CardOutline,
		Element.UIElements.Container,
		ElementFullFrame,
		MainPadding,
	}, true, true)

	Element.UIElements.Main = Main
	Element.UIElements.Locked = Locked

	local densityDestroyed = false
	local function applyDensity(preset)
		if densityDestroyed or not preset then
			return
		end
		local ePad = preset.ElementPadding or Element.UIPadding
		local eInnerY = preset.ElementInnerY
		if eInnerY == nil then
			eInnerY = Config.Window.NewElements and (ePad / 2) or 0
		end
		local wPad = preset.UIPadding or Config.Window.UIPadding
		local minH = (Config.Window.IsPC == false)
			and (preset.MinRowHeightTouch or 44)
			or (preset.MinRowHeightPC or 42)

		Element.UIPadding = ePad
		TagsScrollListLayout.Padding = UDim.new(0, wPad / 2)
		ContainerListLayout.Padding = UDim.new(0, ePad)
		TitleRowListLayout.Padding = UDim.new(0, ePad)
		local innerX = Config.Window.NewElements and (ePad / 2) or 0
		TitleInnerPadding.PaddingTop = UDim.new(0, math.max(0, eInnerY + AddPaddingY))
		TitleInnerPadding.PaddingBottom = UDim.new(0, math.max(0, eInnerY + AddPaddingY))
		TitleInnerPadding.PaddingLeft = UDim.new(0, math.max(0, innerX + AddPaddingX))
		TitleInnerPadding.PaddingRight = UDim.new(0, math.max(0, innerX + AddPaddingX))
		MainSizeConstraint.MinSize = Vector2.new(0, minH)
		MainPadding.PaddingTop = UDim.new(0, ePad)
		MainPadding.PaddingLeft = UDim.new(0, ePad)
		MainPadding.PaddingRight = UDim.new(0, ePad)
		MainPadding.PaddingBottom = UDim.new(0, ePad)
		ElementFullFrame.Size = UDim2.new(1, ePad * 2, 1, ePad * 2)
		CardOutline.Size = UDim2.new(1, ePad * 2, 1, ePad * 2)
		if TitleTextHolder and Element.Justify == "Between" then
			TitleTextHolder.Size = UDim2.new(
				1,
				ImageFrame and (-ImageSize - ePad) or 0,
				1,
				0
			)
		end
	end

	local function cleanupDensityListener()
		if densityDestroyed then
			return
		end
		densityDestroyed = true
		if Config.Window and type(Config.Window._densityListeners) == "table" then
			Config.Window._densityListeners[applyDensity] = nil
		end
	end

	if Config.Window and type(Config.Window._densityListeners) == "table" then
		Config.Window._densityListeners[applyDensity] = applyDensity
	end
	local densityDestroyConn = Creator.AddSignal(Main.Destroying, cleanupDensityListener)

	local hoverMoveConn = nil
	local function disconnectHoverMove()
		if hoverMoveConn then
			pcall(function()
				hoverMoveConn:Disconnect()
			end)
			hoverMoveConn = nil
		end
	end

	if Element.Hover then
		Creator.AddSignal(Main.MouseEnter, function()
			if CanHover then
				Tween(Hover, 0.12, { ImageTransparency = 0.92 }):Play()
				Tween(HoverOutline, 0.12, { ImageTransparency = 0.82 }):Play()
				disconnectHoverMove()
				hoverMoveConn = Main.MouseMoved:Connect(function(x, y)
					if Main.AbsoluteSize.X > 0 then
						local offsetX = ((x - Main.AbsolutePosition.X) / Main.AbsoluteSize.X) - 0.5
						Hover.HoverGradient.Offset = Vector2.new(offsetX, 0)
						HoverOutline.HoverGradient.Offset = Vector2.new(offsetX, 0)
					end
				end)
			end
		end)
		local function endHover()
			disconnectHoverMove()
			if CanHover then
				Tween(Hover, 0.12, { ImageTransparency = 1 }):Play()
				Tween(HoverOutline, 0.12, { ImageTransparency = 1 }):Play()
			end
		end
		Creator.AddSignal(Main.MouseLeave, endHover)
		Creator.AddSignal(Main.InputEnded, function(input)
			if input and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				endHover()
			end
		end)
		Creator.AddSignal(Main.Destroying, disconnectHoverMove)
	end

	function Element:SetTitle(text)
		Element.Title = text
		Title.Text = text or ""
		Title.Visible = text ~= nil and text ~= ""
	end

	function Element:SetDesc(text)
		Element.Desc = text
		Desc.Text = text or ""
		Desc.Visible = text ~= nil and text ~= ""
	end

	function Element:Colorize(obj, prop)
		if Element.Color then
			if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] then
				obj[prop] = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
			elseif typeof(Element.Color) == "Color3" then
				obj[prop] = GetTextColorForHSB(Element.Color)
			end
		end
	end

	if Config.ElementTable then
		Creator.AddSignal(Title:GetPropertyChangedSignal("Text"), function()
			if Element.Title ~= Title.Text then
				Element:SetTitle(Title.Text)
				Config.ElementTable.Title = Title.Text
			end
		end)
		Creator.AddSignal(Desc:GetPropertyChangedSignal("Text"), function()
			if Element.Desc ~= Desc.Text then
				Element:SetDesc(Desc.Text)
				Config.ElementTable.Desc = Desc.Text
			end
		end)
	end

	function Element:SetThumbnail(newThumbnail, newSize)
		Element.Thumbnail = newThumbnail
		if newSize then
			Element.ThumbnailSize = newSize
			ThumbnailSize = newSize
		end
		if ThumbnailFrame then
			ThumbnailFrame:Destroy()
			ThumbnailFrame = nil
		end
		if newThumbnail then
			ThumbnailFrame = Creator.Image(
				newThumbnail,
				Element.Title or "Thumbnail",
				math.max(0, Element.UICorner - 3),
				Config.Window.Folder,
				"Thumbnail",
				false,
				Element.IconThemed
			)
			if ThumbnailFrame then
				ThumbnailFrame.Size = UDim2.new(1, 0, 0, ThumbnailSize)
				ThumbnailFrame.Parent = Element.UIElements.Container
				ThumbnailFrame.LayoutOrder = -1
			end
		end
	end

	function Element:SetImage(newImage, newSize)
		Element.Image = newImage
		if newSize then
			Element.ImageSize = newSize
			ImageSize = newSize
		end
		local OldImageParent = ImageFrame and ImageFrame.Parent or Element.UIElements.Container.TitleFrame
		if ImageFrame then
			ImageFrame:Destroy()
			ImageFrame = nil
		end
		if newImage then
			ImageFrame = Creator.Image(
				newImage,
				newImage,
				math.max(0, Element.UICorner - 3),
				Config.Window.Folder,
				"Image",
				not Element.Color and true or false
			)
			if ImageFrame then
				if typeof(Element.Color) == "string" and Creator.Colors[Element.Color] and not string.find(Element.Image, "rbxthumb") then
					ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Color3.fromHex(Creator.Colors[Element.Color]))
				elseif typeof(Element.Color) == "Color3" and not string.find(Element.Image, "rbxthumb") then
					ImageFrame.ImageLabel.ImageColor3 = GetTextColorForHSB(Element.Color)
				end
				ImageFrame.Visible = true
				ImageFrame.Parent = OldImageParent
				ImageFrame.LayoutOrder = -99
				ImageFrame.Size = UDim2.new(0, ImageSize, 0, ImageSize)
				IconOffset = ImageSize + Element.UIPadding
			end
		else
			IconOffset = 0
		end
		Element.UIElements.Container.TitleFrame.TitleFrame.Size = UDim2.new(1, -IconOffset, 1, 0)
	end

	function Element:Destroy()
		cleanupDensityListener()
		if densityDestroyConn then
			if Creator.RemoveSignal then
				Creator.RemoveSignal(densityDestroyConn)
			else
				pcall(function()
					densityDestroyConn:Disconnect()
				end)
			end
			densityDestroyConn = nil
		end
		disconnectHoverMove()
		Main:Destroy()
	end

	function Element:Lock(newtitle)
		CanHover = false
		disconnectHoverMove()
		Locked.Active = true
		Locked.Visible = true
		LockedTitle.Text = newtitle or "Locked"
	end

	function Element:Unlock()
		CanHover = true
		Locked.Active = false
		Locked.Visible = false
	end

	function Element:Highlight()
		local OutlineGradient = New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.1, 0.9),
				NumberSequenceKeypoint.new(0.5, 0.3),
				NumberSequenceKeypoint.new(0.9, 0.9),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
			Offset = Vector2.new(-1, 0),
			Parent = HighlightOutline,
		})

		local HighlightGradient = New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.15, 0.8),
				NumberSequenceKeypoint.new(0.5, 0.15),
				NumberSequenceKeypoint.new(0.85, 0.8),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
			Offset = Vector2.new(-1, 0),
			Parent = Highlight,
		})

		HighlightOutline.ImageTransparency = 0.65
		Highlight.ImageTransparency = 0.9

		Tween(OutlineGradient, 0.65, { Offset = Vector2.new(1, 0) }):Play()
		Tween(HighlightGradient, 0.65, { Offset = Vector2.new(1, 0) }):Play()

		task.delay(0.7, function()
			if HighlightOutline then
				HighlightOutline.ImageTransparency = 1
			end
			if Highlight then
				Highlight.ImageTransparency = 1
			end
			if OutlineGradient then
				OutlineGradient:Destroy()
			end
			if HighlightGradient then
				HighlightGradient:Destroy()
			end
		end)
	end

	function Element.UpdateShape(Tab)
		if Config.Window.NewElements then
			local newShape = Creator:GetElementPosition(
				Tab.Elements,
				Element.Index,
				Config.ParentConfig.ParentTable.__type == "HStack" or Config.ParentConfig.ParentTable.__type == "Group"
			)

			if newShape and Main then
				local outlineShape = getOutlineShape(newShape)
				if MainTable and MainTable.SetType then
					MainTable:SetType(newShape)
				end
				if LockedTable and LockedTable.SetType then
					LockedTable:SetType(newShape)
				end
				if HighlightTable and HighlightTable.SetType then
					HighlightTable:SetType(newShape)
				end
				if HoverTable and HoverTable.SetType then
					HoverTable:SetType(newShape)
				end
				if CardOutlineTable and CardOutlineTable.SetType then
					CardOutlineTable:SetType(outlineShape)
				end
				if HighlightOutlineTable and HighlightOutlineTable.SetType then
					HighlightOutlineTable:SetType(outlineShape)
				end
				if HoverOutlineTable and HoverOutlineTable.SetType then
					HoverOutlineTable:SetType(outlineShape)
				end
			end
		end
	end

	return Element
end
end

__arkxi_mods.defs["src/elements/Paragraph.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New

function Element:New(ElementConfig)
	ElementConfig.Hover = false
	ElementConfig.TextOffset = 0
	ElementConfig.ParentConfig = ElementConfig
	ElementConfig.IsButtons = ElementConfig.Buttons and #ElementConfig.Buttons > 0 and true or false

	local ParagraphModule = {
		__type = "Paragraph",
		Title = ElementConfig.Title or "Paragraph",
		Desc = ElementConfig.Desc or nil,
		Locked = ElementConfig.Locked or false,
	}
	local Paragraph = __arkxi_mods.load("src/components/window/Element.lua")(ElementConfig)

	ParagraphModule.ParagraphFrame = Paragraph
	if ElementConfig.Buttons and #ElementConfig.Buttons > 0 then
		local ButtonsContainer = New("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Parent = Paragraph.UIElements.Container,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = "Vertical",
			}),
		})

		for _, Button in next, ElementConfig.Buttons do
			local ButtonFrame = CreateButton(
				Button.Title,
				Button.Icon,
				Button.Callback,
				Button.Variant or "Primary",
				ButtonsContainer,
				nil,
				nil,
				ElementConfig.Window.NewElements and 999 or 10
			)
			ButtonFrame.Size = UDim2.new(1, 0, 0, 44)
		end
	end

	return ParagraphModule.__type, ParagraphModule
end

return Element
end

__arkxi_mods.defs["src/elements/Button.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

function Element:New(Config)
	local Button = {
		__type = "Button",
		Title = Config.Title or "Button",
		Desc = Config.Desc or nil,
		Icon = Config.Icon or "cursor-linear",
		IconThemed = Config.IconThemed or false,
		IconColor = Config.IconColor or nil,
		Color = Config.Color,
		Justify = Config.Justify or "Between",
		IconAlign = Config.IconAlign or "Right",
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Callback = Config.Callback or function() end,
		UIElements = {},
	}

	local CanCallback = true

	Button.ButtonFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Button.Title,
		Desc = Button.Desc,
		Parent = Config.Parent,
		Window = Config.Window,
		Color = Button.Color,
		Justify = Button.Justify,
		TextOffset = 28,
		Hover = true,
		Scalable = true,
		Tab = Config.Tab,
		Index = Config.Index,
		ElementTable = Button,
		ParentConfig = Config,
		Size = Config.Size,
		Tags = Config.Tags,
	})

	if Button.ButtonFrame.UIElements and Button.ButtonFrame.UIElements.Main then
		New("UISizeConstraint", {
			MinSize = Vector2.new(0, 44),
			Parent = Button.ButtonFrame.UIElements.Main,
		})
	end

	Button.UIElements.ButtonIcon = Creator.Image(
		Button.Icon,
		Button.Icon,
		0,
		Config.Window.Folder,
		"Button",
		not (Button.Color or Button.IconColor) and true or nil,
		Button.IconThemed
	)

	if Button.UIElements.ButtonIcon then
		if Button.IconColor and Button.UIElements.ButtonIcon:FindFirstChild("ImageLabel") then
			Button.UIElements.ButtonIcon.ImageLabel.ImageColor3 = Button.IconColor
		end

		Button.UIElements.ButtonIcon.Size = UDim2.new(0, 20, 0, 20)
		local isBetween = Button.Justify == "Between"
		local isLeft = Button.IconAlign == "Left"

		if isBetween then
			Button.UIElements.ButtonIcon.Parent = Button.ButtonFrame.UIElements.Main
			if isLeft then
				Button.UIElements.ButtonIcon.AnchorPoint = Vector2.new(0, 0.5)
				Button.UIElements.ButtonIcon.Position = UDim2.new(0, 0, 0.5, 0)
				local container = Button.ButtonFrame.UIElements.Container
				if container then
					container.Position = UDim2.new(container.Position.X.Scale, container.Position.X.Offset + 28, container.Position.Y.Scale, container.Position.Y.Offset)
				end
			else
				Button.UIElements.ButtonIcon.AnchorPoint = Vector2.new(1, 0.5)
				Button.UIElements.ButtonIcon.Position = UDim2.new(1, 0, 0.5, 0)
			end
		else
			Button.UIElements.ButtonIcon.Parent = Button.ButtonFrame.UIElements.Container.TitleFrame
			Button.UIElements.ButtonIcon.LayoutOrder = isLeft and -99999 or 99999
			Button.UIElements.ButtonIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		end

		if Button.UIElements.ButtonIcon:FindFirstChild("ImageLabel") then
			Button.ButtonFrame:Colorize(Button.UIElements.ButtonIcon.ImageLabel, "ImageColor3")
		end
	end

	function Button:Lock()
		Button.Locked = true
		CanCallback = false
		return Button.ButtonFrame:Lock(Button.LockedTitle)
	end
	function Button:Unlock()
		Button.Locked = false
		CanCallback = true
		return Button.ButtonFrame:Unlock()
	end

	if Button.Locked then
		Button:Lock()
	end

	Creator.AddSignal(Button.ButtonFrame.UIElements.Main.MouseButton1Click, function()
		if CanCallback then
			task.spawn(function()
				Creator.SafeCallback(Button.Callback)
			end)
		end
	end)

	return Button.__type, Button
end

return Element
end

__arkxi_mods.defs["src/components/ui/Toggle.lua"] = function()
local Toggle = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = cloneref or clonereference or function(i)
	return i
end
local UserInputService = cloneref(game:GetService("UserInputService"))

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Toggle.New(Value, Icon, IconSize, Parent, Callback, NewElement, Config)
	local ToggleObj = {}
	local Window = Config and Config.Window
	local ArkxiUI = Config and Config.ArkxiUI
	local ReducedMotion = function()
		return (ArkxiUI and ArkxiUI.ReducedMotion) or false
	end

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (ArkxiUI and ArkxiUI.UIScale)
			or (Config and Config.UIScale)
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local TrackWidth = NewElement and 50 or 44
	local TrackHeight = NewElement and 26 or 24
	local Radius = math.floor(TrackHeight / 2)
	local ThumbPadding = 3
	local ThumbRestSize = TrackHeight - (ThumbPadding * 2)
	local ThumbWidth = NewElement and (ThumbRestSize + 4) or ThumbRestSize
	local CurrentValue = Value == true

	local IconToggleFrame
	local IconData = (Icon and Icon ~= "") and Creator.Icon(Icon) or nil
	if IconData then
		local sz = math.clamp(tonumber(IconSize) and math.min(IconSize, ThumbRestSize - 6) or (ThumbRestSize - 6), 10, 14)
		IconToggleFrame = New("ImageLabel", {
			Size = UDim2.new(0, sz, 0, sz),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Image = IconData[1],
			ImageRectOffset = (IconData[2] and IconData[2].ImageRectPosition) or Vector2.new(0, 0),
			ImageRectSize = (IconData[2] and IconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageTransparency = CurrentValue and 0 or 1,
			ImageColor3 = Color3.fromHex("#0A0A0B"),
			ZIndex = 3,
		})
	end

	local function GetOnColors()
		local trackOn = GetThemeColor("Toggle", "#F5F5F7")
		local thumbOn = GetThemeColor("OnAccent", "#0A0A0B")
		if Creator.GetPerceivedBrightness and Creator.GetTextColorForHSB then
			thumbOn = Creator.GetTextColorForHSB(trackOn)
		end
		return trackOn, thumbOn
	end

	local function GetOffColors()
		local trackOff = GetThemeColor("ToggleOff", "#2E2E33")
		local thumbOff = Color3.fromHex("#D4D4D8")
		if Creator.GetPerceivedBrightness and Creator.GetPerceivedBrightness(trackOff) > 0.5 then
			thumbOff = Color3.fromHex("#18181B")
		end
		return trackOff, thumbOff
	end

	local ToggleContainer = New("Frame", {
		Size = UDim2.new(0, 2, 0, 26),
		BackgroundTransparency = 1,
		Parent = Parent,
	})

	local initTrackOn, initThumbOn = GetOnColors()
	local initTrackOff, initThumbOff = GetOffColors()

	local TrackLayer = Creator.NewRoundFrame(Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Layer",
		ImageColor3 = CurrentValue and initTrackOn or initTrackOff,
		ImageTransparency = 0,
		ZIndex = 1,
	})

	local TrackStroke = Creator.NewRoundFrame(Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Stroke",
		ImageColor3 = Color3.fromHex("#FFFFFF"),
		ImageTransparency = CurrentValue and 0.78 or 0.88,
		ZIndex = 2,
	}, {
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.7),
			}),
		}),
	})

	local ThumbHighlight = Creator.NewRoundFrame(Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Rim",
		ImageColor3 = Color3.fromHex("#FFFFFF"),
		ImageTransparency = CurrentValue and 0.86 or 0.65,
		ZIndex = 2,
	})

	local ThumbBar = Creator.NewRoundFrame(Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 0,
		ImageColor3 = CurrentValue and initThumbOn or initThumbOff,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Bar",
		ZIndex = 2,
	}, {
		ThumbHighlight,
		IconToggleFrame,
		New("UIScale", {
			Scale = 1,
		}),
	})

	local ThumbHolder = New("Frame", {
		Size = UDim2.new(0, ThumbWidth, 0, ThumbRestSize),
		Position = UDim2.new(0, CurrentValue and (TrackWidth - ThumbWidth - ThumbPadding) or ThumbPadding, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Name = "Frame",
		ZIndex = 3,
	}, {
		ThumbBar,
	})

	local Hitbox = New("TextButton", {
		Size = UDim2.new(1, 16, 0, 44),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Name = "Hitbox",
		Text = "",
		ZIndex = 5,
		AutoButtonColor = false,
	})

	local ToggleFrame = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 1,
		ImageColor3 = initTrackOff,
		Parent = ToggleContainer,
		Size = UDim2.new(0, TrackWidth, 0, TrackHeight),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Name = "ToggleFrame",
	}, {
		TrackLayer,
		TrackStroke,
		ThumbHolder,
		Hitbox,
	})

	local dragConnection
	local endConnection
	local themeConnection
	local isThisDragging = false
	local activeOwnerToken = nil
	local destroyed = false

	local function CleanupDrag(resetWindowFlag)
		if dragConnection then
			dragConnection:Disconnect()
			dragConnection = nil
		end
		if endConnection then
			endConnection:Disconnect()
			endConnection = nil
		end
		if isThisDragging then
			isThisDragging = false
			if resetWindowFlag ~= false and Window then
				Window.IsToggleDragging = false
			end
			if resetWindowFlag ~= false and ArkxiUI then
				if type(ArkxiUI.ReleaseInput) == "function" then
					if activeOwnerToken then
						ArkxiUI:ReleaseInput(activeOwnerToken)
					end
				elseif not activeOwnerToken or ArkxiUI.CurrentInput == activeOwnerToken then
					ArkxiUI.CurrentInput = nil
				end
			end
			if resetWindowFlag ~= false then
				activeOwnerToken = nil
			end
		end
	end

	local ApplyVisualState

	function ToggleObj:ForceCancelDrag()
		if not isThisDragging and not dragConnection and not endConnection then
			return
		end
		CleanupDrag(true)
		if not destroyed then
			if not ReducedMotion() then
				Tween(ThumbBar.UIScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				ThumbBar.UIScale.Scale = 1
			end
			ApplyVisualState(CurrentValue, false)
		end
	end

	ApplyVisualState = function(toggled, instant)
		local trackOn, thumbOn = GetOnColors()
		local trackOff, thumbOff = GetOffColors()
		local targetX = toggled and (TrackWidth - ThumbWidth - ThumbPadding) or ThumbPadding
		local targetTrack = toggled and trackOn or trackOff
		local targetThumb = toggled and thumbOn or thumbOff
		local targetStrokeTrans = toggled and 0.78 or 0.88
		local targetRimTrans = toggled and 0.86 or 0.65
		local targetIconTrans = toggled and 0 or 1
		local iconColor = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(targetThumb) or targetTrack

		if instant or ReducedMotion() then
			ThumbHolder.Position = UDim2.new(0, targetX, 0.5, 0)
			ThumbHolder.Size = UDim2.new(0, ThumbWidth, 0, ThumbRestSize)
			TrackLayer.ImageColor3 = targetTrack
			TrackStroke.ImageTransparency = targetStrokeTrans
			ThumbBar.ImageColor3 = targetThumb
			ThumbHighlight.ImageTransparency = targetRimTrans
			if IconToggleFrame then
				IconToggleFrame.ImageTransparency = targetIconTrans
				IconToggleFrame.ImageColor3 = iconColor
			end
		else
			-- Elastic Apple Fluid spring stretch-squish + overshoot settle
			local stretchW = math.min(ThumbWidth + 7, TrackWidth - (ThumbPadding * 2))
			local midX = ThumbPadding + math.floor((TrackWidth - (ThumbPadding * 2) - stretchW) * (toggled and 0.65 or 0.35))
			Motion.Spring(ThumbHolder, "Size", UDim2.new(0, stretchW, 0, ThumbRestSize), {
				response = 0.14,
				damping = 0.8,
				onComplete = function()
					if not destroyed then
						Motion.Spring(ThumbHolder, "Size", UDim2.new(0, ThumbWidth, 0, ThumbRestSize), "Bounce")
					end
				end,
			})
			ThumbHolder.Position = UDim2.new(0, ThumbHolder.Position.X.Offset, 0.5, 0)
			local _ = midX
			Motion.Spring(ThumbHolder, "Position", UDim2.new(0, targetX, 0.5, 0), "Bounce")
			Motion.Spring(TrackLayer, "ImageColor3", targetTrack, "Snappy")
			Motion.Spring(TrackStroke, "ImageTransparency", targetStrokeTrans, "Snappy")
			Motion.Spring(ThumbBar, "ImageColor3", targetThumb, "Snappy")
			Motion.Spring(ThumbHighlight, "ImageTransparency", targetRimTrans, "Snappy")
			if IconToggleFrame then
				IconToggleFrame.ImageColor3 = iconColor
				Motion.Spring(IconToggleFrame, "ImageTransparency", targetIconTrans, "Snappy")
			end
			if toggled then
				local pulse = Creator.NewRoundFrame(Radius, "SquircleOutline", {
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ImageColor3 = targetTrack,
					ImageTransparency = 0.45,
					ZIndex = 0,
					Parent = ToggleFrame,
				})
				local tw = Tween(pulse, 0.34, {
					Size = UDim2.new(1, 14, 1, 12),
					ImageTransparency = 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tw.Completed:Connect(function()
					pcall(function() pulse:Destroy() end)
				end)
				tw:Play()
			end
		end
	end

	local function BlendColor(c1, c2, alpha)
		return Color3.new(
			c1.R + (c2.R - c1.R) * alpha,
			c1.G + (c2.G - c1.G) * alpha,
			c1.B + (c2.B - c1.B) * alpha
		)
	end

	function ToggleObj:Set(Toggled, isCallback, isAnim)
		if destroyed then
			return
		end
		local nextVal = Toggled == true
		CurrentValue = nextVal
		ApplyVisualState(nextVal, isAnim == true)

		isCallback = isCallback ~= false
		if Callback and isCallback then
			task.spawn(function()
				if not destroyed then
					Creator.SafeCallback(Callback, nextVal)
				end
			end)
		end
	end

	function ToggleObj:Animate(input, OwnerToggle, ownerToken)
		if destroyed or (Window and Window.IsToggleDragging) then
			return
		end
		if Window then
			Window.IsToggleDragging = true
		end
		activeOwnerToken = ownerToken
		isThisDragging = true

		local activeInput = input
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		local startMouseX = input.Position.X
		local startMouseY = input.Position.Y
		local startFrameX = ThumbHolder.Position.X.Offset
		local hasDragged = false
		local isScrolling = false
		local maxOffset = TrackWidth - ThumbWidth - ThumbPadding
		local travel = math.max(maxOffset - ThumbPadding, 1)
		local trackOn, thumbOn = GetOnColors()
		local trackOff, thumbOff = GetOffColors()
		local stretchWidth = math.min(ThumbWidth + 4, TrackWidth - (ThumbPadding * 2))

		if not ReducedMotion() then
			Tween(ThumbBar.UIScale, 0.16, { Scale = 1.08 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ThumbHolder, 0.14, { Size = UDim2.new(0, stretchWidth, 0, ThumbRestSize) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end

		CleanupDrag(false)
		activeOwnerToken = ownerToken
		isThisDragging = true

		dragConnection = UserInputService.InputChanged:Connect(function(inputChanged)
			if destroyed or not isThisDragging then
				return
			end
			if isTouch then
				if inputChanged.UserInputType ~= Enum.UserInputType.Touch or inputChanged ~= activeInput then
					return
				end
			else
				if inputChanged.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
			end
			if isScrolling then
				return
			end

			local scale = GetUIScale()
			local deltaX = math.abs(inputChanged.Position.X - startMouseX) / scale
			local deltaY = math.abs(inputChanged.Position.Y - startMouseY) / scale

			if not hasDragged and deltaY > 20 and deltaY > deltaX * 1.4 then
				isScrolling = true
				return
			end
			if not hasDragged and deltaX > 6 then
				hasDragged = true
			end

			local mouseDelta = (inputChanged.Position.X - startMouseX) / scale
			local newX = math.clamp(startFrameX + mouseDelta, ThumbPadding, maxOffset)
			local pct = math.clamp((newX - ThumbPadding) / travel, 0, 1)

			TrackLayer.ImageColor3 = BlendColor(trackOff, trackOn, pct)
			ThumbBar.ImageColor3 = BlendColor(thumbOff, thumbOn, pct)
			ThumbHolder.Position = UDim2.new(0, newX, 0.5, 0)
		end)

		endConnection = UserInputService.InputEnded:Connect(function(inputEnded)
			if destroyed or not isThisDragging then
				return
			end
			if isTouch then
				if inputEnded.UserInputType ~= Enum.UserInputType.Touch or inputEnded ~= activeInput then
					return
				end
			else
				if inputEnded.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end
			end

			CleanupDrag(true)

			if not ReducedMotion() then
				Tween(ThumbBar.UIScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				ThumbBar.UIScale.Scale = 1
			end

			if isScrolling and not hasDragged then
				ApplyVisualState(OwnerToggle.Value == true, false)
				return
			end

			if not hasDragged then
				OwnerToggle:Set(not OwnerToggle.Value, true, false)
			else
				local currentX = ThumbHolder.Position.X.Offset
				local barCenter = currentX + (ThumbWidth / 2)
				local newValue = barCenter > (TrackWidth / 2)
				OwnerToggle:Set(newValue, true, false)
			end
		end)
	end

	themeConnection = Creator:OnThemeChange(function()
		if destroyed or not ToggleContainer.Parent then
			if themeConnection then
				themeConnection:Disconnect()
				themeConnection = nil
			end
			return
		end
		ApplyVisualState(CurrentValue, true)
	end)

	Creator.AddSignal(ToggleContainer.Destroying, function()
		destroyed = true
		CleanupDrag(true)
		if themeConnection then
			themeConnection:Disconnect()
			themeConnection = nil
		end
	end)

	ApplyVisualState(CurrentValue, true)

	return ToggleContainer, ToggleObj
end

return Toggle
end

__arkxi_mods.defs["src/components/ui/Checkbox.lua"] = function()
local Checkbox = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

function Checkbox.New(Value, Icon, IconSize, Parent, Callback, Config)
	local CheckboxObj = {}
	local ArkxiUI = Config and Config.ArkxiUI
	local CurrentValue = Value == true
	local destroyed = false

	local Radius = 8
	local BoxSize = 26

	local IconCheckboxFrame
	local vectorCheckA, vectorCheckB
	local customIconData = (Icon and Icon ~= "" and Icon ~= "sfsymbols:checkmark" and Icon ~= "check")
		and Creator.Icon(Icon) or nil

	if customIconData and customIconData[1] and customIconData[1] ~= "" then
		local iconPx = math.clamp(tonumber(IconSize) and math.min(IconSize, BoxSize - 8) or 16, 12, 18)
		IconCheckboxFrame = Creator.Image(
			Icon,
			Icon,
			0,
			(Config and Config.Window and Config.Window.Folder or "Temp"),
			"Checkbox",
			false,
			false,
			"CheckboxIcon"
		)
		IconCheckboxFrame.Size = UDim2.new(0, iconPx, 0, iconPx)
		IconCheckboxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		IconCheckboxFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		IconCheckboxFrame.ZIndex = 3
	else
		-- Crisp native 2-bar vector checkmark (zero external icon pack dependency)
		vectorCheckA = New("Frame", {
			Size = UDim2.new(0, 6, 0, 2),
			Position = UDim2.new(0.5, -3, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#0A0A0B"),
			BackgroundTransparency = CurrentValue and 0 or 1,
			ZIndex = 3,
		})
		vectorCheckB = New("Frame", {
			Size = UDim2.new(0, 11, 0, 2),
			Position = UDim2.new(0.5, 2, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#0A0A0B"),
			BackgroundTransparency = CurrentValue and 0 or 1,
			ZIndex = 3,
		})
		IconCheckboxFrame = New("Frame", {
			Name = "VectorCheck",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			vectorCheckA,
			vectorCheckB,
		})
	end

	local function GetColors()
		local onFill = GetThemeColor("Checkbox", "#F5F5F7")
		local offFill = GetThemeColor("ToggleOff", "#2E2E33")
		local iconColor = Creator.GetTextColorForHSB and Creator.GetTextColorForHSB(onFill) or Color3.fromHex("#0A0A0B")
		return onFill, offFill, iconColor
	end

	local initOn, initOff, initIcon = GetColors()
	if IconCheckboxFrame:FindFirstChild("ImageLabel") then
		IconCheckboxFrame.ImageLabel.ImageColor3 = initIcon
		IconCheckboxFrame.ImageLabel.ImageTransparency = CurrentValue and 0 or 1
		IconCheckboxFrame.ImageLabel.ZIndex = 3
	elseif vectorCheckA and vectorCheckB then
		vectorCheckA.BackgroundColor3 = initIcon
		vectorCheckB.BackgroundColor3 = initIcon
	end

	local VisualBox = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 0,
		ImageColor3 = initOff,
		Size = UDim2.new(0, BoxSize, 0, BoxSize),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -(BoxSize / 2), 0.5, 0),
		Name = "Box",
		ZIndex = 1,
	}, {
		Creator.NewRoundFrame(Radius, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Layer",
			ImageColor3 = initOn,
			ImageTransparency = CurrentValue and 0 or 1,
			ZIndex = 2,
		}),
		Creator.NewRoundFrame(Radius, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Stroke",
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageColor3 = GetThemeColor("Outline", "#36363D"),
			ImageTransparency = CurrentValue and 0.85 or 0.08,
			ZIndex = 3,
		}),
		IconCheckboxFrame,
	})

	local CheckboxHitbox = New("TextButton", {
		Size = UDim2.new(0, 44, 0, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = Parent,
		Name = "CheckboxHitbox",
		ZIndex = 4,
	}, {
		VisualBox,
	})

	local function ApplyState(toggled, instant)
		local onFill, offFill, iconColor = GetColors()
		VisualBox.ImageColor3 = offFill
		VisualBox.Layer.ImageColor3 = onFill
		local targetIconTrans = toggled and 0 or 1
		local iconImg = IconCheckboxFrame:FindFirstChild("ImageLabel")
		if iconImg then
			iconImg.ImageColor3 = iconColor
		elseif vectorCheckA and vectorCheckB then
			vectorCheckA.BackgroundColor3 = iconColor
			vectorCheckB.BackgroundColor3 = iconColor
		end
		local noAnim = instant or (ArkxiUI and ArkxiUI.ReducedMotion)
		if noAnim then
			VisualBox.Layer.ImageTransparency = targetIconTrans
			VisualBox.Stroke.ImageTransparency = toggled and 0.85 or 0.08
			if iconImg then
				iconImg.ImageTransparency = targetIconTrans
			elseif vectorCheckA and vectorCheckB then
				vectorCheckA.BackgroundTransparency = targetIconTrans
				vectorCheckB.BackgroundTransparency = targetIconTrans
			end
		else
			Tween(VisualBox.Layer, 0.1, {
				ImageTransparency = targetIconTrans,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(VisualBox.Stroke, 0.1, {
				ImageTransparency = toggled and 0.85 or 0.08,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if iconImg then
				Tween(iconImg, 0.1, {
					ImageTransparency = targetIconTrans,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			elseif vectorCheckA and vectorCheckB then
				Tween(vectorCheckA, 0.1, { BackgroundTransparency = targetIconTrans }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				Tween(vectorCheckB, 0.1, { BackgroundTransparency = targetIconTrans }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
	end

	function CheckboxObj:Set(Toggled, isCallback, isAnim)
		if destroyed then
			return
		end
		local nextVal = Toggled == true
		CurrentValue = nextVal
		ApplyState(nextVal, isAnim == true)

		isCallback = isCallback ~= false
		if Callback and isCallback then
			task.spawn(function()
				if not destroyed then
					Creator.SafeCallback(Callback, nextVal)
				end
			end)
		end
	end

	local themeConn = Creator:OnThemeChange(function()
		if destroyed or not CheckboxHitbox.Parent then
			return
		end
		ApplyState(CurrentValue, true)
	end)

	Creator.AddSignal(CheckboxHitbox.Destroying, function()
		destroyed = true
		if themeConn and themeConn.Disconnect then
			themeConn:Disconnect()
			themeConn = nil
		end
	end)

	return CheckboxHitbox, CheckboxObj
end

return Checkbox
end

__arkxi_mods.defs["src/elements/Toggle.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local CreateToggle = __arkxi_mods.load("src/components/ui/Toggle.lua").New
local CreateCheckbox = __arkxi_mods.load("src/components/ui/Checkbox.lua").New

local Element = {}

function Element:New(Config)
	local Toggle = {
		__type = "Toggle",
		Title = Config.Title or "Toggle",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Value = Config.Value,
		Icon = Config.Icon or nil,
		IconSize = Config.IconSize or 23, -- from 26 to 0
		Type = Config.Type or "Toggle",
		Callback = Config.Callback or function() end,
		UIElements = {},
	}
	Toggle.ToggleFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Toggle.Title,
		Desc = Toggle.Desc,
		-- Image = Config.Image,
		-- ImageSize = Config.ImageSize,
		-- Thumbnail = Config.Thumbnail,
		-- ThumbnailSize = Config.ThumbnailSize,
		Window = Config.Window,
		Parent = Config.Parent,
		TextOffset = (24 + 24 + 4),
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		ElementTable = Toggle,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local CanCallback = true

	if Toggle.Value == nil then
		Toggle.Value = false
	end

	function Toggle:Lock()
		Toggle.Locked = true
		CanCallback = false
		return Toggle.ToggleFrame:Lock(Toggle.LockedTitle)
	end
	function Toggle:Unlock()
		Toggle.Locked = false
		CanCallback = true
		return Toggle.ToggleFrame:Unlock()
	end

	if Toggle.Locked then
		Toggle:Lock()
	end

	local Toggled = Toggle.Value

	local ToggleFrame, ToggleFunc
	if Toggle.Type == "Toggle" then
		ToggleFrame, ToggleFunc = CreateToggle(
			Toggled,
			Toggle.Icon,
			Toggle.IconSize,
			Toggle.ToggleFrame.UIElements.Main,
			Toggle.Callback,
			Config.Window.NewElements,
			Config
		)
	elseif Toggle.Type == "Checkbox" then
		ToggleFrame, ToggleFunc = CreateCheckbox(
			Toggled,
			Toggle.Icon,
			Toggle.IconSize,
			Toggle.ToggleFrame.UIElements.Main,
			Toggle.Callback,
			Config
		)
	else
		error("Unknown Toggle Type: " .. tostring(Toggle.Type))
	end

	ToggleFrame.AnchorPoint = Vector2.new(1, 0.5)
	ToggleFrame.Position = UDim2.new(1, 0, 0.5, 0)

	function Toggle:Set(v, isCallback, isAnim)
		if CanCallback then
			local nextVal = v == true
			Toggled = nextVal
			Toggle.Value = nextVal
			ToggleFunc:Set(nextVal, isCallback, isAnim or false)
		end
	end

	Toggle:Set(Toggled, false, Config.Window.NewElements)

	local CurInput = Config.ArkxiUI.GenerateGUID()

	if Config.Window.NewElements and ToggleFunc.Animate then
		if Toggle.Type == "Toggle" then
			Creator.AddSignal(ToggleFrame.ToggleFrame.Hitbox.InputBegan, function(Input)
				if
					CanCallback
					and not Config.Window.IsToggleDragging
					and (
						Input.UserInputType == Enum.UserInputType.MouseButton1
						or Input.UserInputType == Enum.UserInputType.Touch
					)
				then
					local ui = Config.ArkxiUI
					if type(ui.ClaimInput) == "function" then
						local claimed = ui:ClaimInput(CurInput, Input, function()
							if ToggleFunc.ForceCancelDrag then
								ToggleFunc:ForceCancelDrag()
							end
						end)
						if not claimed then
							return
						end
					else
						if ui.CurrentInput and ui.CurrentInput ~= CurInput then
							return
						end
						ui.CurrentInput = CurInput
					end

					ToggleFunc:Animate(Input, Toggle, CurInput)
				end
			end)
		end
	else
		if Toggle.Type == "Toggle" then
			Creator.AddSignal(ToggleFrame.ToggleFrame.Hitbox.MouseButton1Click, function()
				if CanCallback then
					Toggle:Set(not Toggle.Value, nil, Config.Window.NewElements)
				end
			end)
		elseif Toggle.Type == "Checkbox" then
			Creator.AddSignal(ToggleFrame.MouseButton1Click, function()
				if CanCallback then
					Toggle:Set(not Toggle.Value, nil, Config.Window.NewElements)
				end
			end)
		end
	end

	return Toggle.__type, Toggle
end

return Element
end

__arkxi_mods.defs["src/elements/Slider.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

local function ComputeRatio(val, minVal, maxVal)
	if maxVal == minVal then
		return val >= maxVal and 1 or 0
	end
	return math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
end

function Element:New(Config)
	local Slider = {
		__type = "Slider",
		Title = Config.Title or nil,
		Desc = Config.Desc or nil,
		Locked = Config.Locked or nil,
		LockedTitle = Config.LockedTitle,
		Value = Config.Value or {},
		Icons = Config.Icons or nil,
		IsTooltip = Config.IsTooltip or false,
		IsTextbox = Config.IsTextbox,
		Step = (Config.Step and Config.Step > 0) and Config.Step or 1,
		Callback = Config.Callback or function() end,
		UIElements = {},
		IsFocusing = false,

		Width = Config.Width or 136,
		TextBoxWidth = Config.Window.NewElements and 44 or 36,
		ThumbSize = 14,
		IconSize = 22,
	}

	if typeof(Slider.Icons) == "table" and next(Slider.Icons) == nil then
		Slider.Icons = {
			From = "sfsymbols:sunMinFill",
			To = "sfsymbols:sunMaxFill",
		}
	end
	if Slider.IsTextbox == nil and Slider.Title == nil then
		Slider.IsTextbox = false
	else
		Slider.IsTextbox = Slider.IsTextbox ~= false
	end

	local MinVal = Slider.Value.Min or 0
	local MaxVal = Slider.Value.Max or 100
	if MinVal > MaxVal then
		MinVal, MaxVal = MaxVal, MinVal
	end
	Slider.Value.Min = MinVal
	Slider.Value.Max = MaxVal

	local isDragging = false
	local destroyed = false
	local moveconnection
	local releaseconnection
	local activeInput
	local Value = math.clamp(Slider.Value.Default or MinVal, MinVal, MaxVal)
	local LastValue = Value
	local delta = ComputeRatio(Value, MinVal, MaxVal)
	local CanCallback = true
	local IsFloat = Slider.Step % 1 ~= 0

	local function FormatValue(val)
		if IsFloat then
			return tonumber(string.format("%.2f", val)) or val
		end
		return math.floor(val + 0.5)
	end

	local function CalculateValue(rawValue)
		local minV = Slider.Value.Min or 0
		local maxV = Slider.Value.Max or 100
		local snapped = math.floor(rawValue / Slider.Step + 0.5) * Slider.Step
		return math.clamp(snapped, minV, maxV)
	end

	local IconFrom, IconTo
	local TotalSliderWidth = 28
	if Slider.Icons then
		if Slider.Icons.From then
			IconFrom = Creator.Image(
				Slider.Icons.From,
				Slider.Icons.From,
				0,
				Config.Window.Folder,
				"SliderIconFrom",
				true,
				true,
				"SliderIconFrom"
			)
			IconFrom.Size = UDim2.new(0, Slider.IconSize, 0, Slider.IconSize)
			TotalSliderWidth = TotalSliderWidth + Slider.IconSize - 2
		end
		if Slider.Icons.To then
			IconTo = Creator.Image(
				Slider.Icons.To,
				Slider.Icons.To,
				0,
				Config.Window.Folder,
				"SliderIconTo",
				true,
				true,
				"SliderIconTo"
			)
			IconTo.Size = UDim2.new(0, Slider.IconSize, 0, Slider.IconSize)
			TotalSliderWidth = TotalSliderWidth + Slider.IconSize - 2
		end
	end

	Slider.SliderFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Slider.Title,
		Desc = Slider.Desc,
		Parent = Config.Parent,
		TextOffset = Slider.Width,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Slider,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local TouchHitbox = New("Frame", {
		Size = UDim2.new(1, 16, 0, 44),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		Name = "TouchHitbox",
		ZIndex = 5,
	})

	local ThumbRestW = Config.Window.NewElements and (Slider.ThumbSize * 2) or (Slider.ThumbSize + 2)
	local ThumbRestH = Config.Window.NewElements and (Slider.ThumbSize + 4) or (Slider.ThumbSize + 2)

	Slider.UIElements.SliderIcon = Creator.NewRoundFrame(99, "Squircle", {
		ImageTransparency = 0,
		ImageColor3 = (Creator.GetThemeProperty and Creator.GetThemeProperty("SliderTrack", Creator.Theme)) or Color3.fromHex("#323238"),
		Size = UDim2.new(1, not Slider.IsTextbox and -TotalSliderWidth or (-Slider.TextBoxWidth - 8), 0, 5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Frame",
		ThemeTag = {
			ImageColor3 = "SliderTrack",
		},
		ZIndex = 2,
	}, {
		TouchHitbox,
		Creator.NewRoundFrame(99, "Squircle", {
			Name = "Frame",
			Size = UDim2.new(delta, 0, 1, 0),
			ImageTransparency = 0,
			ThemeTag = {
				ImageColor3 = "Slider",
			},
			ZIndex = 3,
		}, {
			Creator.NewRoundFrame(99, "Squircle", {
				Size = UDim2.new(0, ThumbRestW, 0, ThumbRestH),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ThemeTag = {
					ImageColor3 = "SliderThumb",
				},
				Name = "Thumb",
				ZIndex = 4,
			}, {
				Creator.NewRoundFrame(999, "SquircleOutline", {
					Size = UDim2.new(1, 0, 1, 0),
					ImageColor3 = Color3.new(1, 1, 1),
					Name = "Highlight",
					ImageTransparency = 0.72,
					ZIndex = 5,
				}),
			}),
		}),
	})

	local ValueTextBox = New("TextBox", {
		Size = UDim2.new(0, Slider.TextBoxWidth, 0, 32),
		TextXAlignment = "Right",
		Text = tostring(FormatValue(Value)),
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextTransparency = 0.1,
		TextSize = 13.5,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		BackgroundTransparency = 1,
		LayoutOrder = -1,
		Visible = Slider.IsTextbox,
		ZIndex = 3,
	})

	Slider.UIElements.SliderContainer = New("Frame", {
		Size = UDim2.new(Slider.Title == nil and 1 or 0, Slider.Title == nil and 0 or Slider.Width, 0, 44),
		Position = UDim2.new(1, Slider.IsTextbox and (Config.Window.NewElements and -12 or 0) or 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Parent = Slider.SliderFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, Slider.Title ~= nil and 8 or 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = Slider.Icons
					and (Slider.Icons.From and (Slider.Icons.To and "Center" or "Left") or Slider.Icons.To and "Right")
				or "Center",
		}),
		IconFrom,
		Slider.UIElements.SliderIcon,
		IconTo,
		ValueTextBox,
	})

	local Tooltip
	if Slider.IsTooltip then
		Tooltip = __arkxi_mods.load("src/components/ui/Tooltip.lua").New(
			tostring(FormatValue(Value)),
			Slider.UIElements.SliderIcon.Frame.Thumb,
			true,
			"Secondary",
			"Small",
			false
		)
		Tooltip.Container.AnchorPoint = Vector2.new(0.5, 1)
		Tooltip.Container.Position = UDim2.new(0.5, 0, 0, -8)
	end

	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local CurInput = Config.ArkxiUI.GenerateGUID()

	local function CleanupDrag()
		if moveconnection then
			moveconnection:Disconnect()
			moveconnection = nil
		end
		if releaseconnection then
			releaseconnection:Disconnect()
			releaseconnection = nil
		end
		activeInput = nil
		if isDragging then
			isDragging = false
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = true
			end
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput == CurInput then
				Config.ArkxiUI.CurrentInput = nil
			end
			if not destroyed and Config.Window.NewElements then
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "Size", UDim2.new(0, ThumbRestW, 0, ThumbRestH), "Bounce")
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "ImageTransparency", 0, "Snappy")
			end
			if Tooltip then
				Tooltip:Close(false)
			end
		end
	end

	local function ApplyFromPositionX(posX)
		local track = Slider.UIElements.SliderIcon
		local width = math.max(track.AbsoluteSize.X, 1)
		local minV = Slider.Value.Min or 0
		local maxV = Slider.Value.Max or 100
		local ratio = math.clamp((posX - track.AbsolutePosition.X) / width, 0, 1)
		local nextVal = (maxV == minV) and minV or CalculateValue(minV + ratio * (maxV - minV))
		nextVal = math.clamp(nextVal, minV, maxV)
		local displayRatio = ComputeRatio(nextVal, minV, maxV)

		if nextVal ~= LastValue then
			local formatted = FormatValue(nextVal)
			Tween(track.Frame, 0.05, { Size = UDim2.new(displayRatio, 0, 1, 0) }):Play()
			ValueTextBox.Text = tostring(formatted)
			if Tooltip then
				Tooltip.TitleFrame.Text = tostring(formatted)
			end
			Slider.Value.Default = formatted
			LastValue = nextVal
			Creator.SafeCallback(Slider.Callback, formatted)
		end
	end

	function Slider:Lock()
		Slider.Locked = true
		CanCallback = false
		CleanupDrag()
		return Slider.SliderFrame:Lock(Slider.LockedTitle)
	end
	function Slider:Unlock()
		Slider.Locked = false
		CanCallback = true
		return Slider.SliderFrame:Unlock()
	end

	if Slider.Locked then
		Slider:Lock()
	end

	function Slider:Set(newVal, input)
		if destroyed or not CanCallback or Slider.IsFocusing then
			return
		end
		if input then
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			if isDragging then
				return
			end
			CleanupDrag()
			isDragging = true
			activeInput = input
			local isTouch = input.UserInputType == Enum.UserInputType.Touch
			if ScrollingFrameParent then
				ScrollingFrameParent.ScrollingEnabled = false
			end

			ApplyFromPositionX(input.Position.X)

			if Config.Window.NewElements then
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "Size", UDim2.new(0, ThumbRestW + 8, 0, ThumbRestH + 7), "Pop")
				Motion.Spring(Slider.UIElements.SliderIcon.Frame.Thumb, "ImageTransparency", 0.15, "Snappy")
			end
			if Tooltip then
				Tooltip:Open()
			end

			moveconnection = UserInputService.InputChanged:Connect(function(moveInput)
				if destroyed or not isDragging then
					return
				end
				if isTouch then
					if moveInput.UserInputType ~= Enum.UserInputType.Touch or moveInput ~= activeInput then
						return
					end
				else
					if moveInput.UserInputType ~= Enum.UserInputType.MouseMovement then
						return
					end
				end
				ApplyFromPositionX(moveInput.Position.X)
			end)

			releaseconnection = UserInputService.InputEnded:Connect(function(endInput)
				if isTouch then
					if endInput.UserInputType ~= Enum.UserInputType.Touch or endInput ~= activeInput then
						return
					end
				else
					if endInput.UserInputType ~= Enum.UserInputType.MouseButton1 then
						return
					end
				end
				CleanupDrag()
			end)
		else
			if isDragging then
				return
			end
			local minV = Slider.Value.Min or 0
			local maxV = Slider.Value.Max or 100
			local clamped = math.clamp(tonumber(newVal) or minV, minV, maxV)
			local nextVal = CalculateValue(clamped)
			local displayRatio = ComputeRatio(nextVal, minV, maxV)

			if nextVal ~= LastValue then
				local formatted = FormatValue(nextVal)
				Tween(Slider.UIElements.SliderIcon.Frame, 0.08, { Size = UDim2.new(displayRatio, 0, 1, 0) }):Play()
				ValueTextBox.Text = tostring(formatted)
				if Tooltip then
					Tooltip.TitleFrame.Text = tostring(formatted)
				end
				Slider.Value.Default = formatted
				LastValue = nextVal
				Creator.SafeCallback(Slider.Callback, formatted)
			end
		end
	end

	function Slider:SetMax(newMax)
		Slider.Value.Max = newMax
		if Slider.Value.Min > newMax then
			Slider.Value.Min = newMax
		end
		local currentValue = tonumber(Slider.Value.Default) or LastValue
		if currentValue > newMax then
			Slider:Set(newMax)
		else
			local newDelta = ComputeRatio(currentValue, Slider.Value.Min or 0, newMax)
			Tween(Slider.UIElements.SliderIcon.Frame, 0.1, { Size = UDim2.new(newDelta, 0, 1, 0) }):Play()
		end
	end

	function Slider:SetMin(newMin)
		Slider.Value.Min = newMin
		if Slider.Value.Max < newMin then
			Slider.Value.Max = newMin
		end
		local currentValue = tonumber(Slider.Value.Default) or LastValue
		if currentValue < newMin then
			Slider:Set(newMin)
		else
			local newDelta = ComputeRatio(currentValue, newMin, Slider.Value.Max or 100)
			Tween(Slider.UIElements.SliderIcon.Frame, 0.1, { Size = UDim2.new(newDelta, 0, 1, 0) }):Play()
		end
	end

	Creator.AddSignal(ValueTextBox.FocusLost, function()
		local newValue = tonumber(ValueTextBox.Text)
		if newValue then
			Slider:Set(newValue)
		else
			ValueTextBox.Text = tostring(FormatValue(LastValue))
			if Tooltip then
				Tooltip.TitleFrame.Text = tostring(FormatValue(LastValue))
			end
		end
	end)

	local function OnPress(input)
		if destroyed or Slider.Locked or isDragging then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			if Config.ArkxiUI then
				Config.ArkxiUI.CurrentInput = CurInput
			end
			Slider:Set(Value, input)
		end
	end

	Creator.AddSignal(TouchHitbox.InputBegan, OnPress)
	Creator.AddSignal(Slider.SliderFrame.UIElements.Main.Destroying, function()
		destroyed = true
		CleanupDrag()
	end)

	return Slider.__type, Slider
end

return Element
end

__arkxi_mods.defs["src/elements/ScrollWheel.lua"] = function()
-- ArkxiUI Opt-In Apple UIPickerView Scroll Wheel (Lua 5.1 / Luau)
-- Cylindrical perspective fade + flick momentum + rubber-band overscroll + detent snap.

local cloneref = cloneref or clonereference or function(i)
	return i
end

local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New

local ScrollWheel = {}

function ScrollWheel.RubberBand(offset, limit, c)
	c = c or 0.55
	local sign = offset < 0 and -1 or 1
	local x = math.abs(offset)
	if limit <= 0 then
		return 0
	end
	return sign * ((x * limit * c) / (limit + c * x))
end

function ScrollWheel.New(_, Config)
	Config = Config or {}
	local Values = (type(Config.Values) == "table" and Config.Values) or { "One", "Two", "Three" }
	local RowH = math.max(tonumber(Config.RowHeight) or 28, 24)
	local VisibleRows = math.max(tonumber(Config.VisibleRows) or 3, 1)
	local WheelH = tonumber(Config.Height) or (RowH * VisibleRows)
	local Callback = Config.Callback or function() end

	local SelectedIdx = 1
	if Config.Value ~= nil then
		for i, v in ipairs(Values) do
			if tostring(v) == tostring(Config.Value) then
				SelectedIdx = i
				break
			end
		end
	end

	local Element = {
		__type = "ScrollWheel",
		Title = Config.Title or "Picker",
		Desc = Config.Desc,
		Values = Values,
		Value = Values[SelectedIdx],
		Index = SelectedIdx,
		Callback = Callback,
		UIElements = {},
	}

	local FrameObj = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Element.Title,
		Desc = Element.Desc,
		Parent = Config.Parent,
		TextOffset = 156,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Element,
		ParentConfig = Config,
		Tags = Config.Tags,
	})
	Element.WheelFrame = FrameObj

	local WheelBox = New("Frame", {
		Size = UDim2.new(0, 148, 0, WheelH),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		Active = true,
		ThemeTag = {
			BackgroundColor3 = "Control",
		},
		BackgroundColor3 = Color3.fromHex("#1E1E22"),
		Parent = FrameObj.UIElements.Main,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIStroke", {
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = { Color = "InputOutline" },
			Color = Color3.fromHex("#36363D"),
		}),
		New("Frame", {
			Name = "SelectionLens",
			Size = UDim2.new(1, -10, 0, RowH),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundColor3 = Color3.fromHex("#FFFFFF"),
			BackgroundTransparency = 0.90,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 7) }),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.78,
				Color = Color3.fromHex("#F5F5F7"),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		}),
		New("Frame", {
			Name = "TopFade",
			Size = UDim2.new(1, 0, 0, math.floor(WheelH * 0.34)),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = Color3.fromHex("#1E1E22"),
			ThemeTag = {
				BackgroundColor3 = "Control",
			},
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 9) }),
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),
		New("Frame", {
			Name = "BottomFade",
			Size = UDim2.new(1, 0, 0, math.floor(WheelH * 0.34)),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = Color3.fromHex("#1E1E22"),
			ThemeTag = {
				BackgroundColor3 = "Control",
			},
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 9) }),
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),
		}),
	})
	Element.UIElements.WheelBox = WheelBox

	if FrameObj and FrameObj.UIElements and FrameObj.UIElements.Main then
		local mainCard = FrameObj.UIElements.Main
		local padY = 20
		if mainCard.FindFirstChildOfClass then
			local uiPad = mainCard:FindFirstChildOfClass("UIPadding")
			if uiPad then
				local pt = (uiPad.PaddingTop and uiPad.PaddingTop.Offset) or 0
				local pb = (uiPad.PaddingBottom and uiPad.PaddingBottom.Offset) or 0
				padY = math.max(pt + pb, 18)
			end
		end
		local minCardH = WheelH + padY
		mainCard.Size = UDim2.new(1, 0, 0, minCardH)
		local sizeConstraint = mainCard.FindFirstChildOfClass and mainCard:FindFirstChildOfClass("UISizeConstraint")
		if sizeConstraint then
			local curMinX = (sizeConstraint.MinSize and sizeConstraint.MinSize.X) or 0
			local curMinY = (sizeConstraint.MinSize and sizeConstraint.MinSize.Y) or 0
			sizeConstraint.MinSize = Vector2.new(curMinX, math.max(curMinY, minCardH))
		else
			New("UISizeConstraint", {
				Name = "WheelSizeConstraint",
				MinSize = Vector2.new(0, minCardH),
				Parent = mainCard,
			})
		end
	end

	local Items = {}
	local scrollPos = (SelectedIdx - 1) * RowH
	local velocity = 0
	local dragging = false
	local dragConn, endConn, inertiaConn
	local destroyed = false
	local ArkxiUI = Config.ArkxiUI
	local CurInput = (ArkxiUI and ArkxiUI.GenerateGUID and ArkxiUI.GenerateGUID()) or tostring(WheelBox)
	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local prevScrollingEnabled = nil
	local function detachConn(c)
		if not c then return nil end
		if Creator.RemoveSignal then
			Creator.RemoveSignal(c)
		else
			c:Disconnect()
		end
		return nil
	end
	local function restoreTabScroll()
		if prevScrollingEnabled ~= nil then
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = prevScrollingEnabled
			end
			prevScrollingEnabled = nil
		end
	end

	local function buildItems()
		for _, lbl in ipairs(Items) do
			lbl:Destroy()
		end
		Items = {}
		for i, v in ipairs(Values) do
			local lbl = New("TextLabel", {
				Size = UDim2.new(1, -16, 0, RowH),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Text = tostring(v),
				TextSize = 13.5,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				ThemeTag = { TextColor3 = "Text" },
				TextColor3 = Color3.fromHex("#F5F5F7"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
				Parent = WheelBox,
			})
			Items[i] = lbl
		end
	end

	local function renderWheel()
		local radius = WheelH * 0.46
		local spread = math.max(VisibleRows * 0.5 + 0.35, 1.85)
		for i, lbl in ipairs(Items) do
			local distRows = ((i - 1) * RowH - scrollPos) / RowH
			local norm = math.clamp(distRows / spread, -1, 1)
			local theta = norm * (math.pi * 0.5)
			local yOffset = math.sin(theta) * radius
			local cosT = math.max(math.cos(theta), 0)
			lbl.Visible = math.abs(distRows) < (spread + 0.2)
			lbl.Position = UDim2.new(0.5, 0, 0.5, yOffset)
			lbl.TextSize = math.floor(9.5 + 4.5 * cosT + 0.5)
			lbl.TextTransparency = 1 - (cosT ^ 1.6)
		end
	end

	local function stopInertia()
		if inertiaConn then
			inertiaConn:Disconnect()
			inertiaConn = nil
		end
	end

	local function commitIndex(idx, fire)
		idx = math.clamp(idx, 1, math.max(1, #Values))
		local changed = idx ~= SelectedIdx
		SelectedIdx = idx
		Element.Index = idx
		Element.Value = Values[idx]
		if fire and changed then
			Creator.SafeCallback(Element.Callback, Element.Value, idx)
		end
	end

	local function snapToNearest(fire)
		local targetIdx = math.clamp(math.floor(scrollPos / RowH + 0.5) + 1, 1, math.max(1, #Values))
		local targetPos = (targetIdx - 1) * RowH
		commitIndex(targetIdx, fire)
		if Motion.IsReduced() then
			scrollPos = targetPos
			renderWheel()
			return
		end
		stopInertia()
		local sig = RunService.PreRender or RunService.RenderStepped
		inertiaConn = sig:Connect(function(dt)
			if destroyed then
				stopInertia()
				return
			end
			dt = math.min(dt or 1 / 60, 0.05)
			local diff = targetPos - scrollPos
			local step = diff * math.min(1, dt * 14)
			scrollPos = scrollPos + step
			if math.abs(diff) < 0.4 then
				scrollPos = targetPos
				renderWheel()
				stopInertia()
				return
			end
			renderWheel()
		end)
	end

	local function startMomentum()
		stopInertia()
		if Motion.IsReduced() or math.abs(velocity) < 30 then
			snapToNearest(true)
			return
		end
		local maxScroll = math.max(0, (#Values - 1) * RowH)
		local sig = RunService.PreRender or RunService.RenderStepped
		inertiaConn = sig:Connect(function(dt)
			if destroyed or dragging then
				stopInertia()
				return
			end
			dt = math.min(dt or 1 / 60, 0.05)
			scrollPos = scrollPos + velocity * dt
			velocity = velocity * math.exp(-5.2 * dt)
			if scrollPos < 0 or scrollPos > maxScroll then
				velocity = velocity * 0.65
				if math.abs(velocity) < 60 then
					snapToNearest(true)
					return
				end
			elseif math.abs(velocity) < 28 then
				snapToNearest(true)
				return
			end
			renderWheel()
		end)
	end

	buildItems()
	renderWheel()

	Creator.AddSignal(WheelBox.InputBegan, function(inp)
		if destroyed or dragging then
			return
		end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if ArkxiUI and ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
			return
		end
		if ArkxiUI then
			ArkxiUI.CurrentInput = CurInput
		end
		stopInertia()
		dragging = true
		if ScrollingFrameParent and ScrollingFrameParent.Parent then
			if prevScrollingEnabled == nil then
				prevScrollingEnabled = ScrollingFrameParent.ScrollingEnabled
			end
			ScrollingFrameParent.ScrollingEnabled = false
		end
		local lastY = inp.Position.Y
		local maxScroll = math.max(0, (#Values - 1) * RowH)
		local rawScroll = scrollPos
		local activeInp = inp

		dragConn = detachConn(dragConn)
		endConn = detachConn(endConn)

		dragConn = Creator.AddSignal(UserInputService.InputChanged, function(mv)
			if destroyed or not dragging then return end
			if activeInp.UserInputType == Enum.UserInputType.Touch then
				if mv ~= activeInp then return end
			elseif mv.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local dy = lastY - mv.Position.Y
			lastY = mv.Position.Y
			rawScroll = rawScroll + dy
			velocity = dy * 48
			if rawScroll < 0 then
				scrollPos = ScrollWheel.RubberBand(rawScroll, RowH * 1.4, 0.55)
			elseif rawScroll > maxScroll then
				scrollPos = maxScroll + ScrollWheel.RubberBand(rawScroll - maxScroll, RowH * 1.4, 0.55)
			else
				scrollPos = rawScroll
			end
			renderWheel()
		end)

		endConn = Creator.AddSignal(UserInputService.InputEnded, function(en)
			if destroyed or not dragging then return end
			if activeInp.UserInputType == Enum.UserInputType.Touch then
				if en ~= activeInp then return end
			elseif en.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			dragging = false
			if ArkxiUI and ArkxiUI.CurrentInput == CurInput then
				ArkxiUI.CurrentInput = nil
			end
			restoreTabScroll()
			dragConn = detachConn(dragConn)
			endConn = detachConn(endConn)
			startMomentum()
		end)
	end)

	Creator.AddSignal(WheelBox.InputChanged, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseWheel then
			scrollPos = math.clamp(scrollPos - inp.Position.Z * RowH, 0, math.max(0, (#Values - 1) * RowH))
			snapToNearest(true)
		end
	end)

	function Element:Set(val)
		for i, v in ipairs(Values) do
			if tostring(v) == tostring(val) then
				scrollPos = (i - 1) * RowH
				commitIndex(i, false)
				renderWheel()
				return
			end
		end
	end

	function Element:Refresh(newValues)
		Values = type(newValues) == "table" and newValues or Values
		Element.Values = Values
		SelectedIdx = math.clamp(SelectedIdx, 1, math.max(1, #Values))
		scrollPos = (SelectedIdx - 1) * RowH
		buildItems()
		renderWheel()
	end

	Creator.AddSignal(WheelBox.Destroying, function()
		destroyed = true
		dragging = false
		if ArkxiUI and ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
		restoreTabScroll()
		stopInertia()
		dragConn = detachConn(dragConn)
		endConn = detachConn(endConn)
	end)

	return FrameObj, Element
end

return ScrollWheel
end

__arkxi_mods.defs["src/elements/ProgressBar.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

local function ToFiniteNumber(Value)
	local Number = tonumber(Value)
	if Number == nil or Number ~= Number or math.abs(Number) == math.huge then
		return nil
	end

	return Number
end

local function FormatNumber(Value)
	if Value % 1 == 0 then
		return tostring(Value)
	end

	return tostring(tonumber(string.format("%.2f", Value)))
end

function Element:New(Config)
	local ValueConfig = typeof(Config.Value) == "table" and Config.Value or {}
	local Min = ToFiniteNumber(ValueConfig.Min) or ToFiniteNumber(Config.Min) or 0
	local Max = ToFiniteNumber(ValueConfig.Max) or ToFiniteNumber(Config.Max) or 100

	if Min > Max then
		Min, Max = Max, Min
	end

	local DefaultValue = typeof(Config.Value) == "number" and Config.Value
		or ToFiniteNumber(ValueConfig.Default)
		or ToFiniteNumber(Config.Default)
		or Min
	DefaultValue = ToFiniteNumber(DefaultValue) or Min

	local Indeterminate = Config.Indeterminate == true

	local ShowValue = Config.ShowValue
	if ShowValue == nil then
		ShowValue = not Indeterminate
	end

	local ValueWidth = math.max(ToFiniteNumber(Config.ValueWidth) or 44, 0)

	local ProgressBar = {
		__type = "ProgressBar",
		Title = Config.Title or "Progress",
		Desc = Config.Desc or nil,
		Value = {
			Min = Min,
			Max = Max,
			Default = math.clamp(DefaultValue, Min, Max),
		},
		ShowValue = ShowValue,
		DisplayMode = Config.DisplayMode or "Percent",
		Format = Config.Format,
		Animate = Config.Animate ~= false,
		AnimationDuration = math.max(ToFiniteNumber(Config.AnimationDuration) or 0.15, 0),
		Indeterminate = Indeterminate,
		IndeterminateText = Config.IndeterminateText or "",
		Speed = math.max(ToFiniteNumber(Config.Speed) or 1, 0.01),
		ControlGap = math.max(ToFiniteNumber(Config.ControlGap) or 16, 0),
		UIElements = {},

		Width = math.max(ToFiniteNumber(Config.Width) or 160, 0),
		ValueWidth = ValueWidth,
	}

	local function GetRatio(Value)
		if ProgressBar.Value.Max == ProgressBar.Value.Min then
			return Value >= ProgressBar.Value.Max and 1 or 0
		end

		return math.clamp((Value - ProgressBar.Value.Min) / (ProgressBar.Value.Max - ProgressBar.Value.Min), 0, 1)
	end

	local function GetValueText(Value, Ratio)
		if ProgressBar.Indeterminate then
			return tostring(ProgressBar.IndeterminateText)
		end

		local Percentage = Ratio * 100

		if typeof(ProgressBar.Format) == "function" then
			local Success, Result =
				pcall(ProgressBar.Format, Value, Percentage, ProgressBar.Value.Min, ProgressBar.Value.Max)

			if Success and Result ~= nil then
				return tostring(Result)
			end
		end

		if ProgressBar.DisplayMode == "Value" then
			return FormatNumber(Value)
		elseif ProgressBar.DisplayMode == "Fraction" then
			return FormatNumber(Value) .. "/" .. FormatNumber(ProgressBar.Value.Max)
		end

		return tostring(math.floor(Percentage + 0.5)) .. "%"
	end

	ProgressBar.ProgressBarFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = ProgressBar.Title,
		Desc = ProgressBar.Desc,
		Parent = Config.Parent,
		TextOffset = ProgressBar.Width + ProgressBar.ControlGap,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = ProgressBar,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	ProgressBar.UIElements.Fill = Creator.NewRoundFrame(99, "Squircle", {
		Name = "Fill",
		Size = ProgressBar.Indeterminate and UDim2.new(0.3, 0, 1, 0)
			or UDim2.new(GetRatio(ProgressBar.Value.Default), 0, 1, 0),
		Position = ProgressBar.Indeterminate and UDim2.new(-0.3, 0, 0, 0) or UDim2.new(0, 0, 0, 0),
		ThemeTag = {
			ImageColor3 = "ProgressBar",
		},
	})

	ProgressBar.UIElements.Bar = Creator.NewRoundFrame(99, "Squircle", {
		Name = "Bar",
		Size = UDim2.new(1, ProgressBar.ShowValue and -(ProgressBar.ValueWidth + 8) or 0, 0, 6),
		ClipsDescendants = true,
		ImageColor3 = (Creator.GetThemeProperty and Creator.GetThemeProperty("SliderTrack", Creator.Theme)) or Color3.fromHex("#323238"),
		ImageTransparency = 0,
		ThemeTag = {
			ImageColor3 = "SliderTrack",
		},
	}, {
		ProgressBar.UIElements.Fill,
	})

	ProgressBar.UIElements.Value = New("TextLabel", {
		Name = "Value",
		Size = UDim2.new(0, ProgressBar.ValueWidth, 0, 20),
		BackgroundTransparency = 1,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		Text = GetValueText(ProgressBar.Value.Default, GetRatio(ProgressBar.Value.Default)),
		TextSize = 14,
		TextTransparency = 0.25,
		TextTruncate = "AtEnd",
		TextXAlignment = "Right",
		Visible = ProgressBar.ShowValue,
		ThemeTag = {
			TextColor3 = "ProgressBarText",
		},
	})

	ProgressBar.UIElements.Container = New("Frame", {
		Name = "ProgressBarContainer",
		Size = UDim2.new(0, ProgressBar.Width, 0, 36),
		Position = UDim2.new(1, 0, Config.Window.NewElements and 0 or 0.5, 0),
		AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5),
		BackgroundTransparency = 1,
		Parent = ProgressBar.ProgressBarFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Right",
			VerticalAlignment = "Center",
		}),
		ProgressBar.UIElements.Bar,
		ProgressBar.UIElements.Value,
	})

	if ProgressBar.Indeterminate then
		local IndeterminateTween = Tween(
			ProgressBar.UIElements.Fill,
			1 / ProgressBar.Speed,
			{ Position = UDim2.new(1, 0, 0, 0) },
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.InOut,
			-1
		)
		Creator.AddSignal(ProgressBar.UIElements.Bar.Destroying, function()
			IndeterminateTween:Cancel()
		end)
		IndeterminateTween:Play()
	end

	local function Update(Value, Instant)
		local NumericValue = ToFiniteNumber(Value)
		if NumericValue == nil then
			return ProgressBar.Value.Default
		end

		NumericValue = math.clamp(NumericValue, ProgressBar.Value.Min, ProgressBar.Value.Max)
		ProgressBar.Value.Default = NumericValue

		local Ratio = GetRatio(NumericValue)
		local Size = UDim2.new(Ratio, 0, 1, 0)

		if ProgressBar.UIElements.Fill and not ProgressBar.Indeterminate then
			if Instant or not ProgressBar.Animate or ProgressBar.AnimationDuration <= 0 then
				ProgressBar.UIElements.Fill.Size = Size
			else
				Tween(
					ProgressBar.UIElements.Fill,
					ProgressBar.AnimationDuration,
					{ Size = Size },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
			end
		end

		ProgressBar.UIElements.Value.Text = GetValueText(NumericValue, Ratio)

		return NumericValue
	end

	function ProgressBar:Set(Value, Instant)
		return Update(Value, Instant == true)
	end

	function ProgressBar:Get()
		return ProgressBar.Value.Default
	end

	function ProgressBar:GetPercentage()
		return GetRatio(ProgressBar.Value.Default) * 100
	end

	function ProgressBar:SetRange(NewMin, NewMax)
		NewMin = ToFiniteNumber(NewMin)
		NewMax = ToFiniteNumber(NewMax)

		if NewMin == nil or NewMax == nil then
			return ProgressBar.Value.Min, ProgressBar.Value.Max
		end

		if NewMin > NewMax then
			NewMin, NewMax = NewMax, NewMin
		end

		ProgressBar.Value.Min = NewMin
		ProgressBar.Value.Max = NewMax
		Update(ProgressBar.Value.Default, false)

		return NewMin, NewMax
	end

	function ProgressBar:SetMin(NewMin)
		NewMin = ToFiniteNumber(NewMin)
		if NewMin == nil then
			return ProgressBar.Value.Min
		end

		ProgressBar:SetRange(NewMin, math.max(NewMin, ProgressBar.Value.Max))
		return ProgressBar.Value.Min
	end

	function ProgressBar:SetMax(NewMax)
		NewMax = ToFiniteNumber(NewMax)
		if NewMax == nil then
			return ProgressBar.Value.Max
		end

		ProgressBar:SetRange(math.min(ProgressBar.Value.Min, NewMax), NewMax)
		return ProgressBar.Value.Max
	end

	Update(ProgressBar.Value.Default, true)

	return ProgressBar.__type, ProgressBar
end

return Element
end

__arkxi_mods.defs["src/elements/Keybind.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {
	UICorner = 6,
	UIPadding = 8,
}

local CreateLabel = __arkxi_mods.load("src/components/ui/Label.lua").New

local function NormalizeKeyName(value)
	local raw
	if typeof(value) == "EnumItem" then
		raw = value.Name
	elseif type(value) == "string" then
		raw = value
	else
		return "F"
	end

	if raw == "MouseLeftButton" or raw == "MouseButton1" then
		return "MouseLeft"
	elseif raw == "MouseRightButton" or raw == "MouseButton2" then
		return "MouseRight"
	end
	return raw
end

function Element:New(Config)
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

	local Keybind = {
		__type = "Keybind",
		Title = Config.Title or "Keybind",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Value = NormalizeKeyName(Config.Value),
		Callback = Config.Callback or function() end,
		CanChange = Config.CanChange ~= false,
		Blacklist = Config.Blacklist or {},
		Picking = false,
		UIElements = {},
	}

	local BlacklistSet = {}
	for _, Item in next, Keybind.Blacklist do
		local name = NormalizeKeyName(Item)
		if name and name ~= "" then
			BlacklistSet[name] = true
		end
	end

	local CanCallback = true
	local pickConnection
	local endedConnection
	local destroyed = false

	local function CleanupPick()
		if pickConnection then
			pickConnection:Disconnect()
			pickConnection = nil
		end
		if endedConnection then
			endedConnection:Disconnect()
			endedConnection = nil
		end
	end

	Keybind.KeybindFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Keybind.Title,
		Desc = Keybind.Desc,
		Parent = Config.Parent,
		TextOffset = 96,
		Hover = Keybind.CanChange,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Keybind,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	Keybind.UIElements.Keybind = CreateLabel(
		Keybind.Value,
		nil,
		Keybind.KeybindFrame.UIElements.Main,
		nil,
		Config.Window.NewElements and 10 or 8
	)

	local PillScale = 0.9
	local PillHeight = 44

	local PillScaleObj = New("UIScale", {
		Parent = Keybind.UIElements.Keybind,
		Scale = PillScale,
	})

	local function UpdatePillSize()
		local textLabel = Keybind.UIElements.Keybind.Frame.Frame.TextLabel
		textLabel.TextXAlignment = "Center"
		local scale = GetUIScale() * PillScale
		local unscaledTextW = (textLabel.TextBounds.X > 0) and (textLabel.TextBounds.X / math.max(scale, 0.01)) or (#tostring(textLabel.Text) * 8)
		local pillWidth = math.max(math.ceil(unscaledTextW) + 28, 44)
		Keybind.UIElements.Keybind.Size = UDim2.new(0, pillWidth, 0, PillHeight)
	end

	Keybind.UIElements.Keybind.AnchorPoint = Vector2.new(1, 0.5)
	Keybind.UIElements.Keybind.Position = UDim2.new(1, 0, 0.5, 0)
	Keybind.UIElements.Keybind.Interactable = false
	UpdatePillSize()

	Creator.AddSignal(
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel:GetPropertyChangedSignal("TextBounds"),
		UpdatePillSize
	)
	Creator.AddSignal(
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel:GetPropertyChangedSignal("Text"),
		UpdatePillSize
	)

	function Keybind:Lock()
		Keybind.Locked = true
		CanCallback = false
		Keybind.Picking = false
		CleanupPick()
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = Keybind.Value
		return Keybind.KeybindFrame:Lock(Keybind.LockedTitle)
	end
	function Keybind:Unlock()
		Keybind.Locked = false
		CanCallback = true
		return Keybind.KeybindFrame:Unlock()
	end

	function Keybind:Set(v)
		local normalizedValue = NormalizeKeyName(v)
		Keybind.Value = normalizedValue
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = normalizedValue
		UpdatePillSize()
	end

	function Keybind:Destroy()
		destroyed = true
		Keybind.Picking = false
		CleanupPick()
		if Keybind.KeybindFrame and Keybind.KeybindFrame.Destroy then
			Keybind.KeybindFrame:Destroy()
		end
	end

	if Keybind.Locked then
		Keybind:Lock()
	end

	local function CancelPicking()
		CleanupPick()
		Keybind.Picking = false
		if not destroyed and Keybind.UIElements.Keybind then
			Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = Keybind.Value
			UpdatePillSize()
		end
	end

	local function FinishPicking(newKey)
		CleanupPick()
		Keybind.Picking = false
		Keybind.Value = newKey
		if not destroyed and Keybind.UIElements.Keybind then
			Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = newKey
			UpdatePillSize()
		end
		if CanCallback then
			Creator.SafeCallback(Keybind.Callback, newKey)
		end
	end

	Creator.AddSignal(Keybind.KeybindFrame.UIElements.Main.MouseButton1Click, function()
		if destroyed or not CanCallback or not Keybind.CanChange then
			return
		end
		if Keybind.Picking then
			CancelPicking()
			return
		end

		CleanupPick()
		Keybind.Picking = true
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = "..."
		UpdatePillSize()

		pickConnection = UserInputService.InputBegan:Connect(function(Input)
			if destroyed or not Keybind.Picking then
				CleanupPick()
				return
			end

			local Key
			if Input.UserInputType == Enum.UserInputType.Keyboard then
				if Input.KeyCode == Enum.KeyCode.Escape then
					CancelPicking()
					return
				end
				local name = Input.KeyCode.Name
				if BlacklistSet[name] then
					return
				end
				Key = name
			elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
				if BlacklistSet["MouseLeft"] then
					return
				end
				Key = "MouseLeft"
			elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
				if BlacklistSet["MouseRight"] then
					return
				end
				Key = "MouseRight"
			end

			if not Key then
				return
			end

			if endedConnection then
				endedConnection:Disconnect()
				endedConnection = nil
			end

			endedConnection = UserInputService.InputEnded:Connect(function(EndInput)
				local matched = (EndInput.UserInputType == Enum.UserInputType.Keyboard and EndInput.KeyCode.Name == Key)
					or (Key == "MouseLeft" and EndInput.UserInputType == Enum.UserInputType.MouseButton1)
					or (Key == "MouseRight" and EndInput.UserInputType == Enum.UserInputType.MouseButton2)
				if matched then
					FinishPicking(Key)
				end
			end)
		end)
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(input)
		if destroyed or UserInputService:GetFocusedTextBox() then
			return
		end
		if not CanCallback or Keybind.Picking then
			return
		end

		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode.Name == Keybind.Value then
				Creator.SafeCallback(Keybind.Callback, input.KeyCode.Name)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.Value == "MouseLeft" then
			Creator.SafeCallback(Keybind.Callback, "MouseLeft")
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 and Keybind.Value == "MouseRight" then
			Creator.SafeCallback(Keybind.Callback, "MouseRight")
		end
	end)

	Creator.AddSignal(Keybind.KeybindFrame.UIElements.Main.Destroying, function()
		destroyed = true
		Keybind.Picking = false
		CleanupPick()
	end)

	return Keybind.__type, Keybind
end

return Element
end

__arkxi_mods.defs["src/elements/Input.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {
	UICorner = 8,
	UIPadding = 8,
}

local CreateInput = __arkxi_mods.load("src/components/ui/Input.lua").New

local ValidationColors = {
	default = nil,
	error = Color3.fromHex("#E05D5D"),
	warning = Color3.fromHex("#D4B160"),
	success = Color3.fromHex("#84B995"),
}

function Element:New(Config)
	local Input = {
		__type = "Input",
		Title = Config.Title or "Input",
		Desc = Config.Desc or nil,
		Type = Config.Type or "Input",
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		InputIcon = Config.InputIcon or false,
		Placeholder = Config.Placeholder or "Enter Text...",
		Value = Config.Value or "",
		Callback = Config.Callback or function() end,
		ClearTextOnFocus = Config.ClearTextOnFocus or false,
		ValidationState = "default",
		UIElements = {},

		Width = 160,
	}

	local CanCallback = true

	Input.InputFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Input.Title,
		Desc = Input.Desc,
		Parent = Config.Parent,
		TextOffset = Input.Width,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Input,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local InputComponent = CreateInput(
		Input.Placeholder,
		Input.InputIcon,
		Input.Type == "Textarea" and Input.InputFrame.UIElements.Container or Input.InputFrame.UIElements.Main,
		Input.Type,
		function(v)
			Input:Set(v, true)
		end,
		nil,
		Config.Window.NewElements and 10 or 8,
		Input.ClearTextOnFocus
	)

	local textBox = InputComponent.Frame.Frame.TextBox
	local outlineFrame = InputComponent.Frame:FindFirstChild("Outline")
	local ClearButton
	local ValidationLabel

	if Input.Type ~= "Textarea" then
		InputComponent.Size = UDim2.new(0, Input.Width, 0, 44)
		InputComponent.Position = UDim2.new(1, 0, Config.Window.NewElements and 0 or 0.5, 0)
		InputComponent.AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5)

		local clearIconData = Creator.Icon("close-circle-linear")
		local clearVisual
		if clearIconData and clearIconData[1] and clearIconData[1] ~= "" then
			clearVisual = New("ImageLabel", {
				Size = UDim2.new(0, 14, 0, 14),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = clearIconData[1],
				ImageRectSize = (clearIconData[2] and clearIconData[2].ImageRectSize) or Vector2.new(0, 0),
				ImageRectOffset = (clearIconData[2] and clearIconData[2].ImageRectPosition) or Vector2.new(0, 0),
				ImageTransparency = 0.15,
				ThemeTag = {
					ImageColor3 = "Icon",
				},
				ImageColor3 = Color3.fromHex("#A1A1AA"),
				ZIndex = 6,
			})
		else
			clearVisual = New("Frame", {
				Size = UDim2.new(0, 12, 0, 12),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, {
				New("Frame", {
					Size = UDim2.new(0, 10, 0, 1.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = 45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
					BackgroundColor3 = Color3.fromHex("#A1A1AA"),
					ZIndex = 6,
				}),
				New("Frame", {
					Size = UDim2.new(0, 10, 0, 1.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = -45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
					BackgroundColor3 = Color3.fromHex("#A1A1AA"),
					ZIndex = 6,
				}),
			})
		end
		ClearButton = New("TextButton", {
			Size = UDim2.new(0, 44, 0, 44),
			Position = UDim2.new(1, 6, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Visible = Input.Value ~= "",
			Parent = InputComponent.Frame,
			Name = "ClearButton",
			ZIndex = 6,
		}, {
			clearVisual,
		})

		local function SyncClearVisibility()
			local hasText = textBox.Text ~= ""
			ClearButton.Visible = hasText and CanCallback
			local baseOffset = (Input.InputIcon and -24 or 0)
			textBox.Size = UDim2.new(1, hasText and (baseOffset - 22) or baseOffset, 1, 0)
		end

		Creator.AddSignal(textBox:GetPropertyChangedSignal("Text"), SyncClearVisibility)
		Creator.AddSignal(ClearButton.MouseButton1Click, function()
			if CanCallback then
				Input:Set("", false, false)
				SyncClearVisibility()
			end
		end)
		SyncClearVisibility()
	else
		InputComponent.Size = UDim2.new(1, 0, 0, 148)
	end

	ValidationLabel = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 12,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Visible = false,
		Parent = Input.InputFrame.UIElements.Container,
		Name = "ValidationMessage",
	})

	function Input:SetValidationState(state, message)
		local normalized = (type(state) == "string" and string.lower(state)) or "default"
		Input.ValidationState = ValidationColors[normalized] and normalized or "default"
		local tint = ValidationColors[Input.ValidationState]
		if outlineFrame then
			if tint then
				outlineFrame.ImageColor3 = tint
				outlineFrame.ImageTransparency = 0.1
			else
				local defaultOutline = Creator.GetThemeProperty and Creator.GetThemeProperty("InputOutline", Creator.Theme)
				outlineFrame.ImageColor3 = (typeof(defaultOutline) == "Color3") and defaultOutline or Color3.fromHex("#2C2C30")
				outlineFrame.ImageTransparency = 0.15
			end
		end
		if message and message ~= "" then
			ValidationLabel.Text = tostring(message)
			ValidationLabel.TextColor3 = tint or (Creator.GetThemeProperty and Creator.GetThemeProperty("Placeholder", Creator.Theme)) or Color3.fromHex("#8A8A93")
			ValidationLabel.Visible = true
		else
			ValidationLabel.Text = ""
			ValidationLabel.Visible = false
		end
	end

	function Input:Lock()
		Input.Locked = true
		CanCallback = false
		if ClearButton then
			ClearButton.Visible = false
		end
		return Input.InputFrame:Lock(Input.LockedTitle)
	end
	function Input:Unlock()
		Input.Locked = false
		CanCallback = true
		if ClearButton then
			ClearButton.Visible = textBox.Text ~= ""
		end
		return Input.InputFrame:Unlock()
	end

	function Input:Set(v, IsUserInput, skipCallback)
		if CanCallback or skipCallback then
			local strVal = tostring(v == nil and "" or v)
			Input.Value = strVal
			if not IsUserInput then
				textBox.Text = strVal
			end
			if not skipCallback and CanCallback then
				Creator.SafeCallback(Input.Callback, strVal)
			end
		end
	end

	function Input:SetPlaceholder(v)
		textBox.PlaceholderText = tostring(v or "")
		Input.Placeholder = textBox.PlaceholderText
	end

	-- Initialize value without firing Callback prematurely
	Input:Set(Input.Value, false, true)

	if Input.Locked then
		Input:Lock()
	end

	return Input.__type, Input
end

return Element
end

__arkxi_mods.defs["src/elements/Divider.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

function Element:New(Config)
    local Divider = New("Frame", {
        Size = Config.ParentType ~= "Group" and UDim2.new(1,0,0,1) or UDim2.new(0,1,1,0),
        Position = UDim2.new(0.5,0,0.5,0),
        AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundTransparency = .9,
        ThemeTag = {
            BackgroundColor3 = "Text"
        }
    })
    local MainDivider = New("Frame", {
        Parent = Config.Parent,
        Size = Config.ParentType ~= "Group" and UDim2.new(1,-7,0,7) or UDim2.new(0,7,1,-7),
        BackgroundTransparency = 1,
    }, {
        Divider
    })
    
    return "Divider", { __type = "Divider", ElementFrame = MainDivider }
end

return Element
end

__arkxi_mods.defs["src/components/ui/Dropdown.lua"] = function()
local DropdownMenu = {}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local CreateInput = __arkxi_mods.load("src/components/ui/Input.lua").New

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local function GetThemeColor(key, fallbackHex)
	local val = Creator.GetThemeProperty and Creator.GetThemeProperty(key, Creator.Theme)
	if typeof(val) == "Color3" then
		return val
	end
	return Color3.fromHex(fallbackHex)
end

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
	local openedAt = 0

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

	local MenuCorner = Element.MenuCorner or 12
	local MenuPadding = Element.MenuPadding or 6
	local TabPadding = Element.TabPadding or 10
	local SearchBarHeight = math.max(Element.SearchBarHeight or 44, 44)
	local RowHeight = 36
	local ItemGap = math.max(math.floor(MenuPadding / 1.5), 3)

	local function SyncDropdownScale()
		local scale = GetUIScale()
		if Config.ArkxiUI and Config.ArkxiUI.DropdownScaleObj then
			Config.ArkxiUI.DropdownScaleObj.Scale = scale
		end
		return scale
	end

	Dropdown.UIElements.UIListLayout = New("UIListLayout", {
		Padding = UDim.new(0, ItemGap),
		FillDirection = "Vertical",
		HorizontalAlignment = "Center",
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local ScrollingFrame = New("ScrollingFrame", {
		Name = "ScrollingFrame",
		Size = UDim2.new(1, 0, 1, 0),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
		ScrollingDirection = "Y",
		ScrollingEnabled = true,
		AutomaticCanvasSize = "Y",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ScrollBarImageTransparency = 0.55,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 13,
	}, {
		Dropdown.UIElements.UIListLayout,
	})

	local ListFrame = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, Dropdown.SearchBarEnabled and (-MenuPadding - SearchBarHeight) or 0),
		ClipsDescendants = true,
		LayoutOrder = 999,
		Name = "Frame",
		ZIndex = 12,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, math.max(MenuCorner - MenuPadding, 4)),
		}),
		ScrollingFrame,
	})

	local MenuContent = New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, MenuPadding),
			PaddingLeft = UDim.new(0, MenuPadding),
			PaddingRight = UDim.new(0, MenuPadding),
			PaddingBottom = UDim.new(0, MenuPadding),
		}),
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, MenuPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		ListFrame,
	})

	-- Keep Outline OUTSIDE MenuContent's UIListLayout so it never pushes rows off-screen
	local MenuOutline = Creator.NewRoundFrame(MenuCorner, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageColor3 = GetThemeColor("Outline", "#36363D"),
		ImageTransparency = 0.08,
		Name = "Outline",
		ZIndex = 15,
	})

	local MenuScale = New("UIScale", {
		Scale = 1,
	})

	Dropdown.UIElements.Menu = Creator.NewRoundFrame(MenuCorner, "Squircle", {
		ThemeTag = {
			ImageColor3 = "DropdownBackground",
		},
		ImageColor3 = GetThemeColor("DropdownBackground", "#141417"),
		ImageTransparency = 0,
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		ClipsDescendants = true,
		Active = true,
		ZIndex = 11,
	}, {
		MenuScale,
		MenuContent,
		MenuOutline,
	})

	Dropdown.UIElements.MenuCanvas = New("Frame", {
		Size = UDim2.new(0, math.max((Dropdown.MenuWidth or 180) + 28, 196), 0, 180),
		BackgroundTransparency = 1,
		Position = UDim2.new(-10, 0, -10, 0),
		Visible = false,
		Active = false,
		ZIndex = 10,
		Parent = Config.ArkxiUI.DropdownGui,
		AnchorPoint = Vector2.new(1, 0),
	}, {
		Dropdown.UIElements.Menu,
		New("UISizeConstraint", {
			MinSize = Vector2.new(176, 44),
			MaxSize = Vector2.new(320, 280),
		}),
	})

	local function EstimateContentHeight()
		local visibleCount = 0
		local dividerCount = 0
		for _, tab in next, Dropdown.Tabs do
			if tab and tab.UIElements and tab.UIElements.TabItem and tab.UIElements.TabItem.Visible then
				visibleCount = visibleCount + 1
			end
		end
		if visibleCount == 0 and Dropdown.Values then
			for _, v in next, Dropdown.Values do
				if typeof(v) == "table" and v.Type == "Divider" then
					dividerCount = dividerCount + 1
				else
					visibleCount = visibleCount + 1
				end
			end
		end
		local totalItems = visibleCount + dividerCount
		local est = (visibleCount * RowHeight) + (dividerCount * 7) + (math.max(totalItems - 1, 0) * ItemGap)
		return math.max(est, RowHeight)
	end

	local function RecalculateCanvasSize()
		if destroyed or not Dropdown.UIElements.Menu then
			return
		end
		local scale = GetUIScale()
		local rawY = Dropdown.UIElements.UIListLayout.AbsoluteContentSize.Y / scale
		local contentY = math.max(rawY, EstimateContentHeight())
		ScrollingFrame.CanvasSize = UDim2.fromOffset(0, contentY)
	end

	local function RecalculateListSize()
		if destroyed or not Dropdown.UIElements.MenuCanvas or not Config.ArkxiUI.DropdownGui then
			return
		end
		local scale = SyncDropdownScale()
		local cam = workspace.CurrentCamera
		local rawVpY = (cam and cam.ViewportSize.Y > 0 and cam.ViewportSize.Y)
			or (Config.ArkxiUI.DropdownGui.AbsoluteSize.Y > 0 and Config.ArkxiUI.DropdownGui.AbsoluteSize.Y)
			or 720
		local vpY = rawVpY / scale
		local topInset = GetGuiInsetTop() / scale
		local maxHeight = math.min(220, math.max(vpY - topInset - 28, 108))
		local rawY = Dropdown.UIElements.UIListLayout.AbsoluteContentSize.Y / scale
		local contentY = math.max(rawY, EstimateContentHeight())
		local searchBarOffset = Dropdown.SearchBarEnabled and (SearchBarHeight + (MenuPadding * 3)) or (MenuPadding * 2)
		local totalY = math.min(contentY + searchBarOffset, maxHeight)
		local width = Dropdown.UIElements.MenuCanvas.Size.X.Offset
		if width <= 0 then
			width = math.max((Dropdown.MenuWidth or 180) + 20, 176)
		end
		Dropdown.UIElements.MenuCanvas.Size = UDim2.fromOffset(width, math.max(totalY, RowHeight + MenuPadding * 2))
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

		local scale = SyncDropdownScale()
		local cam = workspace.CurrentCamera
		local vpX = ((cam and cam.ViewportSize.X > 0 and cam.ViewportSize.X) or dropdownGui.AbsoluteSize.X or 1280) / scale
		local vpY = ((cam and cam.ViewportSize.Y > 0 and cam.ViewportSize.Y) or dropdownGui.AbsoluteSize.Y or 720) / scale
		local insetTop = GetGuiInsetTop() / scale
		local margin = 12

		local guiOriginRaw = dropdownGui.AbsolutePosition or Vector2.new(0, 0)
		local btnPosRaw = button.AbsolutePosition
		local btnSizeRaw = button.AbsoluteSize
		local guiOrigin = { X = guiOriginRaw.X / scale, Y = guiOriginRaw.Y / scale }
		local btnPos = { X = btnPosRaw.X / scale, Y = btnPosRaw.Y / scale }
		local btnSize = { X = btnSizeRaw.X / scale, Y = btnSizeRaw.Y / scale }
		local menuW = menu.Size.X.Offset > 0 and menu.Size.X.Offset or (menu.AbsoluteSize.X / scale)
		local menuH = menu.Size.Y.Offset > 0 and menu.Size.Y.Offset or (menu.AbsoluteSize.Y / scale)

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

	local function SetRowSelectedVisual(tab, selected, locked, instant)
		if not tab or not tab.UIElements or not tab.UIElements.TabItem then
			return
		end
		local item = tab.UIElements.TabItem
		local titleLabel = item.Frame.Title.TextLabel
		local iconFrame = tab.UIElements.TabIcon
		local iconImg = iconFrame and iconFrame:FindFirstChild("ImageLabel")
		local highlight = item:FindFirstChild("Highlight")

		local targetBgTrans = (selected and not locked) and 0 or 1
		local targetHighlightTrans = (selected and not locked) and 0.15 or 1
		local targetTextTrans = locked and 0.55 or (selected and 0 or 0.12)
		local targetIconTrans = locked and 0.55 or (selected and 0 or 0.18)

		if instant then
			item.ImageTransparency = targetBgTrans
			if highlight then
				highlight.ImageTransparency = targetHighlightTrans
			end
			titleLabel.TextTransparency = targetTextTrans
			if iconImg then
				iconImg.ImageTransparency = targetIconTrans
			end
		else
			Tween(item, 0.08, { ImageTransparency = targetBgTrans }):Play()
			if highlight then
				Tween(highlight, 0.08, { ImageTransparency = targetHighlightTrans }):Play()
			end
			Tween(titleLabel, 0.08, { TextTransparency = targetTextTrans }):Play()
			if iconImg then
				Tween(iconImg, 0.08, { ImageTransparency = targetIconTrans }):Play()
			end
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

				tab.Locked = isLocked
				tab.UIElements.TabItem.Active = not isLocked
				SetRowSelectedVisual(tab, tab.Selected, isLocked, false)
			end
		end
	end

	function DropdownModule:Refresh(Values, skipCallback)
		if destroyed or (Config.Window and Config.Window.Destroyed) then
			return
		end

		Values = Values or {}
		Dropdown.Values = Values

		for _, child in next, ScrollingFrame:GetChildren() do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		Dropdown.Tabs = {}

		if Dropdown.SearchBarEnabled and not SearchLabel then
			SearchLabel = CreateInput("Search...", "magnifer-linear", MenuContent, nil, function(val)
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
			SearchLabel.LayoutOrder = 1
			SearchLabel.ZIndex = 13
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
					TabIcon.ZIndex = 14
					if TabIcon:FindFirstChild("ImageLabel") then
						TabIcon.ImageLabel.ImageTransparency = Type == "Dropdown" and 0.18 or 0
						TabIcon.ImageLabel.ZIndex = 14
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
						Parent = ScrollingFrame,
						LayoutOrder = Index,
						ThemeTag = {
							ImageColor3 = "DropdownTabBackground",
						},
						ImageColor3 = GetThemeColor("DropdownTabBackground", "#222226"),
						Active = not TabMain.Locked,
						ZIndex = 13,
					},
					{
						Creator.NewRoundFrame(itemCorner, "SquircleOutline", {
							Size = UDim2.new(1, 0, 1, 0),
							ThemeTag = {
								ImageColor3 = "Outline",
							},
							ImageColor3 = GetThemeColor("Outline", "#36363D"),
							ImageTransparency = 1,
							Name = "Highlight",
							ZIndex = 14,
						}),
						New("Frame", {
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundTransparency = 1,
							Name = "Frame",
							ZIndex = 14,
						}, {
							New("UIListLayout", {
								Padding = UDim.new(0, TabPadding),
								FillDirection = "Horizontal",
								VerticalAlignment = "Center",
							}),
							New("UIPadding", {
								PaddingTop = UDim.new(0, 6),
								PaddingLeft = UDim.new(0, TabPadding),
								PaddingRight = UDim.new(0, TabPadding),
								PaddingBottom = UDim.new(0, 6),
							}),
							TabIcon,
							New("Frame", {
								Size = UDim2.new(1, TabIcon and -(TabPadding + (TabMain.IconSize or Element.TabIcon or 18)) or 0, 0, 0),
								BackgroundTransparency = 1,
								AutomaticSize = "Y",
								Name = "Title",
								ZIndex = 14,
							}, {
								New("TextLabel", {
									Text = tostring(TabMain.Name),
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
									ThemeTag = {
										TextColor3 = "Text",
									},
									TextColor3 = GetThemeColor("Text", "#F5F5F7"),
									TextSize = 13.5,
									BackgroundTransparency = 1,
									TextTransparency = 0.12,
									LayoutOrder = 1,
									AutomaticSize = "Y",
									Size = UDim2.new(1, 0, 0, 0),
									ZIndex = 14,
								}),
								New("TextLabel", {
									Text = TabMain.Desc or "",
									TextXAlignment = "Left",
									FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
									ThemeTag = {
										TextColor3 = "Placeholder",
									},
									TextColor3 = GetThemeColor("Placeholder", "#8A8A93"),
									TextSize = 12,
									BackgroundTransparency = 1,
									TextTransparency = 0.15,
									LayoutOrder = 2,
									AutomaticSize = "Y",
									TextWrapped = true,
									Size = UDim2.new(1, 0, 0, 0),
									Visible = TabMain.Desc and true or false,
									Name = "Desc",
									ZIndex = 14,
								}),
								New("UIListLayout", {
									Padding = UDim.new(0, 2),
									FillDirection = "Vertical",
								}),
							}),
						}),
					},
					true
				)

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

				SetRowSelectedVisual(TabMain, TabMain.Selected, TabMain.Locked, true)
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
								table.insert(Dropdown.Value, TabMain.Original)
							else
								if not Dropdown.AllowNone and #Dropdown.Value <= 1 then
									return
								end
								TabMain.Selected = false
								for i, v in next, Dropdown.Value do
									if (typeof(v) == "table" and v.Title == TabMain.Name) or (v == TabMain.Name) then
										table.remove(Dropdown.Value, i)
										break
									end
								end
							end
							SetRowSelectedVisual(TabMain, TabMain.Selected, false, false)
						else
							for _, otherTab in next, Dropdown.Tabs do
								otherTab.Selected = false
								SetRowSelectedVisual(otherTab, false, otherTab.Locked, false)
							end
							TabMain.Selected = true
							SetRowSelectedVisual(TabMain, true, false, false)
							Dropdown.Value = TabMain.Original
						end
						Callback()
					end)
				elseif Type == "Menu" then
					if not TabMain.Locked then
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseEnter, function()
							SetRowSelectedVisual(TabMain, true, false, false)
						end)
						Creator.AddSignal(TabMain.UIElements.TabItem.MouseLeave, function()
							SetRowSelectedVisual(TabMain, false, false, false)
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
				__arkxi_mods.load("src/elements/Divider.lua"):New({ Parent = ScrollingFrame })
			end
		end

		local menuWidth = math.max((Dropdown.MenuWidth or 180) + 28, 196)
		Dropdown.UIElements.MenuCanvas.Size = UDim2.new(0, menuWidth, 0, Dropdown.UIElements.MenuCanvas.Size.Y.Offset)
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

	local function SetChevronRotation(deg)
		local trig = Dropdown.UIElements.Dropdown
		if not trig then
			return
		end
		local chev = trig:FindFirstChild("Chevron", true) or trig:FindFirstChild("Arrow", true)
		if chev and chev:IsA("GuiObject") then
			Motion.Spring(chev, "Rotation", deg, "Snappy")
		end
	end

	function DropdownModule:Open()
		if destroyed or Dropdown.Locked then
			return
		end
		openSeq = openSeq + 1
		local mySeq = openSeq
		openedAt = os.clock()
		Dropdown.Opened = true
		Dropdown.UIElements.Menu.ImageColor3 = GetThemeColor("DropdownBackground", "#141417")
		Dropdown.UIElements.Menu.Visible = true
		Dropdown.UIElements.MenuCanvas.Visible = true
		Dropdown.UIElements.MenuCanvas.Active = true
		RecalculateCanvasSize()
		RecalculateListSize()
		UpdatePosition()
		SetChevronRotation(180)

		if Motion.IsReduced() then
			MenuScale.Scale = 1
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 1, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 0
		else
			MenuScale.Scale = 0.93
			Dropdown.UIElements.Menu.Size = UDim2.new(1, 0, 1, 0)
			Dropdown.UIElements.Menu.ImageTransparency = 0
			Motion.Spring(MenuScale, "Scale", 1, "Pop")
		end

		task.delay(0.14, function()
			if destroyed or openSeq ~= mySeq or Dropdown.Locked then
				return
			end
			RecalculateCanvasSize()
			RecalculateListSize()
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
		SetChevronRotation(0)

		if Motion.IsReduced() then
			MenuScale.Scale = 1
			Dropdown.UIElements.Menu.ImageTransparency = 1
			Dropdown.UIElements.Menu.Visible = false
			Dropdown.UIElements.MenuCanvas.Visible = false
			Dropdown.UIElements.MenuCanvas.Active = false
			return
		end

		Motion.Spring(MenuScale, "Scale", 0.93, { response = 0.16, damping = 0.95 })
		Tween(Dropdown.UIElements.Menu, 0.14, {
			ImageTransparency = 1,
		}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out):Play()

		task.delay(0.15, function()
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
		if os.clock() - openedAt < 0.12 then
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
		local rawPy = Input.Position.Y
		local menuPy = GetScreenY(rawPy, dropdownGui)
		local btnPy = GetScreenY(rawPy, buttonGui)

		local btnPos, btnSize = triggerButton.AbsolutePosition, triggerButton.AbsoluteSize
		local menuPos, menuSize = menuCanvas.AbsolutePosition, menuCanvas.AbsoluteSize

		local function hitRect(pos, sz, y1, y2)
			local inX = px >= pos.X and px <= pos.X + sz.X
			local inY = (y1 >= pos.Y and y1 <= pos.Y + sz.Y) or (y2 >= pos.Y and y2 <= pos.Y + sz.Y)
			return inX and inY
		end

		local isClickOnDropdown = hitRect(btnPos, btnSize, rawPy, btnPy)
		local isClickOnMenu = hitRect(menuPos, menuSize, rawPy, menuPy)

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
end

__arkxi_mods.defs["src/elements/Dropdown.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local CreateLabel = __arkxi_mods.load("src/components/ui/Label.lua").New
local CreateDropdown = __arkxi_mods.load("src/components/ui/Dropdown.lua").New

local Element = {
	UICorner = 10,
	UIPadding = 12,
	MenuCorner = 12,
	MenuPadding = 6,
	TabPadding = 10,
	SearchBarHeight = 44,
	TabIcon = 18,
}

local function CreateVectorChevron(parent, rightOffset)
	local holder = New("Frame", {
		Name = "DropdownChevron",
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(1, rightOffset, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = parent,
	}, {
		New("Frame", {
			Size = UDim2.new(0, 6, 0, 1.5),
			Position = UDim2.new(0.5, -2, 0.5, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
			BorderSizePixel = 0,
			ThemeTag = {
				BackgroundColor3 = "Icon",
			},
			BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			ZIndex = 5,
		}),
		New("Frame", {
			Size = UDim2.new(0, 6, 0, 1.5),
			Position = UDim2.new(0.5, 2, 0.5, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BorderSizePixel = 0,
			ThemeTag = {
				BackgroundColor3 = "Icon",
			},
			BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			ZIndex = 5,
		}),
	})
	return holder
end

function Element:New(Config)
	local Dropdown = {
		__type = "Dropdown",
		Title = Config.Title or "Dropdown",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Values = Config.Values or {},
		MenuWidth = Config.MenuWidth or 180,
		Value = Config.Value,
		AllowNone = Config.AllowNone,
		SearchBarEnabled = Config.SearchBarEnabled or false,
		Multi = Config.Multi,
		Callback = Config.Callback or nil,

		UIElements = {},
		Opened = false,
		Tabs = {},
		Width = 156,
	}

	if Dropdown.Multi and not Dropdown.Value then
		Dropdown.Value = {}
	end
	if Dropdown.Values and typeof(Dropdown.Value) == "number" then
		Dropdown.Value = Dropdown.Values[Dropdown.Value]
	end

	Dropdown.DropdownFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Dropdown.Title,
		Desc = Dropdown.Desc,
		Parent = Config.Parent,
		TextOffset = Dropdown.Callback and Dropdown.Width or 24,
		Hover = not Dropdown.Callback and true or false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Dropdown,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	if Dropdown.Callback then
		Dropdown.UIElements.Dropdown =
			CreateLabel("", nil, Dropdown.DropdownFrame.UIElements.Main, nil, Config.Window.NewElements and 10 or 8)

		local labelText = Dropdown.UIElements.Dropdown.Frame.Frame.TextLabel
		labelText.TextTruncate = "AtEnd"
		labelText.Size = UDim2.new(1, -24, 1, 0)

		Dropdown.UIElements.Dropdown.Size = UDim2.new(0, Dropdown.Width, 0, 44)
		Dropdown.UIElements.Dropdown.Position = UDim2.new(1, 0, 0.5, 0)
		Dropdown.UIElements.Dropdown.AnchorPoint = Vector2.new(1, 0.5)
	end

	Dropdown.DropdownMenu = CreateDropdown(Config, Dropdown, Element, "Dropdown")

	Dropdown.Display = Dropdown.DropdownMenu.Display
	Dropdown.Refresh = Dropdown.DropdownMenu.Refresh
	Dropdown.Select = Dropdown.DropdownMenu.Select
	Dropdown.Open = Dropdown.DropdownMenu.Open
	Dropdown.Close = Dropdown.DropdownMenu.Close

	local chevronParent = Dropdown.UIElements.Dropdown and Dropdown.UIElements.Dropdown.Frame
		or Dropdown.DropdownFrame.UIElements.Main
	local chevronOffset = Dropdown.UIElements.Dropdown and -12 or 0

	local DropdownIconData = Creator.Icon("alt-arrow-down-linear")
	if DropdownIconData and DropdownIconData[1] and DropdownIconData[1] ~= "" then
		New("ImageLabel", {
			Name = "DropdownChevron",
			Image = DropdownIconData[1],
			ImageRectOffset = (DropdownIconData[2] and DropdownIconData[2].ImageRectPosition) or Vector2.new(0, 0),
			ImageRectSize = (DropdownIconData[2] and DropdownIconData[2].ImageRectSize) or Vector2.new(0, 0),
			Size = UDim2.new(0, 16, 0, 16),
			Position = UDim2.new(1, chevronOffset, 0.5, 0),
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageColor3 = Color3.fromHex("#A1A1AA"),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = chevronParent,
		})
	else
		CreateVectorChevron(chevronParent, chevronOffset)
	end

	function Dropdown:Lock()
		Dropdown.Locked = true
		if Dropdown.Opened or (Dropdown.UIElements.MenuCanvas and Dropdown.UIElements.MenuCanvas.Visible) then
			Dropdown:Close()
		end
		return Dropdown.DropdownFrame:Lock(Dropdown.LockedTitle)
	end
	function Dropdown:Unlock()
		Dropdown.Locked = false
		return Dropdown.DropdownFrame:Unlock()
	end

	if Dropdown.Locked then
		Dropdown:Lock()
	end

	return Dropdown.__type, Dropdown
end

return Element
end

__arkxi_mods.defs["src/modules/Highlighter.lua"] = function()
-- Credits: https://devforum.roblox.com/t/realtime-richtext-lua-syntax-highlighting/2500399
-- Adapted for ArkxiUI

local highlighter = {}
local keywords = {
	lua = {
		"and",
		"break",
		"or",
		"else",
		"elseif",
		"if",
		"then",
		"until",
		"repeat",
		"while",
		"do",
		"for",
		"in",
		"end",
		"local",
		"return",
		"function",
		"export",
	},
	rbx = {
		"game",
		"workspace",
		"script",
		"math",
		"string",
		"table",
		"task",
		"wait",
		"select",
		"next",
		"Enum",
		"tick",
		"assert",
		"shared",
		"loadstring",
		"tonumber",
		"tostring",
		"type",
		"typeof",
		"unpack",
		"Instance",
		"CFrame",
		"Vector3",
		"Vector2",
		"Color3",
		"UDim",
		"UDim2",
		"Ray",
		"BrickColor",
		"OverlapParams",
		"RaycastParams",
		"Axes",
		"Random",
		"Region3",
		"Rect",
		"TweenInfo",
		"collectgarbage",
		"not",
		"utf8",
		"pcall",
		"xpcall",
		"_G",
		"setmetatable",
		"getmetatable",
		"os",
		"pairs",
		"ipairs",
	},
	operators = {
		"#",
		"+",
		"-",
		"*",
		"%",
		"/",
		"^",
		"=",
		"~",
		"=",
		"<",
		">",
	},
}

local colors = {
	numbers = Color3.fromHex("#FAB387"),
	boolean = Color3.fromHex("#FAB387"),
	operator = Color3.fromHex("#94E2D5"),
	lua = Color3.fromHex("#CBA6F7"),
	rbx = Color3.fromHex("#F38BA8"), -- def
	str = Color3.fromHex("#A6E3A1"),
	comment = Color3.fromHex("#9399B2"),
	null = Color3.fromHex("#F38BA8"), -- nil
	call = Color3.fromHex("#89B4FA"),
	self_call = Color3.fromHex("#89B4FA"),
	local_property = Color3.fromHex("#CBA6F7"),
}

local function createKeywordSet(keywords)
	local keywordSet = {}
	for _, keyword in ipairs(keywords) do
		keywordSet[keyword] = true
	end
	return keywordSet
end

local luaSet = createKeywordSet(keywords.lua)
local rbxSet = createKeywordSet(keywords.rbx)
local operatorsSet = createKeywordSet(keywords.operators)

local function getHighlight(tokens, index)
	local token = tokens[index]

	if colors[token .. "_color"] then
		return colors[token .. "_color"]
	end

	if tonumber(token) then
		return colors.numbers
	elseif token == "nil" then
		return colors.null
	elseif token:sub(1, 2) == "--" then
		return colors.comment
	elseif operatorsSet[token] then
		return colors.operator
	elseif luaSet[token] then
		return colors.lua
	elseif rbxSet[token] then
		return colors.rbx
	elseif token:sub(1, 1) == '"' or token:sub(1, 1) == "'" then
		return colors.str
	elseif token == "true" or token == "false" then
		return colors.boolean
	end

	if tokens[index + 1] == "(" then
		if tokens[index - 1] == ":" then
			return colors.self_call
		end

		return colors.call
	end

	if tokens[index - 1] == "." then
		if tokens[index - 2] == "Enum" then
			return colors.rbx
		end

		return colors.local_property
	end
end

function highlighter.run(source, newColors)
	if newColors ~= nil then
		for name, color in next, newColors do
			colors[name] = color
		end
	end

	local tokens = {}
	local currentToken = ""

	local inString = false
	local inComment = false
	local commentPersist = false

	for i = 1, #source do
		local character = source:sub(i, i)

		if inComment then
			if character == "\n" and not commentPersist then
				table.insert(tokens, currentToken)
				table.insert(tokens, character)
				currentToken = ""

				inComment = false
			elseif source:sub(i - 1, i) == "]]" and commentPersist then
				currentToken = currentToken .. "]"

				table.insert(tokens, currentToken)
				currentToken = ""

				inComment = false
				commentPersist = false
			else
				currentToken = currentToken .. character
			end
		elseif inString then
			if character == inString and source:sub(i - 1, i - 1) ~= "\\" or character == "\n" then
				currentToken = currentToken .. character
				inString = false
			else
				currentToken = currentToken .. character
			end
		else
			if source:sub(i, i + 1) == "--" then
				table.insert(tokens, currentToken)
				currentToken = "-"
				inComment = true
				commentPersist = source:sub(i + 2, i + 3) == "[["
			elseif character == '"' or character == "'" then
				table.insert(tokens, currentToken)
				currentToken = character
				inString = character
			elseif operatorsSet[character] then
				table.insert(tokens, currentToken)
				table.insert(tokens, character)
				currentToken = ""
			elseif character:match("[%w_]") then
				currentToken = currentToken .. character
			else
				table.insert(tokens, currentToken)
				table.insert(tokens, character)
				currentToken = ""
			end
		end
	end

	table.insert(tokens, currentToken)

	local highlighted = {}

	for i, token in ipairs(tokens) do
		local highlight = getHighlight(tokens, i)

		if highlight then
			local syntax = string.format(
				'<font color = "#%s">%s</font>',
				highlight:ToHex(),
				token:gsub("<", "&lt;"):gsub(">", "&gt;")
			)

			table.insert(highlighted, syntax)
		else
			table.insert(highlighted, token)
		end
	end

	return table.concat(highlighted)
end

return highlighter
end

__arkxi_mods.defs["src/components/ui/Code.lua"] = function()
local Code = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local Highlighter = __arkxi_mods.load("src/modules/Highlighter.lua")

local MonochromeCodeTheme = {
	numbers = Color3.fromHex("#E4E4E7"),
	boolean = Color3.fromHex("#F5F5F7"),
	operator = Color3.fromHex("#A1A1AA"),
	lua = Color3.fromHex("#FFFFFF"),
	rbx = Color3.fromHex("#D4D4D8"),
	str = Color3.fromHex("#C4C4CC"),
	comment = Color3.fromHex("#8A8A93"),
	null = Color3.fromHex("#A1A1AA"),
	call = Color3.fromHex("#F5F5F7"),
	self_call = Color3.fromHex("#E4E4E7"),
	local_property = Color3.fromHex("#D4D4D8"),
}

local function BuildCodeTheme(customTheme)
	local merged = {}
	for k, v in next, MonochromeCodeTheme do
		merged[k] = v
	end
	if typeof(customTheme) == "table" then
		for k, v in next, customTheme do
			merged[k] = v
		end
	end
	return merged
end

function Code.New(CodeCfg, Window, Parent, Callback, UIScale)
	local destroyed = false
	local copyResetSeq = 0

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (type(UIScale) == "function" and UIScale())
			or (type(UIScale) == "number" and UIScale)
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local CodeModule = {
		Radius = Window.ElementConfig.UICorner,
		Padding = Window.NewElements and (Window.ElementConfig.UIPadding + 4) or Window.ElementConfig.UIPadding,
		CodeFrame = nil,
	}

	local TextLabel = New("TextLabel", {
		Text = "",
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextColor3 = Color3.fromHex("#F5F5F7"),
		TextTransparency = 0,
		TextSize = CodeCfg.CodeSize or 14,
		TextWrapped = false,
		LineHeight = 1.2,
		RichText = true,
		TextXAlignment = "Left",
		Size = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, CodeModule.Padding + 3),
			PaddingLeft = UDim.new(0, CodeModule.Padding + 3),
			PaddingRight = UDim.new(0, CodeModule.Padding + 3),
			PaddingBottom = UDim.new(0, CodeModule.Padding + 3),
		}),
	})
	TextLabel.Font = Enum.Font.Code

	local ScrollingFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticCanvasSize = CodeCfg.Height ~= nil and "XY" or "X",
		ScrollingDirection = CodeCfg.Height ~= nil and "XY" or "X",
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
		ScrollBarImageTransparency = 0.65,
	}, {
		TextLabel,
	})

	local CopyIconData = Creator.Icon("copy-linear")
	local hasCopyIcon = CopyIconData and CopyIconData[1] and CopyIconData[1] ~= ""
	local CopyButton = CodeCfg.CanCopied
			and New("TextButton", {
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(0, 44, 0, 44),
				Position = UDim2.new(1, -math.max(CodeModule.Padding / 4, 2), 0, math.max(CodeModule.Padding / 4, 2)),
				AnchorPoint = Vector2.new(1, 0),
				Visible = Callback and true or false,
				ZIndex = 6,
			}, {
				Creator.NewRoundFrame(math.max(CodeModule.Radius - 4, 6), "Squircle", {
					ThemeTag = {
						ImageColor3 = "Control",
					},
					ImageColor3 = Color3.fromHex("#222226"),
					ImageTransparency = 0.08,
					Size = UDim2.new(0, 32, 0, 32),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Name = "Button",
					ZIndex = 6,
				}, {
					New("UIScale", {
						Scale = 1,
					}),
					hasCopyIcon and New("ImageLabel", {
						Image = CopyIconData[1],
						ImageRectSize = (CopyIconData[2] and CopyIconData[2].ImageRectSize) or Vector2.new(0, 0),
						ImageRectOffset = (CopyIconData[2] and CopyIconData[2].ImageRectPosition) or Vector2.new(0, 0),
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.new(0, 14, 0, 14),
						ThemeTag = {
							ImageColor3 = "Icon",
						},
						ImageColor3 = Color3.fromHex("#F5F5F7"),
						ImageTransparency = 0.08,
						ZIndex = 7,
					}) or New("TextLabel", {
						Name = "CopyFallback",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0),
						Text = "Cp",
						TextSize = 11,
						FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
						ThemeTag = {
							TextColor3 = "Text",
						},
						TextColor3 = Color3.fromHex("#F5F5F7"),
						ZIndex = 7,
					}),
				}),
			})
		or nil

	local OutlineFrame, OutlineFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageTransparency = 0.25,
		Visible = true,
	})

	local TopbarHeight = math.max(24 + (CodeModule.Padding * 2), 44)
	local TopbarFrame, TopbarFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "Squircle-TL-TR", {
		ThemeTag = {
			ImageColor3 = "Text",
		},
		ImageTransparency = 0.96,
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		Visible = CodeCfg.Title and true or false,
	}, {
		New("TextLabel", {
			Text = CodeCfg.Title or "",
			ThemeTag = {
				TextColor3 = "Text",
			},
			TextTransparency = 0.15,
			TextSize = 15,
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextXAlignment = "Left",
			BackgroundTransparency = 1,
			TextTruncate = "AtEnd",
			Size = UDim2.new(1, CopyButton and -44 or 0, 0, 0),
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, CodeModule.Padding + 3),
			PaddingRight = UDim.new(0, CodeModule.Padding + 3),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, CodeModule.Padding),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
	})

	local CodeFrame, CodeFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "Squircle", {
		ThemeTag = {
			ImageColor3 = "ElementBackground",
		},
		ImageColor3 = Color3.fromHex("#101013"),
		ImageTransparency = 0,
		Size = CodeCfg.Height ~= nil
				and UDim2.new(1, 0, CodeCfg.Height.Scale, CodeCfg.Height.Offset == 0 and -40 or CodeCfg.Height.Offset)
			or UDim2.new(1, 0, 0, 20 + (CodeModule.Padding * 2)),
		AutomaticSize = CodeCfg.Height ~= nil and "None" or "Y",
		Parent = Parent,
	}, {
		OutlineFrame,
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, CodeCfg.Height ~= nil and 1 or 0, 0),
			AutomaticSize = CodeCfg.Height ~= nil and "None" or "Y",
			ZIndex = 2,
		}, {
			TopbarFrame,
			ScrollingFrame,
			New("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = "Vertical",
			}),
		}),
		CopyButton,
	}, nil, true)

	CodeModule.CodeFrame = CodeFrame
	CodeModule.CodeFrameModule = CodeFrameModule
	CodeModule.OutlineFrame = OutlineFrame
	CodeModule.OutlineFrameModule = OutlineFrameModule
	CodeModule.TopbarFrame = TopbarFrame
	CodeModule.TopbarFrameModule = TopbarFrameModule

	local function UpdateHeight()
		if destroyed then
			return
		end
		if CodeCfg.Height ~= nil then
			ScrollingFrame.Size = UDim2.new(1, 0, 1, CodeCfg.Title ~= nil and -TopbarHeight or 0)
		else
			ScrollingFrame.Size = UDim2.new(
				1,
				0,
				0,
				(TextLabel.TextBounds.Y / GetUIScale()) + ((CodeModule.Padding + 3) * 2)
			)
		end
	end

	Creator.AddSignal(TextLabel:GetPropertyChangedSignal("TextBounds"), UpdateHeight)
	Creator.AddSignal(CodeFrame.Destroying, function()
		destroyed = true
	end)

	function CodeModule.Set(code)
		if destroyed then
			return
		end
		TextLabel.Text = Highlighter.run(tostring(code or ""), BuildCodeTheme(CodeCfg.CodeTheme))
	end

	function CodeModule.Destroy()
		if destroyed then
			return
		end
		destroyed = true
		if CodeFrame then
			CodeFrame:Destroy()
		end
	end

	CodeModule.Set(CodeCfg.Code)

	if CopyButton then
		Creator.AddSignal(CopyButton.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Tween(CopyButton.Button, 0.06, { ImageTransparency = 0.84 }):Play()
				Tween(CopyButton.Button.UIScale, 0.06, { Scale = 0.92 }):Play()
			end
		end)
		Creator.AddSignal(CopyButton.InputEnded, function()
			Tween(CopyButton.Button, 0.08, { ImageTransparency = 0.94 }):Play()
			Tween(CopyButton.Button.UIScale, 0.08, { Scale = 1 }):Play()
		end)
		Creator.AddSignal(CopyButton.MouseButton1Click, function()
			if destroyed or not Callback then
				return
			end
			Callback()
			copyResetSeq = copyResetSeq + 1
			local mySeq = copyResetSeq
			local CheckIcon = Creator.Icon("check-read-linear")
			local btn = CopyButton:FindFirstChild("Button")
			local img = btn and btn:FindFirstChild("ImageLabel")
			local fallback = btn and btn:FindFirstChild("CopyFallback")
			if CheckIcon and CheckIcon[1] and CheckIcon[1] ~= "" and img then
				img.Image = CheckIcon[1]
				img.ImageRectSize = (CheckIcon[2] and CheckIcon[2].ImageRectSize) or Vector2.new(0, 0)
				img.ImageRectOffset = (CheckIcon[2] and CheckIcon[2].ImageRectPosition) or Vector2.new(0, 0)
			elseif fallback then
				fallback.Text = "OK"
			end

			task.delay(1, function()
				if destroyed or copyResetSeq ~= mySeq or not CopyButton or not CopyButton.Parent then
					return
				end
				local btnReset = CopyButton:FindFirstChild("Button")
				local imgReset = btnReset and btnReset:FindFirstChild("ImageLabel")
				local fallbackReset = btnReset and btnReset:FindFirstChild("CopyFallback")
				local CopyIcon = Creator.Icon("copy-linear")
				if imgReset and CopyIcon and CopyIcon[1] and CopyIcon[1] ~= "" then
					imgReset.Image = CopyIcon[1]
					imgReset.ImageRectSize = (CopyIcon[2] and CopyIcon[2].ImageRectSize) or Vector2.new(0, 0)
					imgReset.ImageRectOffset = (CopyIcon[2] and CopyIcon[2].ImageRectPosition) or Vector2.new(0, 0)
				elseif fallbackReset then
					fallbackReset.Text = "Cp"
				end
			end)
		end)
	end

	return CodeModule
end

return Code
end

__arkxi_mods.defs["src/elements/Code.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local CodeComponent = __arkxi_mods.load("src/components/ui/Code.lua")

local Element = {}

function Element:New(Config)
	local Code = {
		__type = "Code",
		Title = Config.Title,
		Code = Config.Code,
		CodeSize = Config.CodeSize or 14,
		Height = Config.Height,
		CodeTheme = Config.CodeTheme,
		Locked = false,
		CanCopied = Config.CanCopied ~= false,
		OnCopy = Config.OnCopy,

		Index = Config.Index,
	}

	local CanCallback = not Code.Locked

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

	local CodeElement = CodeComponent.New(Code, Config.Window, Config.Parent, function()
		if CanCallback then
			local NewTitle = Code.Title or "code"
			local success, result = pcall(function()
				if setclipboard then
					setclipboard(Code.Code)
				elseif toclipboard then
					toclipboard(Code.Code)
				else
					error("Clipboard API unavailable")
				end

				if Code.OnCopy then
					Code.OnCopy()
				end
			end)
			if not success then
				Config.ArkxiUI:Notify({
					Title = "Error",
					Content = "The " .. NewTitle .. " is not copied. Error: " .. tostring(result),
					Icon = "close-circle-linear",
					Duration = 5,
				})
			end
		end
	end, GetUIScale)

	function Code:SetCode(code)
		CodeElement.Set(code)
		Code.Code = code
	end

	function Code:Set(code)
		return Code.SetCode(code)
	end

	function Code:Destroy()
		if CodeElement and CodeElement.Destroy then
			CodeElement.Destroy()
		end
	end

	function Code.UpdateShape(Tab)
		if Config.Window.NewElements and Tab and Tab.Elements then
			local newShape = Creator:GetElementPosition(
				Tab.Elements,
				Code.Index,
				Config.ParentType == "HStack" or Config.ParentType == "Group"
			)

			if newShape and CodeElement.CodeFrameModule then
				CodeElement.CodeFrameModule:SetType(newShape)
				if CodeElement.TopbarFrameModule then
					CodeElement.TopbarFrameModule:SetType(
						table.find({ "Squircle-BL-BR", "SquircleH-BL-BR" }, newShape) ~= nil and "Square" or newShape
					)
				end
			end
		end
	end

	Code.UIElements = { Main = CodeElement.CodeFrame }
	Code.ElementFrame = CodeElement.CodeFrame

	return Code.__type, Code
end

return Element
end

__arkxi_mods.defs["src/elements/Colorpicker.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))

local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New
local CreateInput = __arkxi_mods.load("src/components/ui/Input.lua").New

local Element = {
	UICorner = 9,
}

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

local function ToGuiPosition(inputPos, screenGui)
	local y = inputPos.Y
	if screenGui and screenGui.IgnoreGuiInset then
		y = y + GetGuiInsetTop()
	end
	return Vector2.new(inputPos.X, y)
end

local function ResolveScreenGui(inst, fallback)
	local sg = nil
	if inst and inst.FindFirstAncestorOfClass then
		pcall(function()
			sg = inst:FindFirstAncestorOfClass("ScreenGui")
		end)
	end
	return sg or fallback
end

local function ClampNumber(val, min, max)
	return math.clamp(tonumber(val) or 0, min, max)
end

local function ToRGB(color)
	return {
		R = math.floor(color.R * 255 + 0.5),
		G = math.floor(color.G * 255 + 0.5),
		B = math.floor(color.B * 255 + 0.5),
	}
end

function Element:Colorpicker(Config, Window, ArkxiUI, OnApply)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title,
		Desc = Config.Desc,
		Default = Config.Value or Config.Default or Color3.fromHex("#F5F5F7"),
		Callback = Config.Callback,
		Transparency = Config.Transparency,
		UIElements = {},
		TextPadding = 10,
	}

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (ArkxiUI and ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local Connections = {}
	local ActiveSlider = nil
	local activeInput = nil
	local cleanedUp = false
	local IsTransparency = Colorpicker.Transparency ~= nil
	local CurInput = ArkxiUI.GenerateGUID()
	local ScrollingFrameParent = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame
	local prevScrollingEnabled = nil

	local function RestoreTabScroll()
		if prevScrollingEnabled ~= nil then
			if ScrollingFrameParent and ScrollingFrameParent.Parent then
				ScrollingFrameParent.ScrollingEnabled = prevScrollingEnabled
			end
			prevScrollingEnabled = nil
		end
	end

	local function ResolveAlpha(transparencyOverride)
		local alpha = Colorpicker.Transparency
		if alpha == nil then
			alpha = transparencyOverride
		end
		if alpha == nil then
			alpha = 0
		end
		return math.clamp(alpha, 0, 1)
	end

	local function CleanupConnections()
		if cleanedUp then
			return
		end
		cleanedUp = true
		ActiveSlider = nil
		activeInput = nil
		Config.IsShowed = false
		RestoreTabScroll()
		if ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
		for i = #Connections, 1, -1 do
			local conn = Connections[i]
			Connections[i] = nil
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
	end

	local function Track(conn)
		if conn then
			table.insert(Connections, conn)
		end
		return conn
	end

	function Colorpicker:SetHSVFromRGB(Color)
		local H, S, V = Color3.toHSV(Color)
		Colorpicker.Hue = H
		Colorpicker.Sat = S
		Colorpicker.Vib = V
	end

	Colorpicker:SetHSVFromRGB(Colorpicker.Default)

	local ColorpickerModule = __arkxi_mods.load("src/components/window/Dialog.lua")
	local ColorpickerFrame = ColorpickerModule.Create(nil, "Dialog", Window, ArkxiUI, Window.UIElements.Main.Main)

	Colorpicker.ColorpickerFrame = ColorpickerFrame

	local padding = ColorpickerFrame.UIPadding or 14
	local dialogW = IsTransparency and 372 or 342
	local contentH = 216
	local buttonsY = 222
	local buttonsH = 36
	local outerW = dialogW + padding * 2
	local outerH = buttonsY + buttonsH + padding * 2
	local inputsX = IsTransparency and 204 or 182
	local inputsW = dialogW - inputsX

	ColorpickerFrame.UIElements.Main.AutomaticSize = "None"
	ColorpickerFrame.UIElements.Main.Size = UDim2.fromOffset(outerW, outerH)
	if ColorpickerFrame.UIElements.MainContainer then
		ColorpickerFrame.UIElements.MainContainer.AutomaticSize = "None"
		ColorpickerFrame.UIElements.MainContainer.Size = UDim2.fromOffset(outerW, outerH)
	end

	local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib

	Colorpicker.UIElements.Title = New("TextLabel", {
		Text = Colorpicker.Title or "Colorpicker",
		TextSize = 16,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextXAlignment = "Left",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromOffset(dialogW, 24),
		Position = UDim2.fromOffset(0, 0),
		AutomaticSize = "None",
		ThemeTag = {
			TextColor3 = "Text",
		},
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	})

	local SatCursor = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(Sat, 0, 1 - Vib, 0),
		BackgroundColor3 = Colorpicker.Default,
		ZIndex = 3,
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local SatVibMap = New("ImageLabel", {
		Size = UDim2.fromOffset(148, 148),
		Position = UDim2.fromOffset(0, 32),
		Image = "rbxassetid://4155801252",
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
		BackgroundTransparency = 0,
		Active = true,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		Creator.NewRoundFrame(8, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 2,
		}),
		SatCursor,
	})
	Colorpicker.UIElements.SatVibMap = SatVibMap

	Colorpicker.UIElements.Inputs = New("Frame", {
		Size = UDim2.fromOffset(inputsW, contentH - 32),
		Position = UDim2.fromOffset(inputsX, 32),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			FillDirection = "Vertical",
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local initialAlpha = ResolveAlpha(Colorpicker.Transparency)

	local OldColorFrame = New("Frame", {
		BackgroundColor3 = Colorpicker.Default,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = initialAlpha,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
	})

	New("ImageLabel", {
		Image = "rbxassetid://14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(78, 188),
		Size = UDim2.fromOffset(70, 22),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		Creator.NewRoundFrame(6, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 2,
		}),
		OldColorFrame,
	})

	local NewDisplayFrame = New("Frame", {
		BackgroundColor3 = Colorpicker.Default,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = initialAlpha,
		ZIndex = 2,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
	})

	New("ImageLabel", {
		Image = "rbxassetid://14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 188),
		Size = UDim2.fromOffset(70, 22),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		Creator.NewRoundFrame(6, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.25,
			ZIndex = 3,
		}),
		NewDisplayFrame,
	})

	local SequenceTable = {}
	for i = 0, 10 do
		local c = i / 10
		table.insert(SequenceTable, ColorSequenceKeypoint.new(c, Color3.fromHSV(c, 1, 1)))
	end

	local HueDragHolder = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	})

	local HueDrag = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, Hue, 0),
		Parent = HueDragHolder,
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local HueHitbox = New("Frame", {
		Size = UDim2.new(0, 32, 1, 12),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 5,
		Name = "HueHitbox",
	})

	local HueSlider = New("Frame", {
		Size = UDim2.fromOffset(10, 148),
		Position = UDim2.fromOffset(158, 32),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Thickness = 1,
			Transparency = 0.35,
			Color = Color3.fromHex("#2E2E33"),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		New("UIGradient", {
			Color = ColorSequence.new(SequenceTable),
			Rotation = 90,
		}),
		HueDragHolder,
		HueHitbox,
	})
	Colorpicker.UIElements.Hue = HueSlider

	local function CreateNewInput(Title, Value)
		local InputFrame = CreateInput(Title, nil, Colorpicker.UIElements.Inputs, nil, nil, nil, 7, nil, true)

		New("TextLabel", {
			BackgroundTransparency = 1,
			TextTransparency = 0.3,
			TextSize = 11,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			AutomaticSize = "XY",
			ThemeTag = {
				TextColor3 = "Placeholder",
			},
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			ZIndex = 3,
			Parent = InputFrame.Frame,
			Text = Title,
		})

		local surface = InputFrame.Frame and InputFrame.Frame.Frame
		if surface and surface.FindFirstChild then
			local outline = surface:FindFirstChild("Outline")
			if outline then
				outline.Transparency = 0
				outline.Color = Color3.fromHex("#2E2E33")
			end
		end
		if surface and surface.FindFirstChildOfClass then
			local inPad = surface:FindFirstChildOfClass("UIPadding")
			if inPad then
				inPad.PaddingLeft = UDim.new(0, 10)
				inPad.PaddingRight = UDim.new(0, 28)
			end
		end

		local textBox = InputFrame.Frame.Frame.TextBox
		textBox.TextSize = 12
		textBox.Text = tostring(Value)
		InputFrame.Size = UDim2.fromOffset(inputsW, 28)

		return InputFrame
	end

	local initRGB = ToRGB(Colorpicker.Default)
	local HexInput = CreateNewInput("Hex", "#" .. Colorpicker.Default:ToHex())
	local RedInput = CreateNewInput("R", initRGB.R)
	local GreenInput = CreateNewInput("G", initRGB.G)
	local BlueInput = CreateNewInput("B", initRGB.B)
	local AlphaInput
	if IsTransparency then
		AlphaInput = CreateNewInput("A", math.floor((1 - initialAlpha) * 100 + 0.5) .. "%")
	end

	local ButtonsContent = New("Frame", {
		Size = UDim2.fromOffset(dialogW, buttonsH),
		AutomaticSize = "None",
		Position = UDim2.fromOffset(0, buttonsY),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
		LayoutOrder = 4,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Center",
		}),
	})
	Colorpicker.UIElements.Buttons = ButtonsContent

	local Buttons = {
		{
			Title = "Cancel",
			Variant = "Secondary",
			Callback = function()
				CleanupConnections()
			end,
		},
		{
			Title = "Apply",
			Variant = "Primary",
			Callback = function()
				local chosenColor = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
				local chosenAlpha = IsTransparency and ResolveAlpha() or nil
				CleanupConnections()
				if OnApply then
					OnApply(chosenColor, chosenAlpha)
				end
			end,
		},
	}

	for _, Button in next, Buttons do
		local ButtonFrame = CreateButton(
			Button.Title,
			Button.Icon,
			Button.Callback,
			Button.Variant,
			ButtonsContent,
			ColorpickerFrame,
			true
		)
		ButtonFrame.Size = UDim2.new(0.5, -4, 0, buttonsH)
		ButtonFrame.AutomaticSize = "None"
		if ButtonFrame.FindFirstChildOfClass then
			local constraint = ButtonFrame:FindFirstChildOfClass("UISizeConstraint")
			if constraint then
				constraint.MinSize = Vector2.new(44, buttonsH)
			end
		end
	end

	local TransparencySlider, TransparencyDrag, TransparencyColor, TransparencyHitbox
	if IsTransparency then
		local TransparencyDragHolder = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		})

		TransparencyDrag = New("ImageLabel", {
			Size = UDim2.new(0, 14, 0, 14),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 1 - initialAlpha, 0),
			BackgroundColor3 = Colorpicker.Default,
			Parent = TransparencyDragHolder,
		}, {
			New("UIStroke", {
				Thickness = 2,
				Transparency = 0.1,
				ThemeTag = {
					Color = "Text",
				},
			}),
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		})

		TransparencyColor = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Colorpicker.Default,
		}, {
			New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Rotation = 270,
			}),
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		})

		TransparencyHitbox = New("Frame", {
			Size = UDim2.new(0, 32, 1, 12),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = 5,
			Name = "TransparencyHitbox",
		})

		TransparencySlider = New("Frame", {
			Size = UDim2.fromOffset(10, 148),
			Position = UDim2.fromOffset(180, 32),
			Parent = ColorpickerFrame.UIElements.Main,
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.35,
				Color = Color3.fromHex("#2E2E33"),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			New("ImageLabel", {
				Image = "rbxassetid://14204231522",
				ImageTransparency = 0.45,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
			TransparencyColor,
			TransparencyDragHolder,
			TransparencyHitbox,
		})
		Colorpicker.UIElements.Transparency = TransparencySlider
	end

	function Colorpicker:Round(Number, Factor)
		if Factor == 0 then
			return math.floor(Number + 0.5)
		end
		local s = tostring(Number)
		local dot = s:find("%.")
		return dot and tonumber(s:sub(1, dot + Factor)) or Number
	end

	function Colorpicker:Update(color, transparency)
		if color then
			Hue, Sat, Vib = Color3.toHSV(color)
			Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = Hue, Sat, Vib
		else
			Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
		end

		local currentColor = Color3.fromHSV(Hue, Sat, Vib)
		local rgb = ToRGB(currentColor)

		SatVibMap.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		SatCursor.Position = UDim2.new(Sat, 0, 1 - Vib, 0)
		SatCursor.BackgroundColor3 = currentColor
		NewDisplayFrame.BackgroundColor3 = currentColor
		HueDrag.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		HueDrag.Position = UDim2.new(0.5, 0, Hue, 0)

		HexInput.Frame.Frame.TextBox.Text = "#" .. currentColor:ToHex()
		RedInput.Frame.Frame.TextBox.Text = tostring(rgb.R)
		GreenInput.Frame.Frame.TextBox.Text = tostring(rgb.G)
		BlueInput.Frame.Frame.TextBox.Text = tostring(rgb.B)

		if (transparency ~= nil or IsTransparency) and TransparencyColor and TransparencyDrag and AlphaInput then
			local alpha = ResolveAlpha(transparency)
			NewDisplayFrame.BackgroundTransparency = alpha
			TransparencyColor.BackgroundColor3 = currentColor
			TransparencyDrag.BackgroundColor3 = currentColor
			TransparencyDrag.BackgroundTransparency = alpha
			TransparencyDrag.Position = UDim2.new(0.5, 0, 1 - alpha, 0)
			AlphaInput.Frame.Frame.TextBox.Text = tostring(Colorpicker:Round((1 - alpha) * 100, 0)) .. "%"
		end
	end

	Colorpicker:Update(Colorpicker.Default, Colorpicker.Transparency)

	local function GetRGB()
		local val = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
		return ToRGB(val)
	end

	Track(Creator.AddSignal(HexInput.Frame.Frame.TextBox.FocusLost, function(Enter)
		if Enter then
			local hex = HexInput.Frame.Frame.TextBox.Text:gsub("#", "")
			local Success, Result = pcall(Color3.fromHex, hex)
			if Success and typeof(Result) == "Color3" then
				Colorpicker:SetHSVFromRGB(Result)
				Colorpicker:Update()
			end
		end
	end))

	local function updateColorFromInput(inputBox, component)
		Track(Creator.AddSignal(inputBox.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = inputBox.Frame.Frame.TextBox
				local current = GetRGB()
				local clamped = math.floor(ClampNumber(textBox.Text, 0, 255) + 0.5)
				textBox.Text = tostring(clamped)

				current[component] = clamped
				local Result = Color3.fromRGB(current.R, current.G, current.B)
				Colorpicker:SetHSVFromRGB(Result)
				Colorpicker:Update()
			end
		end))
	end

	updateColorFromInput(RedInput, "R")
	updateColorFromInput(GreenInput, "G")
	updateColorFromInput(BlueInput, "B")

	if IsTransparency and AlphaInput then
		Track(Creator.AddSignal(AlphaInput.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = AlphaInput.Frame.Frame.TextBox
				local raw = tostring(textBox.Text):gsub("%%", "")
				local clamped = ClampNumber(raw, 0, 100)
				Colorpicker.Transparency = 1 - (clamped * 0.01)
				Colorpicker:Update(nil, Colorpicker.Transparency)
			end
		end))
	end

	local function UpdateSatVib(pos)
		local MinX = SatVibMap.AbsolutePosition.X
		local Width = math.max(SatVibMap.AbsoluteSize.X, 1)
		local MinY = SatVibMap.AbsolutePosition.Y
		local Height = math.max(SatVibMap.AbsoluteSize.Y, 1)

		local clampedX = math.clamp(pos.X, MinX, MinX + Width)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Sat = (clampedX - MinX) / Width
		Colorpicker.Vib = 1 - ((clampedY - MinY) / Height)
		Colorpicker:Update()
	end

	local function UpdateHue(pos)
		local MinY = HueSlider.AbsolutePosition.Y
		local Height = math.max(HueSlider.AbsoluteSize.Y, 1)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Hue = (clampedY - MinY) / Height
		Colorpicker:Update()
	end

	local function UpdateTransparency(pos)
		if not TransparencySlider then
			return
		end
		local MinY = TransparencySlider.AbsolutePosition.Y
		local Height = math.max(TransparencySlider.AbsoluteSize.Y, 1)
		local clampedY = math.clamp(pos.Y, MinY, MinY + Height)

		Colorpicker.Transparency = 1 - ((clampedY - MinY) / Height)
		Colorpicker:Update()
	end

	local function BeginSliderDrag(sliderName, input, updater)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if ArkxiUI.CurrentInput and ArkxiUI.CurrentInput ~= CurInput then
			return
		end
		if ActiveSlider and ActiveSlider ~= sliderName then
			return
		end
		ArkxiUI.CurrentInput = CurInput
		ActiveSlider = sliderName
		activeInput = input
		if ScrollingFrameParent and ScrollingFrameParent.Parent then
			if prevScrollingEnabled == nil then
				prevScrollingEnabled = ScrollingFrameParent.ScrollingEnabled
			end
			ScrollingFrameParent.ScrollingEnabled = false
		end
		local sg = ResolveScreenGui(ColorpickerFrame.UIElements.Main, ArkxiUI.ScreenGui)
		updater(ToGuiPosition(input.Position, sg))
	end

	Track(Creator.AddSignal(UserInputService.InputChanged, function(input)
		if not ActiveSlider then
			return
		end
		local isTouchDrag = activeInput and activeInput.UserInputType == Enum.UserInputType.Touch
		if isTouchDrag then
			if input.UserInputType ~= Enum.UserInputType.Touch or input ~= activeInput then
				return
			end
		else
			if input.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
		end

		local sg = ResolveScreenGui(ColorpickerFrame.UIElements.Main, ArkxiUI.ScreenGui)
		local guiPos = ToGuiPosition(input.Position, sg)
		if ActiveSlider == "SatVib" then
			UpdateSatVib(guiPos)
		elseif ActiveSlider == "Hue" then
			UpdateHue(guiPos)
		elseif ActiveSlider == "Transparency" then
			UpdateTransparency(guiPos)
		end
	end))

	Track(Creator.AddSignal(SatVibMap.InputBegan, function(input)
		BeginSliderDrag("SatVib", input, UpdateSatVib)
	end))

	Track(Creator.AddSignal(HueHitbox.InputBegan, function(input)
		BeginSliderDrag("Hue", input, UpdateHue)
	end))

	if TransparencyHitbox then
		Track(Creator.AddSignal(TransparencyHitbox.InputBegan, function(input)
			BeginSliderDrag("Transparency", input, UpdateTransparency)
		end))
	end

	Track(Creator.AddSignal(UserInputService.InputEnded, function(input)
		if not ActiveSlider then
			return
		end
		local isTouchDrag = activeInput and activeInput.UserInputType == Enum.UserInputType.Touch
		local matched = isTouchDrag
			and (input.UserInputType == Enum.UserInputType.Touch and input == activeInput)
			or (not isTouchDrag and input.UserInputType == Enum.UserInputType.MouseButton1)
		if not matched then
			return
		end
		ActiveSlider = nil
		activeInput = nil
		RestoreTabScroll()
		if ArkxiUI.CurrentInput == CurInput then
			ArkxiUI.CurrentInput = nil
		end
	end))

	Track(Creator.AddSignal(ColorpickerFrame.UIElements.Main.Destroying, function()
		RestoreTabScroll()
		CleanupConnections()
	end))

	if ColorpickerFrame.OnClose then
		ColorpickerFrame:OnClose(CleanupConnections)
	end

	return Colorpicker
end

function Element:New(Config)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title or "Colorpicker",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Default = Config.Default or Color3.fromHex("#F5F5F7"),
		Callback = Config.Callback or function() end,
		UIScale = Config.UIScale,
		Transparency = Config.Transparency,
		Tab = Config.Tab,
		UIElements = {},
		IsShowed = false,
	}

	local CanCallback = true

	Colorpicker.ColorpickerFrame = __arkxi_mods.load("src/components/window/Element.lua")({
		Title = Colorpicker.Title,
		Desc = Colorpicker.Desc,
		Parent = Config.Parent,
		TextOffset = 48,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Colorpicker,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local Swatch = Creator.NewRoundFrame(Element.UICorner, "Squircle", {
		ImageTransparency = Colorpicker.Transparency or 0,
		Active = false,
		ImageColor3 = Colorpicker.Default,
		Parent = Colorpicker.ColorpickerFrame.UIElements.Main,
		Size = UDim2.new(0, 26, 0, 26),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ZIndex = 2,
	}, {
		Creator.NewRoundFrame(Element.UICorner, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.2,
		}),
	})

	local SwatchHitbox = New("TextButton", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
		Name = "SwatchHitbox",
		Parent = Swatch,
	})

	Colorpicker.UIElements.Colorpicker = Swatch

	function Colorpicker:Lock()
		Colorpicker.Locked = true
		CanCallback = false
		return Colorpicker.ColorpickerFrame:Lock(Colorpicker.LockedTitle)
	end
	function Colorpicker:Unlock()
		Colorpicker.Locked = false
		CanCallback = true
		return Colorpicker.ColorpickerFrame:Unlock()
	end

	if Colorpicker.Locked then
		Colorpicker:Lock()
	end

	function Colorpicker:Update(Color, Transparency)
		if Color then
			Colorpicker.Default = Color
			Swatch.ImageColor3 = Color
		end
		if Transparency ~= nil then
			Colorpicker.Transparency = Transparency
			Swatch.ImageTransparency = Transparency
		else
			Swatch.ImageTransparency = Colorpicker.Transparency or 0
		end
	end

	function Colorpicker:Set(c, t)
		return Colorpicker:Update(c, t)
	end

	Creator.AddSignal(SwatchHitbox.MouseButton1Click, function()
		if CanCallback and not Colorpicker.IsShowed then
			Colorpicker.IsShowed = true

			Element:Colorpicker(Colorpicker, Config.Window, Config.ArkxiUI, function(color, transparency)
				Colorpicker:Update(color, transparency)
				Creator.SafeCallback(Colorpicker.Callback, color, transparency)
			end).ColorpickerFrame:Open()
		end
	end)

	return Colorpicker.__type, Colorpicker
end

return Element
end

__arkxi_mods.defs["src/elements/Status.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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
end

__arkxi_mods.defs["src/elements/Log.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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
end

__arkxi_mods.defs["src/elements/ButtonRow.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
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
end

__arkxi_mods.defs["src/elements/ThemeManager.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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
end

__arkxi_mods.defs["src/elements/ConfigManager.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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
end

__arkxi_mods.defs["src/elements/SettingsPanel.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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
end

__arkxi_mods.defs["src/elements/Section.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local okGuiService, GuiService = pcall(function()
	return cloneref(game:GetService("GuiService"))
end)
if not okGuiService then
	GuiService = nil
end

local Element = {}

local POPOUT_BTN_SIZE = 32
local FLOATING_HEADER_H = 40
local FLOATING_ZINDEX = 200
local FLOATING_MIN_W = 240
local FLOATING_MAX_W = 440
local FLOATING_MIN_BODY_H = 64
local FLOATING_MARGIN = 8

local function clampNum(val, minVal, maxVal)
	if val < minVal then
		return minVal
	end
	if val > maxVal then
		return maxVal
	end
	return val
end

local function roundInt(val)
	return math.floor(val + 0.5)
end

local function getTopInset()
	if not GuiService then
		return 0
	end
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	if ok and typeof(inset) == "Vector2" then
		return math.max(inset.Y, 0)
	end
	return 0
end

local function getViewportSize()
	local ok, vp = pcall(function()
		local cam = workspace and workspace.CurrentCamera
		return cam and cam.ViewportSize
	end)
	if ok and typeof(vp) == "Vector2" and vp.X > 0 and vp.Y > 0 then
		return vp
	end
	return Vector2.new(1280, 720)
end

local function supportsGroupTransparency(obj)
	if not obj then
		return false
	end
	local okIs, isCg = pcall(function()
		return obj:IsA("CanvasGroup")
	end)
	if not okIs or not isCg then
		return false
	end
	local okProp, val = pcall(function()
		return obj.GroupTransparency
	end)
	return okProp and type(val) == "number"
end

local function setGroupTransparency(obj, val)
	if not supportsGroupTransparency(obj) then
		return
	end
	pcall(function()
		obj.GroupTransparency = val
	end)
end

local function createContentContainer(props, children)
	local cgProps = {}
	for k, v in pairs(props) do
		cgProps[k] = v
	end
	cgProps.GroupTransparency = 1
	local ok, obj = pcall(New, "CanvasGroup", cgProps, children)
	if ok and obj then
		return obj
	end
	return New("Frame", props, children)
end

local function buildPopOutGlyph()
	local function bar(w, h, ox, oy, rot)
		return New("Frame", {
			Size = UDim2.new(0, w, 0, h),
			Position = UDim2.new(0.5, ox, 0.5, oy),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = rot or 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
		})
	end
	return New("Frame", {
		Name = "PopOutGlyph",
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		bar(10, 1.5, -1, 5), -- bottom
		bar(1.5, 10, -5.5, 0.5), -- left
		bar(5, 1.5, -3.5, -4), -- top-left stub
		bar(1.5, 5, 3.5, 3), -- right-bottom stub
		bar(7, 1.5, 2.5, -2.5, -45), -- diagonal arrow shaft
		bar(4.5, 1.5, 3.5, -5), -- arrow head top
		bar(1.5, 4.5, 5, -3.5), -- arrow head right
	})
end

local function buildGripDots(zIndex)
	local dots = {}
	for row = 0, 2 do
		for col = 0, 1 do
			table.insert(dots, New("Frame", {
				Size = UDim2.new(0, 2.5, 0, 2.5),
				Position = UDim2.new(0.5, col == 0 and -3 or 3, 0.5, (row - 1) * 4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
				BackgroundTransparency = 0.25,
				ZIndex = zIndex,
				ThemeTag = { BackgroundColor3 = "TextSecondary" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}))
		end
	end
	return New("Frame", {
		Name = "GripDots",
		Size = UDim2.new(0, 12, 0, 16),
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, dots)
end

local function safeDisconnectList(list)
	for i = #list, 1, -1 do
		local c = list[i]
		list[i] = nil
		if c then
			Creator.RemoveSignal(c)
		end
	end
end

local function purgeCreatorRefs(root)
	if not root then
		return
	end
	local objects = Creator.Objects
	local fontObjects = Creator.FontObjects
	if not objects and not fontObjects then
		return
	end
	local function purgeOne(obj)
		if not obj then
			return
		end
		if objects then
			objects[obj] = nil
		end
		if fontObjects then
			fontObjects[obj] = nil
		end
	end
	local function walkChildren(node)
		purgeOne(node)
		local okCh, children = pcall(function()
			return node:GetChildren()
		end)
		if okCh and type(children) == "table" then
			for _, ch in ipairs(children) do
				walkChildren(ch)
			end
		end
	end
	local okDesc, desc = pcall(function()
		return root:GetDescendants()
	end)
	if okDesc and type(desc) == "table" then
		purgeOne(root)
		for _, d in ipairs(desc) do
			purgeOne(d)
		end
	else
		walkChildren(root)
	end
end

function Element:New(Config)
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

	local function isReducedMotion()
		return (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) == true
	end

	local Section = {
		__type = "Section",
		Title = Config.Title or "Section",
		Desc = Config.Desc,
		Icon = Config.Icon,
		IconThemed = Config.IconThemed,
		TextXAlignment = Config.TextXAlignment or "Left",
		TextSize = Config.TextSize or 17,
		DescTextSize = Config.DescTextSize or 13,
		Box = Config.Box or false,
		BoxBorder = Config.BoxBorder or false,
		FontWeight = Config.FontWeight or Enum.FontWeight.SemiBold,
		DescFontWeight = Config.DescFontWeight or Enum.FontWeight.Regular,
		TextTransparency = Config.TextTransparency or 0.04,
		DescTextTransparency = Config.DescTextTransparency or 0.35,
		Opened = Config.Opened or false,
		PopOutEnabled = (Config.PopOut == true),
		UIElements = {},

		HeaderSize = math.max(Config.HeaderSize or 48, 44),
		IconSize = 20,
		Padding = 10,

		Elements = {},
		Expandable = false,
	}

	local Icon
	local Main
	local TitleContainer
	local PopOutBtn
	local destroyed = false
	local deferredDone = false
	local collapseGen = 0
	local poppedOut = false
	local popOutState = nil
	local conns = {}
	local popOutConns = {}

	local function trackConn(sig, fn)
		if not sig then
			return nil
		end
		local c = Creator.AddSignal(sig, fn)
		conns[#conns + 1] = c
		return c
	end

	local function trackPopOutConn(sig, fn)
		if not sig then
			return nil
		end
		local c = Creator.AddSignal(sig, fn)
		popOutConns[#popOutConns + 1] = c
		return c
	end

	local function clearPopOutConns()
		safeDisconnectList(popOutConns)
	end

	local function clearAllConns()
		clearPopOutConns()
		safeDisconnectList(conns)
	end

	local ChevronIconData = Creator.Icon("alt-arrow-down-linear")
	local ChevronRotateTarget
	local ChevronIconFrame
	if ChevronIconData and ChevronIconData[1] and ChevronIconData[1] ~= "" then
		local img = New("ImageLabel", {
			Name = "ImageLabel",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = ChevronIconData[1],
			ImageRectSize = (ChevronIconData[2] and ChevronIconData[2].ImageRectSize) or Vector2.new(0, 0),
			ImageRectOffset = (ChevronIconData[2] and ChevronIconData[2].ImageRectPosition) or Vector2.new(0, 0),
			ThemeTag = {
				ImageTransparency = "SectionExpandIconTransparency",
				ImageColor3 = "SectionExpandIcon",
			},
		})
		ChevronRotateTarget = img
		ChevronIconFrame = New("Frame", {
			Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize),
			BackgroundTransparency = 1,
			Visible = false,
			LayoutOrder = 4,
		}, { img })
	else
		ChevronIconFrame = New("Frame", {
			Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize),
			BackgroundTransparency = 1,
			Visible = false,
			LayoutOrder = 4,
		}, {
			New("Frame", {
				Size = UDim2.new(0, 6, 0, 1.5),
				Position = UDim2.new(0.5, -2, 0.5, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = 45,
				BorderSizePixel = 0,
				ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			}),
			New("Frame", {
				Size = UDim2.new(0, 6, 0, 1.5),
				Position = UDim2.new(0.5, 2, 0.5, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = -45,
				BorderSizePixel = 0,
				ThemeTag = { BackgroundColor3 = "SectionExpandIcon" },
				BackgroundColor3 = Color3.fromHex("#A1A1AA"),
			}),
		})
		ChevronRotateTarget = ChevronIconFrame
	end

	local function UpdateTitleSize()
		if not TitleContainer then
			return
		end
		local offset = 0
		if Icon then
			offset = offset - (Section.IconSize + 8)
		end
		if PopOutBtn and PopOutBtn.Visible then
			offset = offset - (POPOUT_BTN_SIZE + 8)
		end
		if ChevronIconFrame.Visible then
			offset = offset - (Section.IconSize + 8)
		end
		TitleContainer.Size = UDim2.new(1, offset, 0, 0)
	end

	function Section:SetIcon(i)
		Section.Icon = i or nil
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if i then
			local folder = (Config.Window and Config.Window.Folder) or "ArkxiUI"
			Icon = Creator.Image(
				i,
				i .. ":" .. Section.Title,
				0,
				folder,
				Section.__type,
				true,
				Section.IconThemed,
				"SectionIcon"
			)
			Icon.Size = UDim2.new(0, Section.IconSize, 0, Section.IconSize)
			Icon.LayoutOrder = 1
			if Main and Main.Outline and Main.Outline.Top then
				Icon.Parent = Main.Outline.Top
			end
		end
		UpdateTitleSize()
	end

	if Section.Icon then
		Section:SetIcon(Section.Icon)
	end

	TitleContainer = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			HorizontalAlignment = Section.TextXAlignment,
			VerticalAlignment = "Center",
			Padding = UDim.new(0, 3),
		}),
	})

	local TitleFrame, DescFrame

	local function createTitle(Text, Type)
		return New("TextLabel", {
			BackgroundTransparency = 1,
			TextXAlignment = Section.TextXAlignment,
			AutomaticSize = "Y",
			TextSize = Type == "Title" and Section.TextSize or Section.DescTextSize,
			TextTransparency = Type == "Title" and Section.TextTransparency or Section.DescTextTransparency,
			ThemeTag = {
				TextColor3 = Type == "Title" and "Text" or "Placeholder",
			},
			FontFace = Font.new(Creator.Font, Type == "Title" and Section.FontWeight or Section.DescFontWeight),
			Text = Text,
			Size = UDim2.new(1, 0, 0, 0),
			TextWrapped = true,
			Parent = TitleContainer,
		})
	end

	TitleFrame = createTitle(Section.Title, "Title")
	if Section.Desc then
		DescFrame = createTitle(Section.Desc, "Desc")
	end

	local ContentContainer = createContentContainer({
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		Name = "Content",
		Visible = false,
		ClipsDescendants = true,
		Position = UDim2.new(0, 0, 0, Section.HeaderSize + 10),
	}, {
		Section.Box and New("UIPadding", {
			PaddingLeft = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
			PaddingRight = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
			PaddingBottom = UDim.new(0, Config.Window.ElementConfig.UIPadding / 1.5),
		}) or nil,
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, Config.Tab.Gap),
			VerticalAlignment = "Top",
		}),
	})

	Main = Creator.NewRoundFrame(Config.Window.ElementConfig.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = Config.Parent,
		AutomaticSize = "Y",
		ThemeTag = {
			ImageTransparency = Section.Box and "SectionBoxBackgroundTransparency" or nil,
			ImageColor3 = "SectionBoxBackground",
		},
		ImageTransparency = not Section.Box and 1 or nil,
	}, {
		Creator.NewRoundFrame(math.max(Config.Window.ElementConfig.UICorner - 1, 6), "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "SectionBoxBorder",
			},
			ImageTransparency = Section.Box and Section.BoxBorder and 0.45 or 1,
			Name = "Outline",
			ClipsDescendants = true,
		}, {
			New("TextButton", {
				Size = UDim2.new(1, 0, 0, Section.Expandable and 0 or (not DescFrame and Section.HeaderSize or 0)),
				BackgroundTransparency = 1,
				AutomaticSize = (not Section.Expandable or DescFrame) and "Y" or nil,
				Text = "",
				Name = "Top",
				AutoButtonColor = false,
			}, {
				Section.Box and New("UIPadding", {
					PaddingTop = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingLeft = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingRight = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
					PaddingBottom = UDim.new(
						0,
						Config.Window.ElementConfig.UIPadding + (Config.Window.NewElements and 4 or 0)
					),
				}) or nil,
				Icon,
				TitleContainer,
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Left",
				}),
				ChevronIconFrame,
			}),
			ContentContainer,
		}),
	})

	Section.ElementFrame = Main

	local function getHeaderHeight(scale)
		local absY = (Main.Outline.Top.AbsoluteSize and Main.Outline.Top.AbsoluteSize.Y) or 0
		if absY > 0 then
			return absY / scale
		end
		return DescFrame and (Section.HeaderSize + 18) or Section.HeaderSize
	end

	local function getContentHeight(scale)
		local content = Main.Outline.Content
		local absY = (content.AbsoluteSize and content.AbsoluteSize.Y) or 0
		local layout = content:FindFirstChildOfClass("UIListLayout")
		local layoutY = (layout and layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
		local padBottom = 0
		if Section.Box and Config.Window and Config.Window.ElementConfig and Config.Window.ElementConfig.UIPadding then
			padBottom = Config.Window.ElementConfig.UIPadding / 1.5
		end
		if absY > 0 and absY >= layoutY then
			return absY / scale
		end
		if layoutY > 0 then
			return (layoutY / scale) + padBottom
		end
		return 0
	end

	local function computeClampedPanelPos(x, y, panelW, panelH, scale)
		local vp = getViewportSize()
		local topInset = getTopInset()
		local renderedW = panelW * scale
		local renderedH = panelH * scale
		local minX = FLOATING_MARGIN
		local minY = math.max(topInset + FLOATING_MARGIN, FLOATING_MARGIN)
		local maxX = math.max(minX, vp.X - renderedW - FLOATING_MARGIN)
		local maxY = math.max(minY, vp.Y - renderedH - FLOATING_MARGIN)
		return clampNum(roundInt(x), minX, maxX), clampNum(roundInt(y), minY, maxY)
	end

	local function computePanelSize(scale)
		local vp = getViewportSize()
		local topInset = getTopInset()
		local maxUnscaledW = math.max(180, (vp.X - (FLOATING_MARGIN * 2)) / scale)
		local maxUnscaledH = math.max(FLOATING_HEADER_H + FLOATING_MIN_BODY_H + 1, (vp.Y - topInset - (FLOATING_MARGIN * 2)) / scale)
		local rawW = (Main.AbsoluteSize and Main.AbsoluteSize.X > 40) and (Main.AbsoluteSize.X / scale) or 320
		local panelW = math.min(clampNum(roundInt(rawW), FLOATING_MIN_W, FLOATING_MAX_W), roundInt(maxUnscaledW))
		local bodyPad = 16
		local contentH = Section.Opened and getContentHeight(scale) or 0
		local desiredBodyH = math.max(FLOATING_MIN_BODY_H, roundInt(contentH + bodyPad))
		local panelH = math.min(FLOATING_HEADER_H + 1 + desiredBodyH, roundInt(maxUnscaledH))
		return panelW, panelH, contentH + bodyPad
	end

	local function syncFloatingLayout(recomputeScale)
		if not poppedOut or not popOutState or not popOutState.panel then
			return
		end
		local state = popOutState
		local scale = GetUIScale()
		if recomputeScale and state.panelScale then
			state.panelScale.Scale = scale
		end
		local panelW, panelH, canvasH = computePanelSize(scale)
		state.panel.Size = UDim2.new(0, panelW, 0, panelH)
		if state.body then
			state.body.CanvasSize = UDim2.new(0, 0, 0, math.max(0, roundInt(canvasH)))
		end
		local curPos = state.panel.Position
		local curX = curPos and curPos.X.Offset or FLOATING_MARGIN
		local curY = curPos and curPos.Y.Offset or (getTopInset() + FLOATING_MARGIN)
		local cx, cy = computeClampedPanelPos(curX, curY, panelW, panelH, scale)
		state.panel.Position = UDim2.new(0, cx, 0, cy)
	end

	local function destroyPopOutResources(reparentBack)
		local state = popOutState
		if not state then
			poppedOut = false
			return
		end
		poppedOut = false
		popOutState = nil
		clearPopOutConns()

		if state.dragModule and state.dragModule.Destroy then
			pcall(function()
				state.dragModule:Destroy()
			end)
		end

		if reparentBack and not destroyed and Main then
			pcall(function()
				if state.origParent then
					Main.Parent = state.origParent
				end
				Main.LayoutOrder = state.origLayoutOrder
				Main.AnchorPoint = state.origAnchorPoint
				Main.Position = state.origPosition
				Main.Size = state.origSize
				Main.AutomaticSize = state.origAutomaticSize
				if Main.Outline and Main.Outline.Top then
					Main.Outline.Top.Visible = state.origTopVisible
				end
				if Main.Outline and Main.Outline.Content then
					Main.Outline.Content.Position = state.origContentPos
					Main.Outline.Content.Visible = state.origContentVisible
				end
			end)
		end

		if state.panel then
			purgeCreatorRefs(state.panel)
			pcall(function()
				state.panel:Destroy()
			end)
		end

		return state
	end

	local function ensurePopOutButton()
		if destroyed or PopOutBtn then
			return PopOutBtn
		end
		if not Main or not Main.Outline or not Main.Outline.Top then
			return nil
		end
		PopOutBtn = New("TextButton", {
			Name = "PopOutButton",
			Size = UDim2.new(0, POPOUT_BTN_SIZE, 0, POPOUT_BTN_SIZE),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 3,
			Visible = true,
			Parent = Main.Outline.Top,
			ThemeTag = { BackgroundColor3 = "Control" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			buildPopOutGlyph(),
		})
		trackConn(PopOutBtn.MouseEnter, function()
			if destroyed or not PopOutBtn then
				return
			end
			if isReducedMotion() then
				PopOutBtn.BackgroundTransparency = 0.15
			else
				Tween(PopOutBtn, 0.14, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)
		trackConn(PopOutBtn.MouseLeave, function()
			if destroyed or not PopOutBtn then
				return
			end
			if isReducedMotion() then
				PopOutBtn.BackgroundTransparency = 1
			else
				Tween(PopOutBtn, 0.16, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)
		trackConn(PopOutBtn.MouseButton1Click, function()
			if destroyed then
				return
			end
			Section:PopOut()
		end)
		UpdateTitleSize()
		return PopOutBtn
	end

	if Section.PopOutEnabled then
		ensurePopOutButton()
	end

	trackConn(Main.Outline.Top:GetPropertyChangedSignal("AbsoluteSize"), function()
		if destroyed or poppedOut or not Main or not Main.Parent then
			return
		end
		Main.Outline.Content.Position = UDim2.new(0, 0, 0, getHeaderHeight(GetUIScale()) + 10)

		if Section.Opened then
			Section:Open(true)
		else
			Section:Close(true)
		end
	end)

	local ElementsModule = Config.ElementsModule

	ElementsModule.Load(Section, Main.Outline.Content, ElementsModule.Elements, Config.Window, Config.ArkxiUI, function()
		if not Section.Expandable then
			Section.Expandable = true
			ChevronIconFrame.Visible = true
			UpdateTitleSize()
			if deferredDone and not poppedOut and not destroyed then
				Main.AutomaticSize = "None"
				Main.Outline.Top.Size = UDim2.new(1, 0, 0, (not DescFrame and Section.HeaderSize or 0))
				Main.Outline.Top.AutomaticSize = DescFrame and "Y" or "None"
				if Section.Opened then
					Section:Open(true)
				else
					Section:Close(true)
				end
			end
		end
	end, ElementsModule, Config.UIScale, Config.Tab)

	UpdateTitleSize()

	function Section:SetTitle(Title)
		Section.Title = Title
		TitleFrame.Text = Title
		if popOutState and popOutState.titleLabel then
			popOutState.titleLabel.Text = Title
		end
	end

	function Section:SetDesc(Desc)
		Section.Desc = Desc
		if not DescFrame then
			DescFrame = createTitle(Desc, "Desc")
		end
		DescFrame.Text = Desc
	end

	function Section:Open(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		collapseGen = collapseGen + 1
		local myGen = collapseGen
		Section.Opened = true
		local content = Main.Outline.Content
		if poppedOut then
			content.Visible = true
			setGroupTransparency(content, 0)
			ChevronRotateTarget.Rotation = 180
			syncFloatingLayout(false)
			return Section
		end
		local scale = GetUIScale()
		local instant = (IsNotAnim == true) or isReducedMotion()
		if not content.Visible then
			if not instant then
				setGroupTransparency(content, 1)
			end
			content.Visible = true
		end
		local headerH = getHeaderHeight(scale)
		local contentH = getContentHeight(scale)
		content.Position = UDim2.new(0, 0, 0, headerH + 10)
		local targetH = headerH + contentH + 10
		local targetSize = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
		if instant then
			Creator.CancelTweens(Main)
			Creator.CancelTweens(ChevronRotateTarget)
			if supportsGroupTransparency(content) then
				Creator.CancelTweens(content)
			end
			Main.Size = targetSize
			ChevronRotateTarget.Rotation = 180
			setGroupTransparency(content, 0)
		else
			Tween(Main, 0.28, { Size = targetSize }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if supportsGroupTransparency(content) then
				Tween(content, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			if collapseGen == myGen then
				content.Visible = true
			end
		end
		return Section
	end

	function Section:Close(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		collapseGen = collapseGen + 1
		local myGen = collapseGen
		Section.Opened = false
		local content = Main.Outline.Content
		if poppedOut then
			setGroupTransparency(content, 1)
			content.Visible = false
			ChevronRotateTarget.Rotation = 0
			syncFloatingLayout(false)
			return Section
		end
		local scale = GetUIScale()
		local instant = (IsNotAnim == true) or isReducedMotion()
		local targetH = getHeaderHeight(scale)
		local targetSize = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, targetH)
		if instant then
			Creator.CancelTweens(Main)
			Creator.CancelTweens(ChevronRotateTarget)
			if supportsGroupTransparency(content) then
				Creator.CancelTweens(content)
			end
			Main.Size = targetSize
			ChevronRotateTarget.Rotation = 0
			setGroupTransparency(content, 1)
			content.Visible = false
		else
			Tween(Main, 0.22, { Size = targetSize }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronRotateTarget, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if supportsGroupTransparency(content) then
				Tween(content, 0.14, { GroupTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			task.delay(0.22, function()
				if destroyed or poppedOut or collapseGen ~= myGen or Section.Opened then
					return
				end
				content.Visible = false
			end)
		end
		return Section
	end

	function Section:ToggleCollapse(IsNotAnim)
		if destroyed or not Section.Expandable then
			return Section
		end
		if Section.Opened then
			return Section:Close(IsNotAnim)
		end
		return Section:Open(IsNotAnim)
	end

	function Section:IsCollapsed()
		return not Section.Opened
	end

	function Section:IsPoppedOut()
		return poppedOut
	end

	function Section:Dock()
		if not poppedOut then
			return Section
		end
		local state = destroyPopOutResources(true)
		if not state or destroyed then
			return Section
		end
		collapseGen = collapseGen + 1
		Section.Opened = state.wasOpened
		if Section.Expandable and Main and Main.Outline and Main.Outline.Content then
			if state.wasOpened then
				Main.Outline.Content.Visible = true
				setGroupTransparency(Main.Outline.Content, 0)
				ChevronRotateTarget.Rotation = 180
			else
				Main.Outline.Content.Visible = false
				setGroupTransparency(Main.Outline.Content, 1)
				ChevronRotateTarget.Rotation = 0
			end
		end
		return Section
	end

	function Section:PopOut()
		if destroyed or poppedOut or not Main then
			return Section
		end
		local overlayParent = (Config.ArkxiUI and Config.ArkxiUI.ScreenGui)
			or (Config.Window and Config.Window.UIElements and Config.Window.UIElements.Main and Config.Window.UIElements.Main.Parent)
			or Main.Parent
		if not overlayParent then
			return Section
		end

		Section.PopOutEnabled = true
		ensurePopOutButton()

		local origParent = Main.Parent
		local origLayoutOrder = Main.LayoutOrder
		local origSize = Main.Size
		local origPosition = Main.Position
		local origAnchorPoint = Main.AnchorPoint
		local origAutomaticSize = Main.AutomaticSize
		local origTopVisible = Main.Outline.Top.Visible
		local origContentPos = Main.Outline.Content.Position
		local origContentVisible = Main.Outline.Content.Visible
		local wasOpened = Section.Opened

		local scale = GetUIScale()
		local panelW, panelH, canvasH = computePanelSize(scale)
		if Section.Expandable and not wasOpened then
			-- Auto-open measurement before computing initial height
			local prevGen = collapseGen
			collapseGen = prevGen + 1
			Section.Opened = true
			panelW, panelH, canvasH = computePanelSize(scale)
		end

		local absPos = Main.AbsolutePosition
		local vp = getViewportSize()
		local startX = (absPos and absPos.X > 0 and absPos.X < vp.X - 40) and absPos.X or ((vp.X - panelW * scale) * 0.5)
		local startY = (absPos and absPos.Y > 0 and absPos.Y < vp.Y - 40) and absPos.Y or ((vp.Y - panelH * scale) * 0.5)
		startX, startY = computeClampedPanelPos(startX, startY, panelW, panelH, scale)

		local panelScale = New("UIScale", { Scale = scale })

		local titleLabel = New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -30, 1, 0),
			Position = UDim2.new(0, 28, 0, 0),
			BackgroundTransparency = 1,
			Text = Section.Title,
			TextColor3 = Color3.fromHex("#F5F5F7"),
			TextSize = 14,
			TextXAlignment = "Left",
			TextTruncate = Enum.TextTruncate and Enum.TextTruncate.AtEnd or nil,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			ZIndex = FLOATING_ZINDEX + 3,
			ThemeTag = { TextColor3 = "Text" },
		})

		local dragHandle = New("Frame", {
			Name = "DragHandle",
			Size = UDim2.new(1, -76, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = FLOATING_ZINDEX + 2,
		}, {
			buildGripDots(FLOATING_ZINDEX + 3),
			titleLabel,
		})

		local dockButton = New("TextButton", {
			Name = "DockButton",
			Size = UDim2.new(0, 60, 0, 30),
			Position = UDim2.new(1, -8, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "Dock",
			TextColor3 = Color3.fromHex("#F5F5F7"),
			TextSize = 12,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			ZIndex = FLOATING_ZINDEX + 3,
			ThemeTag = {
				BackgroundColor3 = "Control",
				TextColor3 = "Text",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", {
				Color = Color3.fromHex("#2E2E33"),
				Thickness = 1,
				Transparency = 0.25,
				ThemeTag = { Color = "Border" },
			}),
		})

		local headerBar = New("Frame", {
			Name = "Header",
			Size = UDim2.new(1, 0, 0, FLOATING_HEADER_H),
			BackgroundColor3 = Color3.fromHex("#141417"),
			BorderSizePixel = 0,
			ZIndex = FLOATING_ZINDEX + 1,
			ThemeTag = { BackgroundColor3 = "Card" },
		}, {
			dragHandle,
			dockButton,
		})

		local headerDivider = New("Frame", {
			Name = "Divider",
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 0, FLOATING_HEADER_H),
			BackgroundColor3 = Color3.fromHex("#222226"),
			BorderSizePixel = 0,
			ZIndex = FLOATING_ZINDEX + 2,
			ThemeTag = { BackgroundColor3 = "Outline" },
		})

		local body = New("ScrollingFrame", {
			Name = "Body",
			Position = UDim2.new(0, 0, 0, FLOATING_HEADER_H + 1),
			Size = UDim2.new(1, 0, 1, -(FLOATING_HEADER_H + 1)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageTransparency = 0.5,
			ScrollBarImageColor3 = Color3.fromHex("#A1A1AA"),
			CanvasSize = UDim2.new(0, 0, 0, math.max(0, roundInt(canvasH))),
			ClipsDescendants = true,
			ZIndex = FLOATING_ZINDEX + 1,
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
			}),
		})

		local floatingPanel = New("Frame", {
			Name = "ArkxiFloatingSection_" .. tostring(Section.Title),
			Parent = overlayParent,
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, startX, 0, startY),
			Size = UDim2.new(0, panelW, 0, panelH),
			BackgroundColor3 = Color3.fromHex("#0C0C0E"),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			ZIndex = FLOATING_ZINDEX,
			ThemeTag = { BackgroundColor3 = "Background" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 12) }),
			New("UIStroke", {
				Color = Color3.fromHex("#2E2E33"),
				Thickness = 1,
				Transparency = 0.15,
				ThemeTag = { Color = "Border" },
			}),
			panelScale,
			headerBar,
			headerDivider,
			body,
		})

		local dragModule = Creator.Drag(floatingPanel, { dragHandle }, nil, {
			Enabled = true,
			BackgroundAlpha = 0.65,
			ContentAlpha = 0.45,
		})

		poppedOut = true
		popOutState = {
			panel = floatingPanel,
			panelScale = panelScale,
			body = body,
			titleLabel = titleLabel,
			dragModule = dragModule,
			origParent = origParent,
			origLayoutOrder = origLayoutOrder,
			origSize = origSize,
			origPosition = origPosition,
			origAnchorPoint = origAnchorPoint,
			origAutomaticSize = origAutomaticSize,
			origTopVisible = origTopVisible,
			origContentPos = origContentPos,
			origContentVisible = origContentVisible,
			wasOpened = wasOpened,
		}

		Creator.CancelTweens(Main)
		Creator.CancelTweens(ChevronRotateTarget)
		if supportsGroupTransparency(Main.Outline.Content) then
			Creator.CancelTweens(Main.Outline.Content)
		end

		Main.Parent = body
		Main.LayoutOrder = 0
		Main.AnchorPoint = Vector2.new(0, 0)
		Main.Position = UDim2.new(0, 0, 0, 0)
		Main.Size = UDim2.new(1, 0, 0, 0)
		Main.AutomaticSize = "Y"
		Main.Outline.Top.Visible = false
		Main.Outline.Content.Position = UDim2.new(0, 0, 0, 0)
		Main.Outline.Content.Visible = true
		setGroupTransparency(Main.Outline.Content, 0)
		if Section.Expandable then
			ChevronRotateTarget.Rotation = 180
		end
		syncFloatingLayout(true)

		trackPopOutConn(dockButton.MouseButton1Click, function()
			if not destroyed and poppedOut then
				Section:Dock()
			end
		end)

		local function onHostDestroying()
			if destroyed or not poppedOut then
				return
			end
			Section:Destroy()
		end

		trackPopOutConn(floatingPanel.Destroying, onHostDestroying)

		local screenGui = Config.ArkxiUI and Config.ArkxiUI.ScreenGui
		if screenGui and screenGui.Destroying and screenGui ~= floatingPanel then
			trackPopOutConn(screenGui.Destroying, onHostDestroying)
		end

		local winMain = Config.Window and Config.Window.UIElements and Config.Window.UIElements.Main
		if winMain and winMain.Destroying and winMain ~= screenGui and winMain ~= origParent then
			trackPopOutConn(winMain.Destroying, onHostDestroying)
		end

		if origParent and origParent.Destroying and origParent ~= screenGui and origParent ~= overlayParent then
			trackPopOutConn(origParent.Destroying, onHostDestroying)
		end

		local scaleObj = Config.ArkxiUI and Config.ArkxiUI.UIScaleObj
		if scaleObj and scaleObj.GetPropertyChangedSignal then
			local okSig, sig = pcall(function()
				return scaleObj:GetPropertyChangedSignal("Scale")
			end)
			if okSig and sig then
				trackPopOutConn(sig, function()
					if not destroyed and poppedOut then
						syncFloatingLayout(true)
					end
				end)
			end
		end

		local okCam, cam = pcall(function()
			return workspace and workspace.CurrentCamera
		end)
		if okCam and cam and cam.GetPropertyChangedSignal then
			local okVpSig, vpSig = pcall(function()
				return cam:GetPropertyChangedSignal("ViewportSize")
			end)
			if okVpSig and vpSig then
				trackPopOutConn(vpSig, function()
					if not destroyed and poppedOut then
						syncFloatingLayout(true)
					end
				end)
			end
		end

		return Section
	end

	function Section:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		collapseGen = collapseGen + 1
		destroyPopOutResources(false)
		clearAllConns()
		local snapshot = {}
		for _, element in next, Section.Elements do
			table.insert(snapshot, element)
		end
		for _, element in ipairs(snapshot) do
			if element and element.Destroy then
				element:Destroy()
			end
		end
		if Icon then
			pcall(function()
				Icon:Destroy()
			end)
			Icon = nil
		end
		if Main then
			pcall(function()
				Main:Destroy()
			end)
		end
	end

	trackConn(Main.Outline.Top.MouseButton1Click, function()
		if Section.Expandable and not poppedOut then
			Section:ToggleCollapse()
		end
	end)

	trackConn(Main.Outline.Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if destroyed then
			return
		end
		if poppedOut then
			syncFloatingLayout(false)
			return
		end
		if Section.Opened then
			Section:Open(true)
		else
			Section:Close(true)
		end
	end)

	trackConn(Main.Destroying, function()
		if not destroyed then
			destroyed = true
			collapseGen = collapseGen + 1
			destroyPopOutResources(false)
			clearAllConns()
		end
	end)

	task.defer(function()
		deferredDone = true
		if destroyed or poppedOut or not Main or not Main.Parent then
			return
		end
		if Section.Expandable then
			Main.Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, getHeaderHeight(GetUIScale()))
			Main.AutomaticSize = "None"
			Main.Outline.Top.Size = UDim2.new(1, 0, 0, (not DescFrame and Section.HeaderSize or 0))
			Main.Outline.Top.AutomaticSize = (not Section.Expandable or DescFrame) and "Y" or "None"
		end
		if Section.Opened then
			Section:Open()
		else
			Section:Close(true)
		end
	end)

	return Section.__type, Section
end

return Element
end

__arkxi_mods.defs["src/elements/Tabbox.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local NewRoundFrame = Creator.NewRoundFrame
local Tween = Creator.Tween

local Element = {}

local TabFactory
local function getTabFactory()
	if not TabFactory then
		TabFactory = __arkxi_mods.load("src/components/window/Tab.lua")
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
end

__arkxi_mods.defs["src/elements/Space.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

function Element:New(Config)
	local isHorizontalParent = Config.ParentType == "Group" or Config.ParentType == "HStack"
	local cols = tonumber(Config.Columns) or 1

	local MainSpace = New("Frame", {
		Parent = Config.Parent,
		Size = isHorizontalParent and UDim2.new(0, 7 * cols, 0, 1) or UDim2.new(1, 0, 0, 7 * cols),
		BackgroundTransparency = 1,
	})

	return "Space", { __type = "Space", ElementFrame = MainSpace }
end

return Element
end

__arkxi_mods.defs["src/elements/Image.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

local function ParseAspectRatio(aspectRatio)
	if type(aspectRatio) == "string" then
		local width, height = aspectRatio:match("(%d+):(%d+)")
		if width and height then
			local w, h = tonumber(width), tonumber(height)
			if w and h and h > 0 then
				return w / h
			end
		end
	elseif type(aspectRatio) == "number" and aspectRatio > 0 then
		return aspectRatio
	end
	return nil
end

function Element:New(Config)
	local ImageModule = {
		__type = "Image",
		Image = Config.Image or "",
		AspectRatio = Config.AspectRatio or "16:9",
		Radius = Config.Radius or Config.Window.ElementConfig.UICorner,
	}

	local MainImage = Creator.Image(
		ImageModule.Image,
		ImageModule.Image,
		ImageModule.Radius,
		Config.Window.Folder,
		"Image",
		false
	)

	if MainImage then
		MainImage.Parent = Config.Parent
		MainImage.Size = UDim2.new(1, 0, 0, 0)
		MainImage.BackgroundTransparency = 1
		ImageModule.ElementFrame = MainImage

		local aspectRatio = ParseAspectRatio(ImageModule.AspectRatio)
		if aspectRatio then
			New("UIAspectRatioConstraint", {
				Parent = MainImage,
				AspectRatio = aspectRatio,
				AspectType = "ScaleWithParentSize",
				DominantAxis = "Width",
			})
		end

		function ImageModule:Destroy()
			if MainImage then
				MainImage:Destroy()
				MainImage = nil
			end
		end
	else
		function ImageModule:Destroy()
		end
	end

	return ImageModule.__type, ImageModule
end

return Element
end

__arkxi_mods.defs["src/elements/Group.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

local function LayoutHorizontalRow(AllElements, Gap)
	local StretchableElements = {}
	local TotalFixedWidth = 0
	local TotalCount = 0

	for _, El in next, AllElements do
		TotalCount = TotalCount + 1
		if El.__type == "Space" then
			TotalFixedWidth = TotalFixedWidth + ((El.ElementFrame and El.ElementFrame.Size.X.Offset) or 7)
		elseif El.__type == "Divider" then
			TotalFixedWidth = TotalFixedWidth + ((El.ElementFrame and El.ElementFrame.Size.X.Offset) or 7)
		else
			table.insert(StretchableElements, El)
		end
	end

	local StretchCount = #StretchableElements
	if StretchCount == 0 then
		return
	end

	local ElementWidthScale = 1 / StretchCount
	local TotalGapWidth = Gap * math.max(TotalCount - 1, 0)
	local TotalOffset = -(TotalGapWidth + TotalFixedWidth)
	local BaseOffset = math.floor(TotalOffset / StretchCount)
	local Remainder = TotalOffset - (BaseOffset * StretchCount)

	for i, El in ipairs(StretchableElements) do
		local Offset = BaseOffset
		if i <= Remainder then
			Offset = Offset + 1
		end
		if El.ElementFrame then
			local curY = El.ElementFrame.Size.Y
			local nextYScale = (curY.Scale == 1) and 0 or curY.Scale
			El.ElementFrame.Size = UDim2.new(ElementWidthScale, Offset, nextYScale, curY.Offset)
		end
	end
end

function Element:New(Config)
	local Gap = (Config.Tab and Config.Tab.Gap) or (Config.Window.NewElements and 1 or 6)

	local GroupModule = {
		__type = "Group",
		Elements = {},
		ElementFrame = nil,
	}

	local GroupFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Parent = Config.Parent,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Top",
			Padding = UDim.new(0, Gap),
		}),
	})

	GroupModule.ElementFrame = GroupFrame

	local ElementsModule = Config.ElementsModule
	ElementsModule.Load(
		GroupModule,
		GroupFrame,
		ElementsModule.Elements,
		Config.Window,
		Config.ArkxiUI,
		function(_CurrentElement, AllElements)
			LayoutHorizontalRow(AllElements, Gap)
		end,
		ElementsModule,
		Config.UIScale,
		Config.Tab
	)

	return GroupModule.__type, GroupModule
end

return Element
end

__arkxi_mods.defs["src/elements/HStack.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

local function LayoutHorizontalRow(AllElements, Gap)
	local StretchableElements = {}
	local TotalFixedWidth = 0
	local TotalCount = 0

	for _, El in next, AllElements do
		TotalCount = TotalCount + 1
		if El.__type == "Space" then
			TotalFixedWidth = TotalFixedWidth + ((El.ElementFrame and El.ElementFrame.Size.X.Offset) or 7)
		elseif El.__type == "Divider" then
			TotalFixedWidth = TotalFixedWidth + ((El.ElementFrame and El.ElementFrame.Size.X.Offset) or 7)
		else
			table.insert(StretchableElements, El)
		end
	end

	local StretchCount = #StretchableElements
	if StretchCount == 0 then
		return
	end

	local ElementWidthScale = 1 / StretchCount
	local TotalGapWidth = Gap * math.max(TotalCount - 1, 0)
	local TotalOffset = -(TotalGapWidth + TotalFixedWidth)
	local BaseOffset = math.floor(TotalOffset / StretchCount)
	local Remainder = TotalOffset - (BaseOffset * StretchCount)

	for i, El in ipairs(StretchableElements) do
		local Offset = BaseOffset
		if i <= Remainder then
			Offset = Offset + 1
		end
		if El.ElementFrame then
			local curY = El.ElementFrame.Size.Y
			local nextYScale = (curY.Scale == 1) and 0 or curY.Scale
			El.ElementFrame.Size = UDim2.new(ElementWidthScale, Offset, nextYScale, curY.Offset)
		end
	end
end

function Element:New(Config)
	local Gap = (Config.Tab and Config.Tab.Gap) or (Config.Window.NewElements and 1 or 6)

	local HStackModule = {
		__type = "HStack",
		AutoSpace = Config.AutoSpace or false,
		Elements = {},
		ElementFrame = nil,
	}

	local HStackFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Parent = Config.Parent,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Top",
			Padding = UDim.new(0, Gap),
		}),
	})

	HStackModule.ElementFrame = HStackFrame

	local ElementsModule = Config.ElementsModule
	ElementsModule.Load(
		HStackModule,
		HStackFrame,
		ElementsModule.Elements,
		Config.Window,
		Config.ArkxiUI,
		function(_CurrentElement, AllElements)
			LayoutHorizontalRow(AllElements, Gap)
		end,
		ElementsModule,
		Config.UIScale,
		Config.Tab
	)

	if HStackModule.AutoSpace then
		for name in next, ElementsModule.Elements do
			if name ~= "Space" and name ~= "Divider" then
				local original = HStackModule[name]
				HStackModule[name] = function(self, config)
					if #HStackModule.Elements > 0 then
						HStackModule:Space()
					end
					return original(self, config)
				end
			end
		end
	end

	return HStackModule.__type, HStackModule
end

return Element
end

__arkxi_mods.defs["src/elements/VStack.lua"] = function()
local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

function Element:New(Config)
	local Gap = (Config.Tab and Config.Tab.Gap) or (Config.Window.NewElements and 1 or 6)

	local VStackModule = {
		__type = "VStack",
		Elements = {},
		ElementFrame = nil,
	}

	local VStackFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Parent = Config.Parent,
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, Gap),
		}),
	})

	VStackModule.ElementFrame = VStackFrame

	local ElementsModule = Config.ElementsModule
	ElementsModule.Load(
		VStackModule,
		VStackFrame,
		ElementsModule.Elements,
		Config.Window,
		Config.ArkxiUI,
		nil,
		ElementsModule,
		Config.UIScale,
		Config.Tab
	)

	return VStackModule.__type, VStackModule
end

return Element
end

__arkxi_mods.defs["src/elements/Viewport.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New

local Element = {}

local function SafeGetPivotPos(obj)
	if not obj then
		return nil
	end
	local ok, pivot = pcall(function()
		return obj:GetPivot()
	end)
	if ok and pivot then
		return pivot.Position
	end
	if obj.IsA and obj:IsA("BasePart") then
		return obj.Position
	end
	return nil
end

local function SafeGetMaxExtent(obj)
	if not obj then
		return 4
	end
	if obj.IsA and obj:IsA("BasePart") then
		return math.max(obj.Size.X, obj.Size.Y, obj.Size.Z, 0.5)
	end
	local ok, _, size = pcall(function()
		return obj:GetBoundingBox()
	end)
	if ok and size then
		return math.max(size.X, size.Y, size.Z, 0.5)
	end
	return 4
end

function Element:New(Config)
	local Viewport = {
		__type = "Viewport",
		Object = Config.Object,
		Camera = Config.Camera or Instance.new("Camera"),
		Interactive = Config.Interactive or false,
		Height = Config.Height or 200,
		Focused = Config.Focused ~= false,
	}

	local Dragging = false
	local Pinching = false
	local LastMousePos, LastPinchDist = nil, 0
	local MinZoom = 1
	local MaxZoom = math.max(SafeGetMaxExtent(Viewport.Object) * 8, 50)
	local destroyed = false
	local TabScrollFrame = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame

	local Main = Creator.NewRoundFrame(Config.Window.ElementConfig.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, Viewport.Height),
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = "ViewportBackground",
			ImageTransparency = "ViewportBackgroundTransparency",
		},
	}, {
		New("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Config.Window.ElementConfig.UICorner),
			}),
			New("ViewportFrame", {
				Name = "Viewport",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				CurrentCamera = Viewport.Camera,
				Active = Viewport.Interactive,
			}, {
				Viewport.Object,
			}),
		}),
	})

	local function RestoreScrolling()
		if TabScrollFrame and TabScrollFrame.Parent then
			TabScrollFrame.ScrollingEnabled = true
		end
	end

	local function IsTouchInsideViewport(Position)
		local AbsPos = Main.CanvasGroup.Viewport.AbsolutePosition
		local Size = Main.CanvasGroup.Viewport.AbsoluteSize
		return Position.X >= AbsPos.X
			and Position.X <= AbsPos.X + Size.X
			and Position.Y >= AbsPos.Y
			and Position.Y <= AbsPos.Y + Size.Y
	end

	local function ApplyZoom(zoomDelta)
		local cam = Viewport.Camera
		local target = SafeGetPivotPos(Viewport.Object)
		if not cam or not target then
			return
		end
		local offset = cam.CFrame.Position - target
		local dist = offset.Magnitude
		if dist < 0.001 then
			return
		end
		local nextDist = math.clamp(dist - zoomDelta, MinZoom, MaxZoom)
		local nextPos = target + (offset.Unit * nextDist)
		cam.CFrame = CFrame.new(nextPos, target)
	end

	local CurInput = Config.ArkxiUI.GenerateGUID()

	local function ReleaseInput()
		Dragging = false
		Pinching = false
		LastMousePos = nil
		if Config.ArkxiUI and Config.ArkxiUI.CurrentInput == CurInput then
			Config.ArkxiUI.CurrentInput = nil
		end
		RestoreScrolling()
	end

	Creator.AddSignal(Main.CanvasGroup.Viewport.MouseEnter, function()
		if Viewport.Interactive and TabScrollFrame then
			TabScrollFrame.ScrollingEnabled = false
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.MouseLeave, function()
		if not Dragging and not Pinching then
			RestoreScrolling()
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputEnded, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseMovement
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			RestoreScrolling()
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputBegan, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or (Input.UserInputType == Enum.UserInputType.Touch and not Pinching)
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			if Config.ArkxiUI then
				Config.ArkxiUI.CurrentInput = CurInput
			end

			Dragging = true
			LastMousePos = Input.Position
		end
	end)

	Creator.AddSignal(UserInputService.InputEnded, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			ReleaseInput()
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(Input)
		if destroyed or not (Viewport.Interactive and Dragging and not Pinching) then
			return
		end
		if
			Input.UserInputType ~= Enum.UserInputType.MouseMovement
			and Input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if not LastMousePos then
			LastMousePos = Input.Position
			return
		end

		local MouseDelta = Input.Position - LastMousePos
		LastMousePos = Input.Position

		local Position = SafeGetPivotPos(Viewport.Object)
		local Camera = Viewport.Camera
		if not Position or not Camera then
			return
		end

		local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.02)
		Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

		local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.02)
		local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

		if PitchedCFrame.UpVector.Y > 0.1 then
			Camera.CFrame = PitchedCFrame
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputChanged, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseWheel then
			ApplyZoom(Input.Position.Z * 2)
		end
	end)

	Creator.AddSignal(UserInputService.TouchPinch, function(touchPositions, scale, velocity, state)
		if destroyed or not Viewport.Interactive then
			return
		end
		if not touchPositions or #touchPositions < 2 then
			return
		end
		if not IsTouchInsideViewport(touchPositions[1]) or not IsTouchInsideViewport(touchPositions[2]) then
			return
		end

		if state == Enum.UserInputState.Begin then
			Pinching = true
			Dragging = false
			LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
		elseif state == Enum.UserInputState.Change then
			if Pinching then
				local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
				local delta = (currentDist - LastPinchDist) * 0.03
				LastPinchDist = currentDist
				ApplyZoom(delta)
			end
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			Pinching = false
		end
	end)

	local function FocusCamera()
		local ModelPosition = SafeGetPivotPos(Viewport.Object)
		if not ModelPosition then
			return
		end
		local MaxExtent = SafeGetMaxExtent(Viewport.Object)
		MinZoom = math.max(MaxExtent * 0.75, 1)
		MaxZoom = math.max(MaxExtent * 8, 50)
		local CameraDistance = math.clamp(MaxExtent * 2, MinZoom, MaxZoom)
		Viewport.Camera.CFrame =
			CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
	end

	if Viewport.Focused then
		FocusCamera()
	end

	function Viewport:SetObject(Object, IsClone)
		if IsClone and Object then
			Object = Object:Clone()
		end
		if Viewport.Object then
			Viewport.Object:Destroy()
		end

		Viewport.Object = Object
		if Viewport.Object then
			Viewport.Object.Parent = Main.CanvasGroup.Viewport
			local maxExt = SafeGetMaxExtent(Viewport.Object)
			MinZoom = math.max(maxExt * 0.75, 1)
			MaxZoom = math.max(maxExt * 8, 50)
		end
	end

	function Viewport:SetHeight(Height)
		Main.Size = UDim2.new(1, 0, 0, Height)
	end

	function Viewport:Focus()
		if Viewport.Object then
			FocusCamera()
		end
	end

	function Viewport:SetCamera(Camera)
		Viewport.Camera = Camera
		Main.CanvasGroup.Viewport.CurrentCamera = Camera
	end

	function Viewport:SetInteractive(Interactive)
		Viewport.Interactive = Interactive
		Main.CanvasGroup.Viewport.Active = Interactive
		if not Interactive then
			ReleaseInput()
		end
	end

	function Viewport:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		ReleaseInput()
		if Main then
			Main:Destroy()
		end
	end

	Creator.AddSignal(Main.Destroying, function()
		destroyed = true
		ReleaseInput()
	end)

	Viewport.Main = Main
	Viewport.ElementFrame = Main

	return Viewport.__type, Viewport
end

return Element
end

__arkxi_mods.defs["src/elements/Init.lua"] = function()
local function RemoveByValue(tbl, target)
	if not tbl then
		return
	end
	for i = #tbl, 1, -1 do
		if tbl[i] == target then
			table.remove(tbl, i)
			return
		end
	end
end

return {
	Elements = {
		Paragraph = __arkxi_mods.load("src/elements/Paragraph.lua"),
		Button = __arkxi_mods.load("src/elements/Button.lua"),
		Toggle = __arkxi_mods.load("src/elements/Toggle.lua"),
		Slider = __arkxi_mods.load("src/elements/Slider.lua"),
		ScrollWheel = __arkxi_mods.load("src/elements/ScrollWheel.lua"),
		ProgressBar = __arkxi_mods.load("src/elements/ProgressBar.lua"),
		Keybind = __arkxi_mods.load("src/elements/Keybind.lua"),
		Input = __arkxi_mods.load("src/elements/Input.lua"),
		Dropdown = __arkxi_mods.load("src/elements/Dropdown.lua"),
		Code = __arkxi_mods.load("src/elements/Code.lua"),
		Colorpicker = __arkxi_mods.load("src/elements/Colorpicker.lua"),
		Status = __arkxi_mods.load("src/elements/Status.lua"),
		Log = __arkxi_mods.load("src/elements/Log.lua"),
		ButtonRow = __arkxi_mods.load("src/elements/ButtonRow.lua"),
		ThemeManager = __arkxi_mods.load("src/elements/ThemeManager.lua"),
		ConfigManager = __arkxi_mods.load("src/elements/ConfigManager.lua"),
		SettingsPanel = __arkxi_mods.load("src/elements/SettingsPanel.lua"),
		Section = __arkxi_mods.load("src/elements/Section.lua"),
		Tabbox = __arkxi_mods.load("src/elements/Tabbox.lua"),
		Divider = __arkxi_mods.load("src/elements/Divider.lua"),
		Space = __arkxi_mods.load("src/elements/Space.lua"),
		Image = __arkxi_mods.load("src/elements/Image.lua"),
		Group = __arkxi_mods.load("src/elements/Group.lua"),
		HStack = __arkxi_mods.load("src/elements/HStack.lua"),
		VStack = __arkxi_mods.load("src/elements/VStack.lua"),
		Viewport = __arkxi_mods.load("src/elements/Viewport.lua"),
		--Video       = require("./Video"),
	},
	Load = function(tbl, Container, Elements, Window, ArkxiUI, OnElementCreateFunction, ElementsModule, UIScale, Tab)
		local targetTab = Tab or tbl
		for name, module in next, Elements do
			tbl[name] = function(self, config)
				config = config or {}
				config.Tab = targetTab
				config.ParentType = tbl.__type
				config.ParentTable = tbl
				config.Index = #tbl.Elements + 1
				config.GlobalIndex = #Window.AllElements + 1
				config.Parent = Container
				config.Window = Window
				config.ArkxiUI = ArkxiUI
				config.UIScale = UIScale
				config.ElementsModule = ElementsModule

				local _elementInstance, content = module:New(config)

				if config.Flag and typeof(config.Flag) == "string" then
					if Window.CurrentConfig then
						Window.CurrentConfig:Register(config.Flag, content)

						if Window.PendingConfigData and Window.PendingConfigData[config.Flag] then
							local data = Window.PendingConfigData[config.Flag]

							local ConfigManager = Window.ConfigManager
							if ConfigManager and ConfigManager.Parser and ConfigManager.Parser[data.__type] then
								task.defer(function()
									local success, err = pcall(function()
										ConfigManager.Parser[data.__type].Load(content, data)
									end)

									if success then
										Window.PendingConfigData[config.Flag] = nil
									else
										warn(
											"[ ArkxiUI ] Failed to apply pending config for '"
												.. config.Flag
												.. "': "
												.. tostring(err)
										)
									end
								end)
							end
						end
					else
						Window.PendingFlags = Window.PendingFlags or {}
						Window.PendingFlags[config.Flag] = content
					end
				end

				table.insert(Window.AllElements, content)
				config.GlobalIndex = #Window.AllElements
				table.insert(tbl.Elements, content)
				config.Index = #tbl.Elements
				if targetTab and targetTab ~= tbl and targetTab.Elements then
					table.insert(targetTab.Elements, content)
				end

				local frame
				for key, value in next, content do
					if typeof(value) == "table" and key ~= "ElementFrame" and key:match("Frame$") then
						frame = value
						break
					end
				end

				if frame and frame.UIElements then
					content.ElementFrame = frame.UIElements.Main
					function content:SetTitle(title)
						return frame.SetTitle and frame:SetTitle(title)
					end
					function content:SetDesc(desc)
						return frame.SetDesc and frame:SetDesc(desc)
					end
					function content:SetImage(image, size)
						return frame.SetImage and frame:SetImage(image, size)
					end
					function content:SetThumbnail(image, size)
						return frame.SetThumbnail and frame:SetThumbnail(image, size)
					end
					function content:Highlight()
						if frame.Highlight then
							frame:Highlight()
						end
					end

					local origDestroy = content.Destroy
					function content:Destroy()
						if origDestroy then
							origDestroy(content)
						elseif frame.Destroy then
							frame:Destroy()
						end

						RemoveByValue(Window.AllElements, content)
						RemoveByValue(tbl.Elements, content)
						if targetTab and targetTab ~= tbl and targetTab.Elements then
							RemoveByValue(targetTab.Elements, content)
						end
						if tbl.UpdateAllElementShapes then
							tbl:UpdateAllElementShapes(tbl)
						end
					end
				end

				if Window.NewElements and tbl.UpdateAllElementShapes then
					tbl:UpdateAllElementShapes(tbl)
				end

				if OnElementCreateFunction then
					OnElementCreateFunction(content, tbl.Elements)
				end
				return content
			end
		end

		function tbl:UpdateAllElementShapes(containerTbl)
			if not containerTbl or not containerTbl.Elements then
				return
			end
			for i, element in ipairs(containerTbl.Elements) do
				local frame
				for key, value in pairs(element) do
					if typeof(value) == "table" and key ~= "ElementFrame" and key:match("Frame$") then
						frame = value
						break
					end
				end

				if not frame and element.UpdateShape then
					frame = element
				end

				if frame then
					frame.Index = i
					if frame.UpdateShape then
						frame.UpdateShape(containerTbl)
					end
				end
			end
		end
	end,
}
end

__arkxi_mods.defs["src/components/window/Tab.lua"] = function()
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local Motion = __arkxi_mods.load("src/modules/Motion.lua")
local New = Creator.New
local Tween = Creator.Tween

local CreateToolTip = __arkxi_mods.load("src/components/ui/Tooltip.lua").New
local CreateScrollSlider = __arkxi_mods.load("src/components/ui/ScrollSlider.lua").New

local TabFactory = {}

local function getLiveScale(Window, fallback)
	if Window and Window.GetUIScale then
		local s = Window:GetUIScale()
		if typeof(s) == "number" and s > 0 then
			return s
		end
	end
	if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
		return Creator.UIScale
	end
	if typeof(fallback) == "number" and fallback > 0 then
		return fallback
	end
	return 1
end

local function supportsGroupTransparency(obj)
	if not obj then
		return false
	end
	local ok, isCg = pcall(function()
		return obj:IsA("CanvasGroup")
	end)
	if ok and isCg then
		return true
	end
	local okProp, val = pcall(function()
		return obj.GroupTransparency
	end)
	return okProp and val ~= nil
end

local function setGroupTransparency(obj, val)
	if obj then
		pcall(function()
			obj.GroupTransparency = val
		end)
	end
end

local function cancelContainerMotion(container)
	if not container then
		return
	end
	if Creator.CancelTweens then
		Creator.CancelTweens(container)
	end
	if Motion.Cancel then
		Motion.Cancel(container, "Position")
		Motion.Cancel(container, "AnchorPoint")
		Motion.Cancel(container, "GroupTransparency")
	end
end

function TabFactory.AnimateSwitch(state, nextIdx, nextContainer, opts)
	opts = opts or {}
	local prevIdx = opts.prevIdx
	if prevIdx == nil then
		prevIdx = state.SelectedTab
	end
	local isSame = (prevIdx == nextIdx)
	local dir = opts.dir
	if dir == nil then
		dir = (prevIdx ~= nil and type(nextIdx) == "number" and type(prevIdx) == "number" and nextIdx < prevIdx) and -1 or 1
	end

	local myGen
	if opts.gen ~= nil then
		myGen = opts.gen
		state._tabGen = myGen
	else
		state._tabGen = (state._tabGen or 0) + 1
		myGen = state._tabGen
	end
	state.SelectedTab = nextIdx

	local isInstant = (opts.instant == true)
		or (opts.reducedMotion == true)
		or Motion.IsReduced()
		or (prevIdx == nil)

	local containers = state.Containers or {}
	local baseZ = opts.baseZIndex or 5
	local activeZ = opts.activeZIndex or (baseZ + 1)
	local prevContainer = (prevIdx ~= nil and not isSame) and containers[prevIdx] or nil
	local activeContainer = nextContainer or containers[nextIdx]

	-- Immediately hide any older outgoing containers so at most 2 are ever visible
	for idx, ContainerObject in next, containers do
		if idx ~= nextIdx and ContainerObject ~= activeContainer and not (not isInstant and idx == prevIdx and ContainerObject == prevContainer) then
			cancelContainerMotion(ContainerObject)
			setGroupTransparency(ContainerObject, 0)
			ContainerObject.Position = UDim2.new(0, 0, 0, 0)
			ContainerObject.AnchorPoint = Vector2.new(0, 0)
			ContainerObject.ZIndex = baseZ
			ContainerObject.Visible = false
		end
	end

	local function fireSettled()
		if opts.onSettled and state._tabGen == myGen then
			opts.onSettled(myGen)
		end
	end

	if prevContainer and prevContainer ~= activeContainer and not isInstant then
		cancelContainerMotion(prevContainer)
		prevContainer.ZIndex = baseZ
		local prevHasCg = supportsGroupTransparency(prevContainer)
		local outProps = { Position = UDim2.new(0, 0, 0, -14 * dir) }
		if prevHasCg then
			outProps.GroupTransparency = 1
		end
		local outDone = false
		local function hideOutgoing()
			if outDone then
				return
			end
			outDone = true
			if state._tabGen == myGen and prevContainer and prevContainer.Parent and state.SelectedTab ~= prevIdx then
				prevContainer.Visible = false
				setGroupTransparency(prevContainer, 0)
				prevContainer.Position = UDim2.new(0, 0, 0, 0)
				prevContainer.AnchorPoint = Vector2.new(0, 0)
			end
		end
		local twOut = Tween(prevContainer, 0.14, outProps, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local hooked = false
		if twOut and twOut.Completed then
			hooked = pcall(function()
				local c
				c = twOut.Completed:Connect(function()
					if c then
						pcall(function() c:Disconnect() end)
						c = nil
					end
					hideOutgoing()
				end)
			end)
		end
		if twOut and twOut.Play then
			twOut:Play()
		end
		if not hooked then
			hideOutgoing()
		end
	end

	if activeContainer then
		cancelContainerMotion(activeContainer)
		activeContainer.ZIndex = activeZ
		activeContainer.Visible = true
		if opts.onBeforeShow then
			opts.onBeforeShow(activeContainer, myGen)
		end
		if isInstant or isSame then
			setGroupTransparency(activeContainer, 0)
			activeContainer.Position = UDim2.new(0, 0, 0, 0)
			activeContainer.AnchorPoint = Vector2.new(0, 0)
			fireSettled()
		else
			local hasCg = supportsGroupTransparency(activeContainer)
			setGroupTransparency(activeContainer, hasCg and 1 or 0)
			activeContainer.Position = UDim2.new(0, 0, 0, 16 * dir)
			activeContainer.AnchorPoint = Vector2.new(0, 0)
			if hasCg then
				local twIn = Tween(activeContainer, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				if twIn and twIn.Completed then
					pcall(function()
						local c
						c = twIn.Completed:Connect(function()
							if c then
								pcall(function() c:Disconnect() end)
								c = nil
							end
							if state._tabGen == myGen and activeContainer and activeContainer.Parent then
								setGroupTransparency(activeContainer, 0)
							end
						end)
					end)
				end
				if twIn and twIn.Play then
					twIn:Play()
				end
			end
			Motion.Spring(activeContainer, "Position", UDim2.new(0, 0, 0, 0), {
				response = 0.28,
				damping = 0.84,
				onComplete = function()
					if state._tabGen == myGen and activeContainer and activeContainer.Parent then
						activeContainer.Position = UDim2.new(0, 0, 0, 0)
						activeContainer.AnchorPoint = Vector2.new(0, 0)
						setGroupTransparency(activeContainer, 0)
						fireSettled()
					end
				end,
			})
		end
	else
		fireSettled()
	end

	return myGen, dir
end

local function createTabController(Window, ArkxiUI, ToolTipParent, TabHighlight)
	local TabModule = {
		Window = Window,
		ArkxiUI = ArkxiUI,
		Tabs = {},
		Containers = {},
		SelectedTab = nil,
		TabCount = 0,
		ToolTipParent = ToolTipParent,
		TabHighlight = TabHighlight,
		_tabGen = 0,
		OnChangeFunc = function() end,
	}

	local function getDur(base)
		if ArkxiUI and (ArkxiUI.ReducedMotion or ArkxiUI.ReducedMotionEnabled) then
			return 0
		end
		return base
	end

	function TabModule.New(Config, UIScale)
		local Tab = {
			__type = "Tab",
			Title = Config.Title or "Tab",
			Desc = Config.Desc,
			Icon = Config.Icon,
			IconColor = Config.IconColor,
			IconShape = Config.IconShape,
			IconThemed = Config.IconThemed,
			Locked = Config.Locked,
			ShowTabTitle = Config.ShowTabTitle,
			TabTitleAlign = Config.TabTitleAlign or "Left",
			CustomEmptyPage = (Config.CustomEmptyPage and next(Config.CustomEmptyPage) ~= nil) and Config.CustomEmptyPage
				or { Icon = "lucide:frown", IconSize = 48, Title = "This tab is Empty", Desc = nil },
			Border = Config.Border,
			Selected = false,
			Index = nil,
			Parent = Config.Parent,
			UIElements = {},
			Elements = {},
			ContainerFrame = nil,
			UICorner = 10,

			Gap = Window.NewElements and 1 or 6,

			TabPaddingX = 6 + (Window.UIPadding / 2),
			TabPaddingY = 5 + (Window.UIPadding / 2),
			TitlePaddingY = 0,
		}

		if Tab.IconShape then
			Tab.TabPaddingX = 4 + (Window.UIPadding / 4)
			Tab.TabPaddingY = 4 + (Window.UIPadding / 4)
			Tab.TitlePaddingY = 2 + (Window.UIPadding / 4)
		end

		TabModule.TabCount = TabModule.TabCount + 1
		local TabIndex = TabModule.TabCount
		Tab.Index = TabIndex

		local minTabHeight = (Window.IsPC == false) and 44 or 36

		Tab.UIElements.Main = Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -7, 0, minTabHeight),
			AutomaticSize = "Y",
			Parent = Config.Parent,
			ThemeTag = {
				ImageColor3 = "TabBackgroundActive",
			},
			ImageTransparency = 1,
		}, {
			New("UISizeConstraint", {
				MinSize = Vector2.new(0, minTabHeight),
			}),
			Creator.NewRoundFrame(Tab.UICorner - 1, "Glass-1.4", {
				Size = UDim2.new(1, 1, 1, 1),
				ThemeTag = {
					ImageColor3 = "TabBorder",
				},
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageTransparency = 1,
				Name = "Outline",
			}),
			Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
				Size = UDim2.new(1, 0, 0, minTabHeight),
				AutomaticSize = "Y",
				ThemeTag = {
					ImageColor3 = "TabBackgroundHover",
				},
				ImageTransparency = 1,
				Name = "Frame",
			}, {
				New("UIListLayout", {
					SortOrder = "LayoutOrder",
					Padding = UDim.new(0, 4 + (Window.UIPadding / 2)),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				New("TextLabel", {
					Text = Tab.Title,
					ThemeTag = {
						TextColor3 = "TabTitle",
					},
					TextTransparency = not Tab.Locked and 0.42 or 0.72,
					TextSize = 13.5,
					Size = UDim2.new(1, 0, 0, 0),
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
					TextWrapped = true,
					RichText = true,
					AutomaticSize = "Y",
					LayoutOrder = 2,
					TextXAlignment = "Left",
					BackgroundTransparency = 1,
				}, {
					New("UIPadding", {
						PaddingTop = UDim.new(0, Tab.TitlePaddingY),
						PaddingBottom = UDim.new(0, Tab.TitlePaddingY),
					}),
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, Tab.TabPaddingY),
					PaddingLeft = UDim.new(0, Tab.TabPaddingX),
					PaddingRight = UDim.new(0, Tab.TabPaddingX),
					PaddingBottom = UDim.new(0, Tab.TabPaddingY),
				}),
			}),
		}, true)

		local TextOffset = 0
		local Icon
		local Icon2

		if Tab.Icon then
			Icon = Creator.Image(
				Tab.Icon,
				Tab.Icon .. ":" .. Tab.Title,
				0,
				Window.Folder,
				Tab.__type,
				Tab.IconColor and false or true,
				Tab.IconThemed,
				"TabIcon"
			)
			Icon.Size = UDim2.new(0, 16, 0, 16)
			local iconImg = Icon:FindFirstChild("ImageLabel")
			if Tab.IconColor and iconImg then
				iconImg.ImageColor3 = Tab.IconColor
			end
			if not Tab.IconShape then
				Icon.Parent = Tab.UIElements.Main.Frame
				Tab.UIElements.Icon = Icon
				if iconImg then
					iconImg.ImageTransparency = not Tab.Locked and 0.35 or 0.72
				end
				TextOffset = -16 - 4 - (Window.UIPadding / 2)
				Tab.UIElements.Main.Frame.TextLabel.Size = UDim2.new(1, TextOffset, 0, 0)
			elseif Tab.IconColor then
				Creator.NewRoundFrame(
					Tab.IconShape ~= "Circle" and (Tab.UICorner + 5 - (2 + (Window.UIPadding / 4))) or 9999,
					"Squircle",
					{
						Size = UDim2.new(0, 26, 0, 26),
						ImageColor3 = Tab.IconColor,
						Parent = Tab.UIElements.Main.Frame,
					},
					{
						Icon,
						Creator.NewRoundFrame(
							Tab.IconShape ~= "Circle" and (Tab.UICorner + 5 - (2 + (Window.UIPadding / 4))) or 9999,
							"Glass-1.4",
							{
								Size = UDim2.new(1, 0, 1, 0),
								ThemeTag = {
									ImageColor3 = "Outline",
								},
								ImageTransparency = 0.6,
								Name = "Outline",
							}
						),
					}
				)
				Icon.AnchorPoint = Vector2.new(0.5, 0.5)
				Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				if iconImg then
					iconImg.ImageTransparency = 0
					iconImg.ImageColor3 = Creator.GetTextColorForHSB(Tab.IconColor, 0.68)
				end
				TextOffset = -26 - 4 - (Window.UIPadding / 2)
				Tab.UIElements.Main.Frame.TextLabel.Size = UDim2.new(1, TextOffset, 0, 0)
			end

			Icon2 = Creator.Image(
				Tab.Icon,
				Tab.Icon .. ":" .. Tab.Title,
				0,
				Window.Folder,
				Tab.__type,
				true,
				Tab.IconThemed,
				"TabIcon"
			)
			Icon2.Size = UDim2.new(0, 18, 0, 18)
			local icon2Img = Icon2:FindFirstChild("ImageLabel")
			if icon2Img then
				icon2Img.ImageTransparency = not Tab.Locked and 0.1 or 0.7
			end
		end

		Tab.UIElements.ContainerFrame = New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, Tab.ShowTabTitle and -((Window.UIPadding * 2.4) + 12) or 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			ElasticBehavior = "Never",
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			AutomaticCanvasSize = "Y",
			ScrollingDirection = "Y",
			ClipsDescendants = true,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingLeft = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingRight = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
				PaddingBottom = UDim.new(0, not Window.HidePanelBackground and 16 or 10),
			}),
			New("UIListLayout", {
				SortOrder = "LayoutOrder",
				Padding = UDim.new(0, Tab.Gap),
				HorizontalAlignment = "Center",
			}),
		})

		local canvasChildren = {
			Tab.UIElements.ContainerFrame,
			New("Frame", {
				Name = "TopEdgeScrim",
				Size = UDim2.new(1, 0, 0, 22),
				Position = UDim2.new(0, 0, 0, Tab.ShowTabTitle and ((Window.UIPadding * 2.4) + 12) or 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 9,
				Active = false,
				ThemeTag = { BackgroundColor3 = "WindowBackground" },
			}, {
				New("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			New("Frame", {
				Name = "BottomEdgeScrim",
				Size = UDim2.new(1, 0, 0, 22),
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 9,
				Active = false,
				ThemeTag = { BackgroundColor3 = "WindowBackground" },
			}, {
				New("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			New("Frame", {
				Size = UDim2.new(1, -14, 1, -14),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Name = "ScrollSliderHolder",
			}),
			New("Frame", {
				Size = UDim2.new(1, 0, 0, ((Window.UIPadding * 2.4) + 12)),
				BackgroundTransparency = 1,
				Visible = Tab.ShowTabTitle or false,
				Name = "TabTitle",
			}, {
				Icon2,
				New("TextLabel", {
					Text = Tab.Title,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 18,
					TextTransparency = 0.08,
					Size = UDim2.new(0, 0, 1, 0),
					FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
					RichText = true,
					LayoutOrder = 2,
					TextXAlignment = "Left",
					BackgroundTransparency = 1,
					AutomaticSize = "X",
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, 14),
					PaddingLeft = UDim.new(0, 16),
					PaddingRight = UDim.new(0, 16),
					PaddingBottom = UDim.new(0, 14),
				}),
				New("UIListLayout", {
					SortOrder = "LayoutOrder",
					Padding = UDim.new(0, 10),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = Tab.TabTitleAlign,
				}),
			}),
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundTransparency = 0.88,
				ThemeTag = {
					BackgroundColor3 = "Outline",
				},
				Position = UDim2.new(0, 0, 0, ((Window.UIPadding * 2.4) + 12)),
				Visible = Tab.ShowTabTitle or false,
			}),
		}

		local okCanvas, canvasInst = pcall(function()
			return New("CanvasGroup", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				Parent = Window.UIElements.MainBar,
				ZIndex = 5,
			}, canvasChildren)
		end)
		if not okCanvas or not canvasInst then
			canvasInst = New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				Parent = Window.UIElements.MainBar,
				ZIndex = 5,
			}, canvasChildren)
		end
		setGroupTransparency(canvasInst, 0)
		Tab.UIElements.ContainerFrameCanvas = canvasInst

		TabModule.Containers[TabIndex] = Tab.UIElements.ContainerFrameCanvas
		TabModule.Tabs[TabIndex] = Tab
		Tab.ContainerFrame = Tab.UIElements.ContainerFrameCanvas

		Creator.AddSignal(Tab.UIElements.Main.MouseButton1Click, function()
			if not Tab.Locked then
				TabModule:SelectTab(TabIndex)
			end
		end)

		if Window.ScrollBarEnabled then
			CreateScrollSlider(
				Tab.UIElements.ContainerFrame,
				Tab.UIElements.ContainerFrameCanvas.ScrollSliderHolder,
				Window,
				3,
				ArkxiUI
			)
		end

		local ToolTip
		local hoverTimer
		local MoveConn
		local IsHovering = false

		local function hideTooltip()
			IsHovering = false
			if hoverTimer then
				pcall(function()
					task.cancel(hoverTimer)
				end)
				hoverTimer = nil
			end
			if MoveConn then
				pcall(function()
					MoveConn:Disconnect()
				end)
				MoveConn = nil
			end
			if ToolTip then
				local tt = ToolTip
				ToolTip = nil
				task.spawn(function()
					tt:Close()
				end)
			end
		end

		if Tab.Desc then
			Creator.AddSignal(Tab.UIElements.Main.MouseEnter, function()
				if Window.IsPC == false then
					return
				end
				IsHovering = true
				hoverTimer = task.spawn(function()
					task.wait(0.35)
					if IsHovering and not ToolTip and TabModule.ToolTipParent then
						ToolTip = CreateToolTip(Tab.Desc, TabModule.ToolTipParent, true)
						ToolTip.Container.AnchorPoint = Vector2.new(0.5, 1)

						local function updatePosition(pos)
							if ToolTip and ToolTip.Container then
								local p = pos
								if not p then
									local ok, loc = pcall(function()
										return UserInputService:GetMouseLocation()
									end)
									p = ok and loc or Vector2.new(0, 0)
								end
								ToolTip.Container.Position = UDim2.new(0, p.X, 0, p.Y - 12)
							end
						end

						updatePosition()
						MoveConn = Creator.AddSignal(UserInputService.InputChanged, function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement then
								updatePosition(input.Position)
							end
						end)
						ToolTip:Open()
					end
				end)
			end)
			Creator.AddSignal(Tab.UIElements.Main.Destroying, hideTooltip)
		end

		Creator.AddSignal(Tab.UIElements.Main.MouseEnter, function()
			if not Tab.Locked and not Tab.Selected then
				Creator.SetThemeTag(Tab.UIElements.Main.Frame, {
					ImageTransparency = "TabBackgroundHoverTransparency",
					ImageColor3 = "TabBackgroundHover",
				}, getDur(0.1))
			end
		end)

		local function onHoverEnd()
			if Tab.Desc then
				hideTooltip()
			end
			if not Tab.Locked then
				Tween(Tab.UIElements.Main.Frame, getDur(0.1), {
					ImageTransparency = 1,
				}):Play()
			end
		end

		Creator.AddSignal(Tab.UIElements.Main.MouseLeave, onHoverEnd)
		Creator.AddSignal(Tab.UIElements.Main.InputEnded, function(input)
			if input and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				onHoverEnd()
			end
		end)

		function Tab:ScrollToTheElement(elemindex)
			local target = Tab.Elements[elemindex]
			if not target or not target.ElementFrame then
				return Tab
			end
			local sf = Tab.UIElements.ContainerFrame
			local liveScale = getLiveScale(Window, UIScale)
			local padTop = sf:FindFirstChildOfClass("UIPadding")
			local padOffset = padTop and padTop.PaddingTop.Offset or 0
			local targetCanvasY = sf.CanvasPosition.Y
				+ ((target.ElementFrame.AbsolutePosition.Y - sf.AbsolutePosition.Y) / liveScale)
				- padOffset
			local maxCanvasY = math.max(0, (sf.AbsoluteCanvasSize.Y - sf.AbsoluteWindowSize.Y) / liveScale)
			targetCanvasY = math.clamp(targetCanvasY, 0, math.max(maxCanvasY, targetCanvasY))

			sf.ScrollingEnabled = false
			Creator.Tween(sf, getDur(0.35), {
				CanvasPosition = Vector2.new(0, targetCanvasY),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			task.delay(getDur(0.38), function()
				if target.Highlight then
					target:Highlight()
				end
				if sf and sf.Parent then
					sf.ScrollingEnabled = true
				end
			end)

			return Tab
		end

		local ElementsModule = __arkxi_mods.load("src/elements/Init.lua")
		ElementsModule.Load(
			Tab,
			Tab.UIElements.ContainerFrame,
			ElementsModule.Elements,
			Window,
			ArkxiUI,
			nil,
			ElementsModule,
			UIScale,
			Tab
		)

		function Tab:LockAll()
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Lock then
					element:Lock()
				end
			end
		end
		function Tab:UnlockAll()
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Unlock then
					element:Unlock()
				end
			end
		end
		function Tab:GetLocked()
			local LockedElements = {}
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == true then
					table.insert(LockedElements, element)
				end
			end
			return LockedElements
		end
		function Tab:GetUnlocked()
			local UnlockedElements = {}
			for _, element in next, Window.AllElements do
				if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == false then
					table.insert(UnlockedElements, element)
				end
			end
			return UnlockedElements
		end

		function Tab:Select()
			return TabModule:SelectTab(Tab.Index)
		end

		task.spawn(function()
			local EmptyPageIcon
			if Tab.CustomEmptyPage.Icon then
				EmptyPageIcon = Creator.Image(Tab.CustomEmptyPage.Icon, Tab.CustomEmptyPage.Icon, 0, Window.Folder or "Temp", "EmptyPage", true)
				EmptyPageIcon.Size = UDim2.fromOffset(Tab.CustomEmptyPage.IconSize or 48, Tab.CustomEmptyPage.IconSize or 48)
			end

			local liveScale = getLiveScale(Window, UIScale)
			local topbarH = Window.Topbar and Window.Topbar.Height or 52
			if Window.UIElements and Window.UIElements.Main and Window.UIElements.Main:FindFirstChild("Main") then
				local tb = Window.UIElements.Main.Main:FindFirstChild("Topbar")
				if tb and tb.AbsoluteSize.Y > 0 then
					topbarH = tb.AbsoluteSize.Y / liveScale
				end
			end

			local Empty = New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -topbarH),
				Parent = Tab.UIElements.ContainerFrame,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = "LayoutOrder",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Center",
					FillDirection = "Vertical",
				}),
				EmptyPageIcon,
				Tab.CustomEmptyPage.Title and New("TextLabel", {
					AutomaticSize = "XY",
					Text = Tab.CustomEmptyPage.Title,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 16,
					TextTransparency = 0.45,
					BackgroundTransparency = 1,
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				}) or nil,
				Tab.CustomEmptyPage.Desc and New("TextLabel", {
					AutomaticSize = "XY",
					Text = Tab.CustomEmptyPage.Desc,
					ThemeTag = {
						TextColor3 = "Text",
					},
					TextSize = 13,
					TextTransparency = 0.6,
					BackgroundTransparency = 1,
					FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
				}) or nil,
			})

			local CreationConn
			CreationConn = Creator.AddSignal(Tab.UIElements.ContainerFrame.ChildAdded, function()
				Empty.Visible = false
				if CreationConn then
					CreationConn:Disconnect()
					CreationConn = nil
				end
			end)
		end)

		local function syncEdgeScrims()
			local canvas = Tab.UIElements.ContainerFrameCanvas
			local scroller = Tab.UIElements.ContainerFrame
			if not canvas or not scroller then return end
			local topScrim = canvas:FindFirstChild("TopEdgeScrim")
			local botScrim = canvas:FindFirstChild("BottomEdgeScrim")
			local yPos = (scroller.CanvasPosition and scroller.CanvasPosition.Y) or 0
			local maxY = math.max(0, (scroller.AbsoluteCanvasSize and scroller.AbsoluteCanvasSize.Y or 0) - (scroller.AbsoluteSize and scroller.AbsoluteSize.Y or 0))
			if topScrim then topScrim.BackgroundTransparency = yPos > 4 and 0.14 or 1 end
			if botScrim then botScrim.BackgroundTransparency = (maxY > 4 and yPos < maxY - 4) and 0.20 or 1 end
		end
		Creator.AddSignal(Tab.UIElements.ContainerFrame:GetPropertyChangedSignal("CanvasPosition"), syncEdgeScrims)

		if not TabModule.SelectedTab and not Tab.Locked then
			TabModule:SelectTab(TabIndex)
		end

		return Tab
	end

	function TabModule:OnChange(func)
		TabModule.OnChangeFunc = func
	end

	function TabModule:SelectTab(TabIndex)
		local targetTab = TabModule.Tabs[TabIndex]
		if not targetTab or targetTab.Locked then
			return
		end
		local prevIdx = TabModule.SelectedTab

		local dur = getDur(0.18)
		local isInstant = (dur <= 0) or Motion.IsReduced() or (prevIdx == nil)
		for _, TabObject in next, TabModule.Tabs do
			if not TabObject.Locked then
				local isTarget = (TabObject == targetTab)
				Tween(TabObject.UIElements.Main, dur, {
					ImageTransparency = isTarget and (Creator.GetThemeProperty("TabBackgroundActiveTransparency", Creator.Theme) or 0) or 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				if TabObject.Border then
					Creator.SetThemeTag(TabObject.UIElements.Main.Outline, {
						ImageTransparency = isTarget and "TabBorderTransparencyActive" or "TabBorderTransparency",
					}, dur)
				end
				Creator.SetThemeTag(TabObject.UIElements.Main.Frame.TextLabel, {
					TextTransparency = isTarget and "TabTextTransparencyActive" or "TabTextTransparency",
				}, dur)
				if TabObject.UIElements.Icon and not TabObject.IconColor then
					local iconImg = TabObject.UIElements.Icon:FindFirstChild("ImageLabel")
					if iconImg then
						Creator.SetThemeTag(iconImg, {
							ImageTransparency = isTarget and "TabIconTransparencyActive" or "TabIconTransparency",
						}, dur)
					end
				end
				TabObject.Selected = isTarget
			end
		end

		if TabModule.TabHighlight and targetTab.UIElements.Main then
			local bar = TabModule.TabHighlight
			local mainPos = targetTab.UIElements.Main.AbsolutePosition
			if mainPos then
				local parentPos = bar.Parent and bar.Parent.AbsolutePosition
				local targetY = mainPos.Y - (parentPos and parentPos.Y or 0)
				local curX = bar.Position and bar.Position.X
				local nextPos = UDim2.new(curX and curX.Scale or 0, curX and curX.Offset or 0, 0, targetY)
				if isInstant then
					bar.Position = nextPos
					bar.Visible = true
				else
					bar.Visible = true
					Motion.Spring(bar, "Position", nextPos, "Tab")
				end
			end
		end

		TabFactory.AnimateSwitch(TabModule, TabIndex, TabModule.Containers[TabIndex], {
			prevIdx = prevIdx,
			instant = isInstant,
			reducedMotion = (dur <= 0),
			onBeforeShow = function(activeContainer)
				local topScrim = activeContainer:FindFirstChild("TopEdgeScrim")
				local botScrim = activeContainer:FindFirstChild("BottomEdgeScrim")
				local scroller = targetTab.UIElements and targetTab.UIElements.ContainerFrame
				if scroller and (topScrim or botScrim) then
					local yPos = (scroller.CanvasPosition and scroller.CanvasPosition.Y) or 0
					if topScrim then topScrim.BackgroundTransparency = yPos > 4 and 0.14 or 1 end
					local maxY = math.max(0, (scroller.AbsoluteCanvasSize and scroller.AbsoluteCanvasSize.Y or 0) - (scroller.AbsoluteSize and scroller.AbsoluteSize.Y or 0))
					if botScrim then botScrim.BackgroundTransparency = (maxY > 4 and yPos < maxY - 4) and 0.20 or 1 end
				end
			end,
		})

		if TabModule.OnChangeFunc then
			TabModule.OnChangeFunc(TabIndex)
		end
	end

	return TabModule
end

function TabFactory.Init(WindowTable, ArkxiUITable, ToolTipParent, TabHighlight)
	return createTabController(WindowTable, ArkxiUITable, ToolTipParent, TabHighlight)
end

-- Safe fallback proxy if called directly outside Init
function TabFactory.New(Config, UIScale)
	local win = Config and Config.Window
	if win and win.TabModule and win.TabModule.New then
		return win.TabModule.New(Config, UIScale)
	end
	return createTabController(win or { UIPadding = 12, Gap = 5, NewElements = true, Topbar = { Height = 52 }, UIElements = {} }, nil, nil, nil).New(Config, UIScale)
end

return TabFactory
end

__arkxi_mods.defs["src/components/window/Section.lua"] = function()
local Section = {}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local New = Creator.New
local Tween = Creator.Tween

local TabModule = __arkxi_mods.load("src/components/window/Tab.lua")

function Section.New(SectionConfig, Parent, Folder, UIScale, Window)
	local SectionModule = {
		Title = SectionConfig.Title or "Section",
		Icon = SectionConfig.Icon,
		IconThemed = SectionConfig.IconThemed,
		Opened = SectionConfig.Opened or false,

		HeaderSize = 44,
		IconSize = 18,

		Expandable = false,
	}

	local function getLiveScale()
		if Window and Window.GetUIScale then
			local s = Window:GetUIScale()
			if typeof(s) == "number" and s > 0 then
				return s
			end
		end
		if typeof(Creator.UIScale) == "number" and Creator.UIScale > 0 then
			return Creator.UIScale
		end
		if typeof(UIScale) == "number" and UIScale > 0 then
			return UIScale
		end
		return 1
	end

	local IconFrame
	if SectionModule.Icon then
		IconFrame = Creator.Image(
			SectionModule.Icon,
			SectionModule.Icon,
			0,
			Folder,
			"Section",
			true,
			SectionModule.IconThemed,
			"TabSectionIcon"
		)

		IconFrame.Size = UDim2.new(0, SectionModule.IconSize, 0, SectionModule.IconSize)
		if IconFrame:FindFirstChild("ImageLabel") then
			IconFrame.ImageLabel.ImageTransparency = 0.28
		end
	end

	local ChevronIconData = Creator.Icon("chevron-down")
	local ChevronIconFrame = New("Frame", {
		Size = UDim2.new(0, SectionModule.IconSize, 0, SectionModule.IconSize),
		BackgroundTransparency = 1,
		Visible = false,
	}, {
		New("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = ChevronIconData and ChevronIconData[1] or "",
			ImageRectSize = ChevronIconData and ChevronIconData[2] and ChevronIconData[2].ImageRectSize,
			ImageRectOffset = ChevronIconData and ChevronIconData[2] and ChevronIconData[2].ImageRectPosition,
			ThemeTag = {
				ImageColor3 = "Icon",
			},
			ImageTransparency = 0.55,
		}),
	})

	local SectionFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
		BackgroundTransparency = 1,
		Parent = Parent,
		ClipsDescendants = true,
	}, {
		New("TextButton", {
			Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
			BackgroundTransparency = 1,
			Text = "",
		}, {
			IconFrame,
			New("TextLabel", {
				Text = SectionModule.Title,
				TextXAlignment = "Left",
				Size = UDim2.new(
					1,
					IconFrame and (-SectionModule.IconSize - 10) * 2
						or (-SectionModule.IconSize - 10),
					1,
					0
				),
				ThemeTag = {
					TextColor3 = "Text",
				},
				FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
				TextSize = 13,
				BackgroundTransparency = 1,
				TextTransparency = 0.55,
				TextWrapped = true,
			}),
			New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, 10),
			}),
			ChevronIconFrame,
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11),
			}),
		}),
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			Name = "Content",
			Visible = true,
			Position = UDim2.new(0, 0, 0, SectionModule.HeaderSize),
		}, {
			New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, (Window and Window.Gap) or 5),
				VerticalAlignment = "Bottom",
			}),
		}),
	})

	function SectionModule:Tab(TabConfig)
		if not SectionModule.Expandable then
			SectionModule.Expandable = true
			ChevronIconFrame.Visible = true
		end
		TabConfig.Parent = SectionFrame.Content
		if Window and Window.TabModule and Window.TabModule.New then
			return Window.TabModule.New(TabConfig, getLiveScale())
		end
		return TabModule.New(TabConfig, getLiveScale())
	end

	function SectionModule:Open()
		if SectionModule.Expandable then
			SectionModule.Opened = true
			local liveScale = getLiveScale()
			Tween(SectionFrame, 0.28, {
				Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize + (SectionFrame.Content.AbsoluteSize.Y / liveScale)),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			Tween(ChevronIconFrame.ImageLabel, 0.14, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	function SectionModule:Close()
		if SectionModule.Expandable then
			SectionModule.Opened = false
			Tween(SectionFrame, 0.22, {
				Size = UDim2.new(1, 0, 0, SectionModule.HeaderSize),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			Tween(ChevronIconFrame.ImageLabel, 0.14, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
	end

	Creator.AddSignal(SectionFrame.TextButton.MouseButton1Click, function()
		if SectionModule.Expandable then
			if SectionModule.Opened then
				SectionModule:Close()
			else
				SectionModule:Open()
			end
		end
	end)

	Creator.AddSignal(SectionFrame.Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if SectionModule.Opened then
			SectionModule:Open()
		end
	end)

	if SectionModule.Opened then
		task.defer(function()
			SectionModule:Open()
		end)
	end

	return SectionModule
end

return Section
end

__arkxi_mods.defs["src/components/search/Icons.lua"] = function()
return { -- lucide
	Tab = "table-of-contents",
	Paragraph = "type",
	Button = "square-mouse-pointer",
	Toggle = "toggle-right",
	Slider = "sliders-horizontal",
	Keybind = "command",
	Input = "text-cursor-input",
	Dropdown = "chevrons-up-down",
	Code = "terminal",
	Colorpicker = "palette",
	ProgressBar = "chart-bar",
	Image = "image",
	Group = "layout-grid",
	HStack = "columns-2",
	VStack = "rows-2",
	Viewport = "box",
	Divider = "minus",
	Space = "move-vertical",
}
end

__arkxi_mods.defs["src/components/search/Init.lua"] = function()
-- ArkxiUI Top-Anchored Command Palette (Ctrl+K)
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local SearchBar = {
	Margin = 12,
	Padding = 10,
}

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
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

		Icons = __arkxi_mods.load("src/components/search/Icons.lua"),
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
end

__arkxi_mods.defs["src/components/window/Init.lua"] = function()
-- /* src/components/Window/Init.lua */

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))
local RunService = cloneref(game:GetService("RunService"))
local Players = cloneref(game:GetService("Players"))

local function GetCurrentCamera()
	return workspace.CurrentCamera
end

local function GetGuiTopInset()
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	return (ok and typeof(inset) == "Vector2" and inset.Y) or 0
end

local function GetLiveScale(arkxiUI)
	local s = arkxiUI and arkxiUI.UIScale
	if typeof(s) == "number" and s > 0 then
		return s
	end
	return 1
end

local function ValidateImageBytes(bytes)
	if type(bytes) ~= "string" or #bytes < 16 then
		return false
	end
	local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
	return (b1 == 0x89 and b2 == 0x50 and b3 == 0x4E and b4 == 0x47)
		or (b1 == 0xFF and b2 == 0xD8 and b3 == 0xFF)
		or (b1 == 0x47 and b2 == 0x49 and b3 == 0x46 and b4 == 0x38)
		or (bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP")
end

local Acrylic = __arkxi_mods.load("src/utils/Acrylic/Init.lua")

local Creator = __arkxi_mods.load("src/modules/Creator.lua")
local DynamicShapeModule = __arkxi_mods.load("src/modules/DynamicShape.lua")
local New = Creator.New
local Tween = Creator.Tween

--local UIComponents = require("../Components/UI.lua")
local CreateLabel = __arkxi_mods.load("src/components/ui/Label.lua").New
local CreateButton = __arkxi_mods.load("src/components/ui/Button.lua").New
local CreateScrollSlider = __arkxi_mods.load("src/components/ui/ScrollSlider.lua").New
local Tag = __arkxi_mods.load("src/components/ui/Tag.lua")

local ConfigManager = __arkxi_mods.load("src/config/Init.lua")

local Notified = false

local function normalizeDragStyle(style)
	local list = Creator.DragStyles
	if type(style) == "string" and type(list) == "table" then
		for _, valid in ipairs(list) do
			if valid == style then
				return valid
			end
		end
	end
	return "Off"
end

local function normalizeDensity(mode)
	if mode == "Compact" or mode == "Default" or mode == "Comfortable" then
		return mode
	end
	return "Default"
end

return function(Config)
	if Config.ArkxiUI and Config.ArkxiUI.DragStyles == nil then
		Config.ArkxiUI.DragStyles = Creator.DragStyles
	end

	if Config.Roundness ~= nil then
		DynamicShapeModule:SetRoundness(Config.Roundness)
	end
	local initialRoundness = DynamicShapeModule:GetRoundness()

	local isNewElements = Config.NewElements ~= false
	local densityMode = normalizeDensity(Config.Density)
	local densityPresets = {
		Compact = {
			Scale = 0.78,
			UIPadding = 9,
			Gap = 4,
			ElementPadding = isNewElements and 8 or 10,
			ElementInnerY = isNewElements and 4 or 0,
			MinRowHeightPC = 33,
			MinRowHeightTouch = 34,
		},
		Default = {
			Scale = 1.0,
			UIPadding = 12,
			Gap = 5,
			ElementPadding = isNewElements and 10 or 13,
			ElementInnerY = isNewElements and 5 or 0,
			MinRowHeightPC = 42,
			MinRowHeightTouch = 44,
		},
		Comfortable = {
			Scale = 1.25,
			UIPadding = 15,
			Gap = 6,
			ElementPadding = isNewElements and 13 or 16,
			ElementInnerY = isNewElements and 6 or 0,
			MinRowHeightPC = 53,
			MinRowHeightTouch = 55,
		},
	}
	local initialPreset = densityPresets[densityMode]

	local Window = {
		Title = Config.Title or "UI Library",
		Author = Config.Author,
		Icon = Config.Icon,
		IconSize = Config.IconSize or 22,
		IconThemed = Config.IconThemed,
		IconRadius = Config.IconRadius or 0,
		Folder = Config.Folder,
		Resizable = Config.Resizable ~= false,
		Background = Config.Background,
		BackgroundImageTransparency = Config.BackgroundImageTransparency or 0,
		ShadowTransparency = Config.ShadowTransparency or 0.6,
		User = Config.User or {},
		Footer = Config.Footer or {},
		Topbar = Config.Topbar or { Height = 52, ButtonsType = "Default" }, -- Default or Mac

		Size = Config.Size,

		MinSize = Config.MinSize or Vector2.new(560, 350),
		MaxSize = Config.MaxSize or Vector2.new(850, 560),

		TopBarButtonIconSize = Config.TopBarButtonIconSize,

		ToggleKey = Config.ToggleKey,
		ElementsRadius = Config.ElementsRadius,
		Radius = Config.Radius or 24,
		Transparent = Config.Transparent or false,
		HideSearchBar = Config.HideSearchBar ~= false,
		ScrollBarEnabled = Config.ScrollBarEnabled or false,
		SideBarWidth = Config.SideBarWidth or 200,
		Acrylic = Config.Acrylic or false,
		NewElements = Config.NewElements ~= false,
		IgnoreAlerts = Config.IgnoreAlerts or false,
		HidePanelBackground = Config.HidePanelBackground or false,
		AutoScale = Config.AutoScale ~= false,
		OpenButton = Config.OpenButton,
		DragFrameSize = 160,
		DragStyle = normalizeDragStyle(Config.DragStyle),
		DragStyles = Creator.DragStyles,

		Position = UDim2.new(0.5, 0, 0.5, 0),
		UICorner = 16, -- Window.Radius (16)
		Roundness = initialRoundness,
		Density = densityMode,
		DensityPresets = densityPresets,
		UIPadding = initialPreset.UIPadding,
		UIElements = {},
		CanDropdown = true,
		Closed = false,
		Parent = Config.Parent,
		Destroyed = false,
		IsFullscreen = false,
		CanResize = Config.Resizable ~= false,
		IsOpenButtonEnabled = true,

		CurrentConfig = nil,
		ConfigManager = nil,
		AcrylicPaint = nil,
		CurrentTab = nil,
		TabModule = nil,

		OnOpenCallback = nil,
		OnCloseCallback = nil,
		OnDestroyCallback = nil,

		IsPC = false,

		Gap = initialPreset.Gap,

		TopBarButtons = {},
		AllElements = {},

		ElementConfig = {},

		PendingFlags = {},

		IsToggleDragging = false,

		_densityListeners = {},
		_userScale = (Config.ArkxiUI and typeof(Config.ArkxiUI.UIScale) == "number" and Config.ArkxiUI.UIScale > 0) and Config.ArkxiUI.UIScale or 1,
		_fitScale = 1,
		_userPositioned = false,
		FitScale = 1,
	}

	Window.UICorner = Window.Radius

	Window.TopBarButtonIconSize = Window.TopBarButtonIconSize or (Window.Topbar.ButtonsType == "Mac" and 11 or 16)

	Window.ElementConfig = {
		UIPadding = initialPreset.ElementPadding,
		UICorner = Window.ElementsRadius or 12,
	}

	if Config.ArkxiUI then
		Config.ArkxiUI.Roundness = initialRoundness
	end

	local _windowCorners = {}
	local function trackWindowCorner(corner, baseRadius)
		if corner and type(baseRadius) == "number" and baseRadius > 0 and baseRadius < 99 then
			_windowCorners[#_windowCorners + 1] = { inst = corner, base = baseRadius }
		end
		return corner
	end
	local function scaledCornerRadius(baseRadius)
		return UDim.new(0, math.floor(baseRadius * (Window.Roundness or 1) + 0.5))
	end
	local function applyWindowCornerRadius(mult)
		local r = (type(mult) == "number" and mult == mult and mult ~= math.huge and mult ~= -math.huge) and mult or DynamicShapeModule:GetRoundness()
		Window.Roundness = r
		if Config.ArkxiUI then
			Config.ArkxiUI.Roundness = r
		end
		for i = #_windowCorners, 1, -1 do
			local item = _windowCorners[i]
			local corner = item and item.inst
			local base = item and item.base
			if corner and type(base) == "number" and base > 0 and base < 99 then
				local ok = pcall(function()
					corner.CornerRadius = UDim.new(0, math.floor(base * r + 0.5))
				end)
				if not ok then
					table.remove(_windowCorners, i)
				end
			end
		end
	end

	local WindowSize = Window.Size or UDim2.new(0, 580, 0, 460)
	Window.Size = UDim2.new(
		WindowSize.X.Scale,
		math.clamp(WindowSize.X.Offset, Window.MinSize.X, Window.MaxSize.X),
		WindowSize.Y.Scale,
		math.clamp(WindowSize.Y.Offset, Window.MinSize.Y, Window.MaxSize.Y)
	)

	local function IsIgnoreGuiInset()
		local sg = Config.ArkxiUI and Config.ArkxiUI.ScreenGui
		if sg then
			local ok, val = pcall(function()
				return sg.IgnoreGuiInset
			end)
			if ok then
				return val == true
			end
		end
		return false
	end

	local function GetCenterPosition()
		local insetTop = IsIgnoreGuiInset() and GetGuiTopInset() or 0
		return UDim2.new(0.5, 0, 0.5, math.floor(insetTop * 0.5 + 0.5))
	end

	local function ComputeFitScale()
		if not Window.AutoScale then
			return 1
		end
		local cam = GetCurrentCamera()
		local vp = cam and cam.ViewportSize
		if not vp or vp.X <= 0 or vp.Y <= 0 then
			return 1
		end
		local winW = (Window.Size and Window.Size.X and Window.Size.X.Offset) or 0
		local winH = (Window.Size and Window.Size.Y and Window.Size.Y.Offset) or 0
		if winW <= 0 or winH <= 0 then
			return 1
		end
		local insetTop = GetGuiTopInset()
		local usableW = math.max(vp.X - 32, 260)
		local usableH = math.max(vp.Y - insetTop - 20, 220)
		return math.clamp(math.min(1, usableW / winW, usableH / winH), 0.55, 1)
	end

	local function GetTargetScale()
		return math.clamp((Window._userScale or 1) * (Window._fitScale or 1), 0.3, 2)
	end

	local function ApplyEffectiveScale(instant)
		local effective = GetTargetScale()
		Config.ArkxiUI.UIScale = effective
		Window.FitScale = Window._fitScale or 1
		if Creator.SetUIScale then
			Creator.SetUIScale(effective)
		else
			Creator.UIScale = effective
		end
		if Config.ArkxiUI.UIScaleObj then
			local reduced = Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)
			local dur = (instant or reduced) and 0 or 0.2
			if dur == 0 then
				if Creator.CancelTweens then
					Creator.CancelTweens(Config.ArkxiUI.UIScaleObj)
				end
				Config.ArkxiUI.UIScaleObj.Scale = effective
			else
				Tween(Config.ArkxiUI.UIScaleObj, dur, { Scale = effective }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		if Config.ArkxiUI.DropdownScaleObj then
			Config.ArkxiUI.DropdownScaleObj.Scale = effective
		end
		return effective
	end

	Window.Position = GetCenterPosition()

	if typeof(Window.Topbar) ~= "table" or next(Window.Topbar) == nil then
		Window.Topbar = { Height = 52, ButtonsType = "Default" }
	end

	if not RunService:IsStudio() and Window.Folder and type(writefile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
			if not isfolder("ArkxiUI/" .. Window.Folder) then makefolder("ArkxiUI/" .. Window.Folder) end
			if not isfolder("ArkxiUI/" .. Window.Folder .. "/assets") then makefolder("ArkxiUI/" .. Window.Folder .. "/assets") end
			if not isfolder(Window.Folder) then makefolder(Window.Folder) end
			if not isfolder(Window.Folder .. "/assets") then makefolder(Window.Folder .. "/assets") end
		end)
	end

	local UICorner = trackWindowCorner(New("UICorner", {
		CornerRadius = scaledCornerRadius(Window.UICorner),
	}), Window.UICorner)

	if Window.Folder then
		Window.ConfigManager = ConfigManager:Init(Window)
	end

	if Window.Acrylic then
		local AcrylicPaint, BlurModule = Acrylic.AcrylicPaint({ UseAcrylic = Window.Acrylic })

		Window.AcrylicPaint = AcrylicPaint
	end

	local ResizeGrip = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(1, -10, 1, -10),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Name = "Grip",
	}, {
		New("Frame", {
			Size = UDim2.new(0, 10, 0, 1.5),
			Position = UDim2.new(0.5, 1, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BackgroundTransparency = 0.72,
			ThemeTag = { BackgroundColor3 = "Icon" },
			Name = "Line1",
		}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
		New("Frame", {
			Size = UDim2.new(0, 5, 0, 1.5),
			Position = UDim2.new(0.5, 4, 0.5, 5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BackgroundTransparency = 0.72,
			ThemeTag = { BackgroundColor3 = "Icon" },
			Name = "Line2",
		}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
	})

	local ResizeHandle = New("Frame", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(1, -2, 1, -2),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 99,
		Active = true,
	}, {
		ResizeGrip,
	})

	local function setResizeGripTransparency(t)
		if ResizeGrip then
			if ResizeGrip:FindFirstChild("Line1") then
				Tween(ResizeGrip.Line1, 0.14, { BackgroundTransparency = t }):Play()
			end
			if ResizeGrip:FindFirstChild("Line2") then
				Tween(ResizeGrip.Line2, 0.14, { BackgroundTransparency = t }):Play()
			end
		end
	end
	local FullScreenIconData = Creator.Icon("expand")
	local FullScreenIcon = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1, -- .65
		ImageColor3 = Color3.new(0, 0, 0),
		ZIndex = 98,
		Active = false, -- true
	}, {
		New("ImageLabel", {
			Size = UDim2.new(0, 70, 0, 70),
			Image = FullScreenIconData and FullScreenIconData[1],
			ImageRectOffset = FullScreenIconData and FullScreenIconData[2] and FullScreenIconData[2].ImageRectPosition,
			ImageRectSize = FullScreenIconData and FullScreenIconData[2] and FullScreenIconData[2].ImageRectSize,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageTransparency = 1,
		}),
	})

	local FullScreenBlur = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1, -- .65
		ImageColor3 = Color3.new(0, 0, 0),
		ZIndex = 999,
		Active = false, -- true
	})

	-- local TabHighlight = Creator.NewRoundFrame(Window.UICorner-(Window.UIPadding/2), "Squircle", {
	--     Size = UDim2.new(1,0,0,0),
	--     ImageTransparency = .95,
	--     ThemeTag = {
	--         ImageColor3 = "Text",
	--     }
	-- })

	local SideBarFramePadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,Window.UIPadding/2),
		--PaddingLeft = UDim.new(0,4+(Window.UIPadding/2)),
		--PaddingRight = UDim.new(0,4+(Window.UIPadding/2)),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})
	local SideBarListLayout = New("UIListLayout", {
		SortOrder = "LayoutOrder",
		Padding = UDim.new(0, Window.Gap),
	})
	local SideBarPadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,4),
		PaddingLeft = UDim.new(0, Window.UIPadding / 2),
		PaddingRight = UDim.new(0, Window.UIPadding / 2),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})

	Window.UIElements.SideBar = New("ScrollingFrame", {
		Size = UDim2.new(
			1,
			Window.ScrollBarEnabled and -3 - (Window.UIPadding / 2) or 0,
			1,
			not Window.HideSearchBar and -34 - 12 or 0
		),
		Position = UDim2.new(0, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollingDirection = "Y",
		ClipsDescendants = true,
		VerticalScrollBarPosition = "Left",
	}, {
		New("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Size = UDim2.new(1, 0, 0, 0),
			Name = "Frame",
		}, {
			SideBarFramePadding,
			SideBarListLayout,
		}),
		SideBarPadding,
		--TabHighlight
	})

	Window.UIElements.SideBarContainer = New("Frame", {
		Size = UDim2.new(
			0,
			Window.SideBarWidth,
			1,
			Window.User.Enabled and -Window.Topbar.Height - 42 - (Window.UIPadding * 2) or -Window.Topbar.Height
		),
		Position = UDim2.new(0, 0, 0, Window.Topbar.Height),
		BackgroundTransparency = 1,
		Visible = true,
	}, {
		New("Frame", {
			Name = "Content",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, not Window.HideSearchBar and -39 - 6 - Window.UIPadding or -Window.UIPadding / 2),
			Position = UDim2.new(0, 0, 1, -Window.UIPadding / 2),
			AnchorPoint = Vector2.new(0, 1),
		}),
		Window.UIElements.SideBar,
	})

	if Window.ScrollBarEnabled then
		CreateScrollSlider(
			Window.UIElements.SideBar,
			Window.UIElements.SideBarContainer.Content,
			Window,
			3,
			Config.ArkxiUI
		)
	end

	local MainBarPadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,Window.UIPadding/2),
		PaddingLeft = UDim.new(0, Window.UIPadding / 2),
		PaddingRight = UDim.new(0, Window.UIPadding / 2),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})

	Window.UIElements.MainBar = New("Frame", {
		Size = UDim2.new(1, -Window.SideBarWidth, 1, -Window.Topbar.Height),
		Position = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "PanelBackground",
				ImageTransparency = "PanelBackgroundTransparency",
			},
			-- ImageColor3 = Color3.new(1,1,1),
			-- ImageTransparency = .95,
			ZIndex = 3,
			Name = "Background",
			Visible = not Window.HidePanelBackground,
		}),
		MainBarPadding,
	})

	local Blur = New("ImageLabel", { -- Shadow
		Image = "rbxassetid://8992230677",
		ThemeTag = {
			ImageColor3 = "WindowShadow",
			--ImageTransparency = "WindowShadowTransparency",
		},
		ImageTransparency = 1, -- .7
		Size = UDim2.new(1, 100, 1, 100),
		Position = UDim2.new(0, -100 / 2, 0, -100 / 2),
		ScaleType = "Slice",
		SliceCenter = Rect.new(99, 99, 99, 99),
		BackgroundTransparency = 1,
		ZIndex = -999999999999999,
		Name = "Blur",
	})

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		Window.IsPC = false
	elseif UserInputService.KeyboardEnabled then
		Window.IsPC = true
	else
		Window.IsPC = nil
	end

	--Window.IsPC = true

	-- local OpenButtonContainer = nil
	-- local OpenButton = nil
	-- local OpenButtonIcon = nil

	local UserIcon
	if Window.User then
		local function GetUserThumb()
			local okT, ImageId = pcall(function()
				return Players:GetUserThumbnailAsync(
					Window.User.Anonymous and 1 or Players.LocalPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size420x420
				)
			end)
			return (okT and ImageId) or ""
		end

		UserIcon = New("TextButton", {
			Size = UDim2.new(
				0,
				math.max(0, Window.SideBarWidth - (Window.UIPadding / 2)),
				0,
				42 + Window.UIPadding
			),
			Position = UDim2.new(0, Window.UIPadding / 2, 1, -(Window.UIPadding / 2)),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Visible = Window.User.Enabled or false,
		}, {
			Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "SquircleOutline", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Text",
				},
				ImageTransparency = 1, -- .85
				Name = "Outline",
			}, {
				New("UIGradient", {
					Rotation = 78,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255)),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.0, 0.1),
						NumberSequenceKeypoint.new(0.5, 1),
						NumberSequenceKeypoint.new(1.0, 0.1),
					}),
				}),
			}),
			Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "Squircle", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Text",
				},
				ImageTransparency = 1, -- .95
				Name = "UserIcon",
			}, {
				New("ImageLabel", {
					Image = GetUserThumb(),
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 42, 0, 42),
					ThemeTag = {
						BackgroundColor3 = "Text",
					},
					BackgroundTransparency = 0.93,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				}),
				New("Frame", {
					AutomaticSize = "XY",
					BackgroundTransparency = 1,
				}, {
					New("TextLabel", {
						Text = Window.User.Anonymous and "Anonymous" or Players.LocalPlayer.DisplayName,
						TextSize = 17,
						ThemeTag = {
							TextColor3 = "Text",
						},
						FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
						AutomaticSize = "Y",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -(42 / 2) - 6, 0, 0),
						TextTruncate = "AtEnd",
						TextXAlignment = "Left",
						Name = "DisplayName",
					}),
					New("TextLabel", {
						Text = Window.User.Anonymous and "anonymous" or Players.LocalPlayer.Name,
						TextSize = 15,
						TextTransparency = 0.6,
						ThemeTag = {
							TextColor3 = "Text",
						},
						FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
						AutomaticSize = "Y",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -(42 / 2) - 6, 0, 0),
						TextTruncate = "AtEnd",
						TextXAlignment = "Left",
						Name = "UserName",
					}),
					New("UIListLayout", {
						Padding = UDim.new(0, 4),
						HorizontalAlignment = "Left",
					}),
				}),
				New("UIListLayout", {
					Padding = UDim.new(0, Window.UIPadding),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, Window.UIPadding / 2),
					PaddingRight = UDim.new(0, Window.UIPadding / 2),
				}),
			}),
		})

		function Window.User:Enable()
			Window.User.Enabled = true
			Tween(
				Window.UIElements.SideBarContainer,
				0.25,
				{ Size = UDim2.new(0, Window.SideBarWidth, 1, -Window.Topbar.Height - 42 - (Window.UIPadding * 2)) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			UserIcon.Visible = true
		end
		function Window.User:Disable()
			Window.User.Enabled = false
			Tween(
				Window.UIElements.SideBarContainer,
				0.25,
				{ Size = UDim2.new(0, Window.SideBarWidth, 1, -Window.Topbar.Height) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			UserIcon.Visible = false
		end
		function Window.User:SetAnonymous(v)
			if v ~= false then
				v = true
			end
			Window.User.Anonymous = v
			UserIcon.UserIcon.ImageLabel.Image = GetUserThumb()
			UserIcon.UserIcon.Frame.DisplayName.Text = v and "Anonymous" or Players.LocalPlayer.DisplayName
			UserIcon.UserIcon.Frame.UserName.Text = v and "anonymous" or Players.LocalPlayer.Name
		end

		if Window.User.Enabled then
			Window.User:Enable()
		else
			Window.User:Disable()
		end

		if Window.User.Callback then
			Creator.AddSignal(UserIcon.MouseButton1Click, function()
				Window.User.Callback()
			end)
			Creator.AddSignal(UserIcon.MouseEnter, function()
				Tween(UserIcon.UserIcon, 0.04, { ImageTransparency = 0.95 }):Play()
				Tween(UserIcon.Outline, 0.04, { ImageTransparency = 0.85 }):Play()
			end)
			Creator.AddSignal(UserIcon.InputEnded, function()
				Tween(UserIcon.UserIcon, 0.04, { ImageTransparency = 1 }):Play()
				Tween(UserIcon.Outline, 0.04, { ImageTransparency = 1 }):Play()
			end)
		end
	end

	local Outline1
	local Outline2

	local IsVideoBG = false
	local BGImage = nil

	local BGVideo = typeof(Window.Background) == "string" and string.match(Window.Background, "^video:(.+)") or nil

	local BGHttpImage = typeof(Window.Background) == "string"
			and not BGVideo
			and string.match(Window.Background, "^https?://.+")
		or nil

	local BGRobloxImage = typeof(Window.Background) == "string"
			and not BGVideo
			and string.match(Window.Background, "^rbxassetid://%d+")
		or nil

	local function GetImageExtension(url)
		if not url or typeof(url) ~= "string" then
			return ".png"
		end
		local cleanUrl = url:match("^([^?#]+)") or url
		local ext = cleanUrl:match("%.(%w+)$")
		if ext then
			ext = ext:lower()
			if ext == "jpg" or ext == "jpeg" or ext == "png" or ext == "webp" then
				return "." .. ext
			end
		end
		return ".png"
	end

	--print(GetImageExtension(BGImageUrl))

	if typeof(Window.Background) == "string" and BGVideo then
		IsVideoBG = true

		local resolvedVideo = BGVideo
		if string.find(BGVideo, "http") then
			local videoPath = (Window.Folder or "Temp") .. "/assets/." .. Creator.SanitizeFilename(BGVideo) .. ".webm"
			local hasFs = (type(isfile) == "function" and type(writefile) == "function" and type(getcustomasset) == "function")
			if hasFs then
				if not isfile(videoPath) then
					local success, result = pcall(function()
						local response = game.HttpGet and game:HttpGet(BGVideo)
							or (Creator.Request and Creator.Request({
								Url = BGVideo,
								Method = "GET",
								Headers = { ["User-Agent"] = "Roblox/Exploit" },
							}).Body)
						if type(response) == "string" and #response > 16 then
							writefile(videoPath, response)
						else
							error("empty video response")
						end
					end)
					if not success then
						warn("[ ArkxiUI.Window.Background ] Failed to download video: " .. tostring(result))
					end
				end

				local success, customAsset = pcall(function()
					return getcustomasset(videoPath)
				end)
				if success and typeof(customAsset) == "string" then
					resolvedVideo = customAsset
				else
					warn("[ ArkxiUI.Window.Background ] Failed to load custom asset: " .. tostring(customAsset))
					resolvedVideo = ""
				end
			else
				resolvedVideo = ""
			end
		end

		BGImage = New("VideoFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Video = resolvedVideo,
			Looped = true,
			Volume = 0,
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
		if resolvedVideo ~= "" then
			pcall(function()
				BGImage:Play()
			end)
		end
	elseif BGHttpImage then
		local imagePath = (Window.Folder or "Temp")
			.. "/assets/."
			.. Creator.SanitizeFilename(BGHttpImage)
			.. GetImageExtension(BGHttpImage)

		local resolvedAsset = ""
		local hasFs = (type(isfile) == "function" and type(writefile) == "function" and type(getcustomasset) == "function")
		if hasFs then
			if not isfile(imagePath) then
				local success, result = pcall(function()
					local response = game.HttpGet and game:HttpGet(BGHttpImage)
						or (Creator.Request and Creator.Request({
							Url = BGHttpImage,
							Method = "GET",
							Headers = { ["User-Agent"] = "Roblox/Exploit" },
						}).Body)

					local okBytes = (Config.ArkxiUI and Config.ArkxiUI.ValidateImageBytes and Config.ArkxiUI.ValidateImageBytes(response))
						or ValidateImageBytes(response)
					if not okBytes then
						error("invalid image bytes")
					end
					writefile(imagePath, response)
				end)

				if not success then
					warn("[ Window.Background ] Failed to download image: " .. tostring(result))
				end
			end

			if isfile(imagePath) then
				local success, customAsset = pcall(function()
					return getcustomasset(imagePath)
				end)
				if success and typeof(customAsset) == "string" then
					resolvedAsset = customAsset
				else
					warn("[ Window.Background ] Failed to load custom asset: " .. tostring(customAsset))
				end
			end
		end

		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = resolvedAsset,
			ImageTransparency = 0,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	elseif BGRobloxImage then
		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = BGRobloxImage,
			ImageTransparency = 0,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	elseif Window.Background then
		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = typeof(Window.Background) == "string" and Window.Background or "",
			ImageTransparency = 1,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	end

	local BottomDragFrame = Creator.NewRoundFrame(99, "Squircle", {
		ImageTransparency = 0.8,
		ImageColor3 = Color3.new(1, 1, 1),
		Size = UDim2.new(0, 0, 0, 4), -- 200
		Position = UDim2.new(0.5, 0, 1, 4),
		AnchorPoint = Vector2.new(0.5, 0),
	}, {
		New("TextButton", {
			Size = UDim2.new(1, 12, 1, 12),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Active = true,
			ZIndex = 99,
			Name = "Frame",
		}),
	})

	function createAuthor(text)
		return New("TextLabel", {
			Text = text,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			BackgroundTransparency = 1,
			TextTransparency = 0.35,
			AutomaticSize = "XY",
			Parent = Window.UIElements.Main and Window.UIElements.Main.Main.Topbar.Left.Title,
			TextXAlignment = "Left",
			TextSize = 13,
			LayoutOrder = 2,
			ThemeTag = {
				TextColor3 = "WindowTopbarAuthor",
			},
			Name = "Author",
		})
	end

	local WindowAuthor
	local WindowIcon

	if Window.Author then
		WindowAuthor = createAuthor(Window.Author)
	end

	local WindowTitle = New("TextLabel", {
		Text = Window.Title,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		Name = "Title",
		TextXAlignment = "Left",
		TextSize = 16,
		ThemeTag = {
			TextColor3 = "WindowTopbarTitle",
		},
	})

	Window.UIElements.Main = New("Frame", {
		Size = UDim2.new(Window.Size.X.Scale, Window.Size.X.Offset, 0, 0),
		Position = Window.Position,
		BackgroundTransparency = 1,
		Parent = Config.Parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = true,
		--GroupTransparency = 1,
	}, {
		Config.ArkxiUI.UIScaleObj,
		Window.AcrylicPaint and Window.AcrylicPaint.Frame or nil,
		Blur,
		Creator.NewRoundFrame(Window.UICorner, "Squircle", {
			ImageTransparency = 1, --  Window.Transparent and Config.ArkxiUI.TransparencyValue or 0,
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "Background",
			ThemeTag = {
				ImageColor3 = "WindowBackground",
			},
			--ZIndex = -9999,
		}, {
			BGImage,
			BottomDragFrame,
			ResizeHandle,
		}),
		--[[New("UIScale", {
			Scale = 0.89,
		}),]]
		--UIStroke,
		UICorner,
		FullScreenIcon,
		FullScreenBlur,
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Main",
			--GroupTransparency = 1,
			Visible = false,
			ZIndex = 97,
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
			Window.UIElements.SideBarContainer,
			Window.UIElements.MainBar,

			UserIcon,

			Outline2,
			New("Frame", { -- Topbar
				Size = UDim2.new(1, 0, 0, Window.Topbar.Height),
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(50, 50, 50),
				Name = "Topbar",
			}, {
				Outline1,
				--[[New("Frame", { -- Outline
                    Size = UDim2.new(1,Window.UIPadding*2, 0, 1),
                    Position = UDim2.new(0,-Window.UIPadding, 1,Window.UIPadding-2),
                    BackgroundTransparency = 0.9,
                    BackgroundColor3 = Color3.fromHex(Config.Theme.Outline),
                }),]]
				New("Frame", { -- Topbar Left Side
					AutomaticSize = "X",
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Name = "Left",
				}, {
					New("UIListLayout", {
						Padding = UDim.new(0, Window.UIPadding + 4),
						SortOrder = "LayoutOrder",
						FillDirection = "Horizontal",
						VerticalAlignment = "Center",
					}),
					New("Frame", {
						AutomaticSize = "XY",
						BackgroundTransparency = 1,
						Name = "Title",
						Size = UDim2.new(0, 0, 1, 0),
						LayoutOrder = 2,
					}, {
						New("UIListLayout", {
							Padding = UDim.new(0, 0),
							SortOrder = "LayoutOrder",
							FillDirection = "Vertical",
							VerticalAlignment = "Center",
						}),
						WindowTitle,
						WindowAuthor,
					}),
					New("UIPadding", {
						PaddingLeft = UDim.new(0, 4),
					}),
				}),
				New("CanvasGroup", {
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Name = "Center",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					AutomaticSize = "Y",
					Visible = false,
				}, {
					--[[New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),]]
					New("ScrollingFrame", { -- Topbar Center Size
						Name = "Holder",
						BackgroundTransparency = 1,
						AutomaticSize = "Y",
						ScrollBarThickness = 0,
						ScrollingDirection = "X",
						AutomaticCanvasSize = "X",
						CanvasSize = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(1, 0, 1, 0),
						--AnchorPoint = Vector2.new(0, 0.5),
						--Position = UDim2.new(0, 0, 0.5, 0),
					}, {

						New("UIListLayout", {
							FillDirection = "Horizontal",
							VerticalAlignment = "Center",
							HorizontalAlignment = "Left",
							Padding = UDim.new(0, Window.UIPadding / 2),
						}),
					}),
				}),
				New("Frame", { -- Topbar Right Side -- Window.UIElements.Main.Main.Topbar.Right
					AutomaticSize = "XY",
					BackgroundTransparency = 1,
					Position = UDim2.new(Window.Topbar.ButtonsType == "Default" and 1 or 0, 0, 0.5, 0),
					AnchorPoint = Vector2.new(Window.Topbar.ButtonsType == "Default" and 1 or 0, 0.5),
					Name = "Right",
				}, {
					New("UIListLayout", {
						Padding = UDim.new(0, Window.Topbar.ButtonsType == "Default" and 9 or 0),
						FillDirection = "Horizontal",
						SortOrder = "LayoutOrder",
					}),
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, Window.UIPadding),
					PaddingLeft = UDim.new(
						0,
						Window.Topbar.ButtonsType == "Default" and Window.UIPadding or Window.UIPadding - 2
					),
					PaddingRight = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, Window.UIPadding),
				}),
			}),
		}),
	})

	Creator.AddSignal(Window.UIElements.Main.Main.Topbar.Left:GetPropertyChangedSignal("AbsoluteSize"), function()
		local liveScale = GetLiveScale(Config.ArkxiUI)
		local LeftWidth = 0
		local RightWidth = Window.UIElements.Main.Main.Topbar.Right.UIListLayout.AbsoluteContentSize.X
			/ liveScale

		LeftWidth = Window.UIElements.Main.Main.Topbar.Left.AbsoluteSize.X / liveScale
		if Window.Topbar.ButtonsType ~= "Default" then
			LeftWidth = LeftWidth + RightWidth + Window.UIPadding - 4
		end

		Window.UIElements.Main.Main.Topbar.Center.Position =
			UDim2.new(0, LeftWidth + (Window.UIPadding / liveScale), 0.5, 0)
		Window.UIElements.Main.Main.Topbar.Center.Size = UDim2.new(
			1,
			-LeftWidth
				- (Window.UIPadding / liveScale)
				- (Window.Topbar.ButtonsType == "Default" and RightWidth + Window.UIPadding or 0),
			1,
			0
		)
	end)

	if Window.Topbar.ButtonsType ~= "Default" then
		Creator.AddSignal(Window.UIElements.Main.Main.Topbar.Right:GetPropertyChangedSignal("AbsoluteSize"), function()
			local liveScale = GetLiveScale(Config.ArkxiUI)
			Window.UIElements.Main.Main.Topbar.Left.Position = UDim2.new(
				0,
				(Window.UIElements.Main.Main.Topbar.Right.AbsoluteSize.X / liveScale) + Window.UIPadding - 4,
				0,
				0
			)
		end)
	end

	local function buildTopbarFallbackGlyph(iconName, color3, isMac)
		local sz = isMac and 7 or 12
		if iconName == "minus" then
			return New("Frame", {
				Size = UDim2.new(0, sz, 0, isMac and 1.5 or 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = color3,
				ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				Name = "FallbackGlyph",
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		elseif iconName == "x" then
			local g = New("Frame", {
				Size = UDim2.new(0, sz, 0, sz),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("Frame", {
					Size = UDim2.new(0, sz + 1, 0, isMac and 1.5 or 1.8),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = 45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
				New("Frame", {
					Size = UDim2.new(0, sz + 1, 0, isMac and 1.5 or 1.8),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = -45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
			return g
		elseif iconName == "maximize" or iconName == "minimize" then
			local sq = isMac and 6 or 10
			return New("Frame", {
				Size = UDim2.new(0, sq, 0, sq),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 2) }),
				New("UIStroke", {
					Thickness = isMac and 1.2 or 1.6,
					Color = color3,
					ThemeTag = not isMac and { Color = "WindowTopbarButtonIcon" } or nil,
				}),
			})
		elseif iconName == "search" then
			return New("Frame", {
				Size = UDim2.new(0, 14, 0, 14),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("Frame", {
					Size = UDim2.new(0, 9, 0, 9),
					Position = UDim2.new(0, 1, 0, 1),
					BackgroundTransparency = 1,
				}, {
					New("UICorner", { CornerRadius = UDim.new(1, 0) }),
					New("UIStroke", {
						Thickness = 1.6,
						Color = color3,
						ThemeTag = not isMac and { Color = "WindowTopbarButtonIcon" } or nil,
					}),
				}),
				New("Frame", {
					Size = UDim2.new(0, 5, 0, 1.6),
					Position = UDim2.new(0, 8, 0, 10),
					Rotation = 45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
		end
		return nil
	end

	function Window:CreateTopbarButton(Name, Icon, Callback, LayoutOrder, IconThemed, Color, IconSize)
		local isDefault = Window.Topbar.ButtonsType == "Default"
		local IconFrame = Creator.Image(
			Icon,
			Icon,
			0,
			Window.Folder,
			"WindowTopbarIcon",
			isDefault and true or false,
			IconThemed,
			"WindowTopbarButtonIcon"
		)
		IconFrame.Size = isDefault
				and UDim2.new(0, IconSize or Window.TopBarButtonIconSize, 0, IconSize or Window.TopBarButtonIconSize)
			or UDim2.new(0, 0, 0, 0)
		IconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		IconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		if IconFrame:FindFirstChild("ImageLabel") then
			IconFrame.ImageLabel.ImageTransparency = isDefault and 0 or 1
			if not isDefault then
				IconFrame.ImageLabel.ImageColor3 = Creator.GetTextColorForHSB(Color or Color3.fromHex("#A1A1AA"))
			end
		end

		local imgLbl = IconFrame:FindFirstChild("ImageLabel")
		local needsFallback = (not imgLbl) or (imgLbl.Image == nil) or (imgLbl.Image == "")
		local fallbackGlyph = nil
		if needsFallback then
			fallbackGlyph = buildTopbarFallbackGlyph(
				Icon,
				isDefault and Color3.fromHex("#F5F5F7") or Creator.GetTextColorForHSB(Color or Color3.fromHex("#A1A1AA")),
				not isDefault
			)
			if fallbackGlyph then
				fallbackGlyph.ZIndex = 10000
				IconFrame.Visible = false
			end
		end

		local visualSize = isDefault and math.min(math.max(Window.Topbar.Height - 16, 32), 38) or 14
		local hitSize = isDefault and 44 or 24

		local Button = Creator.NewRoundFrame(
			isDefault and math.max(8, Window.UICorner - (Window.UIPadding / 2) - 4) or 999,
			"Squircle",
			{
				Size = UDim2.new(0, visualSize, 0, visualSize),
				LayoutOrder = LayoutOrder or 999,
				ZIndex = 9999,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageColor3 = not isDefault and (Color or Color3.fromHex("#A1A1AA")) or nil,
				ThemeTag = isDefault and {
					ImageColor3 = "Text",
				} or nil,
				ImageTransparency = isDefault and 1 or 0,
			},
			{
				IconFrame,
				fallbackGlyph,
				New("UIScale", {
					Scale = 1,
				}),
			},
			true
		)

		local HitProxy = isDefault and New("TextButton", {
			Size = UDim2.new(0, hitSize, 0, hitSize),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 10000,
			AutoButtonColor = false,
		}) or nil

		local ButtonContainer = New("Frame", {
			Size = UDim2.new(0, isDefault and 38 or 24, 0, isDefault and 38 or 24),
			BackgroundTransparency = 1,
			Parent = Window.UIElements.Main.Main.Topbar.Right,
			LayoutOrder = LayoutOrder or 999,
		}, {
			Button,
			HitProxy,
		})

		Window.TopBarButtons[100 - LayoutOrder] = {
			Name = Name,
			Object = ButtonContainer,
		}

		local clickTarget = HitProxy or Button
		Creator.AddSignal(clickTarget.MouseButton1Click, function()
			if Callback then
				Callback()
			end
		end)
		Creator.AddSignal(clickTarget.MouseEnter, function()
			if isDefault then
				Tween(Button, 0.14, { ImageTransparency = 0.90 }):Play()
			else
				if fallbackGlyph then
					fallbackGlyph.Visible = true
				end
				if imgLbl then
					Tween(imgLbl, 0.1, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
				Tween(IconFrame, 0.1, {
					Size = UDim2.new(
						0,
						IconSize or Window.TopBarButtonIconSize,
						0,
						IconSize or Window.TopBarButtonIconSize
					),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)

		Creator.AddSignal(clickTarget.MouseButton1Down, function()
			Tween(Button.UIScale, 0.16, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end)

		Creator.AddSignal(clickTarget.MouseLeave, function()
			if isDefault then
				Tween(Button, 0.1, { ImageTransparency = 1 }):Play()
			else
				if imgLbl then
					Tween(imgLbl, 0.1, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
				Tween(
					IconFrame,
					0.1,
					{ Size = UDim2.new(0, 0, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
			end
		end)

		Creator.AddSignal(clickTarget.InputEnded, function()
			Tween(Button.UIScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut):Play()
		end)

		return Button
	end

	function Window.Topbar:Button(ButtonConfig)
		return Window:CreateTopbarButton(
			ButtonConfig.Name,
			ButtonConfig.Icon,
			ButtonConfig.Callback,
			ButtonConfig.LayoutOrder or 0,
			ButtonConfig.IconThemed,
			ButtonConfig.Color,
			ButtonConfig.IconSize
		)
	end

	-- local Dragged = false

	pcall(function()
		BottomDragFrame:SetAttribute("NoDragFade", true)
		if BottomDragFrame.Frame then BottomDragFrame.Frame:SetAttribute("NoDragFade", true) end
		ResizeHandle:SetAttribute("NoDragFade", true)
	end)

	local WindowDragModule = Creator.Drag(
		Window.UIElements.Main,
		{ Window.UIElements.Main.Main.Topbar, BottomDragFrame.Frame },
		function(dragging, frame, targetPos) -- On drag
			if not Window.Closed then
				if dragging then
					Window._userPositioned = true
				end
				if dragging and frame == BottomDragFrame.Frame then
					Tween(BottomDragFrame, 0.1, { ImageTransparency = 0.35 }):Play()
				else
					Tween(BottomDragFrame, 0.2, { ImageTransparency = 0.8 }):Play()
				end
				Window.Position = targetPos or Window.UIElements.Main.Position
				Window.Dragging = dragging
			end
		end,
		{ Enabled = true, BackgroundAlpha = 0.56, ContentAlpha = 0.44, Duration = 0.16, RestoreDuration = 0.22, DragStyle = Window.DragStyle }
	)

	function Window:SetDragStyle(style)
		local normalized = normalizeDragStyle(style)
		Window.DragStyle = normalized
		if WindowDragModule and WindowDragModule.SetStyle then
			normalized = WindowDragModule:SetStyle(normalized)
			Window.DragStyle = normalized
		end
		return normalized
	end

	function Window:_syncWindowRoundness(value)
		applyWindowCornerRadius(value)
		return Window.Roundness
	end

	function Window:SetRoundness(multiplier)
		local value = DynamicShapeModule:SetRoundness(multiplier)
		applyWindowCornerRadius(value)
		return value
	end
	Window.SetCornerRadius = Window.SetRoundness

	function Window:GetRoundness()
		return DynamicShapeModule:GetRoundness()
	end
	Window.GetCornerRadius = Window.GetRoundness

	function Window:SetDensity(mode)
		local normalized = normalizeDensity(mode)
		local preset = Window.DensityPresets[normalized] or Window.DensityPresets.Default
		Window.Density = normalized
		Window.UIPadding = preset.UIPadding
		Window.Gap = preset.Gap
		if Window.ElementConfig then
			Window.ElementConfig.UIPadding = preset.ElementPadding
		end

		if SideBarListLayout then
			SideBarListLayout.Padding = UDim.new(0, preset.Gap)
		end
		if SideBarFramePadding then
			SideBarFramePadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end
		if SideBarPadding then
			SideBarPadding.PaddingLeft = UDim.new(0, preset.UIPadding / 2)
			SideBarPadding.PaddingRight = UDim.new(0, preset.UIPadding / 2)
			SideBarPadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end
		if MainBarPadding then
			MainBarPadding.PaddingLeft = UDim.new(0, preset.UIPadding / 2)
			MainBarPadding.PaddingRight = UDim.new(0, preset.UIPadding / 2)
			MainBarPadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end

		local listeners = Window._densityListeners
		if type(listeners) == "table" then
			local snapshot = {}
			for key, fn in pairs(listeners) do
				if type(fn) == "function" then
					snapshot[#snapshot + 1] = { key = key, fn = fn }
				end
			end
			for i = 1, #snapshot do
				local item = snapshot[i]
				local ok = pcall(item.fn, preset, normalized)
				if not ok then
					listeners[item.key] = nil
				end
			end
		end

		return normalized
	end

	function Window:GetDensity()
		return Window.Density
	end

	if not IsVideoBG and Window.Background and typeof(Window.Background) == "table" then
		local BackgroundGradient = New("UIGradient")
		for key, value in next, Window.Background do
			BackgroundGradient[key] = value
		end

		Window.UIElements.BackgroundGradient = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Parent = Window.UIElements.Main.Background,
			ImageTransparency = Window.Transparent and Config.ArkxiUI.TransparencyValue or 0,
		}, {
			BackgroundGradient,
		})
	end

	-- local blur = require("../Blur")

	-- blur.new(Window.UIElements.Main.Background, {
	--     Corner = Window.UICorner
	-- })

	--Creator.Blur(Window.UIElements.Main.Background)
	-- local OpenButtonDragModule

	-- if not Window.IsPC then
	--     OpenButtonDragModule = Creator.Drag(OpenButtonContainer)
	-- end

	Window.OpenButtonMain = __arkxi_mods.load("src/components/window/Openbutton.lua").New(Window)

	task.spawn(function()
		if Window.Icon then
			local WindowIconContainer = New("Frame", {
				Size = UDim2.new(0, 22, 0, 22),
				BackgroundTransparency = 1,
				Parent = Window.UIElements.Main.Main.Topbar.Left,
			})

			WindowIcon = Creator.Image(
				Window.Icon,
				Window.Title,
				Window.IconRadius,
				Window.Folder,
				"Window",
				true,
				Window.IconThemed,
				"WindowTopbarIcon"
			)
			WindowIcon.Parent = WindowIconContainer
			WindowIcon.Size = UDim2.new(0, Window.IconSize, 0, Window.IconSize)
			WindowIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
			WindowIcon.AnchorPoint = Vector2.new(0.5, 0.5)

			Window.OpenButtonMain:SetIcon(Window.Icon)

			-- if Creator.Icon(tostring(Window.Icon)) and Creator.Icon(tostring(Window.Icon))[1] then
			--     -- ImageLabel.Image = Creator.Icon(Window.Icon)[1]
			--     -- ImageLabel.ImageRectOffset = Creator.Icon(Window.Icon)[2].ImageRectPosition
			--     -- ImageLabel.ImageRectSize = Creator.Icon(Window.Icon)[2].ImageRectSize
			--     -- OpenButtonIcon.Image = Creator.Icon(Window.Icon)[1]
			--     -- OpenButtonIcon.ImageRectOffset = Creator.Icon(Window.Icon)[2].ImageRectPosition
			--     -- OpenButtonIcon.ImageRectSize = Creator.Icon(Window.Icon)[2].ImageRectSize

			-- end
			-- end
		else
			Window.OpenButtonMain:SetIcon(Window.Icon)
			--OpenButtonIcon.Visible = false
		end
	end)

	function Window:SetToggleKey(keycode)
		Window.ToggleKey = keycode
	end

	function Window:SetTitle(text)
		Window.Title = text
		WindowTitle.Text = text
	end

	function Window:SetAuthor(text)
		Window.Author = text
		if not WindowAuthor then
			WindowAuthor = createAuthor(Window.Author)
		end

		WindowAuthor.Text = text
	end

	function Window:SetSize(size)
		if typeof(size) == "UDim2" then
			Window.Size = size

			Tween(Window.UIElements.Main, 0.08, { Size = size }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if not Window.IsFullscreen and Window.AutoScale then
				Window._fitScale = ComputeFitScale()
				ApplyEffectiveScale(false)
			end
		end
	end

	function Window:SetBackgroundImage(id)
		if BGImage and BGImage:IsA("ImageLabel") then
			BGImage.Image = id
		elseif Window.UIElements.Main and Window.UIElements.Main.Background:FindFirstChildOfClass("ImageLabel") then
			Window.UIElements.Main.Background:FindFirstChildOfClass("ImageLabel").Image = id
		end
	end
	function Window:SetBackgroundImageTransparency(v)
		if BGImage and BGImage:IsA("ImageLabel") then
			BGImage.ImageTransparency = math.floor(v * 10 + 0.5) / 10
		end
		Window.BackgroundImageTransparency = math.floor(v * 10 + 0.5) / 10
	end

	function Window:SetBackgroundTransparency(v)
		local rounded = math.floor(tonumber(v) * 10 + 0.5) / 10
		Config.ArkxiUI.TransparencyValue = rounded
		Window:ToggleTransparency(rounded > 0)
	end

	local CurrentPos
	local CurrentSize
	local iconCopy = Creator.Icon("minimize")
	local iconSquare = Creator.Icon("maximize")

	local FullscreenButton = Window:CreateTopbarButton(
		"Fullscreen",
		Window.Topbar.ButtonsType == "Mac" and "rbxassetid://127426072704909" or "maximize",
		function()
			Window:ToggleFullscreen()
		end,
		(Window.Topbar.ButtonsType == "Default" and 998 or 999),
		true,
		Color3.fromHex("#A1A1AA"),
		Window.Topbar.ButtonsType == "Mac" and 9 or nil
	)

	local function SetSize(isAnimation)
		local liveScale = GetLiveScale(Config.ArkxiUI)
		local topInset = GetGuiTopInset()
		local screenSize = Config.ArkxiUI.ScreenGui.AbsoluteSize
		local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.35
		Tween(Window.UIElements.Main, dur, {
			Size = not Window.IsFullscreen and CurrentSize or UDim2.new(
				0,
				math.max(240, (screenSize.X - 20) / liveScale),
				0,
				math.max(200, (screenSize.Y - topInset - 24) / liveScale)
			),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		Tween(
			Window.UIElements.Main,
			dur,
			{ Position = not Window.IsFullscreen and CurrentPos or UDim2.new(0.5, 0, 0.5, topInset * 0.5) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
	end

	function Window:ToggleFullscreen()
		local isFullscreen = Window.IsFullscreen
		-- Creator.SetDraggable(isFullscreen)
		WindowDragModule:Set(isFullscreen)

		if not isFullscreen then
			CurrentPos = Window.UIElements.Main.Position
			CurrentSize = Window.UIElements.Main.Size

			Window.CanResize = false
		else
			if Window.Resizable then
				Window.CanResize = true
			end
		end

		Window.IsFullscreen = not isFullscreen

		SetSize(true)
	end

	Creator.AddSignal(Config.ArkxiUI.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if Window.IsFullscreen then
			SetSize()
		end
	end)

	Window:CreateTopbarButton("Search", "search", function()
		if Window.OpenCommandPalette then
			Window:OpenCommandPalette()
		end
	end, (Window.Topbar.ButtonsType == "Default" and 996 or 997), true, Color3.fromHex("#A1A1AA"))

	Window:CreateTopbarButton("Minimize", "minus", function()
		if Window.Close then
			Window:Close()
		end
		-- task.spawn(function()
		--     task.wait(.3)
		--     if not Window.IsPC and Window.IsOpenButtonEnabled then
		--         -- OpenButtonContainer.Visible = true
		--         --Window.OpenButtonMain:Visible(true)
		--     end
		-- end)

		-- local NotifiedText = Window.IsPC and "Press " .. Window.ToggleKey.Name .. " to open the Window" or "Click the Button to open the Window"

		-- if not Window.IsOpenButtonEnabled then
		--     Notified = true
		-- end
		-- if not Notified then
		--     Notified = not Notified
		--     Config.ArkxiUI:Notify({
		--         Title = "Minimize",
		--         Content = "You've closed the Window. " .. NotifiedText,
		--         Icon = "eye-off",
		--         Duration = 5,
		--     })
		-- end
	end, (Window.Topbar.ButtonsType == "Default" and 997 or 998), nil, Color3.fromHex("#D4D4D8"))

	function Window:OnOpen(func)
		Window.OnOpenCallback = func
	end
	function Window:OnClose(func)
		Window.OnCloseCallback = func
	end
	function Window:OnDestroy(func)
		Window.OnDestroyCallback = func
	end

	if Config.ArkxiUI.UseAcrylic then
		Window.AcrylicPaint.AddParent(Window.UIElements.Main)
	end

	function Window:SetIconSize(Size)
		local NewSize
		if typeof(Size) == "number" then
			NewSize = UDim2.new(0, Size, 0, Size)
			Window.IconSize = Size
		elseif typeof(Size) == "UDim2" then
			NewSize = Size
			Window.IconSize = Size.X.Offset
		end

		if WindowIcon then
			WindowIcon.Size = NewSize
		end
	end

	local openToken = 0
	local resizeEndConn = nil
	local destroyedExecuted = false

	function Window:SetMaterialProfile(name)
		Window.MaterialProfile = name
		if Config.ArkxiUI and Config.ArkxiUI.SetMaterialProfile then
			return Config.ArkxiUI:SetMaterialProfile(name)
		end
		return nil
	end

	function Window:Open()
		if Window.Destroyed then
			return
		end
		openToken = openToken + 1
		local myToken = openToken
		task.spawn(function()
			if Window.OnOpenCallback then
				task.spawn(function()
					Creator.SafeCallback(Window.OnOpenCallback)
				end)
			end

			task.wait(0.04)
			if Window.Destroyed or myToken ~= openToken then
				return
			end
			Window.Closed = false

			local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.26
			if not Window.IsFullscreen and Window.AutoScale then
				Window._fitScale = ComputeFitScale()
				Window.FitScale = Window._fitScale
			end
			local targetScale = GetTargetScale()
			Config.ArkxiUI.UIScale = targetScale
			if Creator.SetUIScale then
				Creator.SetUIScale(targetScale)
			else
				Creator.UIScale = targetScale
			end
			if Config.ArkxiUI.DropdownScaleObj then
				Config.ArkxiUI.DropdownScaleObj.Scale = targetScale
			end
			local winScale = Config.ArkxiUI.UIScaleObj or Window.UIElements.Main:FindFirstChildOfClass("UIScale")
			if not winScale then
				winScale = New("UIScale", { Parent = Window.UIElements.Main, Scale = targetScale })
			end
			Window.UIElements.Main.Size = Window.Size
			if not Window.IsFullscreen and not Window._userPositioned then
				local centerPos = GetCenterPosition()
				Window.Position = centerPos
				Window.UIElements.Main.Position = centerPos
			end
			winScale.Scale = dur == 0 and targetScale or (targetScale * 0.94)
			Tween(winScale, dur, { Scale = targetScale }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			if Window.UIElements.BackgroundGradient then
				Tween(Window.UIElements.BackgroundGradient, 0.2, {
					ImageTransparency = 0,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end

			-- Respect active MaterialProfile/AcrylicEngine GlassAlpha instead of competing TransparencyValue tween
			if not (Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine) then
				Window.UIElements.Main.Background.ImageTransparency = 1
				local targetBgAlpha = (Window.Transparent and Config.ArkxiUI and Config.ArkxiUI.TransparencyValue) or 0
				Tween(Window.UIElements.Main.Background, 0.3, {
					ImageTransparency = targetBgAlpha,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out):Play()
			end

			if BGImage then
				if BGImage:IsA("VideoFrame") then
					BGImage.Visible = true
				else
					Tween(BGImage, 0.2, {
						ImageTransparency = Window.BackgroundImageTransparency,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end

			if Window.OpenButtonMain and Window.IsOpenButtonEnabled then
				if Window.OpenButtonMain.MorphRestore then
					Window.OpenButtonMain:MorphRestore()
				else
					Window.OpenButtonMain:Visible(false)
				end
			end

			Tween(
				Blur,
				0.25,
				{ ImageTransparency = Window.ShadowTransparency },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()

			Tween(
				BottomDragFrame,
				0.35,
				{ Size = UDim2.new(0, Window.DragFrameSize, 0, 4), ImageTransparency = 0.8 },
				Enum.EasingStyle.Exponential,
				Enum.EasingDirection.Out
			):Play()
			WindowDragModule:Set(true)

			if Window.Resizable then
				local cam = GetCurrentCamera()
				local vpX = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
				local compact = vpX < 640
				ResizeHandle.Visible = not compact
				setResizeGripTransparency(compact and 1 or 0.72)
				Window.CanResize = not compact
			end

			Window.CanDropdown = true
			Window.UIElements.Main.Visible = true
			Window.UIElements.Main:WaitForChild("Main").Visible = true

			-- Respect user acrylic preference: only restore visibility, NEVER force-enable acrylic!
			if Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine and Window.Acrylic ~= false then
				Config.ArkxiUI.AcrylicEngine:SetVisible(true)
			end
		end)
	end
	function Window:Close()
		if Window.Destroyed then
			return { Destroy = function() end }
		end

		openToken = openToken + 1
		local myToken = openToken
		local Close = {}

		if Window.OnCloseCallback then
			task.spawn(function()
				Creator.SafeCallback(Window.OnCloseCallback)
			end)
		end

		if Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine then
			Config.ArkxiUI.AcrylicEngine:SetVisible(false)
		end

		if Window.UIElements.Main and Window.UIElements.Main:FindFirstChild("Main") then
			Window.UIElements.Main.Main.Visible = false
		end

		Window.CanDropdown = false
		Window.Closed = true

		local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.20
		local targetScale = GetTargetScale()
		local winScale = Config.ArkxiUI.UIScaleObj or Window.UIElements.Main:FindFirstChildOfClass("UIScale")
		if winScale then
			Tween(winScale, dur, { Scale = targetScale * 0.94 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		else
			Tween(Window.UIElements.Main, dur, {
				Size = UDim2.new(Window.Size.X.Scale, Window.Size.X.Offset, 0, 0),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		if Window.UIElements.BackgroundGradient then
			Tween(Window.UIElements.BackgroundGradient, 0.18, {
				ImageTransparency = 1,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut):Play()
		end

		if not (Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine) then
			Tween(Window.UIElements.Main.Background, 0.25, {
				ImageTransparency = 1,
			}, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut):Play()
		end

		if BGImage then
			if BGImage:IsA("VideoFrame") then
				BGImage.Visible = false
			else
				Tween(BGImage, 0.25, {
					ImageTransparency = 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		Tween(Blur, 0.22, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		Tween(
			BottomDragFrame,
			0.25,
			{ Size = UDim2.new(0, 0, 0, 4), ImageTransparency = 1 },
			Enum.EasingStyle.Exponential,
			Enum.EasingDirection.InOut
		):Play()
		setResizeGripTransparency(1)
		WindowDragModule:Set(false)
		Window.CanResize = false

		task.delay(dur + 0.02, function()
			if not Window.Closed or Window.Destroyed or myToken ~= openToken then
				return
			end

			Window.UIElements.Main.Visible = false

			-- Always show OpenPill if no ToggleKey is bound (even on PC) so user can reopen
			if Window.OpenButtonMain and Window.IsOpenButtonEnabled and (not Window.IsPC or not Window.ToggleKey) then
				if Window.OpenButtonMain.MorphMinimize then
					Window.OpenButtonMain:MorphMinimize(Window.UIElements.Main.Position, Window.UIElements.Main.AbsoluteSize)
				else
					Window.OpenButtonMain:Visible(true)
				end
			end
		end)

		function Close:Destroy()
			if destroyedExecuted then
				return
			end
			destroyedExecuted = true
			Window.Destroyed = true
			openToken = openToken + 1
			Window._densityListeners = {}
			_windowCorners = {}

			if resizeEndConn then
				pcall(function()
					resizeEndConn:Disconnect()
				end)
				resizeEndConn = nil
			end

			if Window.OnDestroyCallback then
				Creator.SafeCallback(Window.OnDestroyCallback)
			end

			if Window.OpenButtonMain and Window.OpenButtonMain.Destroy then
				pcall(function()
					Window.OpenButtonMain:Destroy()
				end)
			end

			if WindowDragModule and WindowDragModule.Destroy then
				pcall(function()
					WindowDragModule:Destroy()
				end)
			end

			if Window.AcrylicPaint and Window.AcrylicPaint.Model then
				pcall(function()
					Window.AcrylicPaint.Model:Destroy()
				end)
			end

			task.delay(0.05, function()
				if Config.ArkxiUI then
					if Config.ArkxiUI.ScreenGui then
						pcall(function() Config.ArkxiUI.ScreenGui:Destroy() end)
					end
					if Config.ArkxiUI.NotificationGui then
						pcall(function() Config.ArkxiUI.NotificationGui:Destroy() end)
					end
					if Config.ArkxiUI.DropdownGui then
						pcall(function() Config.ArkxiUI.DropdownGui:Destroy() end)
					end
					if Config.ArkxiUI.TooltipGui then
						pcall(function() Config.ArkxiUI.TooltipGui:Destroy() end)
					end
				end
				Creator.DisconnectAll()
			end)
		end

		return Close
	end
	function Window:Destroy()
		return Window:Close():Destroy()
	end
	function Window:Toggle()
		if Window.Closed then
			Window:Open()
		else
			Window:Close()
		end
	end

	function Window:ToggleTransparency(Value)
		-- Config.Transparent = Value
		Window.Transparent = Value
		Config.ArkxiUI.Transparent = Value

		Window.UIElements.Main.Background.ImageTransparency = Value and Config.ArkxiUI.TransparencyValue or 0
		-- Window.UIElements.Main.Background.ImageLabel.ImageTransparency = Value and Config.ArkxiUI.TransparencyValue or 0
		--Window.UIElements.MainBar.Background.ImageTransparency = Value and 0.97 or 0.95
	end

	function Window:LockAll()
		for _, element in next, Window.AllElements do
			if element.Lock then
				element:Lock()
			end
		end
	end
	function Window:UnlockAll()
		for _, element in next, Window.AllElements do
			if element.Unlock then
				element:Unlock()
			end
		end
	end
	function Window:GetLocked()
		local LockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Locked then
				table.insert(LockedElements, element)
			end
		end

		return LockedElements
	end
	function Window:GetUnlocked()
		local UnlockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Locked == false then
				table.insert(UnlockedElements, element)
			end
		end

		return UnlockedElements
	end

	function Window:GetUIScale(v)
		return Config.ArkxiUI.UIScale
	end

	function Window:SetUIScale(v)
		Window._userScale = math.clamp(tonumber(v) or 1, 0.3, 2)
		ApplyEffectiveScale(false)
		return Window
	end

	function Window:SetToTheCenter()
		Window._userPositioned = false
		local centerPos = GetCenterPosition()
		Window.Position = centerPos
		Tween(
			Window.UIElements.Main,
			0.45,
			{ Position = centerPos },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		return Window
	end

	function Window:SetCurrentConfig(ConfigModule)
		Window.CurrentConfig = ConfigModule
	end

	do
		local vpConn = nil
		local function applyAutoScale(instant)
			local cam = GetCurrentCamera()
			if not cam or Window.Destroyed then
				return
			end
			local ViewportSize = cam.ViewportSize
			local compact = ViewportSize.X < 640
			ResizeHandle.Visible = Window.Resizable and not compact
			if Window.Resizable and not Window.IsFullscreen then
				Window.CanResize = not compact
			end

			if not Window.IsFullscreen then
				local newFit = ComputeFitScale()
				local prevFit = Window._fitScale or 1
				Window._fitScale = newFit
				Window.FitScale = newFit
				local targetEffective = GetTargetScale()
				local currentScale = Window:GetUIScale() or 1
				if instant or math.abs(newFit - prevFit) > 0.005 or math.abs(targetEffective - currentScale) > 0.005 then
					ApplyEffectiveScale(instant == true)
				end
				if not Window._userPositioned then
					local centerPos = GetCenterPosition()
					Window.Position = centerPos
					Window.UIElements.Main.Position = centerPos
				end
			end
		end

		local function bindCamera()
			if vpConn then
				pcall(function() vpConn:Disconnect() end)
				vpConn = nil
			end
			local cam = GetCurrentCamera()
			if cam then
				vpConn = Creator.AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
					applyAutoScale(false)
				end)
			end
			applyAutoScale(true)
		end

		bindCamera()
		Creator.AddSignal(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)
	end

	if Window.OpenButtonMain and Window.OpenButtonMain.Button then
		Creator.AddSignal(Window.OpenButtonMain.Button.TextButton.MouseButton1Click, function()
			-- OpenButtonContainer.Visible = false
			--Window.OpenButtonMain:Visible(false)
			Window:Open()
		end)
	end

	Creator.AddSignal(UserInputService.InputBegan, function(input, isProcessed)
		if isProcessed then
			return
		end

		if Window.ToggleKey then
			if input.KeyCode == Window.ToggleKey then
				Window:Toggle()
			end
		end
	end)

	task.spawn(function()
		--task.wait(1.38583)
		Window:Open()
	end)

	function Window:EditOpenButton(OpenButtonConfig)
		return Window.OpenButtonMain:Edit(OpenButtonConfig)
	end

	if Window.OpenButton and typeof(Window.OpenButton) == "table" then
		Window:EditOpenButton(Window.OpenButton)
	end

	local TabModuleMain = __arkxi_mods.load("src/components/window/Tab.lua")
	local SectionModule = __arkxi_mods.load("src/components/window/Section.lua")
	local TabModule = TabModuleMain.Init(Window, Config.ArkxiUI, Config.ArkxiUI.TooltipGui)
	TabModule:OnChange(function(t)
		Window.CurrentTab = t
	end)

	Window.TabModule = TabModule

	function Window:Tab(TabConfig)
		TabConfig.Parent = Window.UIElements.SideBar.Frame
		return TabModule.New(TabConfig, Config.ArkxiUI.UIScale)
	end
	Window.ArkxiTab = Window.Tab

	function Window:SelectTab(Tab)
		TabModule:SelectTab(Tab)
	end

	function Window:Section(SectionConfig)
		return SectionModule.New(
			SectionConfig,
			Window.UIElements.SideBar.Frame,
			Window.Folder,
			Config.ArkxiUI.UIScale,
			Window
		)
	end

	function Window:IsResizable(v)
		Window.Resizable = v
		Window.CanResize = v
	end

	function Window:SetPanelBackground(v)
		if typeof(v) == "boolean" then
			Window.HidePanelBackground = not v
			Window.UIElements.MainBar.Background.Visible = v

			if TabModule and TabModule.Containers then
				for _, Container in next, TabModule.Containers do
					local sf = Container:FindFirstChildOfClass("ScrollingFrame")
					local pad = sf and sf:FindFirstChildOfClass("UIPadding")
					if pad then
						local p = not Window.HidePanelBackground and 16 or 10
						pad.PaddingTop = UDim.new(0, p)
						pad.PaddingLeft = UDim.new(0, p)
						pad.PaddingRight = UDim.new(0, p)
						pad.PaddingBottom = UDim.new(0, p)
					end
				end
			end
		end
	end

	function Window:Divider()
		local Divider = New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0.5, 0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 0.9,
			ThemeTag = {
				BackgroundColor3 = "Text",
			},
		})
		local MainDivider = New("Frame", {
			Parent = Window.UIElements.SideBar.Frame,
			--AutomaticSize = "Y",
			Size = UDim2.new(1, -7, 0, 5),
			BackgroundTransparency = 1,
		}, {
			Divider,
		})

		return MainDivider
	end

	local DialogModule = __arkxi_mods.load("src/components/window/Dialog.lua")
	function Window:Dialog(DialogConfig)
		local DialogTable = {
			Title = DialogConfig.Title or "Dialog",
			Width = DialogConfig.Width or 320,
			Content = DialogConfig.Content,
			Buttons = DialogConfig.Buttons or {},

			TextPadding = 14,
		}
		local Dialog = DialogModule.Create(false, "Dialog", Window, Config.ArkxiUI, Window.UIElements.Main.Main)

		Dialog.UIElements.Main.Size = UDim2.new(0, DialogTable.Width, 0, 0)

		local DialogTopColFrame = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = Dialog.UIElements.Main,
		}, {
			New("UIListLayout", {
				FillDirection = "Vertical",
				--HorizontalAlignment = "Center",
				Padding = UDim.new(0, Dialog.UIPadding),
			}),
		})

		local DialogTopRowFrame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = DialogTopColFrame,
		}, {
			New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, Dialog.UIPadding),
				VerticalAlignment = "Center",
			}),
			New("UIPadding", {
				PaddingTop = UDim.new(0, DialogTable.TextPadding / 2),
				PaddingLeft = UDim.new(0, DialogTable.TextPadding / 2),
				PaddingRight = UDim.new(0, DialogTable.TextPadding / 2),
			}),
		})

		local Icon
		if DialogConfig.Icon then
			Icon = Creator.Image(
				DialogConfig.Icon,
				DialogTable.Title .. ":" .. DialogConfig.Icon,
				0,
				Window.Folder,
				"Dialog",
				true,
				DialogConfig.IconThemed
			)
			Icon.Size = UDim2.new(0, 22, 0, 22)
			Icon.Parent = DialogTopRowFrame
		end

		Dialog.UIElements.UIListLayout = New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Vertical",
			HorizontalAlignment = "Left",
			VerticalFlex = "SpaceBetween",
			Parent = Dialog.UIElements.Main,
		})

		New("UISizeConstraint", {
			MinSize = Vector2.new(180, 20),
			MaxSize = Vector2.new(400, math.huge),
			Parent = Dialog.UIElements.Main,
		})

		Dialog.UIElements.Title = New("TextLabel", {
			Text = DialogTable.Title,
			TextSize = 20,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextXAlignment = "Left",
			TextWrapped = true,
			RichText = true,
			Size = UDim2.new(1, Icon and -26 - Dialog.UIPadding or 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				TextColor3 = "Text",
			},
			BackgroundTransparency = 1,
			Parent = DialogTopRowFrame,
		})
		if DialogTable.Content then
			local Content = New("TextLabel", {
				Text = DialogTable.Content,
				TextSize = 18,
				TextTransparency = 0.4,
				TextWrapped = true,
				RichText = true,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				TextXAlignment = "Left",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				LayoutOrder = 2,
				ThemeTag = {
					TextColor3 = "Text",
				},
				BackgroundTransparency = 1,
				Parent = DialogTopColFrame,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, DialogTable.TextPadding / 2),
					PaddingRight = UDim.new(0, DialogTable.TextPadding / 2),
					PaddingBottom = UDim.new(0, DialogTable.TextPadding / 2),
				}),
			})
		end

		local ButtonsLayout = New("UIListLayout", {
			Padding = UDim.new(0, 6),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			HorizontalFlex = "Fill",
		})

		local ButtonsContent = New("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			AutomaticSize = "None",
			BackgroundTransparency = 1,
			Parent = Dialog.UIElements.Main,
			LayoutOrder = 4,
		}, {
			ButtonsLayout,
		})

		local Buttons = {}

		for _, Button in next, DialogTable.Buttons do
			local ButtonFrame =
				CreateButton(Button.Title, Button.Icon, Button.Callback, Button.Variant, ButtonsContent, Dialog, true)
			table.insert(Buttons, ButtonFrame)
			ButtonFrame.Size = UDim2.new(1, 0, 1, 0)
		end

		local function CheckButtonsOverflow()
			ButtonsLayout.FillDirection = Enum.FillDirection.Horizontal
			ButtonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			ButtonsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			ButtonsContent.AutomaticSize = Enum.AutomaticSize.None

			for _, button in ipairs(Buttons) do
				button.Size = UDim2.new(0, 0, 1, 0)
				button.AutomaticSize = Enum.AutomaticSize.X
			end

			wait()

			local totalWidth = ButtonsLayout.AbsoluteContentSize.X / Config.ArkxiUI.UIScale
			local parentWidth = ButtonsContent.AbsoluteSize.X / Config.ArkxiUI.UIScale

			if totalWidth > parentWidth then
				ButtonsLayout.FillDirection = Enum.FillDirection.Vertical
				ButtonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				ButtonsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
				ButtonsContent.AutomaticSize = Enum.AutomaticSize.Y

				for _, button in ipairs(Buttons) do
					button.Size = UDim2.new(1, 0, 0, 36)
					button.AutomaticSize = Enum.AutomaticSize.None
				end
			else
				local availableSpace = parentWidth - totalWidth
				if availableSpace > 0 then
					local smallestButton = nil
					local smallestWidth = math.huge

					for _, button in ipairs(Buttons) do
						local buttonWidth = button.AbsoluteSize.X / Config.ArkxiUI.UIScale
						if buttonWidth < smallestWidth then
							smallestWidth = buttonWidth
							smallestButton = button
						end
					end

					if smallestButton then
						smallestButton.Size = UDim2.new(0, smallestWidth + availableSpace, 1, 0)
						smallestButton.AutomaticSize = Enum.AutomaticSize.None
					end
				end
			end
		end

		-- Creator.AddSignal(Dialog.UIElements.Main:GetPropertyChangedSignal("AbsoluteSize"), CheckButtonsOverflow)
		-- CheckButtonsOverflow()

		-- wait()
		Dialog:Open()

		return Dialog
	end

	local ClickedClose = false

	Window:CreateTopbarButton("Close", "x", function()
		if not ClickedClose then
			if not Window.IgnoreAlerts then
				ClickedClose = true
				--Window:SetToTheCenter()
				Window:Dialog({
					--Icon = "trash-2",
					Title = "Close Window",
					Content = "Do you want to close this window? You will not be able to open it again.",
					Buttons = {
						{
							Title = "Cancel",
							--Icon = "chevron-left",
							Callback = function()
								ClickedClose = false
							end,
							Variant = "Secondary",
						},
						{
							Title = "Close Window",
							--Icon = "chevron-down",
							Callback = function()
								ClickedClose = false
								Window:Destroy()
							end,
							Variant = "Primary",
						},
					},
				})
			else
				Window:Destroy()
			end
		end
	end, (Window.Topbar.ButtonsType == "Default" and 999 or 997), nil, Color3.fromHex("#F5F5F7"))

	function Window:Tag(TagConfig)
		if Window.UIElements.Main.Main.Topbar.Center.Visible == false then
			Window.UIElements.Main.Main.Topbar.Center.Visible = true
		end
		TagConfig.Window = Window
		return Tag:New(TagConfig, Window.UIElements.Main.Main.Topbar.Center.Holder)
	end

	local CurResizeInput = Config.ArkxiUI.GenerateGUID()
	local isResizing = false
	local initialSize = nil
	local initialInputPosition = nil

	local function startResizing(input)
		if Window.CanResize then
			isResizing = true
			FullScreenIcon.Active = true
			initialSize = Window.UIElements.Main.Size
			initialInputPosition = input.Position
			setResizeGripTransparency(0.25)

			if resizeEndConn then
				pcall(function() resizeEndConn:Disconnect() end)
				resizeEndConn = nil
			end

			resizeEndConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if resizeEndConn then
						pcall(function() resizeEndConn:Disconnect() end)
						resizeEndConn = nil
					end
					if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
						return
					end
					Config.ArkxiUI.CurrentInput = nil
					isResizing = false
					FullScreenIcon.Active = false
					setResizeGripTransparency(0.72)
				end
			end)
		end
	end

	Creator.AddSignal(ResizeHandle.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
				return
			end
			Config.ArkxiUI.CurrentInput = CurResizeInput

			if Window.CanResize then
				startResizing(input)
			end
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if isResizing and Window.CanResize and initialSize and initialInputPosition then
				local liveScale = GetLiveScale(Config.ArkxiUI)
				local delta = input.Position - initialInputPosition
				local newSize = UDim2.new(
					0,
					initialSize.X.Offset + (delta.X * 2 / liveScale),
					0,
					initialSize.Y.Offset + (delta.Y * 2 / liveScale)
				)

				newSize = UDim2.new(
					newSize.X.Scale,
					math.clamp(newSize.X.Offset, Window.MinSize.X, Window.MaxSize.X),
					newSize.Y.Scale,
					math.clamp(newSize.Y.Offset, Window.MinSize.Y, Window.MaxSize.Y)
				)

				Tween(Window.UIElements.Main, 0.06, {
					Size = newSize,
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()

				Window.Size = newSize
			end
		end
	end)

	Creator.AddSignal(ResizeHandle.MouseEnter, function()
		if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
			return
		end
		if not isResizing then
			setResizeGripTransparency(0.25)
		end
	end)
	Creator.AddSignal(ResizeHandle.MouseLeave, function()
		if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
			return
		end
		if not isResizing then
			setResizeGripTransparency(0.72)
		end
	end)

	-- / Double click /

	local LastUpTime = 0
	local DoubleClickWindow = 0.4
	local InitialPosition = nil
	local ClickCount = 0

	function onDoubleClick()
		Window:SetToTheCenter()
	end

	Creator.AddSignal(BottomDragFrame.Frame.MouseButton1Up, function()
		local currentTime = tick()
		local currentPosition = Window.Position

		ClickCount = ClickCount + 1

		if ClickCount == 1 then
			LastUpTime = currentTime
			InitialPosition = currentPosition

			task.spawn(function()
				task.wait(DoubleClickWindow)
				if ClickCount == 1 then
					ClickCount = 0
					InitialPosition = nil
				end
			end)
		elseif ClickCount == 2 then
			if currentTime - LastUpTime <= DoubleClickWindow and currentPosition == InitialPosition then
				onDoubleClick()
			end

			ClickCount = 0
			InitialPosition = nil
			LastUpTime = 0
		else
			ClickCount = 1
			LastUpTime = currentTime
			InitialPosition = currentPosition
		end
	end)

	-- / Command Palette (Ctrl+K) & Search Bar /

	local SearchBar = __arkxi_mods.load("src/components/search/Init.lua")
	local isPaletteOpen = false

	function Window:OpenCommandPalette()
		if isPaletteOpen or Window.Destroyed or Window.Closed then
			return
		end
		isPaletteOpen = true
		Window.CanResize = false
		Tween(FullScreenBlur, 0.12, { ImageTransparency = 0.65 }):Play()
		FullScreenBlur.Active = true

		SearchBar.new(Window.TabModule, Window.UIElements.Main, function()
			isPaletteOpen = false
			if Window.Resizable and not Window.IsFullscreen then
				Window.CanResize = true
			end
			Tween(FullScreenBlur, 0.1, { ImageTransparency = 1 }):Play()
			FullScreenBlur.Active = false
		end, Window)
	end

	Creator.AddSignal(UserInputService.InputBegan, function(input, isProcessed)
		if isProcessed or not input then
			return
		end
		local okCtrl, ctrlHeld = pcall(function()
			return UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		end)
		if okCtrl and ctrlHeld and input.KeyCode == Enum.KeyCode.K then
			Window:OpenCommandPalette()
		end
	end)

	if not Window.HideSearchBar then
		local SearchLabel = CreateLabel("Search...", "search", Window.UIElements.SideBarContainer, true)
		SearchLabel.Size = UDim2.new(1, -Window.UIPadding, 0, 44)
		SearchLabel.Position = UDim2.new(0, Window.UIPadding / 2, 0, 2)

		Creator.AddSignal(SearchLabel.MouseButton1Click, function()
			Window:OpenCommandPalette()
		end)
	end

	-- / TopBar Edit /

	function Window:DisableTopbarButtons(btns)
		for _, b in next, btns do
			for _, i in next, Window.TopBarButtons do
				if i.Name == b then
					i.Object.Visible = false
				end
			end
		end
	end

	-- local Bindings = {
	--     Title = function(v)
	--         Window:SetTitle(v)
	--     end,
	--     Author = function(v)
	--         Window:SetAuthor(v)
	--     end,
	--     Size = function(v)
	--         Window:SetSize(v)
	--     end,
	--     HidePanelBackground  = function(v)
	--         Window:SetPanelBackground(v)
	--     end
	-- }

	-- setmetatable(Window, {
	--     __newindex = function(t, key, value)
	--         rawset(t, key, value)

	--         local bind = bindings[key]
	--         if bind then
	--             bind(value)
	--         end
	--     end
	-- })

	return Window
end
end

__arkxi_mods.defs["src/modules/ArkxiExtras.lua"] = function()
-- ArkxiUI Native Extensions Module
-- Monochrome AMOLED Glass | 5 Material Profiles | Apple G² Squircles | Brand Assets
-- Honest 3D Scene Focus Blur (opt-in DepthOfField) | Guarded UIBlur Probe | Cards & Loader

local DynamicShapeModule = __arkxi_mods.load("src/modules/DynamicShape.lua")

return function(ArkxiUI)
	local _ArkxiGenv = (type(getgenv) == "function" and getgenv()) or _G
	local _ArkxiClone = (type(cloneref) == "function" and cloneref) or function(x) return x end

	local function _safeSvc(name)
		local ok, s = pcall(function() return game:GetService(name) end)
		return ok and s and _ArkxiClone(s) or nil
	end

	local _TweenSvc  = _safeSvc("TweenService")
	local _RunSvc    = _safeSvc("RunService")
	local _Lighting  = _safeSvc("Lighting")
	local _HttpSvc   = _safeSvc("HttpService")
	local _Players   = _safeSvc("Players")
	local _CoreGui   = _safeSvc("CoreGui")
	local _GuiSvc    = _safeSvc("GuiService")
	local _Workspace = workspace
	local _Creator   = ArkxiUI.Creator

	local _ArkxiConns = {}
	local function _trackConn(conn)
		if conn then _ArkxiConns[#_ArkxiConns + 1] = conn end
		return conn
	end
	local function _disconnectConn(conn)
		if not conn then return end
		for i = #_ArkxiConns, 1, -1 do
			if _ArkxiConns[i] == conn then
				table.remove(_ArkxiConns, i)
				break
			end
		end
		pcall(function() conn:Disconnect() end)
	end
	local function _disconnectAllArkxi()
		for i = #_ArkxiConns, 1, -1 do
			local c = _ArkxiConns[i]
			_ArkxiConns[i] = nil
			pcall(function() c:Disconnect() end)
		end
	end

	local function _bindTheme(fn)
		if _Creator and type(_Creator.OnThemeChange) == "function" then
			local sub = _Creator:OnThemeChange(fn)
			if sub and type(sub.Disconnect) == "function" then
				return sub
			end
		end
		return nil
	end

	local function _themeColor(key, fallbackHex)
		if _Creator and type(_Creator.GetThemeProperty) == "function" and ArkxiUI.Theme then
			local ok, val = pcall(_Creator.GetThemeProperty, key, ArkxiUI.Theme)
			if ok and typeof(val) == "Color3" then
				return val
			end
		end
		return Color3.fromHex(fallbackHex or "#F5F5F7")
	end

	local function _getGuiParent()
		local ok, h = pcall(function()
			return type(gethui) == "function" and gethui() or nil
		end)
		if ok and h then return h end
		if _CoreGui then return _CoreGui end
		local lp = _Players and _Players.LocalPlayer
		if lp then
			local okP, pg = pcall(function()
				return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
			end)
			if okP and pg then return pg end
		end
		return nil
	end

	local function _copyText(text)
		local f = (type(setclipboard) == "function" and setclipboard)
			or (type(toclipboard) == "function" and toclipboard)
			or (type(set_clipboard) == "function" and set_clipboard)
			or (type(setrbxclipboard) == "function" and setrbxclipboard)
		if f then
			return (pcall(f, tostring(text or "")))
		end
		return false
	end

	local function _httpGet(url)
		local ok, res = pcall(function()
			if type(game.HttpGet) == "function" then
				local b = game:HttpGet(url)
				if type(b) == "string" and #b > 0 then return b end
			end
			local reqFn = (type(http_request) == "function" and http_request)
				or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
				or (type(request) == "function" and request)
				or nil
			if reqFn then
				local r = reqFn({ Url = url, Method = "GET" })
				if type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
					return r.Body
				end
			end
			if _HttpSvc and type(_HttpSvc.GetAsync) == "function" then
				return _HttpSvc:GetAsync(url)
			end
			return nil
		end)
		if ok and type(res) == "string" and #res > 0 then
			return res
		end
		return nil
	end

	local function _hash8(str)
		local h = 5381
		for i = 1, #str do
			h = (h * 33 + string.byte(str, i)) % 4294967296
		end
		return string.format("%08x", h)
	end

	-- 1. Metadata, Single-Source Shapes/Radii & Brand Kit
	ArkxiUI.EngineVersion = "2.1.0"
	ArkxiUI.Version       = "2.1.0-Arkxi"
	ArkxiUI.AssetsVersion = "v8"
	ArkxiUI.IconStyle     = "linear"
	ArkxiUI.SolarIconsUrl = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/icons/Icons.lua"
	ArkxiUI.DiscordInvite = "https://discord.gg/sMCHwCjEnp"

	ArkxiUI.Radii  = DynamicShapeModule.Radii
	ArkxiUI.Shapes = DynamicShapeModule.Shapes

	local _BrandBase = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/brand/"
	ArkxiUI.Assets = {
		Wordmark     = _BrandBase .. "arkxi_wordmark_white.png",
		WordmarkDark = _BrandBase .. "arkxi_wordmark_dark.png",
		Icon         = _BrandBase .. "arkxi_koi_leap_white_128.png",
		IconSolid    = _BrandBase .. "arkxi_koi_leap_white_128.png",
		KoiLeap512   = _BrandBase .. "arkxi_koi_leap_white.png",
		KoiHero      = _BrandBase .. "arkxi_hero_yinyang_white.png",
		Crest        = _BrandBase .. "arkxi_crest_white_1024.png",
		IconDark     = _BrandBase .. "arkxi_crest_dark_512.png",
		Lockup       = _BrandBase .. "arkxi_lockup_white.png",
		BadgeDark    = _BrandBase .. "arkxi_badge_dark.png",
		UiBg         = _BrandBase .. "arkxi_ui_bg.png",
	}

	local _FontBase = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/fonts/"
	ArkxiUI.Fonts = {
		["arkxi-sans"] = {
			{ name = "Regular",  weight = 400, file = "arkxi-sans-Regular.ttf" },
			{ name = "Medium",   weight = 500, file = "arkxi-sans-Medium.ttf" },
			{ name = "SemiBold", weight = 600, file = "arkxi-sans-SemiBold.ttf" },
			{ name = "Bold",     weight = 700, file = "arkxi-sans-Bold.ttf" },
		},
		["jetbrains-mono"] = {
			{ name = "Regular",  weight = 400, file = "jetbrains-mono-Regular.ttf" },
			{ name = "Bold",     weight = 700, file = "jetbrains-mono-Bold.ttf" },
		},
	}

	-- 2. Image Magic-Byte Validator & Collision-Safe Versioned Asset Cache
	function ArkxiUI.ValidateImageBytes(bytes)
		if type(bytes) ~= "string" or #bytes < 16 then
			return false, "too_short"
		end
		local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
		if b1 == 0x89 and b2 == 0x50 and b3 == 0x4E and b4 == 0x47 then return true, "png" end
		if b1 == 0xFF and b2 == 0xD8 and b3 == 0xFF then return true, "jpeg" end
		if b1 == 0x47 and b2 == 0x49 and b3 == 0x46 and b4 == 0x38 then return true, "gif" end
		if bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP" then return true, "webp" end
		local head = bytes:sub(1, 64):lower()
		if head:find("<html", 1, true) or head:find("<!doctype", 1, true) or head:find("404", 1, true) then
			return false, "html_or_404"
		end
		return false, "unknown_magic"
	end

	local function _assetCacheFileName(url)
		local rawName = url:match("([^/%?]+)%??[^/]*$") or "asset.png"
		if rawName == "" or rawName == "https:" or rawName == "http:" then
			rawName = "asset.png"
		end
		local safe = rawName:gsub("[^%w%._%-]", "_")
		return _hash8(url) .. "_" .. safe
	end

	local _assetCache = {}
	function ArkxiUI.GetAssetCacheKey(keyOrUrl)
		local url = ArkxiUI.Assets[keyOrUrl] or keyOrUrl
		if type(url) ~= "string" or url == "" then return nil end
		if url:match("^rbxassetid://") or url:match("^rbxasset://") then return url end
		return "ArkxiUI/assets_" .. ArkxiUI.AssetsVersion .. "/" .. _assetCacheFileName(url)
	end

	function ArkxiUI.GetAsset(keyOrUrl, force)
		local url = ArkxiUI.Assets[keyOrUrl] or keyOrUrl
		if type(url) ~= "string" or url == "" then return nil end
		if url:match("^rbxassetid://") or url:match("^rbxasset://") then return url end
		if not force and _assetCache[url] then return _assetCache[url] end

		local getAssetFn = (type(getcustomasset) == "function" and getcustomasset)
			or (type(getsynasset) == "function" and getsynasset)
			or nil
		if not getAssetFn or type(writefile) ~= "function" then return nil end

		local folder = "ArkxiUI/assets_" .. ArkxiUI.AssetsVersion
		local path = folder .. "/" .. _assetCacheFileName(url)

		local okPath = pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" then
				if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
				if not isfolder(folder) then makefolder(folder) end
			end
		end)
		if not okPath then return nil end

		local needDl = force == true
		if not needDl and type(isfile) == "function" and type(readfile) == "function" then
			local okC, existing = pcall(function() return isfile(path) and readfile(path) or nil end)
			if not (okC and type(existing) == "string" and ArkxiUI.ValidateImageBytes(existing)) then
				needDl = true
			end
		elseif not needDl then
			needDl = true
		end

		if needDl then
			local raw = _httpGet(url)
			if not raw or not ArkxiUI.ValidateImageBytes(raw) then return nil end
			if not pcall(writefile, path, raw) then return nil end
		end

		local okA, assetId = pcall(getAssetFn, path)
		if okA and type(assetId) == "string" and #assetId > 0 then
			_assetCache[url] = assetId
			return assetId
		end
		return nil
	end

	-- 3. Optional Custom TTF Font Loader (graceful fallback to built-in Inter/Builder Sans)
	function ArkxiUI.LoadCustomFont(selfOrName, maybeName)
		local family = tostring((selfOrName == ArkxiUI) and maybeName or selfOrName or "arkxi-sans")
		local faces = ArkxiUI.Fonts[family]
		if not faces then return false end
		local getAssetFn = (type(getcustomasset) == "function" and getcustomasset)
			or (type(getsynasset) == "function" and getsynasset)
			or nil
		if not getAssetFn or type(writefile) ~= "function" then return false end

		local fontDir = "ArkxiUI/fonts"
		local okDir = pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" then
				if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
				if not isfolder(fontDir) then makefolder(fontDir) end
			end
		end)
		if not okDir then return false end

		local entries = {}
		for _, f in ipairs(faces) do
			local fPath = fontDir .. "/" .. f.file
			local hasFile = false
			if type(isfile) == "function" then
				local okF, ex = pcall(isfile, fPath)
				hasFile = okF and ex == true
			end
			if not hasFile then
				local raw = _httpGet(_FontBase .. f.file)
				if raw and #raw > 1000 then
					pcall(writefile, fPath, raw)
					hasFile = true
				end
			end
			if hasFile then
				local okA, aid = pcall(getAssetFn, fPath)
				if okA and type(aid) == "string" and #aid > 0 then
					entries[#entries + 1] = {
						name = f.name,
						weight = f.weight,
						style = "normal",
						assetId = aid,
					}
				end
			end
		end
		if #entries == 0 or not _HttpSvc then return false end
		local okJson, jsonStr = pcall(function()
			return _HttpSvc:JSONEncode({ name = family, faces = entries })
		end)
		if not okJson then return false end
		local manifestPath = fontDir .. "/" .. family .. ".json"
		if not pcall(writefile, manifestPath, jsonStr) then return false end
		local okM, manifestId = pcall(getAssetFn, manifestPath)
		if okM and type(manifestId) == "string" and #manifestId > 0 then
			pcall(function() ArkxiUI:SetFont(manifestId) end)
			return manifestId
		end
		return false
	end

	-- 4. Apple G² 9-Slice Squircle Helper (uses DynamicShapeModule single source of truth)
	function ArkxiUI.Squircle(parent, radius, kind, props, children)
		radius = tonumber(radius) or DynamicShapeModule.Radii.Card
		kind = kind or "Squircle"
		local shape = DynamicShapeModule.Shapes[kind] or DynamicShapeModule.Shapes.Squircle
		local isBtn = props and props.IsButton == true
		local inst = Instance.new(isBtn and "ImageButton" or "ImageLabel")
		inst.BackgroundTransparency = 1
		inst.BorderSizePixel = 0
		inst.Image = shape.Image
		inst.ScaleType = Enum.ScaleType.Slice
		inst.SliceCenter = shape.Rect
		inst.SliceScale = math.max(radius / shape.Radius, 0.0001)
		if isBtn then inst.AutoButtonColor = false end
		if props then
			for k, v in pairs(props) do
				if k ~= "IsButton" then inst[k] = v end
			end
		end
		if children then
			for _, ch in ipairs(children) do
				if ch then ch.Parent = inst end
			end
		end
		if shape.AutoChange ~= false and string.find(kind, "Squircle", 1, true) then
			local suffix = string.find(kind, "Glass", 1, true) and "Glass"
				or (string.find(kind, "Outline", 1, true) and "Outline" or "")
			if type(DynamicShapeModule.RegisterAutoShape) == "function" then
				DynamicShapeModule.RegisterAutoShape(inst, radius, suffix, nil, kind)
			end
		end
		if parent then inst.Parent = parent end
		return inst
	end

	-- 5. Solar Icons Wrappers (backed directly by Arkxi Icon Engine in Creator.Icons)
	local _icons = _Creator and _Creator.Icons or nil

	function ArkxiUI.LoadSolarIcons(force)
		if _icons and type(_icons.LoadPack) == "function" then
			return _icons.LoadPack("solar", force == true)
		end
		return false
	end

	function ArkxiUI.Icon(selfOrName, nameOrStyle, maybeTable)
		local name, style, asTbl
		if selfOrName == ArkxiUI then
			name, style, asTbl = nameOrStyle, maybeTable, false
		else
			name, style, asTbl = selfOrName, nameOrStyle, maybeTable == true
		end
		if _icons and type(_icons.Icon) == "function" then
			return _icons.Icon(name, style, asTbl)
		end
		return nil
	end

	function ArkxiUI.SetIconStyle(selfOrStyle, maybeStyle)
		local st = (selfOrStyle == ArkxiUI) and maybeStyle or selfOrStyle
		if _icons and type(_icons.SetSolarStyle) == "function" then
			local ok = _icons.SetSolarStyle(st)
			if ok then ArkxiUI.IconStyle = _icons.SolarStyle end
			return ok
		end
		return false
	end

	function ArkxiUI.SearchIcons(selfOrQuery, queryOrLimit, maybeLimit)
		local q, limit
		if selfOrQuery == ArkxiUI then
			q, limit = queryOrLimit, maybeLimit
		else
			q, limit = selfOrQuery, queryOrLimit
		end
		if _icons and type(_icons.Search) == "function" then
			return _icons.Search(q, limit)
		end
		return {}
	end

	-- 6. Material Profiles, Accessibility State & Honest Blur Engine
	ArkxiUI.MaterialProfileOrder = {
		"Solid Surface",
		"Clear Glass",
		"Frosted Glass",
		"Dark Glass",
		"Performance Mode",
	}

	ArkxiUI.MaterialProfiles = {
		["Clear Glass"] = {
			Name = "Clear Glass",
			ShellTransparency = 0.38,
			PanelTransparency = 0.55,
			CardTransparency = 0.22,
			RimTransparencyTop = 0.50,
			RimTransparencyMid = 0.80,
			RimTransparencyBot = 0.66,
			RimColorMode = "Specular",
			NoiseTransparency = 0.96,
			UseNoise = true,
			UseGradient = true,
			SceneBlurAllowed = true,
			BlurSize = 0.55,
			ForceBlurOff = false,
		},
		["Frosted Glass"] = {
			Name = "Frosted Glass",
			ShellTransparency = 0.22,
			PanelTransparency = 0.38,
			CardTransparency = 0.08,
			RimTransparencyTop = 0.62,
			RimTransparencyMid = 0.88,
			RimTransparencyBot = 0.78,
			RimColorMode = "Specular",
			NoiseTransparency = 0.93,
			UseNoise = true,
			UseGradient = true,
			SceneBlurAllowed = true,
			BlurSize = 0.85,
			ForceBlurOff = false,
		},
		["Dark Glass"] = {
			Name = "Dark Glass",
			ShellTransparency = 0.12,
			PanelTransparency = 0.24,
			CardTransparency = 0.04,
			RimTransparencyTop = 0.74,
			RimTransparencyMid = 0.92,
			RimTransparencyBot = 0.86,
			RimColorMode = "Specular",
			NoiseTransparency = 0.95,
			UseNoise = true,
			UseGradient = true,
			SceneBlurAllowed = true,
			BlurSize = 0.35,
			ForceBlurOff = false,
		},
		["Solid Surface"] = {
			Name = "Solid Surface",
			ShellTransparency = 0.00,
			PanelTransparency = 0.00,
			CardTransparency = 0.00,
			RimTransparencyTop = 0.00,
			RimTransparencyMid = 0.00,
			RimTransparencyBot = 0.00,
			RimColorMode = "Outline",
			NoiseTransparency = 1.00,
			UseNoise = false,
			UseGradient = false,
			SceneBlurAllowed = false,
			BlurSize = 0,
			ForceBlurOff = true,
		},
		["Performance Mode"] = {
			Name = "Performance Mode",
			ShellTransparency = 0.00,
			PanelTransparency = 0.00,
			CardTransparency = 0.00,
			RimTransparencyTop = 0.15,
			RimTransparencyMid = 0.15,
			RimTransparencyBot = 0.15,
			RimColorMode = "Flat",
			NoiseTransparency = 1.00,
			UseNoise = false,
			UseGradient = false,
			SceneBlurAllowed = false,
			BlurSize = 0,
			ForceBlurOff = true,
		},
	}

	ArkxiUI.MaterialProfileName = "Solid Surface"
	ArkxiUI.PreferredTransparency = 1
	ArkxiUI.ReducedMotion = false
	ArkxiUI.HighContrast = false
	ArkxiUI.UseNativeUIBlur = false

	pcall(function()
		if _GuiSvc then
			if type(_GuiSvc.PreferredTransparency) == "number" then
				ArkxiUI.PreferredTransparency = math.clamp(_GuiSvc.PreferredTransparency, 0, 1)
			end
			if type(_GuiSvc.ReducedMotionEnabled) == "boolean" then
				ArkxiUI.ReducedMotion = _GuiSvc.ReducedMotionEnabled
			end
		end
	end)

	function ArkxiUI.IsNativeUIBlurSupported()
		local ok, supported = pcall(function()
			local probe = Instance.new("UIBlur")
			if probe then
				probe:Destroy()
				return true
			end
			return false
		end)
		return ok and supported == true
	end

	-- Cached quality check (event-driven via UserGameSettings.Changed, NOT per-frame)
	local _cachedBlurAllowed = true
	local _userSettingsObj = nil
	local function _refreshQualityAllowed()
		local ok, val = pcall(function()
			local us = UserSettings and UserSettings()
			if not us then return 5 end
			local gs = us:GetService("UserGameSettings")
			if not gs then return 5 end
			_userSettingsObj = gs
			local ql = gs.SavedQualityLevel
			return ((type(ql) == "userdata" or type(ql) == "table") and ql.Value) or tonumber(ql) or 0
		end)
		if not ok then
			_cachedBlurAllowed = false
			return false
		end
		if val == 0 then
			_cachedBlurAllowed = false
		elseif val >= 1 and val <= 3 then
			_cachedBlurAllowed = false
		else
			_cachedBlurAllowed = true
		end
		return _cachedBlurAllowed
	end
	_refreshQualityAllowed()

	if _userSettingsObj and _userSettingsObj.Changed then
		pcall(function()
			_trackConn(_userSettingsObj.Changed:Connect(function(prop)
				if prop == "SavedQualityLevel" then
					_refreshQualityAllowed()
					if ArkxiUI.AcrylicEngine and ArkxiUI.AcrylicEngine._syncState then
						ArkxiUI.AcrylicEngine._syncState()
					end
				end
			end))
		end)
	end

	local _savedDofs, _dofEffect = nil, nil
	local _dofUsers, _dofUserCount = {}, 0

	local function _syncGlobalDof()
		local activeIntensity, shouldEnable = 0, false
		for _, u in pairs(_dofUsers) do
			if u._active and u._blurSize > 0 then
				shouldEnable = true
				if u._blurSize > activeIntensity then activeIntensity = u._blurSize end
			end
		end
		shouldEnable = shouldEnable and _cachedBlurAllowed

		if shouldEnable and _Lighting then
			if not _dofEffect then
				local okNew, eff = pcall(function()
					local d = Instance.new("DepthOfFieldEffect")
					d.Name = "ArkxiSceneFocusBlur_DOF"
					d.FarIntensity = 0
					d.InFocusRadius = 0.1
					d.NearIntensity = activeIntensity
					return d
				end)
				if okNew and eff then _dofEffect = eff else return end
			end
			if not _savedDofs then
				_savedDofs = {}
				pcall(function()
					for _, ch in ipairs(_Lighting:GetChildren()) do
						if ch ~= _dofEffect and ch:IsA("DepthOfFieldEffect") then
							_savedDofs[ch] = ch.Enabled
							ch.Enabled = false
						end
					end
					local cam = _Workspace and _Workspace.CurrentCamera
					if cam then
						for _, ch in ipairs(cam:GetChildren()) do
							if ch:IsA("DepthOfFieldEffect") then
								_savedDofs[ch] = ch.Enabled
								ch.Enabled = false
							end
						end
					end
				end)
			end
			pcall(function()
				_dofEffect.NearIntensity = math.clamp(activeIntensity, 0, 1)
				if _dofEffect.Parent ~= _Lighting then _dofEffect.Parent = _Lighting end
				_dofEffect.Enabled = true
			end)
		else
			if _dofEffect then
				pcall(function()
					_dofEffect.Enabled = false
					_dofEffect.Parent = nil
				end)
			end
			if _savedDofs then
				for eff, wasEnabled in pairs(_savedDofs) do
					pcall(function()
						if eff and eff.Parent then eff.Enabled = wasEnabled end
					end)
				end
				_savedDofs = nil
			end
		end
	end

	local function _destroyGlobalDofIfEmpty()
		if _dofUserCount > 0 then _syncGlobalDof() return end
		if _dofEffect then
			pcall(function() _dofEffect:Destroy() end)
			_dofEffect = nil
		end
		if _savedDofs then
			for eff, wasEnabled in pairs(_savedDofs) do
				pcall(function()
					if eff and eff.Parent then eff.Enabled = wasEnabled end
				end)
			end
			_savedDofs = nil
		end
	end

	local function _computeAcrylicViewportRect(targetFrame, cam)
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local pos = (targetFrame and targetFrame.AbsolutePosition) or Vector2.new(0, 0)
		local sz = (targetFrame and targetFrame.AbsoluteSize) or Vector2.new(0, 0)
		local sg = nil
		if targetFrame and type(targetFrame.FindFirstAncestorOfClass) == "function" then
			local okSg, found = pcall(function() return targetFrame:FindFirstAncestorOfClass("ScreenGui") end)
			if okSg then sg = found end
		end
		local sgAbs = Vector2.new(0, 0)
		local ignoreInset = true
		if sg then
			pcall(function()
				if sg.AbsolutePosition then sgAbs = sg.AbsolutePosition end
				ignoreInset = (sg.IgnoreGuiInset == true)
			end)
		end
		-- Universal viewport alignment:
		-- IgnoreGuiInset=true on Delta/CoreGui often reports sg.AbsolutePosition = (0, -topInset),
		-- shifting targetFrame.AbsolutePosition up by ~36-58px; subtracting sgAbs restores exact viewport coords.
		local vpOffset = Vector2.new(0, 0)
		if ignoreInset then
			vpOffset = Vector2.new(-sgAbs.X, -sgAbs.Y)
		else
			local topLeft = Vector2.new(0, 0)
			if _GuiSvc and type(_GuiSvc.GetGuiInset) == "function" then
				local okI, tl = pcall(function() return _GuiSvc:GetGuiInset() end)
				if okI and tl then topLeft = tl end
			end
			vpOffset = topLeft
		end
		local inset = math.max(10, math.clamp(vp.Y / 2560 * 48 + 8, 8, 56) * 0.35)
		if sz.X <= inset * 2 or sz.Y <= inset * 2 then inset = 0 end
		local tlX = math.clamp(pos.X + vpOffset.X + inset, 0, vp.X)
		local tlY = math.clamp(pos.Y + vpOffset.Y + inset, 0, vp.Y)
		local brX = math.clamp(pos.X + vpOffset.X + sz.X - inset, 0, vp.X)
		local brY = math.clamp(pos.Y + vpOffset.Y + sz.Y - inset, 0, vp.Y)
		return tlX, tlY, brX, brY, sgAbs.X, sgAbs.Y
	end
	ArkxiUI._computeAcrylicViewportRect = _computeAcrylicViewportRect

	-- 3D Scene Focus Blur controller (DepthOfFieldEffect — NOT native backdrop blur)
	-- Only creates Camera GlassBody Part & connects PreRender while actively enabled!
	local function _createAcrylicController(targetFrame, opts)
		opts = type(opts) == "table" and opts or {}
		local ctrl = {
			_enabled    = (opts.Enabled == true),
			_blurSize   = math.clamp(tonumber(opts.BlurSize) or 0.85, 0, 1),
			_glassAlpha = math.clamp(tonumber(opts.GlassAlpha) or 0, 0, 0.65),
			_visible    = true,
			_active     = false,
			_destroyed  = false,
			_conns      = {},
			_frameConn  = nil,
			_folder     = nil,
			_part       = nil,
			_mesh       = nil,
		}
		if not _dofUsers[ctrl] then
			_dofUsers[ctrl] = ctrl
			_dofUserCount = _dofUserCount + 1
		end
		local function bindConn(c)
			if c then
				ctrl._conns[#ctrl._conns + 1] = c
				_trackConn(c)
			end
			return c
		end
		local function ensureGlassPart()
			if ctrl._folder and ctrl._part and ctrl._mesh then return true end
			local ok = pcall(function()
				local cam = _Workspace and _Workspace.CurrentCamera
				local folder = Instance.new("Folder")
				folder.Name = "ArkxiSceneBlur_" .. (opts.Name or "Panel")
				local part = Instance.new("Part")
				part.Name = "GlassBody"
				part.Color = Color3.new(0, 0, 0)
				part.Material = Enum.Material.Glass
				part.Reflectance = 0
				part.Size = Vector3.new(1, 1, 0)
				part.Anchored = true
				part.CanCollide = false
				part.Locked = true
				part.CastShadow = false
				part.Transparency = 1
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Brick
				mesh.Offset = Vector3.new(0, 0, -1e-6)
				mesh.Parent = part
				part.Parent = folder
				if cam then folder.Parent = cam end
				ctrl._folder, ctrl._part, ctrl._mesh = folder, part, mesh
			end)
			return ok
		end
		local function destroyGlassPart()
			if ctrl._folder then
				pcall(function() ctrl._folder:Destroy() end)
				ctrl._folder, ctrl._part, ctrl._mesh = nil, nil, nil
			end
		end

		local lastCF, lastVpX, lastVpY, lastFov = nil, -1, -1, -1
		local lastPX, lastPY, lastSX, lastSY, lastSgX, lastSgY = -1, -1, -1, -1, -1, -1

		local function isVis()
			if ctrl._destroyed or not ctrl._enabled or not ctrl._visible then return false end
			if not targetFrame or not targetFrame.Parent or targetFrame.Visible == false then return false end
			local sz = targetFrame.AbsoluteSize
			return sz and sz.X >= 4 and sz.Y >= 4
		end
		local function applyAlpha()
			if type(opts.OnAlpha) == "function" then
				pcall(opts.OnAlpha, ctrl._glassAlpha, ctrl._active and _cachedBlurAllowed and ctrl._blurSize > 0)
			end
		end
		local function updateGeom(force)
			if not ctrl._part or not ctrl._mesh or not targetFrame then return end
			local active = isVis()
			if not active or not _cachedBlurAllowed or ctrl._blurSize <= 0 then return end
			local cam = _Workspace and _Workspace.CurrentCamera
			if not cam then return end
			local cf, vp, fov = cam.CFrame, cam.ViewportSize, cam.FieldOfView
			local pos, sz = targetFrame.AbsolutePosition, targetFrame.AbsoluteSize
			local tlX, tlY, brX, brY, sgX, sgY = _computeAcrylicViewportRect(targetFrame, cam)
			if not force and cf == lastCF and vp.X == lastVpX and vp.Y == lastVpY and fov == lastFov
				and pos.X == lastPX and pos.Y == lastPY and sz.X == lastSX and sz.Y == lastSY
				and sgX == lastSgX and sgY == lastSgY then
				return
			end
			lastCF, lastVpX, lastVpY, lastFov = cf, vp.X, vp.Y, fov
			lastPX, lastPY, lastSX, lastSY, lastSgX, lastSgY = pos.X, pos.Y, sz.X, sz.Y, sgX, sgY

			if brX <= tlX + 2 or brY <= tlY + 2 then return end
			local dist = 0.25
			local okR, tl, tr, br = pcall(function()
				local r1 = cam:ViewportPointToRay(tlX, tlY)
				local r2 = cam:ViewportPointToRay(brX, tlY)
				local r3 = cam:ViewportPointToRay(brX, brY)
				return r1.Origin + r1.Direction * dist, r2.Origin + r2.Direction * dist, r3.Origin + r3.Direction * dist
			end)
			if okR and tl and tr and br then
				pcall(function()
					ctrl._part.CFrame = CFrame.fromMatrix((tl + br) / 2, cf.XVector, cf.YVector, cf.ZVector)
					ctrl._mesh.Scale = Vector3.new((tr - tl).Magnitude, (tr - br).Magnitude, 0)
				end)
			end
		end
		local function stopFrameLoop()
			if ctrl._frameConn then
				_disconnectConn(ctrl._frameConn)
				for i = #ctrl._conns, 1, -1 do
					if ctrl._conns[i] == ctrl._frameConn then
						table.remove(ctrl._conns, i)
						break
					end
				end
				ctrl._frameConn = nil
			end
		end
		local function startFrameLoop()
			if ctrl._frameConn or not _RunSvc then return end
			local frameSig = _RunSvc.PreRender or _RunSvc.RenderStepped
			if frameSig then
				pcall(function()
					ctrl._frameConn = bindConn(frameSig:Connect(function() updateGeom(false) end))
				end)
			end
		end
		local function syncState()
			local profile = ArkxiUI.MaterialProfiles[ArkxiUI.MaterialProfileName]
			local profileAllows = not (profile and profile.ForceBlurOff)
			local active = isVis() and profileAllows and _cachedBlurAllowed and ctrl._blurSize > 0
			ctrl._active = active
			if active then
				if ensureGlassPart() and ctrl._part then
					pcall(function() ctrl._part.Transparency = 0.995 end)
				end
				startFrameLoop()
				lastCF = nil
				updateGeom(true)
			else
				stopFrameLoop()
				destroyGlassPart()
			end
			_syncGlobalDof()
			applyAlpha()
		end
		ctrl._syncState = syncState

		if _Workspace then
			pcall(function()
				bindConn(_Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
					local newCam = _Workspace.CurrentCamera
					if ctrl._folder and newCam and not ctrl._destroyed then
						pcall(function() ctrl._folder.Parent = newCam end)
						lastCF = nil
						updateGeom(true)
					end
				end))
			end)
		end
		if targetFrame then
			pcall(function()
				bindConn(targetFrame:GetPropertyChangedSignal("Visible"):Connect(function()
					syncState()
				end))
			end)
		end

		function ctrl:SetEnabled(val)
			if ctrl._destroyed then return end
			ctrl._enabled = (val == true)
			syncState()
		end
		function ctrl:IsEnabled()
			return ctrl._enabled
		end
		function ctrl:SetVisible(val)
			if ctrl._destroyed then return end
			ctrl._visible = (val == true)
			syncState()
		end
		function ctrl:SetBlurSize(val)
			if ctrl._destroyed then return end
			ctrl._blurSize = math.clamp(tonumber(val) or 0.85, 0, 1)
			syncState()
		end
		function ctrl:SetGlassAlpha(val)
			if ctrl._destroyed then return end
			ctrl._glassAlpha = math.clamp(tonumber(val) or 0.22, 0, 0.65)
			applyAlpha()
		end
		function ctrl:Destroy()
			if ctrl._destroyed then return end
			ctrl._destroyed = true
			ctrl._active = false
			stopFrameLoop()
			for i = #ctrl._conns, 1, -1 do
				local c = ctrl._conns[i]
				ctrl._conns[i] = nil
				_disconnectConn(c)
			end
			destroyGlassPart()
			if _dofUsers[ctrl] then
				_dofUsers[ctrl] = nil
				_dofUserCount = math.max(0, _dofUserCount - 1)
			end
			_destroyGlobalDofIfEmpty()
		end

		syncState()
		return ctrl
	end

	ArkxiUI.CreateStandaloneAcrylic = _createAcrylicController
	ArkxiUI.AcrylicEngine = nil
	local _materialTargets = {}

	local function _applyMaterialVisuals()
		local profile = ArkxiUI.MaterialProfiles[ArkxiUI.MaterialProfileName] or ArkxiUI.MaterialProfiles["Solid Surface"]
		local pref = math.clamp(ArkxiUI.PreferredTransparency or 1, 0, 1)
		local shellAlpha = profile.ShellTransparency * pref
		if ArkxiUI.HighContrast then
			shellAlpha = math.min(shellAlpha, 0.04)
		end

		ArkxiUI.TransparencyValue = shellAlpha
		ArkxiUI.Transparent = (shellAlpha > 0)
		if ArkxiUI.Window then
			ArkxiUI.Window.Transparent = (shellAlpha > 0)
		end

		if ArkxiUI.AcrylicEngine then
			ArkxiUI.AcrylicEngine:SetGlassAlpha(shellAlpha)
			if profile.ForceBlurOff then
				ArkxiUI.AcrylicEngine:SetEnabled(false)
			elseif profile.BlurSize > 0 then
				ArkxiUI.AcrylicEngine:SetBlurSize(profile.BlurSize)
			end
		end

		local win = ArkxiUI.Window
		local mainFrame = win and win.UIElements and win.UIElements.Main
		if mainFrame and mainFrame.Parent then
			local bg = mainFrame:FindFirstChild("Background")
			if bg and bg:IsA("ImageLabel") then
				bg.ImageTransparency = shellAlpha
			end
			local rim = _materialTargets.Rim
			if rim and rim.Parent then
				local grad = rim:FindFirstChild("RimGradient")
				if profile.RimColorMode == "Flat" then
					rim.ImageColor3 = Color3.fromHex("#242427")
				elseif profile.RimColorMode == "Outline" or ArkxiUI.HighContrast then
					rim.ImageColor3 = ArkxiUI.HighContrast and Color3.fromHex("#52525B") or _themeColor("Outline", "#2C2C30")
				else
					rim.ImageColor3 = _themeColor("Text", "#F5F5F7")
				end
				if ArkxiUI.HighContrast then
					rim.ImageTransparency = 0
					if grad then grad.Enabled = false end
				elseif profile.UseGradient then
					rim.ImageTransparency = 0
					if grad then
						grad.Enabled = true
						grad.Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, profile.RimTransparencyTop),
							NumberSequenceKeypoint.new(0.45, profile.RimTransparencyMid),
							NumberSequenceKeypoint.new(1, profile.RimTransparencyBot),
						})
					end
				else
					rim.ImageTransparency = profile.RimTransparencyTop
					if grad then grad.Enabled = false end
				end
			end
			local noiseA = _materialTargets.NoiseA
			local noiseB = _materialTargets.NoiseB
			local showNoise = profile.UseNoise and not ArkxiUI.HighContrast
			if noiseA and noiseA.Parent then
				noiseA.Visible = showNoise
				noiseA.ImageTransparency = showNoise and math.min(0.99, profile.NoiseTransparency + 0.04) or 1
			end
			if noiseB and noiseB.Parent then
				noiseB.Visible = showNoise
				noiseB.ImageTransparency = showNoise and profile.NoiseTransparency or 1
			end
			if _Creator and _Creator.Objects then
				local pTrans = math.min(0.95, profile.PanelTransparency * pref)
				local cTrans = math.min(0.95, profile.CardTransparency * pref)
				if ArkxiUI.HighContrast then
					pTrans = math.min(pTrans, 0.05)
					cTrans = math.min(cTrans, 0.02)
				end
				for obj, data in pairs(_Creator.Objects) do
					local props = data and data.Properties
					if obj and obj.Parent and props then
						if props.ImageTransparency == "PanelBackgroundTransparency" then
							pcall(function() obj.ImageTransparency = pTrans end)
						elseif props.ImageTransparency == "ElementBackgroundTransparency" then
							pcall(function() obj.ImageTransparency = cTrans end)
						elseif props.BackgroundTransparency == "PanelBackgroundTransparency" then
							pcall(function() obj.BackgroundTransparency = pTrans end)
						elseif props.BackgroundTransparency == "ElementBackgroundTransparency" then
							pcall(function() obj.BackgroundTransparency = cTrans end)
						end
					end
				end
			end
		end
	end

	function ArkxiUI.GetMaterialProfiles()
		local out = {}
		for i, name in ipairs(ArkxiUI.MaterialProfileOrder) do
			out[i] = name
		end
		return out
	end

	function ArkxiUI.GetMaterialProfile(selfOrNil)
		local name = ArkxiUI.MaterialProfileName
		return name, ArkxiUI.MaterialProfiles[name]
	end

	function ArkxiUI.SetMaterialProfile(selfOrName, maybeName)
		local name = (selfOrName == ArkxiUI) and maybeName or selfOrName
		local profile = ArkxiUI.MaterialProfiles[name]
		if not profile then return false end
		ArkxiUI.MaterialProfileName = name
		if ArkxiUI.Window then
			ArkxiUI.Window.MaterialProfile = name
		end
		_applyMaterialVisuals()
		return true
	end

	function ArkxiUI.SetReducedMotion(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		ArkxiUI.ReducedMotion = (val == true)
		return ArkxiUI.ReducedMotion
	end

	function ArkxiUI.IsReducedMotion()
		return ArkxiUI.ReducedMotion == true
	end

	function ArkxiUI.SetHighContrast(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		ArkxiUI.HighContrast = (val == true)
		_applyMaterialVisuals()
		return ArkxiUI.HighContrast
	end

	function ArkxiUI.IsHighContrast()
		return ArkxiUI.HighContrast == true
	end

	if _GuiSvc then
		pcall(function()
			_trackConn(_GuiSvc:GetPropertyChangedSignal("PreferredTransparency"):Connect(function()
				ArkxiUI.PreferredTransparency = math.clamp(_GuiSvc.PreferredTransparency, 0, 1)
				_applyMaterialVisuals()
			end))
		end)
		pcall(function()
			_trackConn(_GuiSvc:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
				ArkxiUI.ReducedMotion = (_GuiSvc.ReducedMotionEnabled == true)
			end))
		end)
	end

	local _rimThemeSub = _bindTheme(function()
		_applyMaterialVisuals()
	end)

	function ArkxiUI.IsAcrylicSupported()
		if not _Lighting or not _Workspace then return false end
		local ok = pcall(function()
			local d = Instance.new("DepthOfFieldEffect")
			d:Destroy()
		end)
		return ok and _refreshQualityAllowed()
	end

	local _userWantsSceneBlur = false
	function ArkxiUI.ToggleAcrylic(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		_userWantsSceneBlur = (val == true)
		local profile = ArkxiUI.MaterialProfiles[ArkxiUI.MaterialProfileName]
		local allow = _userWantsSceneBlur and not (profile and profile.ForceBlurOff)
		if ArkxiUI.AcrylicEngine then
			ArkxiUI.AcrylicEngine:SetEnabled(allow)
		end
		if ArkxiUI.Window then
			ArkxiUI.Window.Acrylic = _userWantsSceneBlur
		end
	end
	function ArkxiUI.SetAcrylic(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		ArkxiUI:ToggleAcrylic(val == true)
	end
	ArkxiUI.SetSceneBlur = ArkxiUI.SetAcrylic
	function ArkxiUI.SetBlurSize(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetBlurSize(val) end
	end
	function ArkxiUI.SetGlassAlpha(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		local clamped = math.clamp(tonumber(val) or 0, 0, 0.65)
		ArkxiUI.TransparencyValue = clamped
		if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetGlassAlpha(clamped) end
	end
	function ArkxiUI.GetActiveConnections()
		local creatorCount = (_Creator and type(_Creator.GetSignalCount) == "function")
			and _Creator.GetSignalCount() or 0
		return #_ArkxiConns + creatorCount
	end

	-- 7. LoadingScreen (Monochrome Koi-A Crest + Wordmark + Theme-Reactive Squircle)
	local _activeLoader = nil
	function ArkxiUI.LoadingScreen(selfOrOpts, maybeOpts)
		local opts = (selfOrOpts == ArkxiUI) and maybeOpts or selfOrOpts
		opts = type(opts) == "table" and opts or {}
		if _activeLoader then
			pcall(function() _activeLoader:Destroy() end)
			_activeLoader = nil
		end

		local parent = opts.Parent or _getGuiParent()
		local state = {
			Gui = nil, Frame = nil, Acrylic = nil,
			Current = 0, Total = math.max(1, tonumber(opts.Total) or 100), Closed = false,
		}
		if not parent then
			function state:Set() end
			function state:Step() end
			function state:Close(cb) if type(cb) == "function" then pcall(cb) end end
			function state:Destroy() end
			return state
		end

		local sg = Instance.new("ScreenGui")
		sg.Name = "ArkxiUI_Loader"
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 999990
		sg.ResetOnSpawn = false
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.Parent = parent
		state.Gui = sg

		local card = ArkxiUI.Squircle(sg, DynamicShapeModule.Radii.Window, "Squircle", {
			Name = "LoaderCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(360, 128),
			ImageColor3 = _themeColor("WindowBackground", "#0C0C0E"),
			ImageTransparency = 0,
		})
		state.Frame = card

		local border = ArkxiUI.Squircle(card, DynamicShapeModule.Radii.Window, "SquircleOutline", {
			Name = "Border", Size = UDim2.fromScale(1, 1),
			ImageColor3 = _themeColor("Outline", "#2E2E33"), ImageTransparency = 0, ZIndex = 3,
		})

		local bgAsset = ArkxiUI.GetAsset("UiBg")
		if bgAsset then
			local bgImg = Instance.new("ImageLabel")
			bgImg.Size = UDim2.fromScale(1, 1)
			bgImg.BackgroundTransparency = 1
			bgImg.Image = bgAsset
			bgImg.ImageTransparency = 0.90
			bgImg.ScaleType = Enum.ScaleType.Crop
			bgImg.ZIndex = 0
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, DynamicShapeModule.Radii.Window)
			c.Parent = bgImg
			bgImg.Parent = card
		end

		local scale = Instance.new("UIScale")
		scale.Scale = ArkxiUI.ReducedMotion and 1 or 0.94
		scale.Parent = card

		local brandX = 20
		local crestAsset = ArkxiUI.GetAsset("KoiHero") or ArkxiUI.GetAsset("Icon")
		local wordAsset = ArkxiUI.GetAsset("Wordmark")
		local titleLbl = nil
		if crestAsset then
			local crest = Instance.new("ImageLabel")
			crest.Name = "Crest"
			crest.Size = UDim2.fromOffset(30, 30)
			crest.Position = UDim2.fromOffset(18, 16)
			crest.BackgroundTransparency = 1
			crest.Image = crestAsset
			crest.ImageColor3 = _themeColor("Text", "#F5F5F7")
			crest.ScaleType = Enum.ScaleType.Fit
			crest.ZIndex = 4
			crest.Parent = card
			brandX = 56
		end
		if wordAsset then
			local wm = Instance.new("ImageLabel")
			wm.Name = "Wordmark"
			wm.Size = UDim2.fromOffset(78, 26)
			wm.Position = UDim2.fromOffset(brandX, 18)
			wm.BackgroundTransparency = 1
			wm.Image = wordAsset
			wm.ImageColor3 = _themeColor("Text", "#F5F5F7")
			wm.ScaleType = Enum.ScaleType.Fit
			wm.ZIndex = 4
			wm.Parent = card
		else
			titleLbl = Instance.new("TextLabel")
			titleLbl.Name = "BrandTitle"
			titleLbl.Size = UDim2.new(1, -(brandX + 76), 0, 26)
			titleLbl.Position = UDim2.fromOffset(brandX, 18)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 18
			titleLbl.TextColor3 = _themeColor("Text", "#F5F5F7")
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Text = tostring(opts.Title or "arkxi")
			titleLbl.ZIndex = 4
			titleLbl.Parent = card
		end

		local pctLbl = Instance.new("TextLabel")
		pctLbl.Size = UDim2.fromOffset(64, 24)
		pctLbl.Position = UDim2.new(1, -82, 0, 19)
		pctLbl.BackgroundTransparency = 1
		pctLbl.Font = Enum.Font.Code
		pctLbl.TextSize = 12
		pctLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
		pctLbl.TextXAlignment = Enum.TextXAlignment.Right
		pctLbl.Text = "0%"
		pctLbl.ZIndex = 4
		pctLbl.Parent = card

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(1, -38, 0, 18)
		statusLbl.Position = UDim2.fromOffset(19, 60)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Font = Enum.Font.Gotham
		statusLbl.TextSize = 12
		statusLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
		statusLbl.TextXAlignment = Enum.TextXAlignment.Left
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
		statusLbl.Text = tostring(opts.Subtitle or "Initializing interface...")
		statusLbl.ZIndex = 4
		statusLbl.Parent = card

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -38, 0, 4)
		track.Position = UDim2.fromOffset(19, 96)
		track.BackgroundColor3 = _themeColor("Button", "#26262A")
		track.BorderSizePixel = 0
		track.ZIndex = 4
		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(1, 0)
		tc.Parent = track
		track.Parent = card

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = _themeColor("Primary", "#F5F5F7")
		fill.BorderSizePixel = 0
		fill.ZIndex = 5
		local fc = Instance.new("UICorner")
		fc.CornerRadius = UDim.new(1, 0)
		fc.Parent = fill
		fill.Parent = track

		local themeSub = _bindTheme(function()
			if not card or not card.Parent then return end
			card.ImageColor3 = _themeColor("WindowBackground", "#0E0E10")
			border.ImageColor3 = _themeColor("Outline", "#2C2C30")
			pctLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
			statusLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
			track.BackgroundColor3 = _themeColor("Button", "#26262A")
			fill.BackgroundColor3 = _themeColor("Primary", "#F5F5F7")
			if titleLbl then titleLbl.TextColor3 = _themeColor("Text", "#F5F5F7") end
		end)

		-- 3D Scene Focus Blur defaults OFF unless explicitly requested
		if opts.Acrylic == true then
			state.Acrylic = _createAcrylicController(card, {
				Name = "Loader", Enabled = true, BlurSize = 0.72, GlassAlpha = 0.14,
				OnAlpha = function(a, blurOn)
					if card and card.Parent then card.ImageTransparency = blurOn and a or 0.04 end
				end,
			})
		end
		if _TweenSvc and not ArkxiUI.ReducedMotion then
			pcall(function()
				_TweenSvc:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end)
		else
			scale.Scale = 1
		end

		local function renderRatio(ratio, text)
			ratio = math.clamp(ratio, 0, 1)
			if text ~= nil then statusLbl.Text = tostring(text) end
			pctLbl.Text = string.format("%d%%", math.floor(ratio * 100 + 0.5))
			if _TweenSvc and not ArkxiUI.ReducedMotion then
				pcall(function()
					_TweenSvc:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(ratio, 0, 1, 0) }):Play()
				end)
			else
				fill.Size = UDim2.new(ratio, 0, 1, 0)
			end
		end

		function state:Set(pct, text)
			if state.Closed then return end
			pct = tonumber(pct) or 0
			local ratio = (pct > 1 and pct <= 100) and (pct / 100) or math.clamp(pct / state.Total, 0, 1)
			if pct <= 1 and state.Total == 100 then ratio = math.clamp(pct, 0, 1) end
			state.Current = ratio * state.Total
			renderRatio(ratio, text)
		end
		function state:Step(inc, text)
			if state.Closed then return end
			state.Current = math.clamp(state.Current + (tonumber(inc) or 1), 0, state.Total)
			renderRatio(state.Current / state.Total, text)
		end
		function state:Destroy()
			if state.Closed then return end
			state.Closed = true
			if _activeLoader == state then _activeLoader = nil end
			if themeSub then pcall(function() themeSub:Disconnect() end) themeSub = nil end
			if state.Acrylic then pcall(function() state.Acrylic:Destroy() end) state.Acrylic = nil end
			if state.Gui then pcall(function() state.Gui:Destroy() end) state.Gui = nil end
		end
		function state:Close(onDone)
			if state.Closed then
				if type(onDone) == "function" then pcall(onDone) end
				return
			end
			renderRatio(1, opts.DoneText or "Ready")
			task.spawn(function()
				if _TweenSvc and not ArkxiUI.ReducedMotion and card and card.Parent then
					pcall(function()
						_TweenSvc:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.94 }):Play()
						_TweenSvc:Create(card, TweenInfo.new(0.18), { ImageTransparency = 1 }):Play()
						_TweenSvc:Create(border, TweenInfo.new(0.18), { ImageTransparency = 1 }):Play()
						for _, d in ipairs(card:GetDescendants()) do
							if d:IsA("TextLabel") then
								_TweenSvc:Create(d, TweenInfo.new(0.14), { TextTransparency = 1 }):Play()
							elseif d:IsA("ImageLabel") then
								_TweenSvc:Create(d, TweenInfo.new(0.14), { ImageTransparency = 1 }):Play()
							elseif d:IsA("Frame") then
								_TweenSvc:Create(d, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
							end
						end
					end)
					task.wait(0.2)
				end
				state:Destroy()
				if type(onDone) == "function" then pcall(onDone) end
			end)
		end
		_activeLoader = state
		return state
	end

	-- 8. Monochrome Live-Reactive Concentric Squircle Cards: ChangelogCard & CommunityCard
	local function _findTabContainer(target)
		if not target then return nil end
		if typeof(target) == "Instance" and target:IsA("GuiObject") then return target end
		if type(target) == "table" then
			if type(target.UIElements) == "table" then
				if typeof(target.UIElements.ContainerFrame) == "Instance" then return target.UIElements.ContainerFrame end
				if typeof(target.UIElements.Main) == "Instance" then return target.UIElements.Main end
			end
			if typeof(target.Container) == "Instance" then return target.Container end
		end
		return nil
	end

	function ArkxiUI.ChangelogCard(selfOrTarget, targetOrOpts, maybeOpts)
		local target, opts
		if selfOrTarget == ArkxiUI then target, opts = targetOrOpts, maybeOpts else target, opts = selfOrTarget, targetOrOpts end
		opts = type(opts) == "table" and opts or {}
		local title = tostring(opts.Title or "Changelog")
		local version = tostring(opts.Version or ArkxiUI.Version)
		local dateStr = tostring(opts.Date or "")
		local entries = type(opts.Entries) == "table" and opts.Entries or {}
		local host = _findTabContainer(target)
		if host then
			local card = ArkxiUI.Squircle(host, DynamicShapeModule.Radii.Card, "Squircle", {
				Name = "ArkxiChangelogCard",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ImageColor3 = _themeColor("ElementBackground", "#141417"),
				ImageTransparency = 0,
				LayoutOrder = opts.LayoutOrder or -10,
			})
			local border = ArkxiUI.Squircle(card, DynamicShapeModule.Radii.Card, "SquircleOutline", {
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = _themeColor("Outline", "#2E2E33"),
				ImageTransparency = 0,
				ZIndex = 2,
			})

			local body = Instance.new("Frame")
			body.Name = "Body"
			body.BackgroundTransparency = 1
			body.Size = UDim2.new(1, 0, 0, 0)
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.ZIndex = 3
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 14)
			pad.PaddingBottom = UDim.new(0, 14)
			pad.PaddingLeft = UDim.new(0, 16)
			pad.PaddingRight = UDim.new(0, 16)
			pad.Parent = body
			local list = Instance.new("UIListLayout")
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UDim.new(0, 6)
			list.Parent = body
			body.Parent = card

			local header = Instance.new("Frame")
			header.BackgroundTransparency = 1
			header.Size = UDim2.new(1, 0, 0, 24)
			header.LayoutOrder = 1
			header.ZIndex = 3
			header.Parent = body

			local badgeW = math.max(66, #version * 7 + 20)
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.new(1, -(badgeW + 10), 1, 0)
			tl.BackgroundTransparency = 1
			tl.Font = Enum.Font.GothamBold
			tl.TextSize = 14
			tl.TextColor3 = _themeColor("Text", "#F5F5F7")
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.Text = title
			tl.ZIndex = 3
			tl.Parent = header

			local badge = ArkxiUI.Squircle(header, DynamicShapeModule.Radii.Control, "Squircle", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(badgeW, 22),
				ImageColor3 = _themeColor("Button", "#26262A"),
				ZIndex = 3,
			})
			local bl = Instance.new("TextLabel")
			bl.Size = UDim2.fromScale(1, 1)
			bl.BackgroundTransparency = 1
			bl.Font = Enum.Font.Code
			bl.TextSize = 12
			bl.TextColor3 = _themeColor("Text", "#F5F5F7")
			bl.Text = version
			bl.ZIndex = 4
			bl.Parent = badge

			local dl = nil
			if dateStr ~= "" then
				dl = Instance.new("TextLabel")
				dl.Size = UDim2.new(1, 0, 0, 0)
				dl.AutomaticSize = Enum.AutomaticSize.Y
				dl.BackgroundTransparency = 1
				dl.Font = Enum.Font.Gotham
				dl.TextSize = 12
				dl.TextWrapped = true
				dl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
				dl.TextXAlignment = Enum.TextXAlignment.Left
				dl.Text = dateStr
				dl.LayoutOrder = 2
				dl.ZIndex = 3
				dl.Parent = body
			end

			local rowLabels = {}
			for i, line in ipairs(entries) do
				local r = Instance.new("TextLabel")
				r.Size = UDim2.new(1, 0, 0, 0)
				r.AutomaticSize = Enum.AutomaticSize.Y
				r.BackgroundTransparency = 1
				r.Font = Enum.Font.Gotham
				r.TextSize = 12
				r.TextWrapped = true
				r.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
				r.TextXAlignment = Enum.TextXAlignment.Left
				r.Text = "• " .. tostring(line)
				r.LayoutOrder = 2 + i
				r.ZIndex = 3
				r.Parent = body
				rowLabels[#rowLabels + 1] = r
			end

			local themeSub = _bindTheme(function()
				if not card or not card.Parent then return end
				card.ImageColor3 = _themeColor("ElementBackground", "#161618")
				border.ImageColor3 = _themeColor("Outline", "#2C2C30")
				tl.TextColor3 = _themeColor("Text", "#F5F5F7")
				badge.ImageColor3 = _themeColor("Button", "#26262A")
				bl.TextColor3 = _themeColor("Text", "#F5F5F7")
				if dl then dl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA") end
				local secCol = _themeColor("TextSecondary", "#A1A1AA")
				for _, r in ipairs(rowLabels) do
					if r and r.Parent then r.TextColor3 = secCol end
				end
			end)
			if card.Destroying and themeSub then
				pcall(function()
					local dc
					dc = _trackConn(card.Destroying:Connect(function()
						pcall(function() themeSub:Disconnect() end)
						_disconnectConn(dc)
					end))
				end)
			end
			return card
		end
		if type(target) == "table" and type(target.Paragraph) == "function" then
			local lines = {}
			for _, line in ipairs(entries) do lines[#lines + 1] = "• " .. tostring(line) end
			return target:Paragraph({ Title = title .. " (" .. version .. ")", Desc = table.concat(lines, "\n") })
		end
		return nil
	end

	function ArkxiUI.CommunityCard(selfOrTarget, targetOrOpts, maybeOpts)
		local target, opts
		if selfOrTarget == ArkxiUI then target, opts = targetOrOpts, maybeOpts else target, opts = selfOrTarget, targetOrOpts end
		opts = type(opts) == "table" and opts or {}
		local serverName = tostring(opts.Name or "Arkxi-Hub | Official")
		local inviteUrl  = tostring(opts.Invite or ArkxiUI.DiscordInvite)
		local inviteCode = inviteUrl:match("discord%.gg/([%w%-_]+)") or inviteUrl:match("invite/([%w%-_]+)") or "sMCHwCjEnp"
		local descText   = tostring(opts.Description or "Scripts, updates, premium keys & support tickets.")

		local host = _findTabContainer(target)
		if host then
			local card = ArkxiUI.Squircle(host, DynamicShapeModule.Radii.Card, "Squircle", {
				Name = "ArkxiCommunityCard",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ImageColor3 = _themeColor("ElementBackground", "#141417"),
				ImageTransparency = 0,
				LayoutOrder = opts.LayoutOrder or -20,
			})
			local border = ArkxiUI.Squircle(card, DynamicShapeModule.Radii.Card, "SquircleOutline", {
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = _themeColor("Outline", "#2E2E33"),
				ImageTransparency = 0,
				ZIndex = 2,
			})

			local body = Instance.new("Frame")
			body.BackgroundTransparency = 1
			body.Size = UDim2.new(1, 0, 0, 0)
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.ZIndex = 3
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 14)
			pad.PaddingBottom = UDim.new(0, 14)
			pad.PaddingLeft = UDim.new(0, 14)
			pad.PaddingRight = UDim.new(0, 14)
			pad.Parent = body
			body.Parent = card

			local iconBox = ArkxiUI.Squircle(body, DynamicShapeModule.Radii.Control, "Squircle", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(44, 44),
				ImageColor3 = _themeColor("Button", "#26262A"),
				ZIndex = 3,
			})
			local crest = ArkxiUI.GetAsset("Icon")
			if crest then
				local img = Instance.new("ImageLabel")
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Position = UDim2.fromScale(0.5, 0.5)
				img.Size = UDim2.fromOffset(30, 30)
				img.BackgroundTransparency = 1
				img.Image = crest
				img.ImageColor3 = _themeColor("Text", "#F5F5F7")
				img.ScaleType = Enum.ScaleType.Fit
				img.ZIndex = 4
				img.Parent = iconBox
			else
				local mono = Instance.new("TextLabel")
				mono.Size = UDim2.fromScale(1, 1)
				mono.BackgroundTransparency = 1
				mono.Font = Enum.Font.GothamBold
				mono.TextSize = 15
				mono.TextColor3 = _themeColor("Text", "#F5F5F7")
				mono.Text = "AX"
				mono.ZIndex = 4
				mono.Parent = iconBox
			end

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(56, 2)
			nameLbl.Size = UDim2.new(1, -166, 0, 20)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextColor3 = _themeColor("Text", "#F5F5F7")
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.Text = serverName
			nameLbl.ZIndex = 3
			nameLbl.Parent = body

			local statsLbl = Instance.new("TextLabel")
			statsLbl.Position = UDim2.fromOffset(56, 24)
			statsLbl.Size = UDim2.new(1, -166, 0, 16)
			statsLbl.BackgroundTransparency = 1
			statsLbl.Font = Enum.Font.Gotham
			statsLbl.TextSize = 12
			statsLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
			statsLbl.TextXAlignment = Enum.TextXAlignment.Left
			statsLbl.Text = "discord.gg/" .. inviteCode
			statsLbl.ZIndex = 3
			statsLbl.Parent = body

			local descLbl = Instance.new("TextLabel")
			descLbl.Position = UDim2.fromOffset(0, 56)
			descLbl.Size = UDim2.new(1, -112, 0, 0)
			descLbl.AutomaticSize = Enum.AutomaticSize.Y
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 12
			descLbl.TextWrapped = true
			descLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.Text = descText
			descLbl.ZIndex = 3
			descLbl.Parent = body

			local btnHit = Instance.new("TextButton")
			btnHit.Name = "CopyInviteBtn"
			btnHit.AnchorPoint = Vector2.new(1, 0.5)
			btnHit.Position = UDim2.new(1, 0, 0.5, 0)
			btnHit.Size = UDim2.fromOffset(98, 44)
			btnHit.BackgroundTransparency = 1
			btnHit.Text = ""
			btnHit.AutoButtonColor = false
			btnHit.ZIndex = 4
			btnHit.Parent = body

			local btn = ArkxiUI.Squircle(btnHit, DynamicShapeModule.Radii.Control, "Squircle", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(98, 36),
				ImageColor3 = _themeColor("Primary", "#F5F5F7"),
				ZIndex = 4,
			})
			local btnTxt = Instance.new("TextLabel")
			btnTxt.Size = UDim2.fromScale(1, 1)
			btnTxt.BackgroundTransparency = 1
			btnTxt.Font = Enum.Font.GothamBold
			btnTxt.TextSize = 12
			btnTxt.TextColor3 = _themeColor("OnAccent", "#0A0A0B")
			btnTxt.Text = "Copy Invite"
			btnTxt.ZIndex = 5
			btnTxt.Parent = btn

			local themeSub = _bindTheme(function()
				if not card or not card.Parent then return end
				card.ImageColor3 = _themeColor("ElementBackground", "#161618")
				border.ImageColor3 = _themeColor("Outline", "#2C2C30")
				iconBox.ImageColor3 = _themeColor("Button", "#26262A")
				nameLbl.TextColor3 = _themeColor("Text", "#F5F5F7")
				statsLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
				descLbl.TextColor3 = _themeColor("TextSecondary", "#A1A1AA")
				btn.ImageColor3 = _themeColor("Primary", "#F5F5F7")
				btnTxt.TextColor3 = _themeColor("OnAccent", "#0A0A0B")
			end)

			local clickConn = _trackConn(btnHit.MouseButton1Click:Connect(function()
				local ok = _copyText(inviteUrl)
				btnTxt.Text = ok and "Copied!" or "Copied URL"
				if type(opts.OnCopy) == "function" then pcall(opts.OnCopy, inviteUrl, ok) end
				task.delay(1.6, function()
					if btnTxt and btnTxt.Parent then btnTxt.Text = "Copy Invite" end
				end)
			end))

			if card.Destroying then
				pcall(function()
					local dc
					dc = _trackConn(card.Destroying:Connect(function()
						_disconnectConn(clickConn)
						if themeSub then pcall(function() themeSub:Disconnect() end) end
						_disconnectConn(dc)
					end))
				end)
			end

			if opts.FetchCounts ~= false and _HttpSvc then
				task.spawn(function()
					local bodyStr = _httpGet("https://discord.com/api/v10/invites/" .. inviteCode .. "?with_counts=true")
					if not bodyStr or not card.Parent then return end
					local okD, data = pcall(function() return _HttpSvc:JSONDecode(bodyStr) end)
					if okD and type(data) == "table" and card.Parent then
						if type(data.guild) == "table" and data.guild.name then
							nameLbl.Text = tostring(data.guild.name)
						end
						local members = tonumber(data.approximate_member_count) or 0
						local online = tonumber(data.approximate_presence_count) or 0
						if members > 0 then
							statsLbl.Text = string.format("%d members  •  %d online", members, online)
						end
					end
				end)
			end
			return card
		end
		if type(target) == "table" and type(target.Button) == "function" then
			return target:Button({ Title = serverName, Desc = descText .. " (" .. inviteUrl .. ")", Callback = function() _copyText(inviteUrl) end })
		end
		return nil
	end

	ArkxiUI.Changelog = ArkxiUI.ChangelogCard
	ArkxiUI.Community = ArkxiUI.CommunityCard

	-- 9. Wrap CreateWindow for Monochrome Defaults, 5 Material Profiles & Clean Lifecycle
	local _origCreateWindow = ArkxiUI.CreateWindow
	function ArkxiUI.CreateWindow(selfOrOpts, maybeOpts)
		local opts = (selfOrOpts == ArkxiUI) and maybeOpts or selfOrOpts
		opts = type(opts) == "table" and opts or {}
		local rawOpts = {}
		for k, v in pairs(opts) do rawOpts[k] = v end

		if rawOpts.Theme == nil then rawOpts.Theme = "Arkxi-Theme" end
		if rawOpts.Radius == nil then rawOpts.Radius = DynamicShapeModule.Radii.Window end
		if rawOpts.ElementsRadius == nil then rawOpts.ElementsRadius = DynamicShapeModule.Radii.Card end
		if rawOpts.NewElements == nil then rawOpts.NewElements = true end
		if rawOpts.Folder == nil then rawOpts.Folder = "ArkxiUI" end

		local wantProfile = rawOpts.MaterialProfile or ArkxiUI.MaterialProfileName or "Solid Surface"
		if not ArkxiUI.MaterialProfiles[wantProfile] then wantProfile = "Solid Surface" end
		ArkxiUI.MaterialProfileName = wantProfile
		local activeProf = ArkxiUI.MaterialProfiles[wantProfile]
		if rawOpts.Transparent == nil then
			rawOpts.Transparent = (not activeProf.ForceBlurOff)
		end

		if rawOpts.Icon == "crest" then
			rawOpts.Icon = ArkxiUI.GetAsset("Icon") or "solar:layers"
		end
		if type(rawOpts.OpenButton) == "table" and rawOpts.OpenButton.Icon == "crest" then
			local obCopy = {}
			for k, v in pairs(rawOpts.OpenButton) do obCopy[k] = v end
			obCopy.Icon = ArkxiUI.GetAsset("Icon") or "solar:compass"
			rawOpts.OpenButton = obCopy
		end

		-- Honest blur default: OFF unless caller explicitly opts in with Acrylic = true and profile allows it
		local wantAcrylic = (rawOpts.Acrylic == true) and not activeProf.ForceBlurOff
		_userWantsSceneBlur = (rawOpts.Acrylic == true)
		local wantBlurSize = tonumber(rawOpts.BlurSize) or activeProf.BlurSize or 0
		local wantGlassAlpha = tonumber(rawOpts.GlassAlpha)
		if wantGlassAlpha == nil then wantGlassAlpha = activeProf.ShellTransparency end
		ArkxiUI.TransparencyValue = wantGlassAlpha

		if type(rawOpts.IconStyle) == "string" then ArkxiUI:SetIconStyle(rawOpts.IconStyle) end
		if rawOpts.CustomFont then
			task.spawn(function() pcall(ArkxiUI.LoadCustomFont, rawOpts.CustomFont) end)
		end

		-- Never activate legacy src/utils/Acrylic path automatically
		rawOpts.Acrylic = false

		if rawOpts.PreloadIcons == true then
			pcall(ArkxiUI.LoadSolarIcons, false)
		else
			task.spawn(function() pcall(ArkxiUI.LoadSolarIcons, false) end)
		end

		local win = _origCreateWindow(ArkxiUI, rawOpts)
		if not win then return nil end

		if rawOpts.Theme and ArkxiUI.Themes and ArkxiUI.Themes[rawOpts.Theme] then
			pcall(function() ArkxiUI:SetTheme(rawOpts.Theme) end)
		end

		local mainFrame = (type(win.UIElements) == "table" and win.UIElements.Main) or nil
		if ArkxiUI.AcrylicEngine then
			pcall(function() ArkxiUI.AcrylicEngine:Destroy() end)
			ArkxiUI.AcrylicEngine = nil
		end

		if mainFrame then
			-- Subtle reactivated dual-layer procedural noise grain (off in Solid/Performance modes)
			pcall(function()
				local bg = mainFrame:FindFirstChild("Background") or mainFrame
				if not bg:FindFirstChild("ArkxiNoiseLayerA") then
					local nA = Instance.new("ImageLabel")
					nA.Name = "ArkxiNoiseLayerA"
					nA.Image = "rbxassetid://9968344105"
					nA.Visible = activeProf.UseNoise == true
					nA.ImageTransparency = activeProf.UseNoise and math.min(0.99, activeProf.NoiseTransparency + 0.04) or 1
					nA.ScaleType = Enum.ScaleType.Tile
					nA.TileSize = UDim2.new(0, 128, 0, 128)
					nA.Size = UDim2.fromScale(1, 1)
					nA.BackgroundTransparency = 1
					nA.Active = false
					nA.ZIndex = 1
					local cA = Instance.new("UICorner")
					cA.CornerRadius = UDim.new(0, rawOpts.Radius)
					cA.Parent = nA
					nA.Parent = bg
					_materialTargets.NoiseA = nA
				end
				if not bg:FindFirstChild("ArkxiNoiseLayerB") then
					local nB = Instance.new("ImageLabel")
					nB.Name = "ArkxiNoiseLayerB"
					nB.Image = "rbxassetid://9968344227"
					nB.Visible = activeProf.UseNoise == true
					nB.ImageTransparency = activeProf.UseNoise and activeProf.NoiseTransparency or 1
					nB.ScaleType = Enum.ScaleType.Tile
					nB.TileSize = UDim2.new(0, 128, 0, 128)
					nB.Size = UDim2.fromScale(1, 1)
					nB.BackgroundTransparency = 1
					nB.Active = false
					nB.ZIndex = 1
					local cB = Instance.new("UICorner")
					cB.CornerRadius = UDim.new(0, rawOpts.Radius)
					cB.Parent = nB
					nB.Parent = bg
					_materialTargets.NoiseB = nB
				end
			end)

			-- Monochrome, theme-reactive diagonal specular glass rim
			pcall(function()
				if not mainFrame:FindFirstChild("ArkxiGlassRim") then
					local rim = ArkxiUI.Squircle(mainFrame, rawOpts.Radius, "SquircleOutline", {
						Name = "ArkxiGlassRim",
						Size = UDim2.fromScale(1, 1),
						ImageColor3 = (activeProf.RimColorMode == "Outline") and _themeColor("Outline", "#2E2E33")
							or (activeProf.RimColorMode == "Flat" and Color3.fromHex("#242427") or _themeColor("Text", "#F5F5F7")),
						ImageTransparency = activeProf.UseGradient and 0 or activeProf.RimTransparencyTop,
						ZIndex = 120,
						Active = false,
					})
					local g = Instance.new("UIGradient")
					g.Name = "RimGradient"
					g.Enabled = activeProf.UseGradient == true
					g.Rotation = 115
					g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, activeProf.RimTransparencyTop),
						NumberSequenceKeypoint.new(0.45, activeProf.RimTransparencyMid),
						NumberSequenceKeypoint.new(1, activeProf.RimTransparencyBot),
					})
					g.Parent = rim
					_materialTargets.Rim = rim
				end
			end)

			win.Acrylic = wantAcrylic
			win.MaterialProfile = wantProfile
			ArkxiUI.AcrylicEngine = _createAcrylicController(mainFrame, {
				Name = "Window",
				Enabled = wantAcrylic and not activeProf.ForceBlurOff,
				BlurSize = wantBlurSize,
				GlassAlpha = wantGlassAlpha,
				OnAlpha = function(alpha, blurOn)
					pcall(function()
						if mainFrame and mainFrame.Parent then
							local bg = mainFrame:FindFirstChild("Background")
							if bg and bg:IsA("ImageLabel") then
								bg.ImageTransparency = alpha
							elseif mainFrame:IsA("ImageLabel") then
								mainFrame.ImageTransparency = alpha
							end
						end
					end)
				end,
			})

			_applyMaterialVisuals()

			local userOnOpen, userOnClose = nil, nil
			local origOnOpen, origOnClose = win.OnOpen, win.OnClose
			if type(origOnOpen) == "function" then
				pcall(origOnOpen, win, function()
					if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetVisible(true) end
					if type(userOnOpen) == "function" then pcall(userOnOpen) end
				end)
				win.OnOpen = function(_, cb) userOnOpen = cb end
			end
			if type(origOnClose) == "function" then
				pcall(origOnClose, win, function()
					if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetVisible(false) end
					if type(userOnClose) == "function" then pcall(userOnClose) end
				end)
				win.OnClose = function(_, cb) userOnClose = cb end
			end
		end

		win.SetAcrylic         = function(_, v) ArkxiUI:SetAcrylic(v) end
		win.SetSceneBlur       = function(_, v) ArkxiUI:SetSceneBlur(v) end
		win.SetBlurSize        = function(_, v) ArkxiUI:SetBlurSize(v) end
		win.SetGlassAlpha      = function(_, v) ArkxiUI:SetGlassAlpha(v) end
		win.SetMaterialProfile = function(_, name) return ArkxiUI:SetMaterialProfile(name) end
		win.GetMaterialProfile = function() return ArkxiUI:GetMaterialProfile() end
		win.SetReducedMotion   = function(_, v) return ArkxiUI:SetReducedMotion(v) end
		win.SetHighContrast    = function(_, v) return ArkxiUI:SetHighContrast(v) end
		win.SetIconStyle       = function(_, s) return ArkxiUI:SetIconStyle(s) end
		win.Changelog          = function(_, tab, o) return ArkxiUI:ChangelogCard(tab, o) end
		win.Community          = function(_, tab, o) return ArkxiUI:CommunityCard(tab, o) end

		win.FlashPill          = function(_, text, dur)
			if win.OpenButtonMain and type(win.OpenButtonMain.Flash) == "function" then
				win.OpenButtonMain:Flash(text, dur)
			end
		end
		ArkxiUI.FlashPill      = function(_, text, dur)
			if win.OpenButtonMain and type(win.OpenButtonMain.Flash) == "function" then
				win.OpenButtonMain:Flash(text, dur)
			end
		end
		win.Destroy = function(self)
			ArkxiUI.Destroy()
		end

		return win
	end

	-- 10. Deterministic Unload / Destroy (no 0.4s race, fires OnDestroyCallback, clears globals)
	local _isDestroying = false
	function ArkxiUI.Destroy()
		if _isDestroying then return end
		_isDestroying = true
		local win = ArkxiUI.Window
		if win then
			win.Destroyed = true
			if type(win.OnDestroyCallback) == "function" then
				local cb = win.OnDestroyCallback
				win.OnDestroyCallback = nil
				pcall(cb)
			end
			if win.OpenButtonMain and type(win.OpenButtonMain.Destroy) == "function" then
				pcall(function() win.OpenButtonMain:Destroy() end)
			end
		end
		if _activeLoader then pcall(function() _activeLoader:Destroy() end) _activeLoader = nil end
		if ArkxiUI.Motion and type(ArkxiUI.Motion.DestroyAll) == "function" then
			pcall(ArkxiUI.Motion.DestroyAll)
		end
		if ArkxiUI.AcrylicEngine then pcall(function() ArkxiUI.AcrylicEngine:Destroy() end) ArkxiUI.AcrylicEngine = nil end
		if _rimThemeSub then pcall(function() _rimThemeSub:Disconnect() end) _rimThemeSub = nil end
		_materialTargets = {}
		_disconnectAllArkxi()
		_destroyGlobalDofIfEmpty()
		for _, gName in ipairs({ "ScreenGui", "DropdownGui", "NotificationGui", "OverlayGui", "TooltipGui" }) do
			local g = ArkxiUI[gName]
			if g then pcall(function() g:Destroy() end) end
		end
		if _Creator and type(_Creator.DisconnectAll) == "function" then
			pcall(_Creator.DisconnectAll)
		end
		ArkxiUI.Window = nil
		if _ArkxiGenv and _ArkxiGenv.ArkxiUI == ArkxiUI then
			_ArkxiGenv.ArkxiUI = nil
		end
	end

	ArkxiUI.Unload = ArkxiUI.Destroy
	_ArkxiGenv.ArkxiUI = ArkxiUI
end
end

-- Entry: src/Init.lua
local ArkxiUI = {
	Window = nil,
	Theme = nil,
	Creator = __arkxi_mods.load("src/modules/Creator.lua"),
	LocalizationModule = __arkxi_mods.load("src/modules/Localization.lua"),
	NotificationModule = __arkxi_mods.load("src/components/Notification.lua"),
	Themes = nil,
	_builtinThemes = nil,
	_defaultThemeName = "Arkxi-Theme",
	ThemeFolder = "ArkxiUI/themes/",
	Transparent = false,

	TransparencyValue = 0.15,

	UIScale = 1,
	Roundness = 1.0,

	ConfigManager = nil,
	Version = "2.1.0-Arkxi",

	Services = __arkxi_mods.load("src/utils/services/Init.lua"),

	OnThemeChangeFunction = nil,

	cloneref = nil,
	UIScaleObj = nil,

	CreateWindow = nil,

	CurrentInput = nil,
	_inputLock = nil,
	DragStyles = { "Outline", "Brackets", "Ghost", "Frame", "Off" },
}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

ArkxiUI.cloneref = cloneref

local HttpService = cloneref(game:GetService("HttpService"))
local Players = cloneref(game:GetService("Players"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))

function ArkxiUI.GenerateGUID()
	return HttpService:GenerateGUID(false)
end

local CurInput = ArkxiUI.GenerateGUID()

function ArkxiUI:ClaimInput(token, inputObj, onForceRelease)
	local lock = self._inputLock
	if lock and lock.token ~= token then
		local state = nil
		if lock.input ~= nil then
			local ok, s = pcall(function()
				return lock.input.UserInputState
			end)
			if ok then
				state = s
			end
		end
		local isDead = (lock.input == nil)
			or (state == Enum.UserInputState.End)
			or (state == Enum.UserInputState.Cancel)
		if not isDead then
			return false
		end
		if type(lock.release) == "function" then
			pcall(lock.release)
		end
	end
	self._inputLock = {
		token = token,
		input = inputObj,
		release = onForceRelease,
		startedAt = os.clock(),
	}
	self.CurrentInput = token
	return true
end

function ArkxiUI:ReleaseInput(token)
	if self._inputLock and self._inputLock.token == token then
		self._inputLock = nil
	end
	if self.CurrentInput == token then
		self.CurrentInput = nil
	end
end

ArkxiUI.Creator.AddSignal(UserInputService.InputBegan, function(Input, GameProcessed)
	--[[if GameProcessed then
		return
	end]]

	task.defer(function()
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			local state = Input.UserInputState
			if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then
				ArkxiUI:ClaimInput(CurInput, Input)
			end
		end
	end)
end)
ArkxiUI.Creator.AddSignal(UserInputService.InputEnded, function(Input, GameProcessed)
	if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
		ArkxiUI:ReleaseInput(CurInput)
	end
end)
if UserInputService.WindowFocusReleased then
	ArkxiUI.Creator.AddSignal(UserInputService.WindowFocusReleased, function()
		local lock = ArkxiUI._inputLock
		ArkxiUI._inputLock = nil
		ArkxiUI.CurrentInput = nil
		if lock and type(lock.release) == "function" then
			pcall(lock.release)
		end
	end)
end

local LocalPlayer = Players.LocalPlayer or nil

local Package = HttpService:JSONDecode(__arkxi_mods.load("build/package.lua"))
if Package then
	ArkxiUI.Version = Package.version
end

local KeySystem = __arkxi_mods.load("src/components/KeySystem.lua")

local Creator = ArkxiUI.Creator
local DynamicShapeModule = __arkxi_mods.load("src/modules/DynamicShape.lua")

local New = Creator.New

--local Tween = Creator.Tween
--local ServicesModule = ArkxiUI.Services

local Acrylic = __arkxi_mods.load("src/utils/Acrylic/Init.lua")

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local GUIParent = gethui and gethui() or (CoreGui or LocalPlayer:WaitForChild("PlayerGui"))

local UIScaleObj = New("UIScale", {
	Scale = ArkxiUI.UIScale,
})

ArkxiUI.UIScaleObj = UIScaleObj

ArkxiUI.ScreenGui = New("ScreenGui", {
	Name = "ArkxiUI",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 10,
}, {

	New("Folder", {
		Name = "Window",
	}),
	New("Folder", {
		Name = "KeySystem",
	}),
	New("Folder", {
		Name = "Popups",
	}),
	New("Folder", {
		Name = "ToolTips",
	}),
})

ArkxiUI.DropdownGui = New("ScreenGui", {
	Name = "ArkxiUI/Dropdowns",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 20,
})
ArkxiUI.DropdownScaleObj = New("UIScale", {
	Parent = ArkxiUI.DropdownGui,
	Scale = ArkxiUI.UIScale,
})
ArkxiUI.NotificationGui = New("ScreenGui", {
	Name = "ArkxiUI/Notifications",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 30,
})
ArkxiUI.OverlayGui = New("ScreenGui", {
	Name = "ArkxiUI/Overlays",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 40,
}, {
	New("Folder", {
		Name = "Popups",
	}),
})
ArkxiUI.TooltipGui = New("ScreenGui", {
	Name = "ArkxiUI/Tooltips",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 50,
})
ProtectGui(ArkxiUI.ScreenGui)
ProtectGui(ArkxiUI.DropdownGui)
ProtectGui(ArkxiUI.NotificationGui)
ProtectGui(ArkxiUI.OverlayGui)
ProtectGui(ArkxiUI.TooltipGui)

local Motion = __arkxi_mods.load("src/modules/Motion.lua")
Creator.Init(ArkxiUI)
Motion.Init(ArkxiUI)
ArkxiUI.Motion = Motion

function ArkxiUI:SetParent(parent)
	if ArkxiUI.ScreenGui then
		ArkxiUI.ScreenGui.Parent = parent
	end
	if ArkxiUI.DropdownGui then
		ArkxiUI.DropdownGui.Parent = parent
	end
	if ArkxiUI.NotificationGui then
		ArkxiUI.NotificationGui.Parent = parent
	end
	if ArkxiUI.OverlayGui then
		ArkxiUI.OverlayGui.Parent = parent
	end
	if ArkxiUI.TooltipGui then
		ArkxiUI.TooltipGui.Parent = parent
	end
end
ArkxiUI.TransparencyValue = math.clamp(tonumber(ArkxiUI.TransparencyValue) or 0.15, 0, 1)

local Holder = ArkxiUI.NotificationModule.Init(ArkxiUI.NotificationGui)

function ArkxiUI:Notify(Config)
	Config.Holder = Holder.Frame
	Config.Window = ArkxiUI.Window
	--Config.ArkxiUI = ArkxiUI
	return ArkxiUI.NotificationModule.New(Config)
end

function ArkxiUI:SetNotificationLower(Val)
	Holder.SetLower(Val)
end

function ArkxiUI:SetFont(FontId)
	Creator.UpdateFont(FontId)
end

function ArkxiUI:SetRoundness(multiplier)
	local value = DynamicShapeModule:SetRoundness(multiplier)
	ArkxiUI.Roundness = value
	if ArkxiUI.Window and ArkxiUI.Window._syncWindowRoundness then
		ArkxiUI.Window:_syncWindowRoundness(value)
	end
	return value
end

ArkxiUI.SetCornerRadius = ArkxiUI.SetRoundness

function ArkxiUI:GetRoundness()
	return DynamicShapeModule:GetRoundness()
end

ArkxiUI.GetCornerRadius = ArkxiUI.GetRoundness

local function getValueType(value)
	if type(typeof) == "function" then
		return typeof(value)
	end
	return type(value)
end

local function sanitizeStoreName(name)
	if type(name) ~= "string" then
		return nil, "Invalid name"
	end
	local trimmed = name:match("^%s*(.-)%s*$")
	if not trimmed or trimmed == "" or #trimmed > 64 then
		return nil, "Invalid name"
	end
	if trimmed == "." or trimmed:find("/", 1, true) or trimmed:find("\\", 1, true) or trimmed:find("..", 1, true) or trimmed:find("[%c]") then
		return nil, "Invalid name"
	end
	return trimmed
end

local function isHexColorString(value)
	return type(value) == "string" and (value:match("^#%x%x%x%x%x%x$") ~= nil or value:match("^#%x%x%x$") ~= nil)
end

local function color3ToHex(color)
	local ok, hex = pcall(function()
		return color:ToHex()
	end)
	if ok and type(hex) == "string" and hex:match("^%x%x%x%x%x%x$") then
		return "#" .. hex:upper()
	end
	local r = math.min(255, math.max(0, math.floor((color.R or 0) * 255 + 0.5)))
	local g = math.min(255, math.max(0, math.floor((color.G or 0) * 255 + 0.5)))
	local b = math.min(255, math.max(0, math.floor((color.B or 0) * 255 + 0.5)))
	return string.format("#%02X%02X%02X", r, g, b)
end

local function parseOverrideValue(value)
	if isHexColorString(value) then
		local ok, color = pcall(Color3.fromHex, value)
		if ok and color ~= nil then
			return color
		end
	end
	return value
end

local function cloneThemeTable(source)
	local copy = {}
	if type(source) ~= "table" then
		return copy
	end
	for key, value in pairs(source) do
		if type(value) == "table" then
			local nested = {}
			for nk, nv in pairs(value) do
				nested[nk] = nv
			end
			copy[key] = nested
		else
			copy[key] = value
		end
	end
	return copy
end

local function serializeThemeTable(themeTable)
	local data = {}
	local skipped = 0
	for key, value in pairs(themeTable) do
		if type(key) == "string" then
			local vt = getValueType(value)
			if vt == "Color3" then
				data[key] = color3ToHex(value)
			elseif vt == "number" then
				if value == value and value ~= math.huge and value ~= -math.huge then
					data[key] = value
				else
					skipped = skipped + 1
				end
			elseif vt == "string" or vt == "boolean" then
				data[key] = value
			else
				skipped = skipped + 1
			end
		end
	end
	if skipped > 0 and type(warn) == "function" then
		warn("[ArkxiUI] SaveTheme skipped " .. tostring(skipped) .. " non-serializable field(s)")
	end
	return data
end

local function deserializeThemeTable(rawTable, themeName)
	local theme = {}
	for key, value in pairs(rawTable) do
		if type(key) == "string" then
			local vt = getValueType(value)
			if vt == "string" then
				theme[key] = parseOverrideValue(value)
			elseif vt == "number" or vt == "boolean" or vt == "Color3" then
				theme[key] = value
			end
		end
	end
	theme.Name = themeName or theme.Name
	return theme
end

local function ensureFolderPath(folderPath)
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return
	end
	local current = ""
	for segment in tostring(folderPath):gmatch("[^/\\]+") do
		current = (current == "") and segment or (current .. "/" .. segment)
		local okEx, exists = pcall(isfolder, current)
		if okEx and not exists then
			pcall(makefolder, current)
		end
	end
end

local function getThemeFilePath(name)
	return ArkxiUI.ThemeFolder .. name .. ".json"
end

local function getDefaultThemeFilePath()
	return ArkxiUI.ThemeFolder .. "_default.txt"
end

function ArkxiUI:SetThemePath(path)
	if type(path) ~= "string" then
		return false, "Invalid theme path"
	end
	local trimmed = path:match("^%s*(.-)%s*$")
	if not trimmed or trimmed == "" or trimmed:find("..", 1, true) or trimmed:find("[%c]") then
		return false, "Invalid theme path"
	end
	if not trimmed:match("/$") then
		trimmed = trimmed .. "/"
	end
	ArkxiUI.ThemeFolder = trimmed
	pcall(ensureFolderPath, ArkxiUI.ThemeFolder)
	return true
end

function ArkxiUI:OnThemeChange(func)
	ArkxiUI.OnThemeChangeFunction = func
end

function ArkxiUI:AddTheme(LTheme)
	ArkxiUI.Themes[LTheme.Name] = LTheme
	return LTheme
end

function ArkxiUI:SetTheme(Value)
	if ArkxiUI.Themes[Value] then
		ArkxiUI.Theme = ArkxiUI.Themes[Value]
		Creator.SetTheme(ArkxiUI.Themes[Value])

		if ArkxiUI.OnThemeChangeFunction then
			ArkxiUI.OnThemeChangeFunction(Value)
		end

		return ArkxiUI.Themes[Value]
	end
	return nil
end

function ArkxiUI:GetThemes()
	return ArkxiUI.Themes
end

function ArkxiUI:ListThemes()
	local names = {}
	if type(ArkxiUI.Themes) == "table" then
		for name in pairs(ArkxiUI.Themes) do
			if type(name) == "string" then
				table.insert(names, name)
			end
		end
	end
	table.sort(names)
	return names
end

function ArkxiUI:GetTheme(name)
	if type(ArkxiUI.Themes) ~= "table" then
		return nil
	end
	local key = name or (ArkxiUI.Theme and ArkxiUI.Theme.Name)
	if not key then
		return nil
	end
	return ArkxiUI.Themes[key]
end

function ArkxiUI:CreateTheme(name, overrides, baseName)
	local cleanName, err = sanitizeStoreName(name)
	if not cleanName then
		return nil, err
	end
	local resolvedBase = baseName or "Arkxi-Theme"
	local baseTheme = type(ArkxiUI.Themes) == "table" and ArkxiUI.Themes[resolvedBase] or nil
	if type(baseTheme) ~= "table" then
		return nil, "Base theme not found"
	end
	local theme = cloneThemeTable(baseTheme)
	if type(overrides) == "table" then
		for key, value in pairs(overrides) do
			if key ~= "Name" then
				theme[key] = parseOverrideValue(value)
			end
		end
	end
	theme.Name = cleanName
	return ArkxiUI:AddTheme(theme)
end

function ArkxiUI:SaveTheme(name, themeTable)
	local cleanName, err = sanitizeStoreName(name)
	if not cleanName then
		return false, err
	end
	local target = themeTable or (type(ArkxiUI.Themes) == "table" and ArkxiUI.Themes[cleanName] or nil)
	if type(target) ~= "table" then
		return false, "Theme not found"
	end
	local serialized = serializeThemeTable(target)
	serialized.Name = cleanName
	local ok, jsonData = pcall(function()
		return HttpService:JSONEncode(serialized)
	end)
	if not ok or type(jsonData) ~= "string" then
		return false, "Failed to encode theme: " .. tostring(jsonData)
	end
	if type(writefile) == "function" then
		pcall(ensureFolderPath, ArkxiUI.ThemeFolder)
		local wok, werr = pcall(writefile, getThemeFilePath(cleanName), jsonData)
		if not wok then
			return false, "Failed to write theme: " .. tostring(werr)
		end
	end
	return true, jsonData
end

function ArkxiUI:LoadTheme(name, apply)
	local cleanName, err = sanitizeStoreName(name)
	if not cleanName then
		return nil, err
	end
	local path = getThemeFilePath(cleanName)
	if type(isfile) == "function" and type(readfile) == "function" then
		local okEx, exists = pcall(isfile, path)
		if okEx and exists then
			local rok, raw = pcall(readfile, path)
			if not rok or type(raw) ~= "string" then
				return nil, "Failed to read theme: " .. tostring(raw)
			end
			local dok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if not dok or type(decoded) ~= "table" then
				return nil, "Failed to parse theme: " .. tostring(decoded)
			end
			local theme = deserializeThemeTable(decoded, cleanName)
			ArkxiUI:AddTheme(theme)
			if apply ~= false then
				ArkxiUI:SetTheme(cleanName)
			end
			return theme
		end
	end
	local existing = type(ArkxiUI.Themes) == "table" and ArkxiUI.Themes[cleanName] or nil
	if existing then
		if apply ~= false then
			ArkxiUI:SetTheme(cleanName)
		end
		return existing
	end
	return nil, "Theme not found"
end

function ArkxiUI:GetDefaultTheme()
	if type(ArkxiUI.Themes) == "table" and ArkxiUI._defaultThemeName and ArkxiUI.Themes[ArkxiUI._defaultThemeName] then
		return ArkxiUI._defaultThemeName
	end
	return "Arkxi-Theme"
end

function ArkxiUI:SetDefaultTheme(name)
	local cleanName, err = sanitizeStoreName(name)
	if not cleanName then
		return false, err
	end
	if type(ArkxiUI.Themes) ~= "table" or not ArkxiUI.Themes[cleanName] then
		return false, "Theme not found"
	end
	ArkxiUI._defaultThemeName = cleanName
	if type(writefile) == "function" then
		pcall(ensureFolderPath, ArkxiUI.ThemeFolder)
		local wok, werr = pcall(writefile, getDefaultThemeFilePath(), cleanName)
		if not wok then
			return false, "Failed to persist default theme: " .. tostring(werr)
		end
	end
	return true
end

function ArkxiUI:DeleteTheme(name)
	local cleanName, err = sanitizeStoreName(name)
	if not cleanName then
		return false, err
	end
	if ArkxiUI._builtinThemes and ArkxiUI._builtinThemes[cleanName] then
		return false, "Cannot delete built-in theme"
	end
	local inMem = type(ArkxiUI.Themes) == "table" and ArkxiUI.Themes[cleanName] ~= nil
	local path = getThemeFilePath(cleanName)
	local onDisk = false
	if type(isfile) == "function" then
		local okEx, exists = pcall(isfile, path)
		onDisk = okEx and exists == true
	end
	if not inMem and not onDisk then
		return false, "Theme not found"
	end
	if onDisk and type(delfile) == "function" then
		local dok, derr = pcall(delfile, path)
		if not dok then
			return false, "Failed to delete theme: " .. tostring(derr)
		end
	end
	if type(ArkxiUI.Themes) == "table" then
		ArkxiUI.Themes[cleanName] = nil
	end
	if ArkxiUI._defaultThemeName == cleanName then
		ArkxiUI._defaultThemeName = "Arkxi-Theme"
		if type(writefile) == "function" then
			pcall(ensureFolderPath, ArkxiUI.ThemeFolder)
			pcall(writefile, getDefaultThemeFilePath(), "Arkxi-Theme")
		end
	end
	if ArkxiUI.Theme and ArkxiUI.Theme.Name == cleanName then
		ArkxiUI:SetTheme(ArkxiUI:GetDefaultTheme())
	end
	return true
end
function ArkxiUI:GetCurrentTheme()
	return ArkxiUI.Theme and ArkxiUI.Theme.Name or nil
end
function ArkxiUI:GetTransparency()
	return ArkxiUI.Transparent or false
end
function ArkxiUI:GetWindowSize()
	return ArkxiUI.Window and ArkxiUI.Window.UIElements and ArkxiUI.Window.UIElements.Main and ArkxiUI.Window.UIElements.Main.Size or nil
end
function ArkxiUI:Localization(LocalizationConfig)
	return ArkxiUI.LocalizationModule:New(LocalizationConfig, Creator)
end

function ArkxiUI:SetLanguage(Value)
	if Creator.Localization then
		return Creator.SetLanguage(Value)
	end
	return false
end

function ArkxiUI:ToggleAcrylic(Value)
	if ArkxiUI.Window and ArkxiUI.Window.AcrylicPaint and ArkxiUI.Window.AcrylicPaint.Model then
		ArkxiUI.Window.Acrylic = Value
		ArkxiUI.Window.AcrylicPaint.Model.Transparency = Value and 0.98 or 1
		if Value then
			Acrylic.Enable()
		else
			Acrylic.Disable()
		end
	end
end

function ArkxiUI:Gradient(stops, props)
	local colorSequence = {}
	local transparencySequence = {}

	for posStr, stop in next, stops do
		local position = tonumber(posStr)
		if position then
			position = math.clamp(position / 100, 0, 1)

			local color = stop.Color
			if typeof(color) == "string" and string.sub(color, 1, 1) == "#" then
				color = Color3.fromHex(color)
			end

			local transparency = stop.Transparency or 0

			table.insert(colorSequence, ColorSequenceKeypoint.new(position, color))
			table.insert(transparencySequence, NumberSequenceKeypoint.new(position, transparency))
		end
	end

	table.sort(colorSequence, function(a, b)
		return a.Time < b.Time
	end)
	table.sort(transparencySequence, function(a, b)
		return a.Time < b.Time
	end)

	if #colorSequence < 2 then
		table.insert(colorSequence, ColorSequenceKeypoint.new(1, colorSequence[1].Value))
		table.insert(transparencySequence, NumberSequenceKeypoint.new(1, transparencySequence[1].Value))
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

function ArkxiUI:Popup(PopupConfig)
	PopupConfig.ArkxiUI = ArkxiUI
	local popupParent = (ArkxiUI.OverlayGui and ArkxiUI.OverlayGui:FindFirstChild("Popups")) or ArkxiUI.ScreenGui.Popups
	return __arkxi_mods.load("src/components/popup/Init.lua").new(PopupConfig, popupParent)
end

ArkxiUI.Themes = __arkxi_mods.load("src/themes/Init.lua")(ArkxiUI, Creator)

ArkxiUI._builtinThemes = {}
if type(ArkxiUI.Themes) == "table" then
	for themeName in pairs(ArkxiUI.Themes) do
		ArkxiUI._builtinThemes[themeName] = true
	end
end

if type(isfile) == "function" and type(readfile) == "function" then
	local defaultPath = getDefaultThemeFilePath()
	local okEx, exists = pcall(isfile, defaultPath)
	if okEx and exists then
		local okRead, rawDefault = pcall(readfile, defaultPath)
		if okRead and type(rawDefault) == "string" then
			local cleanDefault = sanitizeStoreName(rawDefault)
			if cleanDefault then
				if not ArkxiUI.Themes[cleanDefault] then
					pcall(function()
						ArkxiUI:LoadTheme(cleanDefault, false)
					end)
				end
				if ArkxiUI.Themes[cleanDefault] then
					ArkxiUI._defaultThemeName = cleanDefault
				end
			end
		end
	end
end

Creator.Themes = ArkxiUI.Themes

ArkxiUI:SetTheme(ArkxiUI:GetDefaultTheme())
ArkxiUI:SetLanguage(Creator.Language)

function ArkxiUI:CreateWindow(Config)
	local CreateWindow = __arkxi_mods.load("src/components/window/Init.lua")

	if not RunService:IsStudio() and type(writefile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
			if Config.Folder then
				if not isfolder(Config.Folder) then makefolder(Config.Folder) end
			elseif Config.Title then
				if not isfolder(Config.Title) then makefolder(Config.Title) end
			end
		end)
	end

	Config.ArkxiUI = ArkxiUI
	Config.Window = ArkxiUI.Window
	Config.Parent = ArkxiUI.ScreenGui.Window

	if ArkxiUI.Window then
		warn("You cannot create more than one window")
		return
	end

	local CanLoadWindow = true

	local defaultTheme = ArkxiUI:GetDefaultTheme()
	local Theme = ArkxiUI.Themes[Config.Theme or defaultTheme] or ArkxiUI.Themes["Arkxi-Theme"]

	if Theme then
		ArkxiUI.Theme = Theme
		Creator.SetTheme(Theme)
	end

	local hwid = gethwid or function()
		return Players.LocalPlayer.UserId
	end

	local Filename = hwid()

	if Config.KeySystem then
		CanLoadWindow = false

		local function loadKeysystem()
			KeySystem.new(Config, Filename, function(c)
				CanLoadWindow = c
			end)
		end

		local keyPath = (Config.Folder or "Temp") .. "/" .. Filename .. ".key"

		if Config.KeySystem.KeyValidator then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isValid = Config.KeySystem.KeyValidator(savedKey)

				if isValid then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		elseif not Config.KeySystem.API then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isKey = (type(Config.KeySystem.Key) == "table") and table.find(Config.KeySystem.Key, savedKey)
					or tostring(Config.KeySystem.Key) == tostring(savedKey)

				if isKey then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		else
			if isfile(keyPath) then
				local fileKey = readfile(keyPath)
				local isSuccess = false

				for _, i in next, Config.KeySystem.API do
					local serviceData = ArkxiUI.Services[i.Type]
					if serviceData then
						local args = {}
						for _, argName in next, serviceData.Args do
							table.insert(args, i[argName])
						end

						local service = serviceData.New(table.unpack(args))
						local success = service.Verify(fileKey)
						if success then
							isSuccess = true
							break
						end
					end
				end

				CanLoadWindow = isSuccess
				if not isSuccess then
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		end

		repeat
			task.wait()
		until CanLoadWindow
	end

	local Window = CreateWindow(Config)

	ArkxiUI.Transparent = Config.Transparent
	ArkxiUI.Window = Window

	if Config.Acrylic then
		Acrylic.init()
	end

	-- function Window:ToggleTransparency(Value)
	--     ArkxiUI.Transparent = Value
	--     ArkxiUI.Window.Transparent = Value

	--     Window.UIElements.Main.Background.BackgroundTransparency = Value and ArkxiUI.TransparencyValue or 0
	--     Window.UIElements.Main.Background.ImageLabel.ImageTransparency = Value and ArkxiUI.TransparencyValue or 0
	--     Window.UIElements.Main.Gradient.UIGradient.Transparency = NumberSequence.new{
	--         NumberSequenceKeypoint.new(0, 1),
	--         NumberSequenceKeypoint.new(1, Value and 0.85 or 0.7),
	--     }
	-- end

	return Window
end

__arkxi_mods.load("src/modules/ArkxiExtras.lua")(ArkxiUI)

return ArkxiUI
