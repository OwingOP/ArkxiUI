local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {}

function Element:New(Config)
	local Button = {
		__type = "Button",
		Title = Config.Title or "Button",
		Desc = Config.Desc or nil,
		Icon = Config.Icon or "mouse-pointer-click",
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

	Button.ButtonFrame = require("../components/window/Element")({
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
