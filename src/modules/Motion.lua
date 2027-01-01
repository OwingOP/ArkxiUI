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
