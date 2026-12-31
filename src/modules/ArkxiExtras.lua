-- ArkxiUI Native Extensions Module
-- Apple G² Squircles | Hardened ArkxiAcrylic | Brand Assets | Solar Helpers
-- LoadingScreen | ChangelogCard | CommunityCard | Optional Custom TTF Loader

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
	local _Workspace = workspace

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

	-- 1. Metadata, Radii, Shapes & Live Koi-A Crest Brand Kit
	ArkxiUI.EngineVersion = "1.0.0"
	ArkxiUI.Version       = "1.0.0-Arkxi"
	ArkxiUI.AssetsVersion = "v6"
	ArkxiUI.IconStyle     = "linear"
	ArkxiUI.SolarIconsUrl = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/icons/Icons.lua"
	ArkxiUI.DiscordInvite = "https://discord.gg/sMCHwCjEnp"

	ArkxiUI.Radii = {
		Window  = 24,
		Panel   = 16,
		Card    = 12,
		Control = 9,
		Pill    = 999,
	}

	ArkxiUI.Shapes = {
		Circle           = { Image = "rbxassetid://111665032676235", Rect = Rect.new(512, 512, 512, 512), Radius = 512 },
		CircleOutline    = { Image = "rbxassetid://108556680453287", Rect = Rect.new(512, 512, 512, 512), Radius = 512 },
		CircleGlass      = { Image = "rbxassetid://95600044758841",  Rect = Rect.new(512, 512, 512, 512), Radius = 512 },
		Squircle         = { Image = "rbxassetid://89641024074289",  Rect = Rect.new(460, 460, 460, 460), Radius = 310 },
		SquircleOutline  = { Image = "rbxassetid://74029063732681",  Rect = Rect.new(512, 512, 512, 512), Radius = 310 },
		SquircleGlass    = { Image = "rbxassetid://131126436897551", Rect = Rect.new(512, 512, 512, 512), Radius = 310 },
		SquircleH        = { Image = "rbxassetid://125083578015333", Rect = Rect.new(512, 325, 512, 325), Radius = 325 },
		SquircleHOutline = { Image = "rbxassetid://107043713170567", Rect = Rect.new(512, 325, 512, 325), Radius = 325 },
		SquircleHGlass   = { Image = "rbxassetid://84819521201001",  Rect = Rect.new(512, 325, 512, 325), Radius = 325 },
		SquircleV        = { Image = "rbxassetid://124965260437653", Rect = Rect.new(325, 512, 325, 512), Radius = 325 },
		SquircleVOutline = { Image = "rbxassetid://88808835404198",  Rect = Rect.new(325, 512, 325, 512), Radius = 325 },
		SquircleVGlass   = { Image = "rbxassetid://124982801466667", Rect = Rect.new(325, 512, 325, 512), Radius = 325 },
		["Squircle-TL-TR"] = { Image = "rbxassetid://75712142040725", Rect = Rect.new(512, 512, 512, 512), Radius = 310, AutoChange = false },
		["Squircle-BL-BR"] = { Image = "rbxassetid://83676684425544", Rect = Rect.new(512, 0, 512, 0),     Radius = 310, AutoChange = false },
	}

	local _BrandBase = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/brand/"
	ArkxiUI.Assets = {
		Wordmark     = _BrandBase .. "arkxi_wordmark_white.png",
		WordmarkDark = _BrandBase .. "arkxi_wordmark_dark.png",
		Icon         = _BrandBase .. "arkxi_crest_white_1024.png",
		IconSolid    = _BrandBase .. "arkxi_crest_white_1024.png",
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

	-- 2. Image Magic-Byte Validator & Versioned Asset Cache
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

	local _assetCache = {}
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
		local fileName = (url:match("([^/%?]+)%??") or "asset.png"):gsub("[^%w%._%-]", "_")
		local path = folder .. "/" .. fileName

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

	-- 4. Apple G² 9-Slice Squircle Helper
	function ArkxiUI.Squircle(parent, radius, kind, props, children)
		radius = tonumber(radius) or ArkxiUI.Radii.Card
		kind = kind or "Squircle"
		local shape = ArkxiUI.Shapes[kind] or ArkxiUI.Shapes.Squircle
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
			local function syncShape()
				if not inst.Parent then return end
				local w, h = inst.AbsoluteSize.X, inst.AbsoluteSize.Y
				if w <= 0 or h <= 0 then return end
				local mn = math.min(w, h)
				local rUse = math.min(radius, mn / 2)
				local pick = "Squircle" .. suffix
				if (rUse / mn) >= (310 / 1024) then
					if w > h * 1.12 then
						pick = "SquircleH" .. suffix
					elseif h > w * 1.12 then
						pick = "SquircleV" .. suffix
					end
				end
				local sp = ArkxiUI.Shapes[pick] or shape
				inst.Image = sp.Image
				inst.SliceCenter = sp.Rect
				inst.SliceScale = math.max(rUse / sp.Radius, 0.0001)
			end
			pcall(function()
				_trackConn(inst:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncShape))
			end)
		end
		if parent then inst.Parent = parent end
		return inst
	end

	-- 5. Solar Icons Wrappers (backed directly by Arkxi Icon Engine in Creator.Icons)
	local _icons = ArkxiUI.Creator and ArkxiUI.Creator.Icons or nil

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

	-- 6. Hardened ArkxiAcrylic Blur Engine
	local function _isGraphicsBlurAllowed()
		local ok, val = pcall(function()
			local us = UserSettings and UserSettings()
			if not us then return 5 end
			local gs = us:GetService("UserGameSettings")
			if not gs then return 5 end
			local ql = gs.SavedQualityLevel
			return ((type(ql) == "userdata" or type(ql) == "table") and ql.Value) or tonumber(ql) or 0
		end)
		if not ok then return true end
		if val >= 1 and val <= 3 then return false end
		return true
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
		shouldEnable = shouldEnable and _isGraphicsBlurAllowed()

		if shouldEnable and _Lighting then
			if not _dofEffect then
				local okNew, eff = pcall(function()
					local d = Instance.new("DepthOfFieldEffect")
					d.Name = "ArkxiAcrylic_DOF"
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

	local function _createAcrylicController(targetFrame, opts)
		opts = type(opts) == "table" and opts or {}
		local ctrl = {
			_enabled    = (opts.Enabled ~= false),
			_blurSize   = math.clamp(tonumber(opts.BlurSize) or 0.78, 0, 1),
			_glassAlpha = math.clamp(tonumber(opts.GlassAlpha) or 0.16, 0, 0.65),
			_visible    = true,
			_active     = false,
			_destroyed  = false,
			_conns      = {},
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

		pcall(function()
			local cam = _Workspace and _Workspace.CurrentCamera
			local folder = Instance.new("Folder")
			folder.Name = "ArkxiAcrylic_" .. (opts.Name or "Panel")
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

		local lastCF, lastVpX, lastVpY, lastFov = nil, -1, -1, -1
		local lastPX, lastPY, lastSX, lastSY = -1, -1, -1, -1

		local function isVis()
			if ctrl._destroyed or not ctrl._enabled or not ctrl._visible then return false end
			if not targetFrame or not targetFrame.Parent or targetFrame.Visible == false then return false end
			local sz = targetFrame.AbsoluteSize
			return sz and sz.X >= 4 and sz.Y >= 4
		end
		local function applyAlpha()
			if type(opts.OnAlpha) == "function" then
				pcall(opts.OnAlpha, ctrl._glassAlpha, ctrl._enabled and _isGraphicsBlurAllowed())
			end
		end
		local function syncState()
			local active = isVis()
			ctrl._active = active
			if ctrl._part then
				pcall(function()
					local allow = active and _isGraphicsBlurAllowed() and ctrl._blurSize > 0
					ctrl._part.Transparency = allow and 0.992 or 1
				end)
			end
			_syncGlobalDof()
			applyAlpha()
		end
		local function updateGeom(force)
			if not ctrl._part or not ctrl._mesh or not targetFrame then return end
			local active = isVis()
			if active ~= ctrl._active then syncState() force = true end
			if not active or not _isGraphicsBlurAllowed() or ctrl._blurSize <= 0 then return end
			local cam = _Workspace and _Workspace.CurrentCamera
			if not cam then return end
			local cf, vp, fov = cam.CFrame, cam.ViewportSize, cam.FieldOfView
			local pos, sz = targetFrame.AbsolutePosition, targetFrame.AbsoluteSize
			if not force and cf == lastCF and vp.X == lastVpX and vp.Y == lastVpY and fov == lastFov
				and pos.X == lastPX and pos.Y == lastPY and sz.X == lastSX and sz.Y == lastSY then
				return
			end
			lastCF, lastVpX, lastVpY, lastFov = cf, vp.X, vp.Y, fov
			lastPX, lastPY, lastSX, lastSY = pos.X, pos.Y, sz.X, sz.Y

			local inset = math.max(10, math.clamp(vp.Y / 2560 * 48 + 8, 8, 56) * 0.35)
			local dist = 0.25
			local okR, tl, tr, br = pcall(function()
				local r1 = cam:ViewportPointToRay(pos.X + inset, pos.Y + inset)
				local r2 = cam:ViewportPointToRay(pos.X + sz.X - inset, pos.Y + inset)
				local r3 = cam:ViewportPointToRay(pos.X + sz.X - inset, pos.Y + sz.Y - inset)
				return r1.Origin + r1.Direction * dist, r2.Origin + r2.Direction * dist, r3.Origin + r3.Direction * dist
			end)
			if okR and tl and tr and br then
				pcall(function()
					ctrl._part.CFrame = CFrame.fromMatrix((tl + br) / 2, cf.XVector, cf.YVector, cf.ZVector)
					ctrl._mesh.Scale = Vector3.new((tr - tl).Magnitude, (tr - br).Magnitude, 0)
				end)
			end
		end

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
					if ctrl._active then updateGeom(true) end
				end))
			end)
		end
		if _RunSvc and _RunSvc.RenderStepped then
			pcall(function()
				bindConn(_RunSvc.RenderStepped:Connect(function() updateGeom(false) end))
			end)
		end

		function ctrl:SetEnabled(val)
			if ctrl._destroyed then return end
			ctrl._enabled = (val == true)
			syncState()
			if ctrl._active then updateGeom(true) end
		end
		function ctrl:SetVisible(val)
			if ctrl._destroyed then return end
			ctrl._visible = (val == true)
			syncState()
			if ctrl._active then updateGeom(true) end
		end
		function ctrl:SetBlurSize(val)
			if ctrl._destroyed then return end
			ctrl._blurSize = math.clamp(tonumber(val) or 0.78, 0, 1)
			syncState()
		end
		function ctrl:SetGlassAlpha(val)
			if ctrl._destroyed then return end
			ctrl._glassAlpha = math.clamp(tonumber(val) or 0.16, 0, 0.65)
			applyAlpha()
		end
		function ctrl:Destroy()
			if ctrl._destroyed then return end
			ctrl._destroyed = true
			ctrl._active = false
			for i = #ctrl._conns, 1, -1 do
				local c = ctrl._conns[i]
				ctrl._conns[i] = nil
				_disconnectConn(c)
			end
			if ctrl._folder then
				pcall(function() ctrl._folder:Destroy() end)
				ctrl._folder, ctrl._part, ctrl._mesh = nil, nil, nil
			end
			if _dofUsers[ctrl] then
				_dofUsers[ctrl] = nil
				_dofUserCount = math.max(0, _dofUserCount - 1)
			end
			_destroyGlobalDofIfEmpty()
		end

		syncState()
		updateGeom(true)
		return ctrl
	end

	ArkxiUI.CreateStandaloneAcrylic = _createAcrylicController
	ArkxiUI.AcrylicEngine = nil

	function ArkxiUI.IsAcrylicSupported()
		if not _Lighting or not _Workspace then return false end
		local ok = pcall(function()
			local d = Instance.new("DepthOfFieldEffect")
			d:Destroy()
		end)
		return ok and _isGraphicsBlurAllowed()
	end

	function ArkxiUI.ToggleAcrylic(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		if ArkxiUI.AcrylicEngine then
			ArkxiUI.AcrylicEngine:SetEnabled(val == true)
			if ArkxiUI.Window then ArkxiUI.Window.Acrylic = (val == true) end
		end
	end
	function ArkxiUI.SetAcrylic(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		ArkxiUI:ToggleAcrylic(val == true)
	end
	function ArkxiUI.SetBlurSize(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetBlurSize(val) end
	end
	function ArkxiUI.SetGlassAlpha(selfOrVal, maybeVal)
		local val = (selfOrVal == ArkxiUI) and maybeVal or selfOrVal
		if ArkxiUI.AcrylicEngine then ArkxiUI.AcrylicEngine:SetGlassAlpha(val) end
	end
	function ArkxiUI.GetActiveConnections()
		return #_ArkxiConns
	end

	-- 7. LoadingScreen (Koi-A Crest + Wordmark + Concentric Apple G² Squircle)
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

		local card = ArkxiUI.Squircle(sg, ArkxiUI.Radii.Window, "Squircle", {
			Name = "LoaderCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromOffset(360, 128),
			ImageColor3 = Color3.fromHex("#0c0f16"),
			ImageTransparency = 0.08,
		})
		state.Frame = card

		local border = ArkxiUI.Squircle(card, ArkxiUI.Radii.Window, "SquircleOutline", {
			Name = "Border", Size = UDim2.fromScale(1, 1),
			ImageColor3 = Color3.fromHex("#2c3546"), ImageTransparency = 0.15, ZIndex = 3,
		})

		local bgAsset = ArkxiUI.GetAsset("UiBg")
		if bgAsset then
			local bgImg = Instance.new("ImageLabel")
			bgImg.Size = UDim2.fromScale(1, 1)
			bgImg.BackgroundTransparency = 1
			bgImg.Image = bgAsset
			bgImg.ImageTransparency = 0.88
			bgImg.ScaleType = Enum.ScaleType.Crop
			bgImg.ZIndex = 0
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, ArkxiUI.Radii.Window)
			c.Parent = bgImg
			bgImg.Parent = card
		end

		local scale = Instance.new("UIScale")
		scale.Scale = 0.94
		scale.Parent = card

		local brandX = 20
		local crestAsset = ArkxiUI.GetAsset("Icon")
		local wordAsset = ArkxiUI.GetAsset("Wordmark")
		if crestAsset then
			local crest = Instance.new("ImageLabel")
			crest.Name = "Crest"
			crest.Size = UDim2.fromOffset(30, 30)
			crest.Position = UDim2.fromOffset(18, 16)
			crest.BackgroundTransparency = 1
			crest.Image = crestAsset
			crest.ImageColor3 = Color3.fromRGB(255, 255, 255)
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
			wm.ImageColor3 = Color3.fromRGB(255, 255, 255)
			wm.ScaleType = Enum.ScaleType.Fit
			wm.ZIndex = 4
			wm.Parent = card
		else
			local t = Instance.new("TextLabel")
			t.Name = "BrandTitle"
			t.Size = UDim2.new(1, -(brandX + 76), 0, 26)
			t.Position = UDim2.fromOffset(brandX, 18)
			t.BackgroundTransparency = 1
			t.Font = Enum.Font.GothamBold
			t.TextSize = 18
			t.TextColor3 = Color3.fromHex("#ffffff")
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.Text = tostring(opts.Title or "arkxi")
			t.ZIndex = 4
			t.Parent = card
		end

		local pctLbl = Instance.new("TextLabel")
		pctLbl.Size = UDim2.fromOffset(64, 24)
		pctLbl.Position = UDim2.new(1, -82, 0, 19)
		pctLbl.BackgroundTransparency = 1
		pctLbl.Font = Enum.Font.Code
		pctLbl.TextSize = 12
		pctLbl.TextColor3 = Color3.fromHex("#b0b0ba")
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
		statusLbl.TextColor3 = Color3.fromHex("#b0b0ba")
		statusLbl.TextXAlignment = Enum.TextXAlignment.Left
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
		statusLbl.Text = tostring(opts.Subtitle or "Initializing interface...")
		statusLbl.ZIndex = 4
		statusLbl.Parent = card

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -38, 0, 5)
		track.Position = UDim2.fromOffset(19, 96)
		track.BackgroundColor3 = Color3.fromHex("#1f1f26")
		track.BorderSizePixel = 0
		track.ZIndex = 4
		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(1, 0)
		tc.Parent = track
		track.Parent = card

		local _accent = (ArkxiUI.Theme and ArkxiUI.Theme.Primary) or Color3.fromHex("#0A84FF")
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = _accent
		fill.BorderSizePixel = 0
		fill.ZIndex = 5
		local fc = Instance.new("UICorner")
		fc.CornerRadius = UDim.new(1, 0)
		fc.Parent = fill
		fill.Parent = track

		if opts.Acrylic ~= false then
			state.Acrylic = _createAcrylicController(card, {
				Name = "Loader", Enabled = true, BlurSize = 0.72, GlassAlpha = 0.12,
				OnAlpha = function(a, blurOn)
					if card and card.Parent then card.ImageTransparency = blurOn and a or 0.04 end
				end,
			})
		end
		if _TweenSvc then
			pcall(function()
				_TweenSvc:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end)
		else
			scale.Scale = 1
		end

		local function renderRatio(ratio, text)
			ratio = math.clamp(ratio, 0, 1)
			if text ~= nil then statusLbl.Text = tostring(text) end
			pctLbl.Text = string.format("%d%%", math.floor(ratio * 100 + 0.5))
			if _TweenSvc then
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
				if _TweenSvc and card and card.Parent then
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

	-- 8. Concentric Squircle Cards: ChangelogCard & CommunityCard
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
		local title, version, dateStr = tostring(opts.Title or "Changelog"), tostring(opts.Version or ArkxiUI.Version), tostring(opts.Date or "")
		local entries = type(opts.Entries) == "table" and opts.Entries or {}
		local host = _findTabContainer(target)
		if host then
			local rowH = 20
			local card = ArkxiUI.Squircle(host, ArkxiUI.Radii.Card, "Squircle", {
				Name = "ArkxiChangelogCard",
				Size = UDim2.new(1, 0, 0, 58 + math.max(1, #entries) * rowH + 14),
				ImageColor3 = Color3.fromHex("#171c26"), ImageTransparency = 0.06,
				LayoutOrder = opts.LayoutOrder or -10,
			})
			ArkxiUI.Squircle(card, ArkxiUI.Radii.Card, "SquircleOutline", {
				Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.fromHex("#2c3546"), ImageTransparency = 0.2, ZIndex = 2,
			})
			local tl = Instance.new("TextLabel")
			tl.Position = UDim2.fromOffset(16, 14)
			tl.Size = UDim2.new(1, -136, 0, 22)
			tl.BackgroundTransparency = 1
			tl.Font = Enum.Font.GothamBold
			tl.TextSize = 14
			tl.TextColor3 = Color3.fromHex("#ffffff")
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.Text = title
			tl.ZIndex = 3
			tl.Parent = card

			local badge = ArkxiUI.Squircle(card, ArkxiUI.Radii.Control, "Squircle", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
				Size = UDim2.fromOffset(math.max(66, #version * 6 + 20), 22),
				ImageColor3 = Color3.fromHex("#15253d"), ZIndex = 3,
			})
			local bl = Instance.new("TextLabel")
			bl.Size = UDim2.fromScale(1, 1)
			bl.BackgroundTransparency = 1
			bl.Font = Enum.Font.Code
			bl.TextSize = 11
			bl.TextColor3 = Color3.fromHex("#60a5fa")
			bl.Text = version
			bl.ZIndex = 4
			bl.Parent = badge

			if dateStr ~= "" then
				local dl = Instance.new("TextLabel")
				dl.Position = UDim2.fromOffset(16, 36)
				dl.Size = UDim2.new(1, -32, 0, 14)
				dl.BackgroundTransparency = 1
				dl.Font = Enum.Font.Gotham
				dl.TextSize = 11
				dl.TextColor3 = Color3.fromHex("#9a9aa4")
				dl.TextXAlignment = Enum.TextXAlignment.Left
				dl.Text = dateStr
				dl.ZIndex = 3
				dl.Parent = card
			end
			for i, line in ipairs(entries) do
				local r = Instance.new("TextLabel")
				r.Position = UDim2.fromOffset(16, 56 + (i - 1) * rowH)
				r.Size = UDim2.new(1, -32, 0, rowH)
				r.BackgroundTransparency = 1
				r.Font = Enum.Font.Gotham
				r.TextSize = 12
				r.TextColor3 = Color3.fromHex("#c8c8d2")
				r.TextXAlignment = Enum.TextXAlignment.Left
				r.TextTruncate = Enum.TextTruncate.AtEnd
				r.Text = "• " .. tostring(line)
				r.ZIndex = 3
				r.Parent = card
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
			local card = ArkxiUI.Squircle(host, ArkxiUI.Radii.Card, "Squircle", {
				Name = "ArkxiCommunityCard", Size = UDim2.new(1, 0, 0, 108),
				ImageColor3 = Color3.fromHex("#171c26"), ImageTransparency = 0.06,
				LayoutOrder = opts.LayoutOrder or -20,
			})
			ArkxiUI.Squircle(card, ArkxiUI.Radii.Card, "SquircleOutline", {
				Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.fromHex("#2c3546"), ImageTransparency = 0.2, ZIndex = 2,
			})
			local iconBox = ArkxiUI.Squircle(card, ArkxiUI.Radii.Control, "Squircle", {
				Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(44, 44),
				ImageColor3 = Color3.fromHex("#0f1a2b"), ZIndex = 3,
			})
			local crest = ArkxiUI.GetAsset("Icon")
			if crest then
				local img = Instance.new("ImageLabel")
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Position = UDim2.fromScale(0.5, 0.5)
				img.Size = UDim2.fromOffset(30, 30)
				img.BackgroundTransparency = 1
				img.Image = crest
				img.ScaleType = Enum.ScaleType.Fit
				img.ZIndex = 4
				img.Parent = iconBox
			else
				local mono = Instance.new("TextLabel")
				mono.Size = UDim2.fromScale(1, 1)
				mono.BackgroundTransparency = 1
				mono.Font = Enum.Font.GothamBold
				mono.TextSize = 15
				mono.TextColor3 = Color3.fromHex("#ffffff")
				mono.Text = "AX"
				mono.ZIndex = 4
				mono.Parent = iconBox
			end
			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(68, 15)
			nameLbl.Size = UDim2.new(1, -172, 0, 20)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextColor3 = Color3.fromHex("#ffffff")
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.Text = serverName
			nameLbl.ZIndex = 3
			nameLbl.Parent = card

			local statsLbl = Instance.new("TextLabel")
			statsLbl.Position = UDim2.fromOffset(68, 37)
			statsLbl.Size = UDim2.new(1, -172, 0, 16)
			statsLbl.BackgroundTransparency = 1
			statsLbl.Font = Enum.Font.Gotham
			statsLbl.TextSize = 11
			statsLbl.TextColor3 = Color3.fromHex("#b0b0ba")
			statsLbl.TextXAlignment = Enum.TextXAlignment.Left
			statsLbl.Text = "discord.gg/" .. inviteCode
			statsLbl.ZIndex = 3
			statsLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Position = UDim2.fromOffset(14, 70)
			descLbl.Size = UDim2.new(1, -124, 0, 24)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 12
			descLbl.TextColor3 = Color3.fromHex("#b0b0ba")
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.Text = descText
			descLbl.ZIndex = 3
			descLbl.Parent = card

			local _ctaColor = (ArkxiUI.Theme and ArkxiUI.Theme.Primary) or Color3.fromHex("#0A84FF")
			local btn = ArkxiUI.Squircle(card, ArkxiUI.Radii.Control, "Squircle", {
				IsButton = true, Name = "CopyInviteBtn",
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(96, 34), ImageColor3 = _ctaColor, ZIndex = 4,
			})
			local btnTxt = Instance.new("TextLabel")
			btnTxt.Size = UDim2.fromScale(1, 1)
			btnTxt.BackgroundTransparency = 1
			btnTxt.Font = Enum.Font.GothamBold
			btnTxt.TextSize = 12
			btnTxt.TextColor3 = Color3.fromHex("#ffffff")
			btnTxt.Text = "Copy Invite"
			btnTxt.ZIndex = 5
			btnTxt.Parent = btn

			_trackConn(btn.MouseButton1Click:Connect(function()
				local ok = _copyText(inviteUrl)
				btnTxt.Text = ok and "Copied!" or "Copied URL"
				if type(opts.OnCopy) == "function" then pcall(opts.OnCopy, inviteUrl, ok) end
				task.delay(1.6, function()
					if btnTxt and btnTxt.Parent then btnTxt.Text = "Copy Invite" end
				end)
			end))

			if opts.FetchCounts ~= false and _HttpSvc then
				task.spawn(function()
					local body = _httpGet("https://discord.com/api/v10/invites/" .. inviteCode .. "?with_counts=true")
					if not body or not card.Parent then return end
					local okD, data = pcall(function() return _HttpSvc:JSONDecode(body) end)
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

	-- 9. Wrap CreateWindow cleanly for Arkxi defaults + ArkxiAcrylic + Destroy cleanup
	local _origCreateWindow = ArkxiUI.CreateWindow
	function ArkxiUI.CreateWindow(selfOrOpts, maybeOpts)
		local opts = (selfOrOpts == ArkxiUI) and maybeOpts or selfOrOpts
		opts = type(opts) == "table" and opts or {}
		local rawOpts = {}
		for k, v in pairs(opts) do rawOpts[k] = v end

		if rawOpts.Theme == nil then rawOpts.Theme = "Arkxi-Theme" end
		if rawOpts.Radius == nil then rawOpts.Radius = ArkxiUI.Radii.Window end
		if rawOpts.ElementsRadius == nil then rawOpts.ElementsRadius = ArkxiUI.Radii.Card end
		if rawOpts.NewElements == nil then rawOpts.NewElements = true end
		if rawOpts.Transparent == nil then rawOpts.Transparent = true end
		if rawOpts.Folder == nil then rawOpts.Folder = "ArkxiUI" end

		-- Support Icon = "crest" to display the Koi-A Crest right in the topbar & open pill
		if rawOpts.Icon == "crest" then
			rawOpts.Icon = ArkxiUI.GetAsset("Icon") or "solar:layers"
		end
		if type(rawOpts.OpenButton) == "table" and rawOpts.OpenButton.Icon == "crest" then
			local obCopy = {}
			for k, v in pairs(rawOpts.OpenButton) do obCopy[k] = v end
			obCopy.Icon = ArkxiUI.GetAsset("Icon") or "solar:compass"
			rawOpts.OpenButton = obCopy
		end

		local wantAcrylic = (rawOpts.Acrylic ~= false)
		local wantBlurSize = tonumber(rawOpts.BlurSize) or 0.85
		local wantGlassAlpha = tonumber(rawOpts.GlassAlpha) or 0.20

		if type(rawOpts.IconStyle) == "string" then ArkxiUI:SetIconStyle(rawOpts.IconStyle) end
		if rawOpts.CustomFont then
			task.spawn(function() pcall(ArkxiUI.LoadCustomFont, rawOpts.CustomFont) end)
		end

		-- Use hardened ArkxiAcrylic controller instead of legacy global DOF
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
			-- Add crisp Apple visionOS/iOS cut-glass specular hairline border on the outer squircle window
			pcall(function()
				if not mainFrame:FindFirstChild("ArkxiGlassRim") then
					local rim = ArkxiUI.Squircle(mainFrame, rawOpts.Radius, "SquircleOutline", {
						Name = "ArkxiGlassRim",
						Size = UDim2.fromScale(1, 1),
						ImageColor3 = Color3.new(1, 1, 1),
						ImageTransparency = 0.78,
						ZIndex = 120,
						Active = false,
					})
					local g = Instance.new("UIGradient")
					g.Rotation = 115
					g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.05),
						NumberSequenceKeypoint.new(0.45, 0.55),
						NumberSequenceKeypoint.new(1, 0.35),
					})
					g.Parent = rim
				end
			end)
			win.Acrylic = wantAcrylic
			ArkxiUI.AcrylicEngine = _createAcrylicController(mainFrame, {
				Name = "Window",
				Enabled = wantAcrylic,
				BlurSize = wantBlurSize,
				GlassAlpha = wantGlassAlpha,
				OnAlpha = function(alpha, blurOn)
					pcall(function()
						if rawOpts.Transparent and mainFrame and mainFrame.Parent then
							local bg = mainFrame:FindFirstChild("Background")
							if bg and bg:IsA("ImageLabel") then
								bg.ImageTransparency = blurOn and alpha or math.min(alpha, 0.08)
							elseif mainFrame:IsA("ImageLabel") then
								mainFrame.ImageTransparency = blurOn and alpha or math.min(alpha, 0.08)
							end
						end
					end)
				end,
			})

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

		win.SetAcrylic    = function(_, v) ArkxiUI:SetAcrylic(v) end
		win.SetBlurSize   = function(_, v) ArkxiUI:SetBlurSize(v) end
		win.SetGlassAlpha = function(_, v) ArkxiUI:SetGlassAlpha(v) end
		win.SetIconStyle  = function(_, s) return ArkxiUI:SetIconStyle(s) end
		win.Changelog     = function(_, tab, o) return ArkxiUI:ChangelogCard(tab, o) end
		win.Community     = function(_, tab, o) return ArkxiUI:CommunityCard(tab, o) end

		local _origWinDestroy = win.Destroy
		win.Destroy = function(self)
			if ArkxiUI.AcrylicEngine then
				pcall(function() ArkxiUI.AcrylicEngine:Destroy() end)
				ArkxiUI.AcrylicEngine = nil
			end
			_disconnectAllArkxi()
			if _origWinDestroy then pcall(_origWinDestroy, self) end
			if ArkxiUI.Window == self then ArkxiUI.Window = nil end
		end

		return win
	end

	-- 10. Deterministic Unload / Destroy
	function ArkxiUI.Destroy()
		if _activeLoader then pcall(function() _activeLoader:Destroy() end) _activeLoader = nil end
		if ArkxiUI.AcrylicEngine then pcall(function() ArkxiUI.AcrylicEngine:Destroy() end) ArkxiUI.AcrylicEngine = nil end
		_disconnectAllArkxi()
		_destroyGlobalDofIfEmpty()
		for _, gName in ipairs({ "ScreenGui", "NotificationGui", "DropdownGui", "TooltipGui" }) do
			local g = ArkxiUI[gName]
			if g then pcall(function() g:Destroy() end) end
		end
		if ArkxiUI.Creator and type(ArkxiUI.Creator.DisconnectAll) == "function" then
			pcall(ArkxiUI.Creator.DisconnectAll)
		end
		ArkxiUI.Window = nil
	end

	ArkxiUI.Unload = ArkxiUI.Destroy
	_ArkxiGenv.ArkxiUI = ArkxiUI
end
