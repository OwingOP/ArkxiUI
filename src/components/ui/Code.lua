local Code = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Highlighter = require("../../modules/Highlighter")

local MonochromeCodeTheme = {
	numbers = Color3.fromHex("#E4E4E7"),
	boolean = Color3.fromHex("#F5F5F7"),
	operator = Color3.fromHex("#A1A1AA"),
	lua = Color3.fromHex("#FFFFFF"),
	rbx = Color3.fromHex("#D4D4D8"),
	str = Color3.fromHex("#C4C4CC"),
	comment = Color3.fromHex("#8A8A93"),
	null = Color3.fromHex("#A1A1AA"),
	call = Color3.fromHex("#F5F5F7"),
	self_call = Color3.fromHex("#E4E4E7"),
	local_property = Color3.fromHex("#D4D4D8"),
}

local function BuildCodeTheme(customTheme)
	local merged = {}
	for k, v in next, MonochromeCodeTheme do
		merged[k] = v
	end
	if typeof(customTheme) == "table" then
		for k, v in next, customTheme do
			merged[k] = v
		end
	end
	return merged
end

function Code.New(CodeCfg, Window, Parent, Callback, UIScale)
	local destroyed = false
	local copyResetSeq = 0

	local function GetUIScale()
		local s = (Window and Window.GetUIScale and Window:GetUIScale())
			or (type(UIScale) == "function" and UIScale())
			or (type(UIScale) == "number" and UIScale)
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local CodeModule = {
		Radius = Window.ElementConfig.UICorner,
		Padding = Window.NewElements and (Window.ElementConfig.UIPadding + 4) or Window.ElementConfig.UIPadding,
		CodeFrame = nil,
	}

	local TextLabel = New("TextLabel", {
		Text = "",
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextColor3 = Color3.fromHex("#F5F5F7"),
		TextTransparency = 0,
		TextSize = CodeCfg.CodeSize or 14,
		TextWrapped = false,
		LineHeight = 1.2,
		RichText = true,
		TextXAlignment = "Left",
		Size = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, CodeModule.Padding + 3),
			PaddingLeft = UDim.new(0, CodeModule.Padding + 3),
			PaddingRight = UDim.new(0, CodeModule.Padding + 3),
			PaddingBottom = UDim.new(0, CodeModule.Padding + 3),
		}),
	})
	TextLabel.Font = Enum.Font.Code

	local ScrollingFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticCanvasSize = CodeCfg.Height ~= nil and "XY" or "X",
		ScrollingDirection = CodeCfg.Height ~= nil and "XY" or "X",
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#8A8A93"),
		ScrollBarImageTransparency = 0.65,
	}, {
		TextLabel,
	})

	local CopyIconData = Creator.Icon("copy-linear")
	local hasCopyIcon = CopyIconData and CopyIconData[1] and CopyIconData[1] ~= ""
	local CopyButton = CodeCfg.CanCopied
			and New("TextButton", {
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(0, 44, 0, 44),
				Position = UDim2.new(1, -math.max(CodeModule.Padding / 4, 2), 0, math.max(CodeModule.Padding / 4, 2)),
				AnchorPoint = Vector2.new(1, 0),
				Visible = Callback and true or false,
				ZIndex = 6,
			}, {
				Creator.NewRoundFrame(math.max(CodeModule.Radius - 4, 6), "Squircle", {
					ThemeTag = {
						ImageColor3 = "Control",
					},
					ImageColor3 = Color3.fromHex("#222226"),
					ImageTransparency = 0.08,
					Size = UDim2.new(0, 32, 0, 32),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Name = "Button",
					ZIndex = 6,
				}, {
					New("UIScale", {
						Scale = 1,
					}),
					hasCopyIcon and New("ImageLabel", {
						Image = CopyIconData[1],
						ImageRectSize = (CopyIconData[2] and CopyIconData[2].ImageRectSize) or Vector2.new(0, 0),
						ImageRectOffset = (CopyIconData[2] and CopyIconData[2].ImageRectPosition) or Vector2.new(0, 0),
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.new(0, 14, 0, 14),
						ThemeTag = {
							ImageColor3 = "Icon",
						},
						ImageColor3 = Color3.fromHex("#F5F5F7"),
						ImageTransparency = 0.08,
						ZIndex = 7,
					}) or New("TextLabel", {
						Name = "CopyFallback",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0),
						Text = "Cp",
						TextSize = 11,
						FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
						ThemeTag = {
							TextColor3 = "Text",
						},
						TextColor3 = Color3.fromHex("#F5F5F7"),
						ZIndex = 7,
					}),
				}),
			})
		or nil

	local OutlineFrame, OutlineFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "SquircleOutline", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = "Outline",
		},
		ImageTransparency = 0.25,
		Visible = true,
	})

	local TopbarHeight = math.max(24 + (CodeModule.Padding * 2), 44)
	local TopbarFrame, TopbarFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "Squircle-TL-TR", {
		ThemeTag = {
			ImageColor3 = "Text",
		},
		ImageTransparency = 0.96,
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		Visible = CodeCfg.Title and true or false,
	}, {
		New("TextLabel", {
			Text = CodeCfg.Title or "",
			ThemeTag = {
				TextColor3 = "Text",
			},
			TextTransparency = 0.15,
			TextSize = 15,
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextXAlignment = "Left",
			BackgroundTransparency = 1,
			TextTruncate = "AtEnd",
			Size = UDim2.new(1, CopyButton and -44 or 0, 0, 0),
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, CodeModule.Padding + 3),
			PaddingRight = UDim.new(0, CodeModule.Padding + 3),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, CodeModule.Padding),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
	})

	local CodeFrame, CodeFrameModule = Creator.NewRoundFrame(CodeModule.Radius, "Squircle", {
		ThemeTag = {
			ImageColor3 = "ElementBackground",
		},
		ImageColor3 = Color3.fromHex("#101013"),
		ImageTransparency = 0,
		Size = CodeCfg.Height ~= nil
				and UDim2.new(1, 0, CodeCfg.Height.Scale, CodeCfg.Height.Offset == 0 and -40 or CodeCfg.Height.Offset)
			or UDim2.new(1, 0, 0, 20 + (CodeModule.Padding * 2)),
		AutomaticSize = CodeCfg.Height ~= nil and "None" or "Y",
		Parent = Parent,
	}, {
		OutlineFrame,
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, CodeCfg.Height ~= nil and 1 or 0, 0),
			AutomaticSize = CodeCfg.Height ~= nil and "None" or "Y",
			ZIndex = 2,
		}, {
			TopbarFrame,
			ScrollingFrame,
			New("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = "Vertical",
			}),
		}),
		CopyButton,
	}, nil, true)

	CodeModule.CodeFrame = CodeFrame
	CodeModule.CodeFrameModule = CodeFrameModule
	CodeModule.OutlineFrame = OutlineFrame
	CodeModule.OutlineFrameModule = OutlineFrameModule
	CodeModule.TopbarFrame = TopbarFrame
	CodeModule.TopbarFrameModule = TopbarFrameModule

	local function UpdateHeight()
		if destroyed then
			return
		end
		if CodeCfg.Height ~= nil then
			ScrollingFrame.Size = UDim2.new(1, 0, 1, CodeCfg.Title ~= nil and -TopbarHeight or 0)
		else
			ScrollingFrame.Size = UDim2.new(
				1,
				0,
				0,
				(TextLabel.TextBounds.Y / GetUIScale()) + ((CodeModule.Padding + 3) * 2)
			)
		end
	end

	Creator.AddSignal(TextLabel:GetPropertyChangedSignal("TextBounds"), UpdateHeight)
	Creator.AddSignal(CodeFrame.Destroying, function()
		destroyed = true
	end)

	function CodeModule.Set(code)
		if destroyed then
			return
		end
		TextLabel.Text = Highlighter.run(tostring(code or ""), BuildCodeTheme(CodeCfg.CodeTheme))
	end

	function CodeModule.Destroy()
		if destroyed then
			return
		end
		destroyed = true
		if CodeFrame then
			CodeFrame:Destroy()
		end
	end

	CodeModule.Set(CodeCfg.Code)

	if CopyButton then
		Creator.AddSignal(CopyButton.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Tween(CopyButton.Button, 0.06, { ImageTransparency = 0.84 }):Play()
				Tween(CopyButton.Button.UIScale, 0.06, { Scale = 0.92 }):Play()
			end
		end)
		Creator.AddSignal(CopyButton.InputEnded, function()
			Tween(CopyButton.Button, 0.08, { ImageTransparency = 0.94 }):Play()
			Tween(CopyButton.Button.UIScale, 0.08, { Scale = 1 }):Play()
		end)
		Creator.AddSignal(CopyButton.MouseButton1Click, function()
			if destroyed or not Callback then
				return
			end
			Callback()
			copyResetSeq = copyResetSeq + 1
			local mySeq = copyResetSeq
			local CheckIcon = Creator.Icon("check-read-linear")
			local btn = CopyButton:FindFirstChild("Button")
			local img = btn and btn:FindFirstChild("ImageLabel")
			local fallback = btn and btn:FindFirstChild("CopyFallback")
			if CheckIcon and CheckIcon[1] and CheckIcon[1] ~= "" and img then
				img.Image = CheckIcon[1]
				img.ImageRectSize = (CheckIcon[2] and CheckIcon[2].ImageRectSize) or Vector2.new(0, 0)
				img.ImageRectOffset = (CheckIcon[2] and CheckIcon[2].ImageRectPosition) or Vector2.new(0, 0)
			elseif fallback then
				fallback.Text = "OK"
			end

			task.delay(1, function()
				if destroyed or copyResetSeq ~= mySeq or not CopyButton or not CopyButton.Parent then
					return
				end
				local btnReset = CopyButton:FindFirstChild("Button")
				local imgReset = btnReset and btnReset:FindFirstChild("ImageLabel")
				local fallbackReset = btnReset and btnReset:FindFirstChild("CopyFallback")
				local CopyIcon = Creator.Icon("copy-linear")
				if imgReset and CopyIcon and CopyIcon[1] and CopyIcon[1] ~= "" then
					imgReset.Image = CopyIcon[1]
					imgReset.ImageRectSize = (CopyIcon[2] and CopyIcon[2].ImageRectSize) or Vector2.new(0, 0)
					imgReset.ImageRectOffset = (CopyIcon[2] and CopyIcon[2].ImageRectPosition) or Vector2.new(0, 0)
				elseif fallbackReset then
					fallbackReset.Text = "Cp"
				end
			end)
		end)
	end

	return CodeModule
end

return Code
