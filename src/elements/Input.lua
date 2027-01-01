local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {
	UICorner = 8,
	UIPadding = 8,
}

local CreateInput = require("../components/ui/Input").New

local ValidationColors = {
	default = nil,
	error = Color3.fromHex("#E05D5D"),
	warning = Color3.fromHex("#D4B160"),
	success = Color3.fromHex("#84B995"),
}

function Element:New(Config)
	local Input = {
		__type = "Input",
		Title = Config.Title or "Input",
		Desc = Config.Desc or nil,
		Type = Config.Type or "Input",
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		InputIcon = Config.InputIcon or false,
		Placeholder = Config.Placeholder or "Enter Text...",
		Value = Config.Value or "",
		Callback = Config.Callback or function() end,
		ClearTextOnFocus = Config.ClearTextOnFocus or false,
		ValidationState = "default",
		UIElements = {},

		Width = 160,
	}

	local CanCallback = true

	Input.InputFrame = require("../components/window/Element")({
		Title = Input.Title,
		Desc = Input.Desc,
		Parent = Config.Parent,
		TextOffset = Input.Width,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Input,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local InputComponent = CreateInput(
		Input.Placeholder,
		Input.InputIcon,
		Input.Type == "Textarea" and Input.InputFrame.UIElements.Container or Input.InputFrame.UIElements.Main,
		Input.Type,
		function(v)
			Input:Set(v, true)
		end,
		nil,
		Config.Window.NewElements and 10 or 8,
		Input.ClearTextOnFocus
	)

	local textBox = InputComponent.Frame.Frame.TextBox
	local outlineFrame = InputComponent.Frame:FindFirstChild("Outline")
	local ClearButton
	local ValidationLabel

	if Input.Type ~= "Textarea" then
		InputComponent.Size = UDim2.new(0, Input.Width, 0, 44)
		InputComponent.Position = UDim2.new(1, 0, Config.Window.NewElements and 0 or 0.5, 0)
		InputComponent.AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5)

		local clearIconData = Creator.Icon("close-circle-linear")
		local clearVisual
		if clearIconData and clearIconData[1] and clearIconData[1] ~= "" then
			clearVisual = New("ImageLabel", {
				Size = UDim2.new(0, 14, 0, 14),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = clearIconData[1],
				ImageRectSize = (clearIconData[2] and clearIconData[2].ImageRectSize) or Vector2.new(0, 0),
				ImageRectOffset = (clearIconData[2] and clearIconData[2].ImageRectPosition) or Vector2.new(0, 0),
				ImageTransparency = 0.15,
				ThemeTag = {
					ImageColor3 = "Icon",
				},
				ImageColor3 = Color3.fromHex("#A1A1AA"),
				ZIndex = 6,
			})
		else
			clearVisual = New("Frame", {
				Size = UDim2.new(0, 12, 0, 12),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, {
				New("Frame", {
					Size = UDim2.new(0, 10, 0, 1.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = 45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
					BackgroundColor3 = Color3.fromHex("#A1A1AA"),
					ZIndex = 6,
				}),
				New("Frame", {
					Size = UDim2.new(0, 10, 0, 1.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = -45,
					BorderSizePixel = 0,
					ThemeTag = { BackgroundColor3 = "Icon" },
					BackgroundColor3 = Color3.fromHex("#A1A1AA"),
					ZIndex = 6,
				}),
			})
		end
		ClearButton = New("TextButton", {
			Size = UDim2.new(0, 44, 0, 44),
			Position = UDim2.new(1, 6, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Visible = Input.Value ~= "",
			Parent = InputComponent.Frame,
			Name = "ClearButton",
			ZIndex = 6,
		}, {
			clearVisual,
		})

		local function SyncClearVisibility()
			local hasText = textBox.Text ~= ""
			ClearButton.Visible = hasText and CanCallback
			local baseOffset = (Input.InputIcon and -24 or 0)
			textBox.Size = UDim2.new(1, hasText and (baseOffset - 22) or baseOffset, 1, 0)
		end

		Creator.AddSignal(textBox:GetPropertyChangedSignal("Text"), SyncClearVisibility)
		Creator.AddSignal(ClearButton.MouseButton1Click, function()
			if CanCallback then
				Input:Set("", false, false)
				SyncClearVisibility()
			end
		end)
		SyncClearVisibility()
	else
		InputComponent.Size = UDim2.new(1, 0, 0, 148)
	end

	ValidationLabel = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 12,
		TextXAlignment = "Left",
		TextWrapped = true,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
		Visible = false,
		Parent = Input.InputFrame.UIElements.Container,
		Name = "ValidationMessage",
	})

	function Input:SetValidationState(state, message)
		local normalized = (type(state) == "string" and string.lower(state)) or "default"
		Input.ValidationState = ValidationColors[normalized] and normalized or "default"
		local tint = ValidationColors[Input.ValidationState]
		if outlineFrame then
			if tint then
				outlineFrame.ImageColor3 = tint
				outlineFrame.ImageTransparency = 0.1
			else
				local defaultOutline = Creator.GetThemeProperty and Creator.GetThemeProperty("InputOutline", Creator.Theme)
				outlineFrame.ImageColor3 = (typeof(defaultOutline) == "Color3") and defaultOutline or Color3.fromHex("#2C2C30")
				outlineFrame.ImageTransparency = 0.15
			end
		end
		if message and message ~= "" then
			ValidationLabel.Text = tostring(message)
			ValidationLabel.TextColor3 = tint or (Creator.GetThemeProperty and Creator.GetThemeProperty("Placeholder", Creator.Theme)) or Color3.fromHex("#8A8A93")
			ValidationLabel.Visible = true
		else
			ValidationLabel.Text = ""
			ValidationLabel.Visible = false
		end
	end

	function Input:Lock()
		Input.Locked = true
		CanCallback = false
		if ClearButton then
			ClearButton.Visible = false
		end
		return Input.InputFrame:Lock(Input.LockedTitle)
	end
	function Input:Unlock()
		Input.Locked = false
		CanCallback = true
		if ClearButton then
			ClearButton.Visible = textBox.Text ~= ""
		end
		return Input.InputFrame:Unlock()
	end

	function Input:Set(v, IsUserInput, skipCallback)
		if CanCallback or skipCallback then
			local strVal = tostring(v == nil and "" or v)
			Input.Value = strVal
			if not IsUserInput then
				textBox.Text = strVal
			end
			if not skipCallback and CanCallback then
				Creator.SafeCallback(Input.Callback, strVal)
			end
		end
	end

	function Input:SetPlaceholder(v)
		textBox.PlaceholderText = tostring(v or "")
		Input.Placeholder = textBox.PlaceholderText
	end

	-- Initialize value without firing Callback prematurely
	Input:Set(Input.Value, false, true)

	if Input.Locked then
		Input:Lock()
	end

	return Input.__type, Input
end

return Element
