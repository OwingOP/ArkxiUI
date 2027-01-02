--[[
    ArkxiUI v2.1.0-Arkxi — Unified Showcase (v2.3 + P0 + P1 + P2)
    Solid Surface AMOLED Monochrome (default) • Opt-in Glass Profiles • G² Squircles • Solar Icons

    Direct GitHub loadstring: https://github.com/OwingOP/ArkxiUI
]]

local GuiService = game:GetService("GuiService")

local ARKXI_UI_URL = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI.lua"

local rawSource = game:HttpGet(ARKXI_UI_URL)
assert(
    type(rawSource) == "string"
        and rawSource:find("ArkxiUI", 1, true)
        and rawSource:find("2.1.0-Arkxi", 1, true)
        and rawSource:find("SetMaterialProfile", 1, true),
    "[ArkxiUI_Example] Stale build detected on GitHub — push ArkxiUI v2.1.0-Arkxi (with SetMaterialProfile) to OwingOP/ArkxiUI (main) first."
)
local chunk, compileErr = loadstring(rawSource)
assert(chunk, "[ArkxiUI_Example] Failed to compile ArkxiUI.lua: " .. tostring(compileErr))
local ArkxiUI = chunk()
assert(type(ArkxiUI) == "table" and type(ArkxiUI.CreateWindow) == "function", "[ArkxiUI_Example] Invalid ArkxiUI module returned")

if type(getgenv) == "function" then
    getgenv().ArkxiUI = ArkxiUI
end

local Loader = nil
if type(ArkxiUI.LoadingScreen) == "function" then
    Loader = ArkxiUI:LoadingScreen({
        Title = "arkxi",
        Subtitle = "Loading ArkxiUI v2.1.0-Arkxi (Solid Surface)...",
        Total = 4,
        Acrylic = false,
    })
end

if Loader then Loader:Step(1, "Loading Solar Icons (linear)...") end
pcall(function()
    if type(ArkxiUI.LoadSolarIcons) == "function" then
        ArkxiUI.LoadSolarIcons(false)
    end
end)

if Loader then Loader:Step(1, "Applying Solid Surface AMOLED theme...") end
if type(ArkxiUI.SetTheme) == "function" then
    ArkxiUI:SetTheme("Arkxi-Theme")
end
if type(ArkxiUI.SetMaterialProfile) == "function" then
    ArkxiUI:SetMaterialProfile("Solid Surface")
end
if type(ArkxiUI.SetIconStyle) == "function" then
    ArkxiUI:SetIconStyle("linear")
end

if Loader then Loader:Step(1, "Building main window...") end

-- Crisp opaque Solid Surface AMOLED defaults; TabHighlight stays disabled.
local Window = ArkxiUI:CreateWindow({
    Title = "arkxi",
    Author = "Arkxi-Hub  •  v2.1.0-Arkxi",
    Icon = "crest",
    Folder = "ArkxiUI_Example",
    Size = UDim2.fromOffset(560, 360),
    MinSize = Vector2.new(420, 280),
    MaxSize = Vector2.new(900, 620),
    Theme = "Arkxi-Theme",
    MaterialProfile = "Solid Surface",
    NewElements = true,
    Transparent = false,
    Acrylic = false,
    GlassAlpha = 0,
    Radius = 24,
    ElementsRadius = 12,
    IconStyle = "linear",
    SideBarWidth = 164,
    ScrollBarEnabled = true,
    ToggleKey = Enum.KeyCode.RightControl,
    OpenButton = {
        Title = "arkxi",
        Icon = "crest",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 1,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
    },
})

-- ---------------------------------------------------------------------------
-- Tab 1: Home & P0 (Paragraph, 6 Status variants, live Log, ButtonRow)
-- ---------------------------------------------------------------------------
local HomeTab = Window:Tab({
    Title = "Home & P0",
    Icon = "solar:home",
})

HomeTab:Paragraph({
    Title = "ArkxiUI v2.1.0-Arkxi",
    Desc = "Solid Surface AMOLED monochrome showcase covering P0 (Status, Log, ButtonRow, Theme CRUD, RenameConfig), P1 (Section PopOut, DragStyles, Dynamic Island, Tabbox), and P2 (CornerRadius, Density, Theme/Config Managers, SettingsPanel). Press Ctrl+K for Command Palette.",
})

local BarStatus = nil
local barProgress = 40
local ActivityLog = nil
local logSeq = 0

if type(HomeTab.Status) == "function" then
    HomeTab:Status({
        Style = "Plain",
        Title = "Surface",
        Value = "Solid Surface • Opaque",
    })
    HomeTab:Status({
        Style = "Row",
        Title = "Theme",
        Value = "Arkxi-Theme (AMOLED)",
    })
    HomeTab:Status({
        Style = "Badge",
        Title = "Build",
        Value = "v2.1.0-Arkxi",
        Tone = "Accent",
    })
    HomeTab:Status({
        Style = "Dot",
        Title = "Runtime",
        Value = "Ready",
        Tone = "Success",
    })
    BarStatus = HomeTab:Status({
        Style = "Bar",
        Title = "Sync Progress",
        Progress = barProgress,
        Max = 100,
        Value = "40/100",
    })
    HomeTab:Status({
        Style = "Stat",
        Title = "Material",
        Value = "Obsidian",
        Desc = "Zero glass haze or backdrop blur by default",
    })
end

if type(HomeTab.Log) == "function" then
    ActivityLog = HomeTab:Log({
        Title = "Activity Log",
        Desc = "Timestamped ring buffer (MaxEntries = 25).",
        Timestamps = true,
        MaxEntries = 25,
        MaxRows = 5,
        ShowClear = true,
    })
    ActivityLog:Add("ArkxiUI v2.1.0-Arkxi initialized (Solid Surface)", "Success")
    ActivityLog:Add("Monochrome palette active (#0C0C0E / #141417 / #F5F5F7)", "Accent")
end

if type(HomeTab.ButtonRow) == "function" then
    HomeTab:ButtonRow({
        Buttons = {
            {
                Title = "Add Log",
                Variant = "Primary",
                Callback = function()
                    logSeq = logSeq + 1
                    if ActivityLog then
                        ActivityLog:Add("Event #" .. tostring(logSeq) .. " recorded", (logSeq % 3 == 0) and "Warning" or "Text")
                    end
                end,
            },
            {
                Title = "Update Bar",
                Callback = function()
                    barProgress = (barProgress >= 100) and 20 or (barProgress + 20)
                    if BarStatus then
                        BarStatus:SetProgress(barProgress, 100)
                        BarStatus:SetValue(tostring(barProgress) .. "/100")
                    end
                    if ActivityLog then
                        ActivityLog:Add("Progress updated -> " .. tostring(barProgress) .. "/100", "Accent")
                    end
                end,
            },
            {
                Title = "Clear Log",
                Variant = "Danger",
                Callback = function()
                    if ActivityLog then
                        ActivityLog:Clear()
                    end
                end,
            },
        },
    })
end

-- ---------------------------------------------------------------------------
-- Tab 2: Controls & P1 (PopOut Section, Tabbox subtabs, core inputs, DragStyle)
-- ---------------------------------------------------------------------------
local ControlsTab = Window:Tab({
    Title = "Controls & P1",
    Icon = "solar:sliders",
})

local ControlsSec = ControlsTab:Section({
    Title = "Interactive Controls",
    Desc = "Collapsible header with opt-in detachable PopOut.",
    Opened = true,
    PopOut = true,
})

ControlsSec:Toggle({
    Title = "Sample Toggle",
    Desc = "Procedural monochrome capsule switch.",
    Value = false,
    Callback = function(v)
        if type(ArkxiUI.Notify) == "function" then
            ArkxiUI:Notify({
                Title = "Toggle",
                Content = v and "Enabled" or "Disabled",
                Duration = 2,
                Icon = "solar:check",
            })
        end
    end,
})

ControlsSec:Slider({
    Title = "Sample Slider",
    Desc = "Clamped drag tracking with live value updates.",
    Step = 1,
    Value = { Min = 0, Max = 100, Default = 60 },
    Callback = function() end,
})

ControlsSec:Colorpicker({
    Title = "Accent Preview",
    Default = Color3.fromHex("#F5F5F7"),
    Transparency = 0,
    Callback = function() end,
})

ControlsSec:Dropdown({
    Title = "Drag Style",
    Desc = "Preview overlay shown while dragging the window.",
    Values = { "Outline", "Brackets", "Ghost", "Frame", "Off" },
    Value = "Off",
    Callback = function(style)
        if type(Window.SetDragStyle) == "function" then
            Window:SetDragStyle(style)
        end
    end,
})

local function populateInputControls(coreTarget, inputsTarget, wheelTarget)
    coreTarget:Dropdown({
        Title = "Single Select Dropdown",
        Values = { "Alpha", "Beta", "Gamma", "Delta" },
        Value = "Alpha",
        Callback = function() end,
    })

    coreTarget:Dropdown({
        Title = "Multi Select Dropdown",
        Values = { "Option A", "Option B", "Option C", "Option D" },
        Multi = true,
        Value = { "Option A" },
        Callback = function() end,
    })

    inputsTarget:Input({
        Title = "Text Input",
        Desc = "WCAG AA placeholder contrast with monochrome focus ring.",
        Value = "",
        Placeholder = "Type here...",
        Callback = function() end,
    })

    inputsTarget:Keybind({
        Title = "Toggle Window Keybind",
        Desc = "Press a key or MouseLeft/MouseRight; Escape cancels.",
        Value = "RightControl",
        Callback = function(keyName)
            local okKc, kc = pcall(function()
                return Enum and Enum.KeyCode and Enum.KeyCode[keyName]
            end)
            if okKc and kc and type(Window.SetToggleKey) == "function" then
                Window:SetToggleKey(kc)
            end
        end,
    })

    wheelTarget:ScrollWheel({
        Title = "Scroll Wheel Picker",
        Desc = "Cylinder fade with inertia, rubber-band snap & scroll lock.",
        Values = { "0.10s", "0.25s", "0.50s", "0.75s", "1.00s", "1.50s", "2.00s" },
        Value = "0.50s",
        Callback = function() end,
    })
end

if type(ControlsTab.Tabbox) == "function" then
    local SubBox = ControlsTab:Tabbox({
        Title = "P1 Subtabs",
        Desc = "Shared CanvasGroup crossfade transitions.",
    })
    local CoreSub = SubBox:Tab({ Title = "Core", Icon = "solar:sliders" })
    local InputsSub = SubBox:Tab({ Title = "Inputs", Icon = "solar:keyboard" })
    local WheelSub = SubBox:Tab({ Title = "Wheel", Icon = "solar:refresh" })
    populateInputControls(CoreSub, InputsSub, WheelSub)
else
    populateInputControls(ControlsSec, ControlsSec, ControlsSec)
end

-- ---------------------------------------------------------------------------
-- Tab 3: Managers (ThemeManager & ConfigManager composite elements)
-- ---------------------------------------------------------------------------
local ManagersTab = Window:Tab({
    Title = "Managers",
    Icon = "solar:folder",
})

if type(ManagersTab.ThemeManager) == "function" then
    ManagersTab:ThemeManager({
        Title = "Theme Manager",
        Desc = "Create, save, load, set default, and delete custom themes.",
        ShowLog = true,
        ShowCustomColors = true,
    })
else
    ManagersTab:Paragraph({
        Title = "Theme Manager",
        Desc = "Available on bundled ArkxiUI builds with P2 managers.",
    })
end

if type(ManagersTab.ConfigManager) == "function" then
    ManagersTab:ConfigManager({
        Title = "Config Manager",
        Desc = "Create, save, load, rename, delete, and toggle AutoLoad configs.",
        ShowLog = true,
    })
else
    ManagersTab:Paragraph({
        Title = "Config Manager",
        Desc = "Available on bundled ArkxiUI builds with P2 managers.",
    })
end

-- ---------------------------------------------------------------------------
-- Tab 4: Settings & System (SettingsPanel, Command Palette, Diagnostics, Unload)
-- ---------------------------------------------------------------------------
local SettingsTab = Window:Tab({
    Title = "Settings & System",
    Icon = "solar:settings",
})

if type(SettingsTab.SettingsPanel) == "function" then
    SettingsTab:SettingsPanel({
        Title = "Appearance & Settings",
        Desc = "UI Scale, Density, Corner Radius, Drag Style, Material Profile, Glass Transparency, Background URL, Reduced Motion, and High Contrast.",
    })
else
    SettingsTab:Paragraph({
        Title = "Appearance & Settings",
        Desc = "SettingsPanel requires bundled ArkxiUI P2 build.",
    })
end

local function getDiagnostics()
    local insetTL = Vector2.new(0, 0)
    pcall(function()
        if GuiService and GuiService.GetGuiInset then
            insetTL = GuiService:GetGuiInset()
        end
    end)
    local activeConns = (type(ArkxiUI.GetActiveConnections) == "function") and ArkxiUI:GetActiveConnections() or 0
    local fitScale = Window.FitScale or Window._fitScale or 1
    return string.format(
        "Version: %s\nActiveConnections: %d\nGuiInset: (%.0f, %.0f)\nfitScale: %.2f\nDensity: %s | Roundness: %.2f | DragStyle: %s",
        tostring(ArkxiUI.Version or "2.1.0-Arkxi"),
        activeConns,
        insetTL.X,
        insetTL.Y,
        fitScale,
        tostring(Window.Density or "Default"),
        tonumber(Window.Roundness) or 1.0,
        tostring(Window.DragStyle or "Off")
    )
end

local DiagPara = SettingsTab:Paragraph({
    Title = "Diagnostics",
    Desc = getDiagnostics(),
})

SettingsTab:Button({
    Title = "Command Palette",
    Desc = "Opens the top-anchored search & action palette (Ctrl+K).",
    Icon = "solar:search",
    Callback = function()
        if type(Window.OpenCommandPalette) == "function" then
            Window:OpenCommandPalette()
        end
    end,
})

SettingsTab:Button({
    Title = "Refresh Diagnostics",
    Desc = "Updates ActiveConnections, GuiInset, and fitScale readout.",
    Icon = "solar:refresh",
    Callback = function()
        if DiagPara and type(DiagPara.SetDesc) == "function" then
            DiagPara:SetDesc(getDiagnostics())
        end
    end,
})

SettingsTab:Button({
    Title = "Unload ArkxiUI",
    Desc = "Destroys UI, removes optional DOF blur, and disconnects all listeners.",
    Icon = "solar:trash",
    Callback = function()
        if type(ArkxiUI.Destroy) == "function" then
            ArkxiUI:Destroy()
        end
    end,
})

if Loader then
    Loader:Step(1, "Ready")
    Loader:Close(function()
        if type(ArkxiUI.Notify) == "function" then
            ArkxiUI:Notify({
                Title = "arkxi",
                Content = "ArkxiUI v2.1.0-Arkxi loaded cleanly.",
                Duration = 3,
                Icon = "solar:check",
            })
        end
    end)
end
