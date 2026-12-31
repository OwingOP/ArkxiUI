local Creator = require("../modules/Creator")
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
