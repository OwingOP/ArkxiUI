local Creator = require("../modules/Creator")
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
