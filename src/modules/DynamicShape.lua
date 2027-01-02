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
