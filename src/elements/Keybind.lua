local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {
	UICorner = 6,
	UIPadding = 8,
}

local CreateLabel = require("../components/ui/Label").New

local function NormalizeKeyName(value)
	local raw
	if typeof(value) == "EnumItem" then
		raw = value.Name
	elseif type(value) == "string" then
		raw = value
	else
		return "F"
	end

	if raw == "MouseLeftButton" or raw == "MouseButton1" then
		return "MouseLeft"
	elseif raw == "MouseRightButton" or raw == "MouseButton2" then
		return "MouseRight"
	end
	return raw
end

function Element:New(Config)
	local function GetUIScale()
		local s = (Config.Window and Config.Window.GetUIScale and Config.Window:GetUIScale())
			or (Config.ArkxiUI and Config.ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local Keybind = {
		__type = "Keybind",
		Title = Config.Title or "Keybind",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Value = NormalizeKeyName(Config.Value),
		Callback = Config.Callback or function() end,
		CanChange = Config.CanChange ~= false,
		Blacklist = Config.Blacklist or {},
		Picking = false,
		UIElements = {},
	}

	local BlacklistSet = {}
	for _, Item in next, Keybind.Blacklist do
		local name = NormalizeKeyName(Item)
		if name and name ~= "" then
			BlacklistSet[name] = true
		end
	end

	local CanCallback = true
	local pickConnection
	local endedConnection
	local destroyed = false

	local function CleanupPick()
		if pickConnection then
			pickConnection:Disconnect()
			pickConnection = nil
		end
		if endedConnection then
			endedConnection:Disconnect()
			endedConnection = nil
		end
	end

	Keybind.KeybindFrame = require("../components/window/Element")({
		Title = Keybind.Title,
		Desc = Keybind.Desc,
		Parent = Config.Parent,
		TextOffset = 96,
		Hover = Keybind.CanChange,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Keybind,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	Keybind.UIElements.Keybind = CreateLabel(
		Keybind.Value,
		nil,
		Keybind.KeybindFrame.UIElements.Main,
		nil,
		Config.Window.NewElements and 10 or 8
	)

	local PillScale = 0.9
	local PillHeight = 44

	local PillScaleObj = New("UIScale", {
		Parent = Keybind.UIElements.Keybind,
		Scale = PillScale,
	})

	local function UpdatePillSize()
		local textLabel = Keybind.UIElements.Keybind.Frame.Frame.TextLabel
		textLabel.TextXAlignment = "Center"
		local scale = GetUIScale() * PillScale
		local unscaledTextW = (textLabel.TextBounds.X > 0) and (textLabel.TextBounds.X / math.max(scale, 0.01)) or (#tostring(textLabel.Text) * 8)
		local pillWidth = math.max(math.ceil(unscaledTextW) + 28, 44)
		Keybind.UIElements.Keybind.Size = UDim2.new(0, pillWidth, 0, PillHeight)
	end

	Keybind.UIElements.Keybind.AnchorPoint = Vector2.new(1, 0.5)
	Keybind.UIElements.Keybind.Position = UDim2.new(1, 0, 0.5, 0)
	Keybind.UIElements.Keybind.Interactable = false
	UpdatePillSize()

	Creator.AddSignal(
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel:GetPropertyChangedSignal("TextBounds"),
		UpdatePillSize
	)
	Creator.AddSignal(
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel:GetPropertyChangedSignal("Text"),
		UpdatePillSize
	)

	function Keybind:Lock()
		Keybind.Locked = true
		CanCallback = false
		Keybind.Picking = false
		CleanupPick()
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = Keybind.Value
		return Keybind.KeybindFrame:Lock(Keybind.LockedTitle)
	end
	function Keybind:Unlock()
		Keybind.Locked = false
		CanCallback = true
		return Keybind.KeybindFrame:Unlock()
	end

	function Keybind:Set(v)
		local normalizedValue = NormalizeKeyName(v)
		Keybind.Value = normalizedValue
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = normalizedValue
		UpdatePillSize()
	end

	function Keybind:Destroy()
		destroyed = true
		Keybind.Picking = false
		CleanupPick()
		if Keybind.KeybindFrame and Keybind.KeybindFrame.Destroy then
			Keybind.KeybindFrame:Destroy()
		end
	end

	if Keybind.Locked then
		Keybind:Lock()
	end

	local function CancelPicking()
		CleanupPick()
		Keybind.Picking = false
		if not destroyed and Keybind.UIElements.Keybind then
			Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = Keybind.Value
			UpdatePillSize()
		end
	end

	local function FinishPicking(newKey)
		CleanupPick()
		Keybind.Picking = false
		Keybind.Value = newKey
		if not destroyed and Keybind.UIElements.Keybind then
			Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = newKey
			UpdatePillSize()
		end
		if CanCallback then
			Creator.SafeCallback(Keybind.Callback, newKey)
		end
	end

	Creator.AddSignal(Keybind.KeybindFrame.UIElements.Main.MouseButton1Click, function()
		if destroyed or not CanCallback or not Keybind.CanChange then
			return
		end
		if Keybind.Picking then
			CancelPicking()
			return
		end

		CleanupPick()
		Keybind.Picking = true
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = "..."
		UpdatePillSize()

		pickConnection = UserInputService.InputBegan:Connect(function(Input)
			if destroyed or not Keybind.Picking then
				CleanupPick()
				return
			end

			local Key
			if Input.UserInputType == Enum.UserInputType.Keyboard then
				if Input.KeyCode == Enum.KeyCode.Escape then
					CancelPicking()
					return
				end
				local name = Input.KeyCode.Name
				if BlacklistSet[name] then
					return
				end
				Key = name
			elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
				if BlacklistSet["MouseLeft"] then
					return
				end
				Key = "MouseLeft"
			elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
				if BlacklistSet["MouseRight"] then
					return
				end
				Key = "MouseRight"
			end

			if not Key then
				return
			end

			if endedConnection then
				endedConnection:Disconnect()
				endedConnection = nil
			end

			endedConnection = UserInputService.InputEnded:Connect(function(EndInput)
				local matched = (EndInput.UserInputType == Enum.UserInputType.Keyboard and EndInput.KeyCode.Name == Key)
					or (Key == "MouseLeft" and EndInput.UserInputType == Enum.UserInputType.MouseButton1)
					or (Key == "MouseRight" and EndInput.UserInputType == Enum.UserInputType.MouseButton2)
				if matched then
					FinishPicking(Key)
				end
			end)
		end)
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(input)
		if destroyed or UserInputService:GetFocusedTextBox() then
			return
		end
		if not CanCallback or Keybind.Picking then
			return
		end

		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode.Name == Keybind.Value then
				Creator.SafeCallback(Keybind.Callback, input.KeyCode.Name)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.Value == "MouseLeft" then
			Creator.SafeCallback(Keybind.Callback, "MouseLeft")
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 and Keybind.Value == "MouseRight" then
			Creator.SafeCallback(Keybind.Callback, "MouseRight")
		end
	end)

	Creator.AddSignal(Keybind.KeybindFrame.UIElements.Main.Destroying, function()
		destroyed = true
		Keybind.Picking = false
		CleanupPick()
	end)

	return Keybind.__type, Keybind
end

return Element
