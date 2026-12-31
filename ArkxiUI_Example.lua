--[[
    ArkxiUI v2.0 — Full Component Showcase
    Apple Dark Liquid Glass (Sapphire default) • G² Squircles • ArkxiAcrylic • Solar Icons • Koi-A Crest

    Direct GitHub loadstring: https://github.com/OwingOP/ArkxiUI
]]

local ARKXI_UI_URL = "https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI.lua"

local rawSource = game:HttpGet(ARKXI_UI_URL)
assert(
    type(rawSource) == "string" and rawSource:find("ArkxiUI", 1, true) and rawSource:find("ArkxiAcrylic", 1, true),
    "[ArkxiUI_Example] Old build detected on GitHub — push the latest ArkxiUI.lua to OwingOP/ArkxiUI (main) first."
)
local chunk, compileErr = loadstring(rawSource)
assert(chunk, "[ArkxiUI_Example] Failed to compile ArkxiUI.lua: " .. tostring(compileErr))
local ArkxiUI = chunk()
assert(type(ArkxiUI) == "table" and type(ArkxiUI.CreateWindow) == "function", "[ArkxiUI_Example] Invalid ArkxiUI module returned")

-- 1. Apple G² Squircle Loading Screen with Koi-A Crest + Wordmark
local Loader = ArkxiUI:LoadingScreen({
    Title = "arkxi",
    Subtitle = "Loading ArkxiUI...",
    Total = 5,
    Acrylic = true,
})

Loader:Step(1, "Loading Solar Icons (linear)...")
pcall(function() ArkxiUI.LoadSolarIcons(false) end)

Loader:Step(1, "Applying Apple Dark Liquid Glass theme...")
ArkxiUI:SetTheme("Arkxi-Sapphire")
ArkxiUI:SetIconStyle("linear")

Loader:Step(1, "Building main window...")

-- 2. Main Window (concentric Apple G² squircles: 24px outer / 12px cards / 9px controls / pill)
local Window = ArkxiUI:CreateWindow({
    Title = "arkxi",
    Author = "Arkxi-Hub  •  v2.0",
    Icon = "crest",
    Folder = "ArkxiUI_Example",
    Size = UDim2.fromOffset(620, 440),
    MinSize = Vector2.new(440, 300),
    MaxSize = Vector2.new(900, 620),
    Theme = "Arkxi-Sapphire",
    NewElements = true,
    Transparent = true,
    Acrylic = true,
    BlurSize = 0.85,
    GlassAlpha = 0.20,
    Radius = 24,
    ElementsRadius = 12,
    IconStyle = "linear",
    SideBarWidth = 172,
    HideSearchBar = false,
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

Loader:Step(1, "Populating showcase tabs...")

-- 3. Home Tab (CommunityCard, ChangelogCard, Glass & Acrylic controls)
local HomeTab = Window:Tab({
    Title = "Home",
    Icon = "solar:home",
})

ArkxiUI:CommunityCard(HomeTab, {
    Name = "Arkxi-Hub | Official",
    Invite = "https://discord.gg/sMCHwCjEnp",
    Description = "Updates, scripts, premium keys & support tickets.",
    FetchCounts = true,
    LayoutOrder = -20,
})

ArkxiUI:ChangelogCard(HomeTab, {
    Title = "What's New",
    Version = "v2.0",
    Date = "Apple Liquid Glass",
    Entries = {
        "Apple iOS 26 Dark Liquid Glass (Sapphire / Indigo / Crimson / Emerald)",
        "Concentric G² squircles (24px window -> 12px card -> 9px control -> pill)",
        "Elevated card surfaces (no muddy glass-on-glass washout)",
        "Koi-A Crest + arkxi wordmark loading screen & native 6-dot OpenPill",
        "Fixed Notification/Dialog folder bug, Placeholder tag & DisconnectAll leak",
    },
    LayoutOrder = -10,
})

HomeTab:Section({ Title = "Glass & Visuals" })

HomeTab:Toggle({
    Title = "Acrylic Blur",
    Desc = "DepthOfField frosted glass behind the window (auto-off when closed or low quality).",
    Value = true,
    Callback = function(state)
        ArkxiUI:SetAcrylic(state)
    end,
})

HomeTab:Slider({
    Title = "Blur Intensity",
    Desc = "Adjusts DepthOfField NearIntensity.",
    Step = 0.02,
    Value = { Min = 0, Max = 1, Default = 0.85 },
    Callback = function(val)
        ArkxiUI:SetBlurSize(val)
    end,
})

HomeTab:Slider({
    Title = "Glass Transparency",
    Desc = "Balances dark slate glass opacity against background blur.",
    Step = 0.02,
    Value = { Min = 0, Max = 0.55, Default = 0.20 },
    Callback = function(val)
        ArkxiUI:SetGlassAlpha(val)
    end,
})

HomeTab:Dropdown({
    Title = "Theme",
    Desc = "Switch Apple Dark Liquid Glass accent palettes live.",
    Values = { "Arkxi-Sapphire", "Arkxi-Indigo", "Arkxi-Crimson", "Arkxi-Emerald", "AMOLED Dark", "Arkxi-PureBlack" },
    Value = "Arkxi-Sapphire",
    Callback = function(selected)
        ArkxiUI:SetTheme(selected)
    end,
})

HomeTab:Dropdown({
    Title = "Solar Icon Style",
    Desc = "Default icon pack style for ArkxiUI:Icon lookups.",
    Values = { "linear", "outline", "bold", "bold-duotone", "line-duotone", "broken" },
    Value = "linear",
    Callback = function(style)
        ArkxiUI:SetIconStyle(style)
        ArkxiUI:Notify({
            Title = "Icon Style Updated",
            Content = "Active Solar style set to: " .. tostring(style),
            Duration = 2.5,
            Icon = "solar:palette",
        })
    end,
})

-- 4. Components Tab
local CompTab = Window:Tab({
    Title = "Components",
    Icon = "solar:sliders",
})

local InputSec = CompTab:Section({ Title = "Interactive Controls" })

InputSec:Toggle({
    Title = "Sample Toggle",
    Desc = "Liquid glass capsule switch with semantic accent.",
    Value = false,
    Callback = function(v)
        ArkxiUI:Notify({
            Title = "Toggle",
            Content = v and "Enabled" or "Disabled",
            Duration = 2,
            Icon = "solar:check",
        })
    end,
})

InputSec:Slider({
    Title = "Sample Slider",
    Desc = "Continuous value slider with smooth thumb.",
    Step = 1,
    Value = { Min = 0, Max = 100, Default = 60 },
    Callback = function() end,
})

InputSec:Dropdown({
    Title = "Single Select Dropdown",
    Values = { "Alpha", "Beta", "Gamma", "Delta" },
    Value = "Alpha",
    Callback = function() end,
})

InputSec:Dropdown({
    Title = "Multi Select Dropdown",
    Values = { "Option A", "Option B", "Option C", "Option D" },
    Multi = true,
    Value = { "Option A" },
    Callback = function() end,
})

InputSec:Input({
    Title = "Text Input",
    Desc = "Enter any label or note.",
    Value = "",
    Placeholder = "Type here...",
    Callback = function() end,
})

InputSec:Keybind({
    Title = "Toggle Window Keybind",
    Desc = "Press a key to rebind window toggle.",
    Value = "RightControl",
    Callback = function(keyName)
        local kc = Enum.KeyCode[keyName]
        if kc and type(Window.SetToggleKey) == "function" then
            Window:SetToggleKey(kc)
        end
    end,
})

InputSec:Colorpicker({
    Title = "Accent Preview",
    Default = Color3.fromHex("#0A84FF"),
    Callback = function() end,
})

InputSec:Button({
    Title = "Trigger Notification",
    Desc = "Shows a sleek Arkxi toast notification.",
    Icon = "solar:bell",
    Callback = function()
        ArkxiUI:Notify({
            Title = "ArkxiUI",
            Content = "Squircles + ArkxiAcrylic + Solar Icons active.",
            Duration = 3.5,
            Icon = "solar:sparkles",
        })
    end,
})

-- 5. System Tab
local SysTab = Window:Tab({
    Title = "System",
    Icon = "solar:settings",
})

SysTab:Paragraph({
    Title = "Runtime Diagnostics",
    Desc = "Version: " .. tostring(ArkxiUI.Version)
        .. "\nAssets: " .. tostring(ArkxiUI.AssetsVersion)
        .. "\nActive Connections: " .. tostring(ArkxiUI:GetActiveConnections())
        .. "\nAcrylic Supported: " .. tostring(ArkxiUI.IsAcrylicSupported()),
})

SysTab:Button({
    Title = "Search Solar Icons ('shield')",
    Desc = "Prints matching Solar icon keys to console.",
    Icon = "solar:search",
    Callback = function()
        local hits = ArkxiUI:SearchIcons("shield", 8)
        ArkxiUI:Notify({
            Title = "Solar Search",
            Content = #hits > 0 and table.concat(hits, ", ") or "Solar icons still loading...",
            Duration = 4,
            Icon = "solar:shield",
        })
    end,
})

SysTab:Button({
    Title = "Unload ArkxiUI",
    Desc = "Destroys UI, removes DepthOfField blur, and disconnects all listeners.",
    Icon = "solar:trash",
    Callback = function()
        ArkxiUI:Destroy()
    end,
})

Loader:Step(1, "Ready")
Loader:Close(function()
    ArkxiUI:Notify({
        Title = "arkxi",
        Content = "ArkxiUI loaded cleanly.",
        Duration = 3.5,
        Icon = "solar:check",
    })
end)
