-- ArkxiUI Native Extensions Module
-- Monochrome AMOLED Glass | 5 Material Profiles | Apple G² Squircles | Brand Assets
-- Honest 3D Scene Focus Blur (opt-in DepthOfField) | Guarded UIBlur Probe | Cards & Loader

local DynamicShapeModule = require("./DynamicShape")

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
