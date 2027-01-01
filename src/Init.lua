local ArkxiUI = {
	Window = nil,
	Theme = nil,
	Creator = require("./modules/Creator"),
	LocalizationModule = require("./modules/Localization"),
	NotificationModule = require("./components/Notification"),
	Themes = nil,
	Transparent = false,

	TransparencyValue = 0.15,

	UIScale = 1,

	ConfigManager = nil,
	Version = "2.1.0-Arkxi",

	Services = require("./utils/services/Init"),

	OnThemeChangeFunction = nil,

	cloneref = nil,
	UIScaleObj = nil,

	CreateWindow = nil,

	CurrentInput = nil,
	_inputLock = nil,
}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

ArkxiUI.cloneref = cloneref

local HttpService = cloneref(game:GetService("HttpService"))
local Players = cloneref(game:GetService("Players"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))

function ArkxiUI.GenerateGUID()
	return HttpService:GenerateGUID(false)
end

local CurInput = ArkxiUI.GenerateGUID()

function ArkxiUI:ClaimInput(token, inputObj, onForceRelease)
	local lock = self._inputLock
	if lock and lock.token ~= token then
		local state = nil
		if lock.input ~= nil then
			local ok, s = pcall(function()
				return lock.input.UserInputState
			end)
			if ok then
				state = s
			end
		end
		local isDead = (lock.input == nil)
			or (state == Enum.UserInputState.End)
			or (state == Enum.UserInputState.Cancel)
		if not isDead then
			return false
		end
		if type(lock.release) == "function" then
			pcall(lock.release)
		end
	end
	self._inputLock = {
		token = token,
		input = inputObj,
		release = onForceRelease,
		startedAt = os.clock(),
	}
	self.CurrentInput = token
	return true
end

function ArkxiUI:ReleaseInput(token)
	if self._inputLock and self._inputLock.token == token then
		self._inputLock = nil
	end
	if self.CurrentInput == token then
		self.CurrentInput = nil
	end
end

ArkxiUI.Creator.AddSignal(UserInputService.InputBegan, function(Input, GameProcessed)
	--[[if GameProcessed then
		return
	end]]

	task.defer(function()
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			local state = Input.UserInputState
			if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then
				ArkxiUI:ClaimInput(CurInput, Input)
			end
		end
	end)
end)
ArkxiUI.Creator.AddSignal(UserInputService.InputEnded, function(Input, GameProcessed)
	if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
		ArkxiUI:ReleaseInput(CurInput)
	end
end)
if UserInputService.WindowFocusReleased then
	ArkxiUI.Creator.AddSignal(UserInputService.WindowFocusReleased, function()
		local lock = ArkxiUI._inputLock
		ArkxiUI._inputLock = nil
		ArkxiUI.CurrentInput = nil
		if lock and type(lock.release) == "function" then
			pcall(lock.release)
		end
	end)
end

local LocalPlayer = Players.LocalPlayer or nil

local Package = HttpService:JSONDecode(require("../build/package"))
if Package then
	ArkxiUI.Version = Package.version
end

local KeySystem = require("./components/KeySystem")

local Creator = ArkxiUI.Creator

local New = Creator.New

--local Tween = Creator.Tween
--local ServicesModule = ArkxiUI.Services

local Acrylic = require("./utils/Acrylic/Init")

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local GUIParent = gethui and gethui() or (CoreGui or LocalPlayer:WaitForChild("PlayerGui"))

local UIScaleObj = New("UIScale", {
	Scale = ArkxiUI.UIScale,
})

ArkxiUI.UIScaleObj = UIScaleObj

ArkxiUI.ScreenGui = New("ScreenGui", {
	Name = "ArkxiUI",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 10,
}, {

	New("Folder", {
		Name = "Window",
	}),
	New("Folder", {
		Name = "KeySystem",
	}),
	New("Folder", {
		Name = "Popups",
	}),
	New("Folder", {
		Name = "ToolTips",
	}),
})

ArkxiUI.DropdownGui = New("ScreenGui", {
	Name = "ArkxiUI/Dropdowns",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 20,
})
ArkxiUI.DropdownScaleObj = New("UIScale", {
	Parent = ArkxiUI.DropdownGui,
	Scale = ArkxiUI.UIScale,
})
ArkxiUI.NotificationGui = New("ScreenGui", {
	Name = "ArkxiUI/Notifications",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 30,
})
ArkxiUI.OverlayGui = New("ScreenGui", {
	Name = "ArkxiUI/Overlays",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 40,
}, {
	New("Folder", {
		Name = "Popups",
	}),
})
ArkxiUI.TooltipGui = New("ScreenGui", {
	Name = "ArkxiUI/Tooltips",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = 50,
})
ProtectGui(ArkxiUI.ScreenGui)
ProtectGui(ArkxiUI.DropdownGui)
ProtectGui(ArkxiUI.NotificationGui)
ProtectGui(ArkxiUI.OverlayGui)
ProtectGui(ArkxiUI.TooltipGui)

local Motion = require("./modules/Motion")
Creator.Init(ArkxiUI)
Motion.Init(ArkxiUI)
ArkxiUI.Motion = Motion

function ArkxiUI:SetParent(parent)
	if ArkxiUI.ScreenGui then
		ArkxiUI.ScreenGui.Parent = parent
	end
	if ArkxiUI.DropdownGui then
		ArkxiUI.DropdownGui.Parent = parent
	end
	if ArkxiUI.NotificationGui then
		ArkxiUI.NotificationGui.Parent = parent
	end
	if ArkxiUI.OverlayGui then
		ArkxiUI.OverlayGui.Parent = parent
	end
	if ArkxiUI.TooltipGui then
		ArkxiUI.TooltipGui.Parent = parent
	end
end
ArkxiUI.TransparencyValue = math.clamp(tonumber(ArkxiUI.TransparencyValue) or 0.15, 0, 1)

local Holder = ArkxiUI.NotificationModule.Init(ArkxiUI.NotificationGui)

function ArkxiUI:Notify(Config)
	Config.Holder = Holder.Frame
	Config.Window = ArkxiUI.Window
	--Config.ArkxiUI = ArkxiUI
	return ArkxiUI.NotificationModule.New(Config)
end

function ArkxiUI:SetNotificationLower(Val)
	Holder.SetLower(Val)
end

function ArkxiUI:SetFont(FontId)
	Creator.UpdateFont(FontId)
end

function ArkxiUI:OnThemeChange(func)
	ArkxiUI.OnThemeChangeFunction = func
end

function ArkxiUI:AddTheme(LTheme)
	ArkxiUI.Themes[LTheme.Name] = LTheme
	return LTheme
end

function ArkxiUI:SetTheme(Value)
	if ArkxiUI.Themes[Value] then
		ArkxiUI.Theme = ArkxiUI.Themes[Value]
		Creator.SetTheme(ArkxiUI.Themes[Value])

		if ArkxiUI.OnThemeChangeFunction then
			ArkxiUI.OnThemeChangeFunction(Value)
		end

		return ArkxiUI.Themes[Value]
	end
	return nil
end

function ArkxiUI:GetThemes()
	return ArkxiUI.Themes
end
function ArkxiUI:GetCurrentTheme()
	return ArkxiUI.Theme and ArkxiUI.Theme.Name or nil
end
function ArkxiUI:GetTransparency()
	return ArkxiUI.Transparent or false
end
function ArkxiUI:GetWindowSize()
	return ArkxiUI.Window and ArkxiUI.Window.UIElements and ArkxiUI.Window.UIElements.Main and ArkxiUI.Window.UIElements.Main.Size or nil
end
function ArkxiUI:Localization(LocalizationConfig)
	return ArkxiUI.LocalizationModule:New(LocalizationConfig, Creator)
end

function ArkxiUI:SetLanguage(Value)
	if Creator.Localization then
		return Creator.SetLanguage(Value)
	end
	return false
end

function ArkxiUI:ToggleAcrylic(Value)
	if ArkxiUI.Window and ArkxiUI.Window.AcrylicPaint and ArkxiUI.Window.AcrylicPaint.Model then
		ArkxiUI.Window.Acrylic = Value
		ArkxiUI.Window.AcrylicPaint.Model.Transparency = Value and 0.98 or 1
		if Value then
			Acrylic.Enable()
		else
			Acrylic.Disable()
		end
	end
end

function ArkxiUI:Gradient(stops, props)
	local colorSequence = {}
	local transparencySequence = {}

	for posStr, stop in next, stops do
		local position = tonumber(posStr)
		if position then
			position = math.clamp(position / 100, 0, 1)

			local color = stop.Color
			if typeof(color) == "string" and string.sub(color, 1, 1) == "#" then
				color = Color3.fromHex(color)
			end

			local transparency = stop.Transparency or 0

			table.insert(colorSequence, ColorSequenceKeypoint.new(position, color))
			table.insert(transparencySequence, NumberSequenceKeypoint.new(position, transparency))
		end
	end

	table.sort(colorSequence, function(a, b)
		return a.Time < b.Time
	end)
	table.sort(transparencySequence, function(a, b)
		return a.Time < b.Time
	end)

	if #colorSequence < 2 then
		table.insert(colorSequence, ColorSequenceKeypoint.new(1, colorSequence[1].Value))
		table.insert(transparencySequence, NumberSequenceKeypoint.new(1, transparencySequence[1].Value))
	end

	local gradientData = {
		Color = ColorSequence.new(colorSequence),
		Transparency = NumberSequence.new(transparencySequence),
	}

	if props then
		for k, v in pairs(props) do
			gradientData[k] = v
		end
	end

	return gradientData
end

function ArkxiUI:Popup(PopupConfig)
	PopupConfig.ArkxiUI = ArkxiUI
	local popupParent = (ArkxiUI.OverlayGui and ArkxiUI.OverlayGui:FindFirstChild("Popups")) or ArkxiUI.ScreenGui.Popups
	return require("./components/popup/Init").new(PopupConfig, popupParent)
end

ArkxiUI.Themes = require("./themes/Init")(ArkxiUI, Creator)

Creator.Themes = ArkxiUI.Themes

ArkxiUI:SetTheme("Arkxi-Theme")
ArkxiUI:SetLanguage(Creator.Language)

function ArkxiUI:CreateWindow(Config)
	local CreateWindow = require("./components/window/Init")

	if not RunService:IsStudio() and type(writefile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder("ArkxiUI") then makefolder("ArkxiUI") end
			if Config.Folder then
				if not isfolder(Config.Folder) then makefolder(Config.Folder) end
			elseif Config.Title then
				if not isfolder(Config.Title) then makefolder(Config.Title) end
			end
		end)
	end

	Config.ArkxiUI = ArkxiUI
	Config.Window = ArkxiUI.Window
	Config.Parent = ArkxiUI.ScreenGui.Window

	if ArkxiUI.Window then
		warn("You cannot create more than one window")
		return
	end

	local CanLoadWindow = true

	local Theme = ArkxiUI.Themes[Config.Theme or "Arkxi-Theme"] or ArkxiUI.Themes["Arkxi-Theme"]

	if Theme then
		ArkxiUI.Theme = Theme
		Creator.SetTheme(Theme)
	end

	local hwid = gethwid or function()
		return Players.LocalPlayer.UserId
	end

	local Filename = hwid()

	if Config.KeySystem then
		CanLoadWindow = false

		local function loadKeysystem()
			KeySystem.new(Config, Filename, function(c)
				CanLoadWindow = c
			end)
		end

		local keyPath = (Config.Folder or "Temp") .. "/" .. Filename .. ".key"

		if Config.KeySystem.KeyValidator then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isValid = Config.KeySystem.KeyValidator(savedKey)

				if isValid then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		elseif not Config.KeySystem.API then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isKey = (type(Config.KeySystem.Key) == "table") and table.find(Config.KeySystem.Key, savedKey)
					or tostring(Config.KeySystem.Key) == tostring(savedKey)

				if isKey then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		else
			if isfile(keyPath) then
				local fileKey = readfile(keyPath)
				local isSuccess = false

				for _, i in next, Config.KeySystem.API do
					local serviceData = ArkxiUI.Services[i.Type]
					if serviceData then
						local args = {}
						for _, argName in next, serviceData.Args do
							table.insert(args, i[argName])
						end

						local service = serviceData.New(table.unpack(args))
						local success = service.Verify(fileKey)
						if success then
							isSuccess = true
							break
						end
					end
				end

				CanLoadWindow = isSuccess
				if not isSuccess then
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		end

		repeat
			task.wait()
		until CanLoadWindow
	end

	local Window = CreateWindow(Config)

	ArkxiUI.Transparent = Config.Transparent
	ArkxiUI.Window = Window

	if Config.Acrylic then
		Acrylic.init()
	end

	-- function Window:ToggleTransparency(Value)
	--     ArkxiUI.Transparent = Value
	--     ArkxiUI.Window.Transparent = Value

	--     Window.UIElements.Main.Background.BackgroundTransparency = Value and ArkxiUI.TransparencyValue or 0
	--     Window.UIElements.Main.Background.ImageLabel.ImageTransparency = Value and ArkxiUI.TransparencyValue or 0
	--     Window.UIElements.Main.Gradient.UIGradient.Transparency = NumberSequence.new{
	--         NumberSequenceKeypoint.new(0, 1),
	--         NumberSequenceKeypoint.new(1, Value and 0.85 or 0.7),
	--     }
	-- end

	return Window
end

require("./modules/ArkxiExtras")(ArkxiUI)

return ArkxiUI
