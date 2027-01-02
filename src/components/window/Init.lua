-- /* src/components/Window/Init.lua */

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local GuiService = cloneref(game:GetService("GuiService"))
local RunService = cloneref(game:GetService("RunService"))
local Players = cloneref(game:GetService("Players"))

local function GetCurrentCamera()
	return workspace.CurrentCamera
end

local function GetGuiTopInset()
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	return (ok and typeof(inset) == "Vector2" and inset.Y) or 0
end

local function GetLiveScale(arkxiUI)
	local s = arkxiUI and arkxiUI.UIScale
	if typeof(s) == "number" and s > 0 then
		return s
	end
	return 1
end

local function ValidateImageBytes(bytes)
	if type(bytes) ~= "string" or #bytes < 16 then
		return false
	end
	local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
	return (b1 == 0x89 and b2 == 0x50 and b3 == 0x4E and b4 == 0x47)
		or (b1 == 0xFF and b2 == 0xD8 and b3 == 0xFF)
		or (b1 == 0x47 and b2 == 0x49 and b3 == 0x46 and b4 == 0x38)
		or (bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP")
end

local Acrylic = require("../../utils/Acrylic/Init")

local Creator = require("../../modules/Creator")
local DynamicShapeModule = require("../../modules/DynamicShape")
local New = Creator.New
local Tween = Creator.Tween

--local UIComponents = require("../Components/UI.lua")
local CreateLabel = require("../ui/Label").New
local CreateButton = require("../ui/Button").New
local CreateScrollSlider = require("../ui/ScrollSlider").New
local Tag = require("../ui/Tag")

local ConfigManager = require("../../config/Init")

local Notified = false

local function normalizeDragStyle(style)
	local list = Creator.DragStyles
	if type(style) == "string" and type(list) == "table" then
		for _, valid in ipairs(list) do
			if valid == style then
				return valid
			end
		end
	end
	return "Off"
end

local function normalizeDensity(mode)
	if mode == "Compact" or mode == "Default" or mode == "Comfortable" then
		return mode
	end
	return "Default"
end

return function(Config)
	if Config.ArkxiUI and Config.ArkxiUI.DragStyles == nil then
		Config.ArkxiUI.DragStyles = Creator.DragStyles
	end

	if Config.Roundness ~= nil then
		DynamicShapeModule:SetRoundness(Config.Roundness)
	end
	local initialRoundness = DynamicShapeModule:GetRoundness()

	local isNewElements = Config.NewElements ~= false
	local densityMode = normalizeDensity(Config.Density)
	local densityPresets = {
		Compact = {
			Scale = 0.78,
			UIPadding = 9,
			Gap = 4,
			ElementPadding = isNewElements and 8 or 10,
			ElementInnerY = isNewElements and 4 or 0,
			MinRowHeightPC = 33,
			MinRowHeightTouch = 34,
		},
		Default = {
			Scale = 1.0,
			UIPadding = 12,
			Gap = 5,
			ElementPadding = isNewElements and 10 or 13,
			ElementInnerY = isNewElements and 5 or 0,
			MinRowHeightPC = 42,
			MinRowHeightTouch = 44,
		},
		Comfortable = {
			Scale = 1.25,
			UIPadding = 15,
			Gap = 6,
			ElementPadding = isNewElements and 13 or 16,
			ElementInnerY = isNewElements and 6 or 0,
			MinRowHeightPC = 53,
			MinRowHeightTouch = 55,
		},
	}
	local initialPreset = densityPresets[densityMode]

	local Window = {
		Title = Config.Title or "UI Library",
		Author = Config.Author,
		Icon = Config.Icon,
		IconSize = Config.IconSize or 22,
		IconThemed = Config.IconThemed,
		IconRadius = Config.IconRadius or 0,
		Folder = Config.Folder,
		Resizable = Config.Resizable ~= false,
		Background = Config.Background,
		BackgroundImageTransparency = Config.BackgroundImageTransparency or 0,
		ShadowTransparency = Config.ShadowTransparency or 0.6,
		User = Config.User or {},
		Footer = Config.Footer or {},
		Topbar = Config.Topbar or { Height = 52, ButtonsType = "Default" }, -- Default or Mac

		Size = Config.Size,

		MinSize = Config.MinSize or Vector2.new(560, 350),
		MaxSize = Config.MaxSize or Vector2.new(850, 560),

		TopBarButtonIconSize = Config.TopBarButtonIconSize,

		ToggleKey = Config.ToggleKey,
		ElementsRadius = Config.ElementsRadius,
		Radius = Config.Radius or 24,
		Transparent = Config.Transparent or false,
		HideSearchBar = Config.HideSearchBar ~= false,
		ScrollBarEnabled = Config.ScrollBarEnabled or false,
		SideBarWidth = Config.SideBarWidth or 200,
		Acrylic = Config.Acrylic or false,
		NewElements = Config.NewElements ~= false,
		IgnoreAlerts = Config.IgnoreAlerts or false,
		HidePanelBackground = Config.HidePanelBackground or false,
		AutoScale = Config.AutoScale ~= false,
		OpenButton = Config.OpenButton,
		DragFrameSize = 160,
		DragStyle = normalizeDragStyle(Config.DragStyle),
		DragStyles = Creator.DragStyles,

		Position = UDim2.new(0.5, 0, 0.5, 0),
		UICorner = 16, -- Window.Radius (16)
		Roundness = initialRoundness,
		Density = densityMode,
		DensityPresets = densityPresets,
		UIPadding = initialPreset.UIPadding,
		UIElements = {},
		CanDropdown = true,
		Closed = false,
		Parent = Config.Parent,
		Destroyed = false,
		IsFullscreen = false,
		CanResize = Config.Resizable ~= false,
		IsOpenButtonEnabled = true,

		CurrentConfig = nil,
		ConfigManager = nil,
		AcrylicPaint = nil,
		CurrentTab = nil,
		TabModule = nil,

		OnOpenCallback = nil,
		OnCloseCallback = nil,
		OnDestroyCallback = nil,

		IsPC = false,

		Gap = initialPreset.Gap,

		TopBarButtons = {},
		AllElements = {},

		ElementConfig = {},

		PendingFlags = {},

		IsToggleDragging = false,

		_densityListeners = {},
		_userScale = (Config.ArkxiUI and typeof(Config.ArkxiUI.UIScale) == "number" and Config.ArkxiUI.UIScale > 0) and Config.ArkxiUI.UIScale or 1,
		_fitScale = 1,
		_userPositioned = false,
		FitScale = 1,
	}

	Window.UICorner = Window.Radius

	Window.TopBarButtonIconSize = Window.TopBarButtonIconSize or (Window.Topbar.ButtonsType == "Mac" and 11 or 16)

	Window.ElementConfig = {
		UIPadding = initialPreset.ElementPadding,
		UICorner = Window.ElementsRadius or 12,
	}

	if Config.ArkxiUI then
		Config.ArkxiUI.Roundness = initialRoundness
	end

	local _windowCorners = {}
	local function trackWindowCorner(corner, baseRadius)
		if corner and type(baseRadius) == "number" and baseRadius > 0 and baseRadius < 99 then
			_windowCorners[#_windowCorners + 1] = { inst = corner, base = baseRadius }
		end
		return corner
	end
	local function scaledCornerRadius(baseRadius)
		return UDim.new(0, math.floor(baseRadius * (Window.Roundness or 1) + 0.5))
	end
	local function applyWindowCornerRadius(mult)
		local r = (type(mult) == "number" and mult == mult and mult ~= math.huge and mult ~= -math.huge) and mult or DynamicShapeModule:GetRoundness()
		Window.Roundness = r
		if Config.ArkxiUI then
			Config.ArkxiUI.Roundness = r
		end
		for i = #_windowCorners, 1, -1 do
			local item = _windowCorners[i]
			local corner = item and item.inst
			local base = item and item.base
			if corner and type(base) == "number" and base > 0 and base < 99 then
				local ok = pcall(function()
					corner.CornerRadius = UDim.new(0, math.floor(base * r + 0.5))
				end)
				if not ok then
					table.remove(_windowCorners, i)
				end
			end
		end
	end

	local WindowSize = Window.Size or UDim2.new(0, 580, 0, 460)
	Window.Size = UDim2.new(
		WindowSize.X.Scale,
		math.clamp(WindowSize.X.Offset, Window.MinSize.X, Window.MaxSize.X),
		WindowSize.Y.Scale,
		math.clamp(WindowSize.Y.Offset, Window.MinSize.Y, Window.MaxSize.Y)
	)

	local function IsIgnoreGuiInset()
		local sg = Config.ArkxiUI and Config.ArkxiUI.ScreenGui
		if sg then
			local ok, val = pcall(function()
				return sg.IgnoreGuiInset
			end)
			if ok then
				return val == true
			end
		end
		return false
	end

	local function GetCenterPosition()
		local insetTop = IsIgnoreGuiInset() and GetGuiTopInset() or 0
		return UDim2.new(0.5, 0, 0.5, math.floor(insetTop * 0.5 + 0.5))
	end

	local function ComputeFitScale()
		if not Window.AutoScale then
			return 1
		end
		local cam = GetCurrentCamera()
		local vp = cam and cam.ViewportSize
		if not vp or vp.X <= 0 or vp.Y <= 0 then
			return 1
		end
		local winW = (Window.Size and Window.Size.X and Window.Size.X.Offset) or 0
		local winH = (Window.Size and Window.Size.Y and Window.Size.Y.Offset) or 0
		if winW <= 0 or winH <= 0 then
			return 1
		end
		local insetTop = GetGuiTopInset()
		local usableW = math.max(vp.X - 32, 260)
		local usableH = math.max(vp.Y - insetTop - 20, 220)
		return math.clamp(math.min(1, usableW / winW, usableH / winH), 0.55, 1)
	end

	local function GetTargetScale()
		return math.clamp((Window._userScale or 1) * (Window._fitScale or 1), 0.3, 2)
	end

	local function ApplyEffectiveScale(instant)
		local effective = GetTargetScale()
		Config.ArkxiUI.UIScale = effective
		Window.FitScale = Window._fitScale or 1
		if Creator.SetUIScale then
			Creator.SetUIScale(effective)
		else
			Creator.UIScale = effective
		end
		if Config.ArkxiUI.UIScaleObj then
			local reduced = Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)
			local dur = (instant or reduced) and 0 or 0.2
			if dur == 0 then
				if Creator.CancelTweens then
					Creator.CancelTweens(Config.ArkxiUI.UIScaleObj)
				end
				Config.ArkxiUI.UIScaleObj.Scale = effective
			else
				Tween(Config.ArkxiUI.UIScaleObj, dur, { Scale = effective }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		if Config.ArkxiUI.DropdownScaleObj then
			Config.ArkxiUI.DropdownScaleObj.Scale = effective
		end
		return effective
	end

	Window.Position = GetCenterPosition()

	if typeof(Window.Topbar) ~= "table" or next(Window.Topbar) == nil then
		Window.Topbar = { Height = 52, ButtonsType = "Default" }
	end

	if not RunService:IsStudio() and Window.Folder and type(writefile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
			if not isfolder("ArkxiUI/" .. Window.Folder) then makefolder("ArkxiUI/" .. Window.Folder) end
			if not isfolder("ArkxiUI/" .. Window.Folder .. "/assets") then makefolder("ArkxiUI/" .. Window.Folder .. "/assets") end
			if not isfolder(Window.Folder) then makefolder(Window.Folder) end
			if not isfolder(Window.Folder .. "/assets") then makefolder(Window.Folder .. "/assets") end
		end)
	end

	local UICorner = trackWindowCorner(New("UICorner", {
		CornerRadius = scaledCornerRadius(Window.UICorner),
	}), Window.UICorner)

	if Window.Folder then
		Window.ConfigManager = ConfigManager:Init(Window)
	end

	if Window.Acrylic then
		local AcrylicPaint, BlurModule = Acrylic.AcrylicPaint({ UseAcrylic = Window.Acrylic })

		Window.AcrylicPaint = AcrylicPaint
	end

	local ResizeGrip = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(1, -10, 1, -10),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Name = "Grip",
	}, {
		New("Frame", {
			Size = UDim2.new(0, 10, 0, 1.5),
			Position = UDim2.new(0.5, 1, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BackgroundTransparency = 0.72,
			ThemeTag = { BackgroundColor3 = "Icon" },
			Name = "Line1",
		}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
		New("Frame", {
			Size = UDim2.new(0, 5, 0, 1.5),
			Position = UDim2.new(0.5, 4, 0.5, 5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BackgroundTransparency = 0.72,
			ThemeTag = { BackgroundColor3 = "Icon" },
			Name = "Line2",
		}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
	})

	local ResizeHandle = New("Frame", {
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(1, -2, 1, -2),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 99,
		Active = true,
	}, {
		ResizeGrip,
	})

	local function setResizeGripTransparency(t)
		if ResizeGrip then
			if ResizeGrip:FindFirstChild("Line1") then
				Tween(ResizeGrip.Line1, 0.14, { BackgroundTransparency = t }):Play()
			end
			if ResizeGrip:FindFirstChild("Line2") then
				Tween(ResizeGrip.Line2, 0.14, { BackgroundTransparency = t }):Play()
			end
		end
	end
	local FullScreenIconData = Creator.Icon("expand")
	local FullScreenIcon = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1, -- .65
		ImageColor3 = Color3.new(0, 0, 0),
		ZIndex = 98,
		Active = false, -- true
	}, {
		New("ImageLabel", {
			Size = UDim2.new(0, 70, 0, 70),
			Image = FullScreenIconData and FullScreenIconData[1],
			ImageRectOffset = FullScreenIconData and FullScreenIconData[2] and FullScreenIconData[2].ImageRectPosition,
			ImageRectSize = FullScreenIconData and FullScreenIconData[2] and FullScreenIconData[2].ImageRectSize,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageTransparency = 1,
		}),
	})

	local FullScreenBlur = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1, -- .65
		ImageColor3 = Color3.new(0, 0, 0),
		ZIndex = 999,
		Active = false, -- true
	})

	-- local TabHighlight = Creator.NewRoundFrame(Window.UICorner-(Window.UIPadding/2), "Squircle", {
	--     Size = UDim2.new(1,0,0,0),
	--     ImageTransparency = .95,
	--     ThemeTag = {
	--         ImageColor3 = "Text",
	--     }
	-- })

	local SideBarFramePadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,Window.UIPadding/2),
		--PaddingLeft = UDim.new(0,4+(Window.UIPadding/2)),
		--PaddingRight = UDim.new(0,4+(Window.UIPadding/2)),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})
	local SideBarListLayout = New("UIListLayout", {
		SortOrder = "LayoutOrder",
		Padding = UDim.new(0, Window.Gap),
	})
	local SideBarPadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,4),
		PaddingLeft = UDim.new(0, Window.UIPadding / 2),
		PaddingRight = UDim.new(0, Window.UIPadding / 2),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})

	Window.UIElements.SideBar = New("ScrollingFrame", {
		Size = UDim2.new(
			1,
			Window.ScrollBarEnabled and -3 - (Window.UIPadding / 2) or 0,
			1,
			not Window.HideSearchBar and -34 - 12 or 0
		),
		Position = UDim2.new(0, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollingDirection = "Y",
		ClipsDescendants = true,
		VerticalScrollBarPosition = "Left",
	}, {
		New("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Size = UDim2.new(1, 0, 0, 0),
			Name = "Frame",
		}, {
			SideBarFramePadding,
			SideBarListLayout,
		}),
		SideBarPadding,
		--TabHighlight
	})

	Window.UIElements.SideBarContainer = New("Frame", {
		Size = UDim2.new(
			0,
			Window.SideBarWidth,
			1,
			Window.User.Enabled and -Window.Topbar.Height - 42 - (Window.UIPadding * 2) or -Window.Topbar.Height
		),
		Position = UDim2.new(0, 0, 0, Window.Topbar.Height),
		BackgroundTransparency = 1,
		Visible = true,
	}, {
		New("Frame", {
			Name = "Content",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, not Window.HideSearchBar and -39 - 6 - Window.UIPadding or -Window.UIPadding / 2),
			Position = UDim2.new(0, 0, 1, -Window.UIPadding / 2),
			AnchorPoint = Vector2.new(0, 1),
		}),
		Window.UIElements.SideBar,
	})

	if Window.ScrollBarEnabled then
		CreateScrollSlider(
			Window.UIElements.SideBar,
			Window.UIElements.SideBarContainer.Content,
			Window,
			3,
			Config.ArkxiUI
		)
	end

	local MainBarPadding = New("UIPadding", {
		--PaddingTop = UDim.new(0,Window.UIPadding/2),
		PaddingLeft = UDim.new(0, Window.UIPadding / 2),
		PaddingRight = UDim.new(0, Window.UIPadding / 2),
		PaddingBottom = UDim.new(0, Window.UIPadding / 2),
	})

	Window.UIElements.MainBar = New("Frame", {
		Size = UDim2.new(1, -Window.SideBarWidth, 1, -Window.Topbar.Height),
		Position = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "PanelBackground",
				ImageTransparency = "PanelBackgroundTransparency",
			},
			-- ImageColor3 = Color3.new(1,1,1),
			-- ImageTransparency = .95,
			ZIndex = 3,
			Name = "Background",
			Visible = not Window.HidePanelBackground,
		}),
		MainBarPadding,
	})

	local Blur = New("ImageLabel", { -- Shadow
		Image = "rbxassetid://8992230677",
		ThemeTag = {
			ImageColor3 = "WindowShadow",
			--ImageTransparency = "WindowShadowTransparency",
		},
		ImageTransparency = 1, -- .7
		Size = UDim2.new(1, 100, 1, 100),
		Position = UDim2.new(0, -100 / 2, 0, -100 / 2),
		ScaleType = "Slice",
		SliceCenter = Rect.new(99, 99, 99, 99),
		BackgroundTransparency = 1,
		ZIndex = -999999999999999,
		Name = "Blur",
	})

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		Window.IsPC = false
	elseif UserInputService.KeyboardEnabled then
		Window.IsPC = true
	else
		Window.IsPC = nil
	end

	--Window.IsPC = true

	-- local OpenButtonContainer = nil
	-- local OpenButton = nil
	-- local OpenButtonIcon = nil

	local UserIcon
	if Window.User then
		local function GetUserThumb()
			local okT, ImageId = pcall(function()
				return Players:GetUserThumbnailAsync(
					Window.User.Anonymous and 1 or Players.LocalPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size420x420
				)
			end)
			return (okT and ImageId) or ""
		end

		UserIcon = New("TextButton", {
			Size = UDim2.new(
				0,
				math.max(0, Window.SideBarWidth - (Window.UIPadding / 2)),
				0,
				42 + Window.UIPadding
			),
			Position = UDim2.new(0, Window.UIPadding / 2, 1, -(Window.UIPadding / 2)),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Visible = Window.User.Enabled or false,
		}, {
			Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "SquircleOutline", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Text",
				},
				ImageTransparency = 1, -- .85
				Name = "Outline",
			}, {
				New("UIGradient", {
					Rotation = 78,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255)),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.0, 0.1),
						NumberSequenceKeypoint.new(0.5, 1),
						NumberSequenceKeypoint.new(1.0, 0.1),
					}),
				}),
			}),
			Creator.NewRoundFrame(Window.UICorner - (Window.UIPadding / 2), "Squircle", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Text",
				},
				ImageTransparency = 1, -- .95
				Name = "UserIcon",
			}, {
				New("ImageLabel", {
					Image = GetUserThumb(),
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 42, 0, 42),
					ThemeTag = {
						BackgroundColor3 = "Text",
					},
					BackgroundTransparency = 0.93,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				}),
				New("Frame", {
					AutomaticSize = "XY",
					BackgroundTransparency = 1,
				}, {
					New("TextLabel", {
						Text = Window.User.Anonymous and "Anonymous" or Players.LocalPlayer.DisplayName,
						TextSize = 17,
						ThemeTag = {
							TextColor3 = "Text",
						},
						FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
						AutomaticSize = "Y",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -(42 / 2) - 6, 0, 0),
						TextTruncate = "AtEnd",
						TextXAlignment = "Left",
						Name = "DisplayName",
					}),
					New("TextLabel", {
						Text = Window.User.Anonymous and "anonymous" or Players.LocalPlayer.Name,
						TextSize = 15,
						TextTransparency = 0.6,
						ThemeTag = {
							TextColor3 = "Text",
						},
						FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
						AutomaticSize = "Y",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -(42 / 2) - 6, 0, 0),
						TextTruncate = "AtEnd",
						TextXAlignment = "Left",
						Name = "UserName",
					}),
					New("UIListLayout", {
						Padding = UDim.new(0, 4),
						HorizontalAlignment = "Left",
					}),
				}),
				New("UIListLayout", {
					Padding = UDim.new(0, Window.UIPadding),
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, Window.UIPadding / 2),
					PaddingRight = UDim.new(0, Window.UIPadding / 2),
				}),
			}),
		})

		function Window.User:Enable()
			Window.User.Enabled = true
			Tween(
				Window.UIElements.SideBarContainer,
				0.25,
				{ Size = UDim2.new(0, Window.SideBarWidth, 1, -Window.Topbar.Height - 42 - (Window.UIPadding * 2)) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			UserIcon.Visible = true
		end
		function Window.User:Disable()
			Window.User.Enabled = false
			Tween(
				Window.UIElements.SideBarContainer,
				0.25,
				{ Size = UDim2.new(0, Window.SideBarWidth, 1, -Window.Topbar.Height) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			UserIcon.Visible = false
		end
		function Window.User:SetAnonymous(v)
			if v ~= false then
				v = true
			end
			Window.User.Anonymous = v
			UserIcon.UserIcon.ImageLabel.Image = GetUserThumb()
			UserIcon.UserIcon.Frame.DisplayName.Text = v and "Anonymous" or Players.LocalPlayer.DisplayName
			UserIcon.UserIcon.Frame.UserName.Text = v and "anonymous" or Players.LocalPlayer.Name
		end

		if Window.User.Enabled then
			Window.User:Enable()
		else
			Window.User:Disable()
		end

		if Window.User.Callback then
			Creator.AddSignal(UserIcon.MouseButton1Click, function()
				Window.User.Callback()
			end)
			Creator.AddSignal(UserIcon.MouseEnter, function()
				Tween(UserIcon.UserIcon, 0.04, { ImageTransparency = 0.95 }):Play()
				Tween(UserIcon.Outline, 0.04, { ImageTransparency = 0.85 }):Play()
			end)
			Creator.AddSignal(UserIcon.InputEnded, function()
				Tween(UserIcon.UserIcon, 0.04, { ImageTransparency = 1 }):Play()
				Tween(UserIcon.Outline, 0.04, { ImageTransparency = 1 }):Play()
			end)
		end
	end

	local Outline1
	local Outline2

	local IsVideoBG = false
	local BGImage = nil

	local BGVideo = typeof(Window.Background) == "string" and string.match(Window.Background, "^video:(.+)") or nil

	local BGHttpImage = typeof(Window.Background) == "string"
			and not BGVideo
			and string.match(Window.Background, "^https?://.+")
		or nil

	local BGRobloxImage = typeof(Window.Background) == "string"
			and not BGVideo
			and string.match(Window.Background, "^rbxassetid://%d+")
		or nil

	local function GetImageExtension(url)
		if not url or typeof(url) ~= "string" then
			return ".png"
		end
		local cleanUrl = url:match("^([^?#]+)") or url
		local ext = cleanUrl:match("%.(%w+)$")
		if ext then
			ext = ext:lower()
			if ext == "jpg" or ext == "jpeg" or ext == "png" or ext == "webp" then
				return "." .. ext
			end
		end
		return ".png"
	end

	--print(GetImageExtension(BGImageUrl))

	if typeof(Window.Background) == "string" and BGVideo then
		IsVideoBG = true

		local resolvedVideo = BGVideo
		if string.find(BGVideo, "http") then
			local videoPath = (Window.Folder or "Temp") .. "/assets/." .. Creator.SanitizeFilename(BGVideo) .. ".webm"
			local hasFs = (type(isfile) == "function" and type(writefile) == "function" and type(getcustomasset) == "function")
			if hasFs then
				if not isfile(videoPath) then
					local success, result = pcall(function()
						local response = game.HttpGet and game:HttpGet(BGVideo)
							or (Creator.Request and Creator.Request({
								Url = BGVideo,
								Method = "GET",
								Headers = { ["User-Agent"] = "Roblox/Exploit" },
							}).Body)
						if type(response) == "string" and #response > 16 then
							writefile(videoPath, response)
						else
							error("empty video response")
						end
					end)
					if not success then
						warn("[ ArkxiUI.Window.Background ] Failed to download video: " .. tostring(result))
					end
				end

				local success, customAsset = pcall(function()
					return getcustomasset(videoPath)
				end)
				if success and typeof(customAsset) == "string" then
					resolvedVideo = customAsset
				else
					warn("[ ArkxiUI.Window.Background ] Failed to load custom asset: " .. tostring(customAsset))
					resolvedVideo = ""
				end
			else
				resolvedVideo = ""
			end
		end

		BGImage = New("VideoFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Video = resolvedVideo,
			Looped = true,
			Volume = 0,
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
		if resolvedVideo ~= "" then
			pcall(function()
				BGImage:Play()
			end)
		end
	elseif BGHttpImage then
		local imagePath = (Window.Folder or "Temp")
			.. "/assets/."
			.. Creator.SanitizeFilename(BGHttpImage)
			.. GetImageExtension(BGHttpImage)

		local resolvedAsset = ""
		local hasFs = (type(isfile) == "function" and type(writefile) == "function" and type(getcustomasset) == "function")
		if hasFs then
			if not isfile(imagePath) then
				local success, result = pcall(function()
					local response = game.HttpGet and game:HttpGet(BGHttpImage)
						or (Creator.Request and Creator.Request({
							Url = BGHttpImage,
							Method = "GET",
							Headers = { ["User-Agent"] = "Roblox/Exploit" },
						}).Body)

					local okBytes = (Config.ArkxiUI and Config.ArkxiUI.ValidateImageBytes and Config.ArkxiUI.ValidateImageBytes(response))
						or ValidateImageBytes(response)
					if not okBytes then
						error("invalid image bytes")
					end
					writefile(imagePath, response)
				end)

				if not success then
					warn("[ Window.Background ] Failed to download image: " .. tostring(result))
				end
			end

			if isfile(imagePath) then
				local success, customAsset = pcall(function()
					return getcustomasset(imagePath)
				end)
				if success and typeof(customAsset) == "string" then
					resolvedAsset = customAsset
				else
					warn("[ Window.Background ] Failed to load custom asset: " .. tostring(customAsset))
				end
			end
		end

		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = resolvedAsset,
			ImageTransparency = 0,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	elseif BGRobloxImage then
		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = BGRobloxImage,
			ImageTransparency = 0,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	elseif Window.Background then
		BGImage = New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = typeof(Window.Background) == "string" and Window.Background or "",
			ImageTransparency = 1,
			ScaleType = "Crop",
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
		})
	end

	local BottomDragFrame = Creator.NewRoundFrame(99, "Squircle", {
		ImageTransparency = 0.8,
		ImageColor3 = Color3.new(1, 1, 1),
		Size = UDim2.new(0, 0, 0, 4), -- 200
		Position = UDim2.new(0.5, 0, 1, 4),
		AnchorPoint = Vector2.new(0.5, 0),
	}, {
		New("TextButton", {
			Size = UDim2.new(1, 12, 1, 12),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Active = true,
			ZIndex = 99,
			Name = "Frame",
		}),
	})

	function createAuthor(text)
		return New("TextLabel", {
			Text = text,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			BackgroundTransparency = 1,
			TextTransparency = 0.35,
			AutomaticSize = "XY",
			Parent = Window.UIElements.Main and Window.UIElements.Main.Main.Topbar.Left.Title,
			TextXAlignment = "Left",
			TextSize = 13,
			LayoutOrder = 2,
			ThemeTag = {
				TextColor3 = "WindowTopbarAuthor",
			},
			Name = "Author",
		})
	end

	local WindowAuthor
	local WindowIcon

	if Window.Author then
		WindowAuthor = createAuthor(Window.Author)
	end

	local WindowTitle = New("TextLabel", {
		Text = Window.Title,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		AutomaticSize = "XY",
		Name = "Title",
		TextXAlignment = "Left",
		TextSize = 16,
		ThemeTag = {
			TextColor3 = "WindowTopbarTitle",
		},
	})

	Window.UIElements.Main = New("Frame", {
		Size = UDim2.new(Window.Size.X.Scale, Window.Size.X.Offset, 0, 0),
		Position = Window.Position,
		BackgroundTransparency = 1,
		Parent = Config.Parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = true,
		--GroupTransparency = 1,
	}, {
		Config.ArkxiUI.UIScaleObj,
		Window.AcrylicPaint and Window.AcrylicPaint.Frame or nil,
		Blur,
		Creator.NewRoundFrame(Window.UICorner, "Squircle", {
			ImageTransparency = 1, --  Window.Transparent and Config.ArkxiUI.TransparencyValue or 0,
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "Background",
			ThemeTag = {
				ImageColor3 = "WindowBackground",
			},
			--ZIndex = -9999,
		}, {
			BGImage,
			BottomDragFrame,
			ResizeHandle,
		}),
		--[[New("UIScale", {
			Scale = 0.89,
		}),]]
		--UIStroke,
		UICorner,
		FullScreenIcon,
		FullScreenBlur,
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Main",
			--GroupTransparency = 1,
			Visible = false,
			ZIndex = 97,
		}, {
			trackWindowCorner(New("UICorner", {
				CornerRadius = scaledCornerRadius(Window.UICorner),
			}), Window.UICorner),
			Window.UIElements.SideBarContainer,
			Window.UIElements.MainBar,

			UserIcon,

			Outline2,
			New("Frame", { -- Topbar
				Size = UDim2.new(1, 0, 0, Window.Topbar.Height),
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(50, 50, 50),
				Name = "Topbar",
			}, {
				Outline1,
				--[[New("Frame", { -- Outline
                    Size = UDim2.new(1,Window.UIPadding*2, 0, 1),
                    Position = UDim2.new(0,-Window.UIPadding, 1,Window.UIPadding-2),
                    BackgroundTransparency = 0.9,
                    BackgroundColor3 = Color3.fromHex(Config.Theme.Outline),
                }),]]
				New("Frame", { -- Topbar Left Side
					AutomaticSize = "X",
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Name = "Left",
				}, {
					New("UIListLayout", {
						Padding = UDim.new(0, Window.UIPadding + 4),
						SortOrder = "LayoutOrder",
						FillDirection = "Horizontal",
						VerticalAlignment = "Center",
					}),
					New("Frame", {
						AutomaticSize = "XY",
						BackgroundTransparency = 1,
						Name = "Title",
						Size = UDim2.new(0, 0, 1, 0),
						LayoutOrder = 2,
					}, {
						New("UIListLayout", {
							Padding = UDim.new(0, 0),
							SortOrder = "LayoutOrder",
							FillDirection = "Vertical",
							VerticalAlignment = "Center",
						}),
						WindowTitle,
						WindowAuthor,
					}),
					New("UIPadding", {
						PaddingLeft = UDim.new(0, 4),
					}),
				}),
				New("CanvasGroup", {
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Name = "Center",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					AutomaticSize = "Y",
					Visible = false,
				}, {
					--[[New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),]]
					New("ScrollingFrame", { -- Topbar Center Size
						Name = "Holder",
						BackgroundTransparency = 1,
						AutomaticSize = "Y",
						ScrollBarThickness = 0,
						ScrollingDirection = "X",
						AutomaticCanvasSize = "X",
						CanvasSize = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(1, 0, 1, 0),
						--AnchorPoint = Vector2.new(0, 0.5),
						--Position = UDim2.new(0, 0, 0.5, 0),
					}, {

						New("UIListLayout", {
							FillDirection = "Horizontal",
							VerticalAlignment = "Center",
							HorizontalAlignment = "Left",
							Padding = UDim.new(0, Window.UIPadding / 2),
						}),
					}),
				}),
				New("Frame", { -- Topbar Right Side -- Window.UIElements.Main.Main.Topbar.Right
					AutomaticSize = "XY",
					BackgroundTransparency = 1,
					Position = UDim2.new(Window.Topbar.ButtonsType == "Default" and 1 or 0, 0, 0.5, 0),
					AnchorPoint = Vector2.new(Window.Topbar.ButtonsType == "Default" and 1 or 0, 0.5),
					Name = "Right",
				}, {
					New("UIListLayout", {
						Padding = UDim.new(0, Window.Topbar.ButtonsType == "Default" and 9 or 0),
						FillDirection = "Horizontal",
						SortOrder = "LayoutOrder",
					}),
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, Window.UIPadding),
					PaddingLeft = UDim.new(
						0,
						Window.Topbar.ButtonsType == "Default" and Window.UIPadding or Window.UIPadding - 2
					),
					PaddingRight = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, Window.UIPadding),
				}),
			}),
		}),
	})

	Creator.AddSignal(Window.UIElements.Main.Main.Topbar.Left:GetPropertyChangedSignal("AbsoluteSize"), function()
		local liveScale = GetLiveScale(Config.ArkxiUI)
		local LeftWidth = 0
		local RightWidth = Window.UIElements.Main.Main.Topbar.Right.UIListLayout.AbsoluteContentSize.X
			/ liveScale

		LeftWidth = Window.UIElements.Main.Main.Topbar.Left.AbsoluteSize.X / liveScale
		if Window.Topbar.ButtonsType ~= "Default" then
			LeftWidth = LeftWidth + RightWidth + Window.UIPadding - 4
		end

		Window.UIElements.Main.Main.Topbar.Center.Position =
			UDim2.new(0, LeftWidth + (Window.UIPadding / liveScale), 0.5, 0)
		Window.UIElements.Main.Main.Topbar.Center.Size = UDim2.new(
			1,
			-LeftWidth
				- (Window.UIPadding / liveScale)
				- (Window.Topbar.ButtonsType == "Default" and RightWidth + Window.UIPadding or 0),
			1,
			0
		)
	end)

	if Window.Topbar.ButtonsType ~= "Default" then
		Creator.AddSignal(Window.UIElements.Main.Main.Topbar.Right:GetPropertyChangedSignal("AbsoluteSize"), function()
			local liveScale = GetLiveScale(Config.ArkxiUI)
			Window.UIElements.Main.Main.Topbar.Left.Position = UDim2.new(
				0,
				(Window.UIElements.Main.Main.Topbar.Right.AbsoluteSize.X / liveScale) + Window.UIPadding - 4,
				0,
				0
			)
		end)
	end

	local function buildTopbarFallbackGlyph(iconName, color3, isMac)
		local sz = isMac and 7 or 12
		if iconName == "minus" then
			return New("Frame", {
				Size = UDim2.new(0, sz, 0, isMac and 1.5 or 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = color3,
				ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				Name = "FallbackGlyph",
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		elseif iconName == "x" then
			local g = New("Frame", {
				Size = UDim2.new(0, sz, 0, sz),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("Frame", {
					Size = UDim2.new(0, sz + 1, 0, isMac and 1.5 or 1.8),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = 45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
				New("Frame", {
					Size = UDim2.new(0, sz + 1, 0, isMac and 1.5 or 1.8),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = -45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
			return g
		elseif iconName == "maximize" or iconName == "minimize" then
			local sq = isMac and 6 or 10
			return New("Frame", {
				Size = UDim2.new(0, sq, 0, sq),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 2) }),
				New("UIStroke", {
					Thickness = isMac and 1.2 or 1.6,
					Color = color3,
					ThemeTag = not isMac and { Color = "WindowTopbarButtonIcon" } or nil,
				}),
			})
		elseif iconName == "search" then
			return New("Frame", {
				Size = UDim2.new(0, 14, 0, 14),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Name = "FallbackGlyph",
			}, {
				New("Frame", {
					Size = UDim2.new(0, 9, 0, 9),
					Position = UDim2.new(0, 1, 0, 1),
					BackgroundTransparency = 1,
				}, {
					New("UICorner", { CornerRadius = UDim.new(1, 0) }),
					New("UIStroke", {
						Thickness = 1.6,
						Color = color3,
						ThemeTag = not isMac and { Color = "WindowTopbarButtonIcon" } or nil,
					}),
				}),
				New("Frame", {
					Size = UDim2.new(0, 5, 0, 1.6),
					Position = UDim2.new(0, 8, 0, 10),
					Rotation = 45,
					BorderSizePixel = 0,
					BackgroundColor3 = color3,
					ThemeTag = not isMac and { BackgroundColor3 = "WindowTopbarButtonIcon" } or nil,
				}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
		end
		return nil
	end

	function Window:CreateTopbarButton(Name, Icon, Callback, LayoutOrder, IconThemed, Color, IconSize)
		local isDefault = Window.Topbar.ButtonsType == "Default"
		local IconFrame = Creator.Image(
			Icon,
			Icon,
			0,
			Window.Folder,
			"WindowTopbarIcon",
			isDefault and true or false,
			IconThemed,
			"WindowTopbarButtonIcon"
		)
		IconFrame.Size = isDefault
				and UDim2.new(0, IconSize or Window.TopBarButtonIconSize, 0, IconSize or Window.TopBarButtonIconSize)
			or UDim2.new(0, 0, 0, 0)
		IconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		IconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		if IconFrame:FindFirstChild("ImageLabel") then
			IconFrame.ImageLabel.ImageTransparency = isDefault and 0 or 1
			if not isDefault then
				IconFrame.ImageLabel.ImageColor3 = Creator.GetTextColorForHSB(Color or Color3.fromHex("#A1A1AA"))
			end
		end

		local imgLbl = IconFrame:FindFirstChild("ImageLabel")
		local needsFallback = (not imgLbl) or (imgLbl.Image == nil) or (imgLbl.Image == "")
		local fallbackGlyph = nil
		if needsFallback then
			fallbackGlyph = buildTopbarFallbackGlyph(
				Icon,
				isDefault and Color3.fromHex("#F5F5F7") or Creator.GetTextColorForHSB(Color or Color3.fromHex("#A1A1AA")),
				not isDefault
			)
			if fallbackGlyph then
				fallbackGlyph.ZIndex = 10000
				IconFrame.Visible = false
			end
		end

		local visualSize = isDefault and math.min(math.max(Window.Topbar.Height - 16, 32), 38) or 14
		local hitSize = isDefault and 44 or 24

		local Button = Creator.NewRoundFrame(
			isDefault and math.max(8, Window.UICorner - (Window.UIPadding / 2) - 4) or 999,
			"Squircle",
			{
				Size = UDim2.new(0, visualSize, 0, visualSize),
				LayoutOrder = LayoutOrder or 999,
				ZIndex = 9999,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ImageColor3 = not isDefault and (Color or Color3.fromHex("#A1A1AA")) or nil,
				ThemeTag = isDefault and {
					ImageColor3 = "Text",
				} or nil,
				ImageTransparency = isDefault and 1 or 0,
			},
			{
				IconFrame,
				fallbackGlyph,
				New("UIScale", {
					Scale = 1,
				}),
			},
			true
		)

		local HitProxy = isDefault and New("TextButton", {
			Size = UDim2.new(0, hitSize, 0, hitSize),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 10000,
			AutoButtonColor = false,
		}) or nil

		local ButtonContainer = New("Frame", {
			Size = UDim2.new(0, isDefault and 38 or 24, 0, isDefault and 38 or 24),
			BackgroundTransparency = 1,
			Parent = Window.UIElements.Main.Main.Topbar.Right,
			LayoutOrder = LayoutOrder or 999,
		}, {
			Button,
			HitProxy,
		})

		Window.TopBarButtons[100 - LayoutOrder] = {
			Name = Name,
			Object = ButtonContainer,
		}

		local clickTarget = HitProxy or Button
		Creator.AddSignal(clickTarget.MouseButton1Click, function()
			if Callback then
				Callback()
			end
		end)
		Creator.AddSignal(clickTarget.MouseEnter, function()
			if isDefault then
				Tween(Button, 0.14, { ImageTransparency = 0.90 }):Play()
			else
				if fallbackGlyph then
					fallbackGlyph.Visible = true
				end
				if imgLbl then
					Tween(imgLbl, 0.1, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
				Tween(IconFrame, 0.1, {
					Size = UDim2.new(
						0,
						IconSize or Window.TopBarButtonIconSize,
						0,
						IconSize or Window.TopBarButtonIconSize
					),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end)

		Creator.AddSignal(clickTarget.MouseButton1Down, function()
			Tween(Button.UIScale, 0.16, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end)

		Creator.AddSignal(clickTarget.MouseLeave, function()
			if isDefault then
				Tween(Button, 0.1, { ImageTransparency = 1 }):Play()
			else
				if imgLbl then
					Tween(imgLbl, 0.1, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
				Tween(
					IconFrame,
					0.1,
					{ Size = UDim2.new(0, 0, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
			end
		end)

		Creator.AddSignal(clickTarget.InputEnded, function()
			Tween(Button.UIScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut):Play()
		end)

		return Button
	end

	function Window.Topbar:Button(ButtonConfig)
		return Window:CreateTopbarButton(
			ButtonConfig.Name,
			ButtonConfig.Icon,
			ButtonConfig.Callback,
			ButtonConfig.LayoutOrder or 0,
			ButtonConfig.IconThemed,
			ButtonConfig.Color,
			ButtonConfig.IconSize
		)
	end

	-- local Dragged = false

	pcall(function()
		BottomDragFrame:SetAttribute("NoDragFade", true)
		if BottomDragFrame.Frame then BottomDragFrame.Frame:SetAttribute("NoDragFade", true) end
		ResizeHandle:SetAttribute("NoDragFade", true)
	end)

	local WindowDragModule = Creator.Drag(
		Window.UIElements.Main,
		{ Window.UIElements.Main.Main.Topbar, BottomDragFrame.Frame },
		function(dragging, frame, targetPos) -- On drag
			if not Window.Closed then
				if dragging then
					Window._userPositioned = true
				end
				if dragging and frame == BottomDragFrame.Frame then
					Tween(BottomDragFrame, 0.1, { ImageTransparency = 0.35 }):Play()
				else
					Tween(BottomDragFrame, 0.2, { ImageTransparency = 0.8 }):Play()
				end
				Window.Position = targetPos or Window.UIElements.Main.Position
				Window.Dragging = dragging
			end
		end,
		{ Enabled = true, BackgroundAlpha = 0.56, ContentAlpha = 0.44, Duration = 0.16, RestoreDuration = 0.22, DragStyle = Window.DragStyle }
	)

	function Window:SetDragStyle(style)
		local normalized = normalizeDragStyle(style)
		Window.DragStyle = normalized
		if WindowDragModule and WindowDragModule.SetStyle then
			normalized = WindowDragModule:SetStyle(normalized)
			Window.DragStyle = normalized
		end
		return normalized
	end

	function Window:_syncWindowRoundness(value)
		applyWindowCornerRadius(value)
		return Window.Roundness
	end

	function Window:SetRoundness(multiplier)
		local value = DynamicShapeModule:SetRoundness(multiplier)
		applyWindowCornerRadius(value)
		return value
	end
	Window.SetCornerRadius = Window.SetRoundness

	function Window:GetRoundness()
		return DynamicShapeModule:GetRoundness()
	end
	Window.GetCornerRadius = Window.GetRoundness

	function Window:SetDensity(mode)
		local normalized = normalizeDensity(mode)
		local preset = Window.DensityPresets[normalized] or Window.DensityPresets.Default
		Window.Density = normalized
		Window.UIPadding = preset.UIPadding
		Window.Gap = preset.Gap
		if Window.ElementConfig then
			Window.ElementConfig.UIPadding = preset.ElementPadding
		end

		if SideBarListLayout then
			SideBarListLayout.Padding = UDim.new(0, preset.Gap)
		end
		if SideBarFramePadding then
			SideBarFramePadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end
		if SideBarPadding then
			SideBarPadding.PaddingLeft = UDim.new(0, preset.UIPadding / 2)
			SideBarPadding.PaddingRight = UDim.new(0, preset.UIPadding / 2)
			SideBarPadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end
		if MainBarPadding then
			MainBarPadding.PaddingLeft = UDim.new(0, preset.UIPadding / 2)
			MainBarPadding.PaddingRight = UDim.new(0, preset.UIPadding / 2)
			MainBarPadding.PaddingBottom = UDim.new(0, preset.UIPadding / 2)
		end

		local listeners = Window._densityListeners
		if type(listeners) == "table" then
			local snapshot = {}
			for key, fn in pairs(listeners) do
				if type(fn) == "function" then
					snapshot[#snapshot + 1] = { key = key, fn = fn }
				end
			end
			for i = 1, #snapshot do
				local item = snapshot[i]
				local ok = pcall(item.fn, preset, normalized)
				if not ok then
					listeners[item.key] = nil
				end
			end
		end

		return normalized
	end

	function Window:GetDensity()
		return Window.Density
	end

	if not IsVideoBG and Window.Background and typeof(Window.Background) == "table" then
		local BackgroundGradient = New("UIGradient")
		for key, value in next, Window.Background do
			BackgroundGradient[key] = value
		end

		Window.UIElements.BackgroundGradient = Creator.NewRoundFrame(Window.UICorner, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Parent = Window.UIElements.Main.Background,
			ImageTransparency = Window.Transparent and Config.ArkxiUI.TransparencyValue or 0,
		}, {
			BackgroundGradient,
		})
	end

	-- local blur = require("../Blur")

	-- blur.new(Window.UIElements.Main.Background, {
	--     Corner = Window.UICorner
	-- })

	--Creator.Blur(Window.UIElements.Main.Background)
	-- local OpenButtonDragModule

	-- if not Window.IsPC then
	--     OpenButtonDragModule = Creator.Drag(OpenButtonContainer)
	-- end

	Window.OpenButtonMain = require("./Openbutton").New(Window)

	task.spawn(function()
		if Window.Icon then
			local WindowIconContainer = New("Frame", {
				Size = UDim2.new(0, 22, 0, 22),
				BackgroundTransparency = 1,
				Parent = Window.UIElements.Main.Main.Topbar.Left,
			})

			WindowIcon = Creator.Image(
				Window.Icon,
				Window.Title,
				Window.IconRadius,
				Window.Folder,
				"Window",
				true,
				Window.IconThemed,
				"WindowTopbarIcon"
			)
			WindowIcon.Parent = WindowIconContainer
			WindowIcon.Size = UDim2.new(0, Window.IconSize, 0, Window.IconSize)
			WindowIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
			WindowIcon.AnchorPoint = Vector2.new(0.5, 0.5)

			Window.OpenButtonMain:SetIcon(Window.Icon)

			-- if Creator.Icon(tostring(Window.Icon)) and Creator.Icon(tostring(Window.Icon))[1] then
			--     -- ImageLabel.Image = Creator.Icon(Window.Icon)[1]
			--     -- ImageLabel.ImageRectOffset = Creator.Icon(Window.Icon)[2].ImageRectPosition
			--     -- ImageLabel.ImageRectSize = Creator.Icon(Window.Icon)[2].ImageRectSize
			--     -- OpenButtonIcon.Image = Creator.Icon(Window.Icon)[1]
			--     -- OpenButtonIcon.ImageRectOffset = Creator.Icon(Window.Icon)[2].ImageRectPosition
			--     -- OpenButtonIcon.ImageRectSize = Creator.Icon(Window.Icon)[2].ImageRectSize

			-- end
			-- end
		else
			Window.OpenButtonMain:SetIcon(Window.Icon)
			--OpenButtonIcon.Visible = false
		end
	end)

	function Window:SetToggleKey(keycode)
		Window.ToggleKey = keycode
	end

	function Window:SetTitle(text)
		Window.Title = text
		WindowTitle.Text = text
	end

	function Window:SetAuthor(text)
		Window.Author = text
		if not WindowAuthor then
			WindowAuthor = createAuthor(Window.Author)
		end

		WindowAuthor.Text = text
	end

	function Window:SetSize(size)
		if typeof(size) == "UDim2" then
			Window.Size = size

			Tween(Window.UIElements.Main, 0.08, { Size = size }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			if not Window.IsFullscreen and Window.AutoScale then
				Window._fitScale = ComputeFitScale()
				ApplyEffectiveScale(false)
			end
		end
	end

	function Window:SetBackgroundImage(id)
		if BGImage and BGImage:IsA("ImageLabel") then
			BGImage.Image = id
		elseif Window.UIElements.Main and Window.UIElements.Main.Background:FindFirstChildOfClass("ImageLabel") then
			Window.UIElements.Main.Background:FindFirstChildOfClass("ImageLabel").Image = id
		end
	end
	function Window:SetBackgroundImageTransparency(v)
		if BGImage and BGImage:IsA("ImageLabel") then
			BGImage.ImageTransparency = math.floor(v * 10 + 0.5) / 10
		end
		Window.BackgroundImageTransparency = math.floor(v * 10 + 0.5) / 10
	end

	function Window:SetBackgroundTransparency(v)
		local rounded = math.floor(tonumber(v) * 10 + 0.5) / 10
		Config.ArkxiUI.TransparencyValue = rounded
		Window:ToggleTransparency(rounded > 0)
	end

	local CurrentPos
	local CurrentSize
	local iconCopy = Creator.Icon("minimize")
	local iconSquare = Creator.Icon("maximize")

	local FullscreenButton = Window:CreateTopbarButton(
		"Fullscreen",
		Window.Topbar.ButtonsType == "Mac" and "rbxassetid://127426072704909" or "maximize",
		function()
			Window:ToggleFullscreen()
		end,
		(Window.Topbar.ButtonsType == "Default" and 998 or 999),
		true,
		Color3.fromHex("#A1A1AA"),
		Window.Topbar.ButtonsType == "Mac" and 9 or nil
	)

	local function SetSize(isAnimation)
		local liveScale = GetLiveScale(Config.ArkxiUI)
		local topInset = GetGuiTopInset()
		local screenSize = Config.ArkxiUI.ScreenGui.AbsoluteSize
		local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.35
		Tween(Window.UIElements.Main, dur, {
			Size = not Window.IsFullscreen and CurrentSize or UDim2.new(
				0,
				math.max(240, (screenSize.X - 20) / liveScale),
				0,
				math.max(200, (screenSize.Y - topInset - 24) / liveScale)
			),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		Tween(
			Window.UIElements.Main,
			dur,
			{ Position = not Window.IsFullscreen and CurrentPos or UDim2.new(0.5, 0, 0.5, topInset * 0.5) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
	end

	function Window:ToggleFullscreen()
		local isFullscreen = Window.IsFullscreen
		-- Creator.SetDraggable(isFullscreen)
		WindowDragModule:Set(isFullscreen)

		if not isFullscreen then
			CurrentPos = Window.UIElements.Main.Position
			CurrentSize = Window.UIElements.Main.Size

			Window.CanResize = false
		else
			if Window.Resizable then
				Window.CanResize = true
			end
		end

		Window.IsFullscreen = not isFullscreen

		SetSize(true)
	end

	Creator.AddSignal(Config.ArkxiUI.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if Window.IsFullscreen then
			SetSize()
		end
	end)

	Window:CreateTopbarButton("Search", "search", function()
		if Window.OpenCommandPalette then
			Window:OpenCommandPalette()
		end
	end, (Window.Topbar.ButtonsType == "Default" and 996 or 997), true, Color3.fromHex("#A1A1AA"))

	Window:CreateTopbarButton("Minimize", "minus", function()
		if Window.Close then
			Window:Close()
		end
		-- task.spawn(function()
		--     task.wait(.3)
		--     if not Window.IsPC and Window.IsOpenButtonEnabled then
		--         -- OpenButtonContainer.Visible = true
		--         --Window.OpenButtonMain:Visible(true)
		--     end
		-- end)

		-- local NotifiedText = Window.IsPC and "Press " .. Window.ToggleKey.Name .. " to open the Window" or "Click the Button to open the Window"

		-- if not Window.IsOpenButtonEnabled then
		--     Notified = true
		-- end
		-- if not Notified then
		--     Notified = not Notified
		--     Config.ArkxiUI:Notify({
		--         Title = "Minimize",
		--         Content = "You've closed the Window. " .. NotifiedText,
		--         Icon = "eye-off",
		--         Duration = 5,
		--     })
		-- end
	end, (Window.Topbar.ButtonsType == "Default" and 997 or 998), nil, Color3.fromHex("#D4D4D8"))

	function Window:OnOpen(func)
		Window.OnOpenCallback = func
	end
	function Window:OnClose(func)
		Window.OnCloseCallback = func
	end
	function Window:OnDestroy(func)
		Window.OnDestroyCallback = func
	end

	if Config.ArkxiUI.UseAcrylic then
		Window.AcrylicPaint.AddParent(Window.UIElements.Main)
	end

	function Window:SetIconSize(Size)
		local NewSize
		if typeof(Size) == "number" then
			NewSize = UDim2.new(0, Size, 0, Size)
			Window.IconSize = Size
		elseif typeof(Size) == "UDim2" then
			NewSize = Size
			Window.IconSize = Size.X.Offset
		end

		if WindowIcon then
			WindowIcon.Size = NewSize
		end
	end

	local openToken = 0
	local resizeEndConn = nil
	local destroyedExecuted = false

	function Window:SetMaterialProfile(name)
		Window.MaterialProfile = name
		if Config.ArkxiUI and Config.ArkxiUI.SetMaterialProfile then
			return Config.ArkxiUI:SetMaterialProfile(name)
		end
		return nil
	end

	function Window:Open()
		if Window.Destroyed then
			return
		end
		openToken = openToken + 1
		local myToken = openToken
		task.spawn(function()
			if Window.OnOpenCallback then
				task.spawn(function()
					Creator.SafeCallback(Window.OnOpenCallback)
				end)
			end

			task.wait(0.04)
			if Window.Destroyed or myToken ~= openToken then
				return
			end
			Window.Closed = false

			local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.26
			if not Window.IsFullscreen and Window.AutoScale then
				Window._fitScale = ComputeFitScale()
				Window.FitScale = Window._fitScale
			end
			local targetScale = GetTargetScale()
			Config.ArkxiUI.UIScale = targetScale
			if Creator.SetUIScale then
				Creator.SetUIScale(targetScale)
			else
				Creator.UIScale = targetScale
			end
			if Config.ArkxiUI.DropdownScaleObj then
				Config.ArkxiUI.DropdownScaleObj.Scale = targetScale
			end
			local winScale = Config.ArkxiUI.UIScaleObj or Window.UIElements.Main:FindFirstChildOfClass("UIScale")
			if not winScale then
				winScale = New("UIScale", { Parent = Window.UIElements.Main, Scale = targetScale })
			end
			Window.UIElements.Main.Size = Window.Size
			if not Window.IsFullscreen and not Window._userPositioned then
				local centerPos = GetCenterPosition()
				Window.Position = centerPos
				Window.UIElements.Main.Position = centerPos
			end
			winScale.Scale = dur == 0 and targetScale or (targetScale * 0.94)
			Tween(winScale, dur, { Scale = targetScale }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

			if Window.UIElements.BackgroundGradient then
				Tween(Window.UIElements.BackgroundGradient, 0.2, {
					ImageTransparency = 0,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end

			-- Respect active MaterialProfile/AcrylicEngine GlassAlpha instead of competing TransparencyValue tween
			if not (Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine) then
				Window.UIElements.Main.Background.ImageTransparency = 1
				local targetBgAlpha = (Window.Transparent and Config.ArkxiUI and Config.ArkxiUI.TransparencyValue) or 0
				Tween(Window.UIElements.Main.Background, 0.3, {
					ImageTransparency = targetBgAlpha,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out):Play()
			end

			if BGImage then
				if BGImage:IsA("VideoFrame") then
					BGImage.Visible = true
				else
					Tween(BGImage, 0.2, {
						ImageTransparency = Window.BackgroundImageTransparency,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
				end
			end

			if Window.OpenButtonMain and Window.IsOpenButtonEnabled then
				if Window.OpenButtonMain.MorphRestore then
					Window.OpenButtonMain:MorphRestore()
				else
					Window.OpenButtonMain:Visible(false)
				end
			end

			Tween(
				Blur,
				0.25,
				{ ImageTransparency = Window.ShadowTransparency },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()

			Tween(
				BottomDragFrame,
				0.35,
				{ Size = UDim2.new(0, Window.DragFrameSize, 0, 4), ImageTransparency = 0.8 },
				Enum.EasingStyle.Exponential,
				Enum.EasingDirection.Out
			):Play()
			WindowDragModule:Set(true)

			if Window.Resizable then
				local cam = GetCurrentCamera()
				local vpX = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
				local compact = vpX < 640
				ResizeHandle.Visible = not compact
				setResizeGripTransparency(compact and 1 or 0.72)
				Window.CanResize = not compact
			end

			Window.CanDropdown = true
			Window.UIElements.Main.Visible = true
			Window.UIElements.Main:WaitForChild("Main").Visible = true

			-- Respect user acrylic preference: only restore visibility, NEVER force-enable acrylic!
			if Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine and Window.Acrylic ~= false then
				Config.ArkxiUI.AcrylicEngine:SetVisible(true)
			end
		end)
	end
	function Window:Close()
		if Window.Destroyed then
			return { Destroy = function() end }
		end

		openToken = openToken + 1
		local myToken = openToken
		local Close = {}

		if Window.OnCloseCallback then
			task.spawn(function()
				Creator.SafeCallback(Window.OnCloseCallback)
			end)
		end

		if Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine then
			Config.ArkxiUI.AcrylicEngine:SetVisible(false)
		end

		if Window.UIElements.Main and Window.UIElements.Main:FindFirstChild("Main") then
			Window.UIElements.Main.Main.Visible = false
		end

		Window.CanDropdown = false
		Window.Closed = true

		local dur = (Config.ArkxiUI and (Config.ArkxiUI.ReducedMotion or Config.ArkxiUI.ReducedMotionEnabled)) and 0 or 0.20
		local targetScale = GetTargetScale()
		local winScale = Config.ArkxiUI.UIScaleObj or Window.UIElements.Main:FindFirstChildOfClass("UIScale")
		if winScale then
			Tween(winScale, dur, { Scale = targetScale * 0.94 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		else
			Tween(Window.UIElements.Main, dur, {
				Size = UDim2.new(Window.Size.X.Scale, Window.Size.X.Offset, 0, 0),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		end
		if Window.UIElements.BackgroundGradient then
			Tween(Window.UIElements.BackgroundGradient, 0.18, {
				ImageTransparency = 1,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut):Play()
		end

		if not (Config.ArkxiUI and Config.ArkxiUI.AcrylicEngine) then
			Tween(Window.UIElements.Main.Background, 0.25, {
				ImageTransparency = 1,
			}, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut):Play()
		end

		if BGImage then
			if BGImage:IsA("VideoFrame") then
				BGImage.Visible = false
			else
				Tween(BGImage, 0.25, {
					ImageTransparency = 1,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
		end
		Tween(Blur, 0.22, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		Tween(
			BottomDragFrame,
			0.25,
			{ Size = UDim2.new(0, 0, 0, 4), ImageTransparency = 1 },
			Enum.EasingStyle.Exponential,
			Enum.EasingDirection.InOut
		):Play()
		setResizeGripTransparency(1)
		WindowDragModule:Set(false)
		Window.CanResize = false

		task.delay(dur + 0.02, function()
			if not Window.Closed or Window.Destroyed or myToken ~= openToken then
				return
			end

			Window.UIElements.Main.Visible = false

			-- Always show OpenPill if no ToggleKey is bound (even on PC) so user can reopen
			if Window.OpenButtonMain and Window.IsOpenButtonEnabled and (not Window.IsPC or not Window.ToggleKey) then
				if Window.OpenButtonMain.MorphMinimize then
					Window.OpenButtonMain:MorphMinimize(Window.UIElements.Main.Position, Window.UIElements.Main.AbsoluteSize)
				else
					Window.OpenButtonMain:Visible(true)
				end
			end
		end)

		function Close:Destroy()
			if destroyedExecuted then
				return
			end
			destroyedExecuted = true
			Window.Destroyed = true
			openToken = openToken + 1
			Window._densityListeners = {}
			_windowCorners = {}

			if resizeEndConn then
				pcall(function()
					resizeEndConn:Disconnect()
				end)
				resizeEndConn = nil
			end

			if Window.OnDestroyCallback then
				Creator.SafeCallback(Window.OnDestroyCallback)
			end

			if Window.OpenButtonMain and Window.OpenButtonMain.Destroy then
				pcall(function()
					Window.OpenButtonMain:Destroy()
				end)
			end

			if WindowDragModule and WindowDragModule.Destroy then
				pcall(function()
					WindowDragModule:Destroy()
				end)
			end

			if Window.AcrylicPaint and Window.AcrylicPaint.Model then
				pcall(function()
					Window.AcrylicPaint.Model:Destroy()
				end)
			end

			task.delay(0.05, function()
				if Config.ArkxiUI then
					if Config.ArkxiUI.ScreenGui then
						pcall(function() Config.ArkxiUI.ScreenGui:Destroy() end)
					end
					if Config.ArkxiUI.NotificationGui then
						pcall(function() Config.ArkxiUI.NotificationGui:Destroy() end)
					end
					if Config.ArkxiUI.DropdownGui then
						pcall(function() Config.ArkxiUI.DropdownGui:Destroy() end)
					end
					if Config.ArkxiUI.TooltipGui then
						pcall(function() Config.ArkxiUI.TooltipGui:Destroy() end)
					end
				end
				Creator.DisconnectAll()
			end)
		end

		return Close
	end
	function Window:Destroy()
		return Window:Close():Destroy()
	end
	function Window:Toggle()
		if Window.Closed then
			Window:Open()
		else
			Window:Close()
		end
	end

	function Window:ToggleTransparency(Value)
		-- Config.Transparent = Value
		Window.Transparent = Value
		Config.ArkxiUI.Transparent = Value

		Window.UIElements.Main.Background.ImageTransparency = Value and Config.ArkxiUI.TransparencyValue or 0
		-- Window.UIElements.Main.Background.ImageLabel.ImageTransparency = Value and Config.ArkxiUI.TransparencyValue or 0
		--Window.UIElements.MainBar.Background.ImageTransparency = Value and 0.97 or 0.95
	end

	function Window:LockAll()
		for _, element in next, Window.AllElements do
			if element.Lock then
				element:Lock()
			end
		end
	end
	function Window:UnlockAll()
		for _, element in next, Window.AllElements do
			if element.Unlock then
				element:Unlock()
			end
		end
	end
	function Window:GetLocked()
		local LockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Locked then
				table.insert(LockedElements, element)
			end
		end

		return LockedElements
	end
	function Window:GetUnlocked()
		local UnlockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Locked == false then
				table.insert(UnlockedElements, element)
			end
		end

		return UnlockedElements
	end

	function Window:GetUIScale(v)
		return Config.ArkxiUI.UIScale
	end

	function Window:SetUIScale(v)
		Window._userScale = math.clamp(tonumber(v) or 1, 0.3, 2)
		ApplyEffectiveScale(false)
		return Window
	end

	function Window:SetToTheCenter()
		Window._userPositioned = false
		local centerPos = GetCenterPosition()
		Window.Position = centerPos
		Tween(
			Window.UIElements.Main,
			0.45,
			{ Position = centerPos },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		return Window
	end

	function Window:SetCurrentConfig(ConfigModule)
		Window.CurrentConfig = ConfigModule
	end

	do
		local vpConn = nil
		local function applyAutoScale(instant)
			local cam = GetCurrentCamera()
			if not cam or Window.Destroyed then
				return
			end
			local ViewportSize = cam.ViewportSize
			local compact = ViewportSize.X < 640
			ResizeHandle.Visible = Window.Resizable and not compact
			if Window.Resizable and not Window.IsFullscreen then
				Window.CanResize = not compact
			end

			if not Window.IsFullscreen then
				local newFit = ComputeFitScale()
				local prevFit = Window._fitScale or 1
				Window._fitScale = newFit
				Window.FitScale = newFit
				local targetEffective = GetTargetScale()
				local currentScale = Window:GetUIScale() or 1
				if instant or math.abs(newFit - prevFit) > 0.005 or math.abs(targetEffective - currentScale) > 0.005 then
					ApplyEffectiveScale(instant == true)
				end
				if not Window._userPositioned then
					local centerPos = GetCenterPosition()
					Window.Position = centerPos
					Window.UIElements.Main.Position = centerPos
				end
			end
		end

		local function bindCamera()
			if vpConn then
				pcall(function() vpConn:Disconnect() end)
				vpConn = nil
			end
			local cam = GetCurrentCamera()
			if cam then
				vpConn = Creator.AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
					applyAutoScale(false)
				end)
			end
			applyAutoScale(true)
		end

		bindCamera()
		Creator.AddSignal(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)
	end

	if Window.OpenButtonMain and Window.OpenButtonMain.Button then
		Creator.AddSignal(Window.OpenButtonMain.Button.TextButton.MouseButton1Click, function()
			-- OpenButtonContainer.Visible = false
			--Window.OpenButtonMain:Visible(false)
			Window:Open()
		end)
	end

	Creator.AddSignal(UserInputService.InputBegan, function(input, isProcessed)
		if isProcessed then
			return
		end

		if Window.ToggleKey then
			if input.KeyCode == Window.ToggleKey then
				Window:Toggle()
			end
		end
	end)

	task.spawn(function()
		--task.wait(1.38583)
		Window:Open()
	end)

	function Window:EditOpenButton(OpenButtonConfig)
		return Window.OpenButtonMain:Edit(OpenButtonConfig)
	end

	if Window.OpenButton and typeof(Window.OpenButton) == "table" then
		Window:EditOpenButton(Window.OpenButton)
	end

	local TabModuleMain = require("./Tab")
	local SectionModule = require("./Section")
	local TabModule = TabModuleMain.Init(Window, Config.ArkxiUI, Config.ArkxiUI.TooltipGui)
	TabModule:OnChange(function(t)
		Window.CurrentTab = t
	end)

	Window.TabModule = TabModule

	function Window:Tab(TabConfig)
		TabConfig.Parent = Window.UIElements.SideBar.Frame
		return TabModule.New(TabConfig, Config.ArkxiUI.UIScale)
	end
	Window.ArkxiTab = Window.Tab

	function Window:SelectTab(Tab)
		TabModule:SelectTab(Tab)
	end

	function Window:Section(SectionConfig)
		return SectionModule.New(
			SectionConfig,
			Window.UIElements.SideBar.Frame,
			Window.Folder,
			Config.ArkxiUI.UIScale,
			Window
		)
	end

	function Window:IsResizable(v)
		Window.Resizable = v
		Window.CanResize = v
	end

	function Window:SetPanelBackground(v)
		if typeof(v) == "boolean" then
			Window.HidePanelBackground = not v
			Window.UIElements.MainBar.Background.Visible = v

			if TabModule and TabModule.Containers then
				for _, Container in next, TabModule.Containers do
					local sf = Container:FindFirstChildOfClass("ScrollingFrame")
					local pad = sf and sf:FindFirstChildOfClass("UIPadding")
					if pad then
						local p = not Window.HidePanelBackground and 16 or 10
						pad.PaddingTop = UDim.new(0, p)
						pad.PaddingLeft = UDim.new(0, p)
						pad.PaddingRight = UDim.new(0, p)
						pad.PaddingBottom = UDim.new(0, p)
					end
				end
			end
		end
	end

	function Window:Divider()
		local Divider = New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0.5, 0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 0.9,
			ThemeTag = {
				BackgroundColor3 = "Text",
			},
		})
		local MainDivider = New("Frame", {
			Parent = Window.UIElements.SideBar.Frame,
			--AutomaticSize = "Y",
			Size = UDim2.new(1, -7, 0, 5),
			BackgroundTransparency = 1,
		}, {
			Divider,
		})

		return MainDivider
	end

	local DialogModule = require("./Dialog")
	function Window:Dialog(DialogConfig)
		local DialogTable = {
			Title = DialogConfig.Title or "Dialog",
			Width = DialogConfig.Width or 320,
			Content = DialogConfig.Content,
			Buttons = DialogConfig.Buttons or {},

			TextPadding = 14,
		}
		local Dialog = DialogModule.Create(false, "Dialog", Window, Config.ArkxiUI, Window.UIElements.Main.Main)

		Dialog.UIElements.Main.Size = UDim2.new(0, DialogTable.Width, 0, 0)

		local DialogTopColFrame = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = Dialog.UIElements.Main,
		}, {
			New("UIListLayout", {
				FillDirection = "Vertical",
				--HorizontalAlignment = "Center",
				Padding = UDim.new(0, Dialog.UIPadding),
			}),
		})

		local DialogTopRowFrame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = DialogTopColFrame,
		}, {
			New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, Dialog.UIPadding),
				VerticalAlignment = "Center",
			}),
			New("UIPadding", {
				PaddingTop = UDim.new(0, DialogTable.TextPadding / 2),
				PaddingLeft = UDim.new(0, DialogTable.TextPadding / 2),
				PaddingRight = UDim.new(0, DialogTable.TextPadding / 2),
			}),
		})

		local Icon
		if DialogConfig.Icon then
			Icon = Creator.Image(
				DialogConfig.Icon,
				DialogTable.Title .. ":" .. DialogConfig.Icon,
				0,
				Window.Folder,
				"Dialog",
				true,
				DialogConfig.IconThemed
			)
			Icon.Size = UDim2.new(0, 22, 0, 22)
			Icon.Parent = DialogTopRowFrame
		end

		Dialog.UIElements.UIListLayout = New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Vertical",
			HorizontalAlignment = "Left",
			VerticalFlex = "SpaceBetween",
			Parent = Dialog.UIElements.Main,
		})

		New("UISizeConstraint", {
			MinSize = Vector2.new(180, 20),
			MaxSize = Vector2.new(400, math.huge),
			Parent = Dialog.UIElements.Main,
		})

		Dialog.UIElements.Title = New("TextLabel", {
			Text = DialogTable.Title,
			TextSize = 20,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
			TextXAlignment = "Left",
			TextWrapped = true,
			RichText = true,
			Size = UDim2.new(1, Icon and -26 - Dialog.UIPadding or 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				TextColor3 = "Text",
			},
			BackgroundTransparency = 1,
			Parent = DialogTopRowFrame,
		})
		if DialogTable.Content then
			local Content = New("TextLabel", {
				Text = DialogTable.Content,
				TextSize = 18,
				TextTransparency = 0.4,
				TextWrapped = true,
				RichText = true,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				TextXAlignment = "Left",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				LayoutOrder = 2,
				ThemeTag = {
					TextColor3 = "Text",
				},
				BackgroundTransparency = 1,
				Parent = DialogTopColFrame,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, DialogTable.TextPadding / 2),
					PaddingRight = UDim.new(0, DialogTable.TextPadding / 2),
					PaddingBottom = UDim.new(0, DialogTable.TextPadding / 2),
				}),
			})
		end

		local ButtonsLayout = New("UIListLayout", {
			Padding = UDim.new(0, 6),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			HorizontalFlex = "Fill",
		})

		local ButtonsContent = New("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			AutomaticSize = "None",
			BackgroundTransparency = 1,
			Parent = Dialog.UIElements.Main,
			LayoutOrder = 4,
		}, {
			ButtonsLayout,
		})

		local Buttons = {}

		for _, Button in next, DialogTable.Buttons do
			local ButtonFrame =
				CreateButton(Button.Title, Button.Icon, Button.Callback, Button.Variant, ButtonsContent, Dialog, true)
			table.insert(Buttons, ButtonFrame)
			ButtonFrame.Size = UDim2.new(1, 0, 1, 0)
		end

		local function CheckButtonsOverflow()
			ButtonsLayout.FillDirection = Enum.FillDirection.Horizontal
			ButtonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			ButtonsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			ButtonsContent.AutomaticSize = Enum.AutomaticSize.None

			for _, button in ipairs(Buttons) do
				button.Size = UDim2.new(0, 0, 1, 0)
				button.AutomaticSize = Enum.AutomaticSize.X
			end

			wait()

			local totalWidth = ButtonsLayout.AbsoluteContentSize.X / Config.ArkxiUI.UIScale
			local parentWidth = ButtonsContent.AbsoluteSize.X / Config.ArkxiUI.UIScale

			if totalWidth > parentWidth then
				ButtonsLayout.FillDirection = Enum.FillDirection.Vertical
				ButtonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				ButtonsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
				ButtonsContent.AutomaticSize = Enum.AutomaticSize.Y

				for _, button in ipairs(Buttons) do
					button.Size = UDim2.new(1, 0, 0, 36)
					button.AutomaticSize = Enum.AutomaticSize.None
				end
			else
				local availableSpace = parentWidth - totalWidth
				if availableSpace > 0 then
					local smallestButton = nil
					local smallestWidth = math.huge

					for _, button in ipairs(Buttons) do
						local buttonWidth = button.AbsoluteSize.X / Config.ArkxiUI.UIScale
						if buttonWidth < smallestWidth then
							smallestWidth = buttonWidth
							smallestButton = button
						end
					end

					if smallestButton then
						smallestButton.Size = UDim2.new(0, smallestWidth + availableSpace, 1, 0)
						smallestButton.AutomaticSize = Enum.AutomaticSize.None
					end
				end
			end
		end

		-- Creator.AddSignal(Dialog.UIElements.Main:GetPropertyChangedSignal("AbsoluteSize"), CheckButtonsOverflow)
		-- CheckButtonsOverflow()

		-- wait()
		Dialog:Open()

		return Dialog
	end

	local ClickedClose = false

	Window:CreateTopbarButton("Close", "x", function()
		if not ClickedClose then
			if not Window.IgnoreAlerts then
				ClickedClose = true
				--Window:SetToTheCenter()
				Window:Dialog({
					--Icon = "trash-2",
					Title = "Close Window",
					Content = "Do you want to close this window? You will not be able to open it again.",
					Buttons = {
						{
							Title = "Cancel",
							--Icon = "chevron-left",
							Callback = function()
								ClickedClose = false
							end,
							Variant = "Secondary",
						},
						{
							Title = "Close Window",
							--Icon = "chevron-down",
							Callback = function()
								ClickedClose = false
								Window:Destroy()
							end,
							Variant = "Primary",
						},
					},
				})
			else
				Window:Destroy()
			end
		end
	end, (Window.Topbar.ButtonsType == "Default" and 999 or 997), nil, Color3.fromHex("#F5F5F7"))

	function Window:Tag(TagConfig)
		if Window.UIElements.Main.Main.Topbar.Center.Visible == false then
			Window.UIElements.Main.Main.Topbar.Center.Visible = true
		end
		TagConfig.Window = Window
		return Tag:New(TagConfig, Window.UIElements.Main.Main.Topbar.Center.Holder)
	end

	local CurResizeInput = Config.ArkxiUI.GenerateGUID()
	local isResizing = false
	local initialSize = nil
	local initialInputPosition = nil

	local function startResizing(input)
		if Window.CanResize then
			isResizing = true
			FullScreenIcon.Active = true
			initialSize = Window.UIElements.Main.Size
			initialInputPosition = input.Position
			setResizeGripTransparency(0.25)

			if resizeEndConn then
				pcall(function() resizeEndConn:Disconnect() end)
				resizeEndConn = nil
			end

			resizeEndConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if resizeEndConn then
						pcall(function() resizeEndConn:Disconnect() end)
						resizeEndConn = nil
					end
					if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
						return
					end
					Config.ArkxiUI.CurrentInput = nil
					isResizing = false
					FullScreenIcon.Active = false
					setResizeGripTransparency(0.72)
				end
			end)
		end
	end

	Creator.AddSignal(ResizeHandle.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
				return
			end
			Config.ArkxiUI.CurrentInput = CurResizeInput

			if Window.CanResize then
				startResizing(input)
			end
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if isResizing and Window.CanResize and initialSize and initialInputPosition then
				local liveScale = GetLiveScale(Config.ArkxiUI)
				local delta = input.Position - initialInputPosition
				local newSize = UDim2.new(
					0,
					initialSize.X.Offset + (delta.X * 2 / liveScale),
					0,
					initialSize.Y.Offset + (delta.Y * 2 / liveScale)
				)

				newSize = UDim2.new(
					newSize.X.Scale,
					math.clamp(newSize.X.Offset, Window.MinSize.X, Window.MaxSize.X),
					newSize.Y.Scale,
					math.clamp(newSize.Y.Offset, Window.MinSize.Y, Window.MaxSize.Y)
				)

				Tween(Window.UIElements.Main, 0.06, {
					Size = newSize,
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()

				Window.Size = newSize
			end
		end
	end)

	Creator.AddSignal(ResizeHandle.MouseEnter, function()
		if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
			return
		end
		if not isResizing then
			setResizeGripTransparency(0.25)
		end
	end)
	Creator.AddSignal(ResizeHandle.MouseLeave, function()
		if Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurResizeInput then
			return
		end
		if not isResizing then
			setResizeGripTransparency(0.72)
		end
	end)

	-- / Double click /

	local LastUpTime = 0
	local DoubleClickWindow = 0.4
	local InitialPosition = nil
	local ClickCount = 0

	function onDoubleClick()
		Window:SetToTheCenter()
	end

	Creator.AddSignal(BottomDragFrame.Frame.MouseButton1Up, function()
		local currentTime = tick()
		local currentPosition = Window.Position

		ClickCount = ClickCount + 1

		if ClickCount == 1 then
			LastUpTime = currentTime
			InitialPosition = currentPosition

			task.spawn(function()
				task.wait(DoubleClickWindow)
				if ClickCount == 1 then
					ClickCount = 0
					InitialPosition = nil
				end
			end)
		elseif ClickCount == 2 then
			if currentTime - LastUpTime <= DoubleClickWindow and currentPosition == InitialPosition then
				onDoubleClick()
			end

			ClickCount = 0
			InitialPosition = nil
			LastUpTime = 0
		else
			ClickCount = 1
			LastUpTime = currentTime
			InitialPosition = currentPosition
		end
	end)

	-- / Command Palette (Ctrl+K) & Search Bar /

	local SearchBar = require("../search/Init")
	local isPaletteOpen = false

	function Window:OpenCommandPalette()
		if isPaletteOpen or Window.Destroyed or Window.Closed then
			return
		end
		isPaletteOpen = true
		Window.CanResize = false
		Tween(FullScreenBlur, 0.12, { ImageTransparency = 0.65 }):Play()
		FullScreenBlur.Active = true

		SearchBar.new(Window.TabModule, Window.UIElements.Main, function()
			isPaletteOpen = false
			if Window.Resizable and not Window.IsFullscreen then
				Window.CanResize = true
			end
			Tween(FullScreenBlur, 0.1, { ImageTransparency = 1 }):Play()
			FullScreenBlur.Active = false
		end, Window)
	end

	Creator.AddSignal(UserInputService.InputBegan, function(input, isProcessed)
		if isProcessed or not input then
			return
		end
		local okCtrl, ctrlHeld = pcall(function()
			return UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		end)
		if okCtrl and ctrlHeld and input.KeyCode == Enum.KeyCode.K then
			Window:OpenCommandPalette()
		end
	end)

	if not Window.HideSearchBar then
		local SearchLabel = CreateLabel("Search...", "search", Window.UIElements.SideBarContainer, true)
		SearchLabel.Size = UDim2.new(1, -Window.UIPadding, 0, 44)
		SearchLabel.Position = UDim2.new(0, Window.UIPadding / 2, 0, 2)

		Creator.AddSignal(SearchLabel.MouseButton1Click, function()
			Window:OpenCommandPalette()
		end)
	end

	-- / TopBar Edit /

	function Window:DisableTopbarButtons(btns)
		for _, b in next, btns do
			for _, i in next, Window.TopBarButtons do
				if i.Name == b then
					i.Object.Visible = false
				end
			end
		end
	end

	-- local Bindings = {
	--     Title = function(v)
	--         Window:SetTitle(v)
	--     end,
	--     Author = function(v)
	--         Window:SetAuthor(v)
	--     end,
	--     Size = function(v)
	--         Window:SetSize(v)
	--     end,
	--     HidePanelBackground  = function(v)
	--         Window:SetPanelBackground(v)
	--     end
	-- }

	-- setmetatable(Window, {
	--     __newindex = function(t, key, value)
	--         rawset(t, key, value)

	--         local bind = bindings[key]
	--         if bind then
	--             bind(value)
	--         end
	--     end
	-- })

	return Window
end
