local Creator = require("../modules/Creator")
local New = Creator.New

local CreateLabel = require("../components/ui/Label").New
local CreateDropdown = require("../components/ui/Dropdown").New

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

	Dropdown.DropdownFrame = require("../components/window/Element")({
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
