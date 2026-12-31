local KeySystem = {}

local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local CreateButton = require("./ui/Button").New
local CreateInput = require("./ui/Input").New

local DEFAULT_SERVICE_ICONS = {
	platoboost = "shield-check",
	pandadevelopment = "key",
}

local function safeCopy(text)
	if type(setclipboard) == "function" then
		return pcall(setclipboard, text)
	elseif type(toclipboard) == "function" then
		return pcall(toclipboard, text)
	end
	return false
end

local function safeWriteFile(path, content)
	if type(writefile) == "function" then
		return pcall(writefile, path, content)
	end
	return false
end

function KeySystem.new(Config, Filename, func, keyValidator)
	local KeyDialogInit = require("./window/Dialog")
	local KeyDialog = KeyDialogInit.Create(true, "Popup", Config.Window, Config.ArkxiUI, Config.ArkxiUI.ScreenGui.KeySystem)

	local Services = {}
	local EnteredKey

	local ThumbnailSize = (Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Width) or 180
	local UISize = 420
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		UISize = 420 + math.floor(ThumbnailSize * 0.5)
	end

	local cam = workspace.CurrentCamera
	local vpW = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
	local scale = (Config.ArkxiUI and Config.ArkxiUI.UIScale) or 1
	if scale <= 0 then
		scale = 1
	end
	UISize = math.min(UISize, math.max(260, math.floor((vpW - 32) / scale)))

	KeyDialog.UIElements.Main.AutomaticSize = "Y"
	KeyDialog.UIElements.Main.Size = UDim2.new(0, UISize, 0, 0)

	local IconFrame
	if Config.Icon then
		IconFrame = Creator.Image(Config.Icon, (Config.Title or "ArkxiUI") .. ":" .. Config.Icon, 0, Config.Folder or "Temp", "KeySystem", true, Config.IconThemed)
		IconFrame.Size = UDim2.new(0, 22, 0, 22)
		IconFrame.LayoutOrder = -1
	end

	local Title = New("TextLabel", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Text = Config.KeySystem.Title or Config.Title or "Key Verification",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		ThemeTag = {
			TextColor3 = "PopupTitle",
		},
		TextSize = 18,
	})

	local IconAndTitleContainer = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		IconFrame,
		Title,
	})

	local InputFrame = CreateInput("Enter Key", "key", nil, "Input", function(k)
		EnteredKey = k
	end)
	InputFrame.Size = UDim2.new(1, 0, 0, 44)

	local NoteText
	if Config.KeySystem.Note and Config.KeySystem.Note ~= "" then
		NoteText = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			TextXAlignment = "Left",
			Text = Config.KeySystem.Note,
			TextSize = 13.5,
			TextTransparency = 0.25,
			ThemeTag = {
				TextColor3 = "PopupContent",
			},
			BackgroundTransparency = 1,
			RichText = true,
			TextWrapped = true,
		})
	end

	local ButtonsContainer = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = "X",
			Size = UDim2.new(0, 0, 1, 0),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
			}),
		}),
	})

	local ThumbnailFrame
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		local ThumbnailTitle
		if Config.KeySystem.Thumbnail.Title then
			ThumbnailTitle = New("TextLabel", {
				Text = Config.KeySystem.Thumbnail.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 16,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1,
				AutomaticSize = "XY",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			})
		end
		ThumbnailFrame = New("ImageLabel", {
			Image = Config.KeySystem.Thumbnail.Image,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ThumbnailSize, 1, -12),
			Position = UDim2.new(0, 6, 0, 6),
			Parent = KeyDialog.UIElements.Main,
			ScaleType = "Crop",
		}, {
			ThumbnailTitle,
			New("UICorner", {
				CornerRadius = UDim.new(0, 18),
			}),
		})
	end

	New("Frame", {
		Size = UDim2.new(1, ThumbnailFrame and -ThumbnailSize or 0, 1, 0),
		Position = UDim2.new(0, ThumbnailFrame and ThumbnailSize or 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = KeyDialog.UIElements.Main,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = "Vertical",
			}),
			IconAndTitleContainer,
			NoteText,
			InputFrame,
			ButtonsContainer,
			New("UIPadding", {
				PaddingTop = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingBottom = UDim.new(0, 16),
			}),
		}),
	})

	local ExitButton = CreateButton("Exit", "log-out", function()
		KeyDialog:Close()
	end, "Tertiary", ButtonsContainer.Frame)
	if ExitButton then
		ExitButton.Size = UDim2.new(0, 0, 0, 44)
		ExitButton.AutomaticSize = "X"
	end

	if ThumbnailFrame and ExitButton then
		ExitButton.Parent = ThumbnailFrame
		ExitButton.Position = UDim2.new(0, 10, 1, -10)
		ExitButton.AnchorPoint = Vector2.new(0, 1)
	end

	if Config.KeySystem.URL then
		local getBtn = CreateButton("Get Key", "key", function()
			local ok = safeCopy(Config.KeySystem.URL)
			Config.ArkxiUI:Notify({
				Title = "Key System",
				Content = ok and "Key link copied to clipboard." or "Clipboard API unavailable in this executor.",
				Icon = ok and "check" or "triangle-alert",
			})
		end, "Secondary", ButtonsContainer.Frame)
		if getBtn then
			getBtn.Size = UDim2.new(0, 0, 0, 44)
			getBtn.AutomaticSize = "X"
		end
	end

	if Config.KeySystem.API then
		local Width = 240
		local Opened = false
		local ButtonFrame = CreateButton("Get Key", "key", nil, "Secondary", ButtonsContainer.Frame)
		if ButtonFrame then
			ButtonFrame.Size = UDim2.new(0, 0, 0, 44)
			ButtonFrame.AutomaticSize = "X"
		end

		local Divider = Creator.NewRoundFrame(99, "Squircle", {
			Size = UDim2.new(0, 1, 0, 18),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.7,
		})

		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			Parent = ButtonFrame.Frame,
		}, {
			Divider,
			New("UIListLayout", {
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
			}),
		})

		local ChevronDown = Creator.Image("chevron-down", "chevron-down", 0, Config.Folder or "Temp", "KeySystem", true)
		ChevronDown.Size = UDim2.new(0, 18, 0, 18)

		New("Frame", {
			Size = UDim2.new(0, 18, 0, 18),
			Parent = ButtonFrame.Frame,
			BackgroundTransparency = 1,
		}, {
			ChevronDown,
		})

		local DropdownFrame = Creator.NewRoundFrame(14, "Squircle", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				ImageColor3 = "DropdownBackground",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 4),
			}),
		})

		local DropdownContainer = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, Width, 0, 0),
			ClipsDescendants = true,
			AnchorPoint = Vector2.new(1, 0),
			Parent = ButtonFrame,
			Position = UDim2.new(1, 0, 1, 10),
		}, {
			DropdownFrame,
		})

		New("TextLabel", {
			Text = "Select Service",
			BackgroundTransparency = 1,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			ThemeTag = { TextColor3 = "Text" },
			TextTransparency = 0.25,
			TextSize = 13.5,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			TextWrapped = true,
			TextXAlignment = "Left",
			Parent = DropdownFrame,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 6),
			}),
		})

		for _, i in next, Config.KeySystem.API do
			local serviceDef = Config.ArkxiUI.Services and Config.ArkxiUI.Services[i.Type]
			if serviceDef then
				local args = {}
				for _, argName in next, serviceDef.Args or {} do
					table.insert(args, i[argName])
				end

				local serviceInstance = serviceDef.New(table.unpack(args))
				serviceInstance.Type = i.Type
				table.insert(Services, serviceInstance)

				local fallbackIcon = DEFAULT_SERVICE_ICONS[i.Type] or "key"
				local chosenIcon = i.Icon or serviceDef.Icon or fallbackIcon
				local IconFrameSvc = Creator.Image(chosenIcon, chosenIcon, 0, Config.Folder or "Temp", "KeySystem", true)
				IconFrameSvc.Size = UDim2.new(0, 20, 0, 20)

				local APIFrame = Creator.NewRoundFrame(10, "Squircle", {
					Size = UDim2.new(1, 0, 0, 44),
					ThemeTag = { ImageColor3 = "Text" },
					ImageTransparency = 1,
					Parent = DropdownFrame,
					AutomaticSize = "Y",
				}, {
					New("UISizeConstraint", {
						MinSize = Vector2.new(0, 44),
					}),
					New("UIListLayout", {
						FillDirection = "Horizontal",
						Padding = UDim.new(0, 10),
						VerticalAlignment = "Center",
					}),
					IconFrameSvc,
					New("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 8),
					}),
					New("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -30, 0, 0),
						AutomaticSize = "Y",
					}, {
						New("UIListLayout", {
							FillDirection = "Vertical",
							Padding = UDim.new(0, 2),
						}),
						New("TextLabel", {
							Text = i.Title or serviceDef.Name or tostring(i.Type),
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.05,
							TextSize = 14,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							TextXAlignment = "Left",
						}),
						New("TextLabel", {
							Text = i.Desc or "",
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.35,
							TextSize = 12.5,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							Visible = (i.Desc ~= nil and i.Desc ~= ""),
							TextXAlignment = "Left",
						}),
					}),
				}, true)

				Creator.AddSignal(APIFrame.MouseEnter, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 0.92 }):Play()
				end)
				Creator.AddSignal(APIFrame.MouseLeave, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 1 }):Play()
				end)
				Creator.AddSignal(APIFrame.MouseButton1Click, function()
					if serviceInstance.Copy then
						pcall(serviceInstance.Copy)
					end
					Config.ArkxiUI:Notify({
						Title = "Key System",
						Content = "Key link copied to clipboard.",
						Icon = "key",
					})
				end)
			end
		end

		Creator.AddSignal(ButtonFrame.MouseButton1Click, function()
			if not Opened then
				Tween(
					DropdownContainer,
					0.24,
					{ Size = UDim2.new(0, Width, 0, DropdownFrame.AbsoluteSize.Y + 2) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.24, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				Tween(
					DropdownContainer,
					0.2,
					{ Size = UDim2.new(0, Width, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			Opened = not Opened
		end)
	end

	local function handleSuccess(key)
		KeyDialog:Close()
		safeWriteFile((Config.Folder or "Temp") .. "/" .. tostring(Filename) .. ".key", tostring(key))
		task.wait(0.25)
		func(true)
	end

	local SubmitButton = CreateButton("Submit", "arrow-right", function()
		local key = tostring(EnteredKey or "")

		if Config.KeySystem.KeyValidator then
			local ok, isValid = pcall(Config.KeySystem.KeyValidator, key)
			if ok and isValid then
				if Config.KeySystem.SaveKey then
					handleSuccess(key)
				else
					KeyDialog:Close()
					task.wait(0.25)
					func(true)
				end
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = "Invalid key. Please verify and try again.",
					Icon = "triangle-alert",
				})
			end
		elseif not Config.KeySystem.API then
			local isKey = (type(Config.KeySystem.Key) == "table" and table.find(Config.KeySystem.Key, key) ~= nil)
				or (Config.KeySystem.Key == key)

			if isKey then
				if Config.KeySystem.SaveKey then
					handleSuccess(key)
				else
					KeyDialog:Close()
					task.wait(0.25)
					func(true)
				end
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = "Invalid key. Please check your key and try again.",
					Icon = "triangle-alert",
				})
			end
		else
			local isSuccess, result
			for _, service in next, Services do
				local success, res = pcall(service.Verify, key)
				if success and res then
					isSuccess, result = true, res
					break
				end
				result = res
			end

			if isSuccess then
				handleSuccess(key)
			else
				Config.ArkxiUI:Notify({
					Title = "Key System",
					Content = tostring(result or "Verification failed."),
					Icon = "triangle-alert",
				})
			end
		end
	end, "Primary", ButtonsContainer)

	if SubmitButton then
		SubmitButton.Size = UDim2.new(0, 0, 0, 44)
		SubmitButton.AutomaticSize = "X"
		SubmitButton.AnchorPoint = Vector2.new(1, 0.5)
		SubmitButton.Position = UDim2.new(1, 0, 0.5, 0)
	end

	KeyDialog:Open()
end

return KeySystem
