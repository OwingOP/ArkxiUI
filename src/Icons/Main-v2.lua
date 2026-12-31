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
