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
