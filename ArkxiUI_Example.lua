--[[
    ArkxiUI v1.0.0 — Full Component Showcase
    Monochrome AMOLED Glass • Apple G² Squircles • ArkxiAcrylic • Solar Icons • Koi-A Crest

    Direct GitHub loadstring (upload ArkxiUI_GitHub_Upload.zip contents to OwingOP/assets main).
]]

local ARKXI_UI_URL = "https://raw.githubusercontent.com/OwingOP/assets/main/ArkxiUI.lua"

local rawSource = game:HttpGet(ARKXI_UI_URL)
assert(
    type(rawSource) == "string" and (rawSource:find("ArkxiUI v1.0.0", 1, true) or rawSource:find("Footagesus/WindUI", 1, true)),
    "[ArkxiUI_Example] Old build detected on GitHub — upload the new ArkxiUI.lua from ArkxiUI_GitHub_Upload.zip to OwingOP/assets/main/ first."
)
local chunk, compileErr = loadstring(rawSource)
assert(chunk, "[ArkxiUI_Example] Failed to compile ArkxiUI.lua: " .. tostring(compileErr))
local ArkxiUI = chunk()
assert(type(ArkxiUI) == "table" and type(ArkxiUI.CreateWindow) == "function", "[ArkxiUI_Example] Invalid ArkxiUI module returned")

-- 1. Apple G² Squircle Loading Screen with Koi-A Crest + Wordmark
local Loader = ArkxiUI:LoadingScreen({
    Title = "arkxi",
    Subtitle = "Loading ArkxiUI (WindUI v1.6.66 Arkxi Edition)...",
    Total = 5,
    Acrylic = true,
})

Loader:Step(1, "Loading Solar Icons (linear)...")
pcall(function() ArkxiUI.LoadSolarIcons(false) end)

Loader:Step(1, "Applying Monochrome AMOLED Glass theme...")
ArkxiUI:SetTheme("Arkxi-Theme")
ArkxiUI:SetIconStyle("linear")

Loader:Step(1, "Building main window...")

-- 2. Main Window (concentric Apple G² squircles: 18px outer / 12px cards / 8px controls)
local Window = ArkxiUI:CreateWindow({
    Title = "arkxi",
    Author = "Arkxi-Hub  •  WindUI v1.6.66 Arkxi Edition",
    Icon = "solar:layers",
    Folder = "ArkxiUI_Example",
    Size = UDim2.fromOffset(610, 440),
    MinSize = Vector2.new(440, 300),
    MaxSize = Vector2.new(900, 620),
    Theme = "Arkxi-Theme",
    Transparent = true,
    Acrylic = true,
    BlurSize = 0.78,
    GlassAlpha = 0.16,
    Radius = 18,
    ElementsRadius = 12,
    IconStyle = "linear",
    SideBarWidth = 176,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    ToggleKey = Enum.KeyCode.RightControl,
    OpenButton = {
        Title = "arkxi",
        Icon = "solar:compass",
        CornerRadius = UDim.new(0, 10),
        StrokeThickness = 1,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        Color = ColorSequence.new(
            Color3.fromHex("#18181b"),
            Color3.fromHex("#2c2c34")
        ),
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
    LayoutOrder = 1,
})

ArkxiUI:ChangelogCard(HomeTab, {
    Title = "What's New",
    Version = ArkxiUI.Version,
    Date = "WindUI v1.6.66 Fork",
    Entries = {
        "Apple G² continuous squircle geometry (18px -> 14px -> 12px -> 8px -> pill)",
        "Hardened ArkxiAcrylic blur (visibility-coupled, ViewportPointToRay, camera rebind)",
        "Monochrome AMOLED Glass theme + PureBlack option",
        "Solar Icons (7,330 icons, linear default) with Lucide fallback",
        "Koi-A Crest brand kit + clean text fallback when fs APIs are unavailable",
    },
    LayoutOrder = 2,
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
    Value = { Min = 0, Max = 1, Default = 0.78 },
    Callback = function(val)
        ArkxiUI:SetBlurSize(val)
    end,
})

HomeTab:Slider({
    Title = "Glass Transparency",
    Desc = "Balances AMOLED darkness against background blur.",
    Step = 0.02,
    Value = { Min = 0, Max = 0.55, Default = 0.16 },
    Callback = function(val)
        ArkxiUI:SetGlassAlpha(val)
    end,
})

HomeTab:Dropdown({
    Title = "Theme",
    Desc = "Switch between frosted glass and true pure black.",
    Values = { "Arkxi-Theme", "AMOLED Dark", "Arkxi-PureBlack" },
    Value = "Arkxi-Theme",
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
    Desc = "Monochrome G² squircle switch.",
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
    Default = Color3.fromHex("#ffffff"),
    Callback = function() end,
})

InputSec:Button({
    Title = "Trigger Notification",
    Desc = "Shows a monochrome Arkxi toast notification.",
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
        Content = "ArkxiUI (WindUI v1.6.66 Arkxi Edition) loaded cleanly.",
        Duration = 3.5,
        Icon = "solar:check",
    })
end)
