--[[
    ArkxiUI v2.1.0-Arkxi — Full Component Showcase
    Solid Surface AMOLED Monochrome (default) • Opt-in Glass Profiles • G² Squircles • Solar Icons • Koi-A Crest

    Direct GitHub loadstring: https://github.com/OwingOP/ArkxiUI
]]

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

-- 1. Monochrome G² Squircle Loading Screen with Koi-A Crest + Wordmark
local Loader = ArkxiUI:LoadingScreen({
    Title = "arkxi",
    Subtitle = "Loading ArkxiUI v2.1.0-Arkxi (Solid Surface)...",
    Total = 5,
    Acrylic = false,
})

Loader:Step(1, "Loading Solar Icons (linear)...")
pcall(function() ArkxiUI.LoadSolarIcons(false) end)

Loader:Step(1, "Applying Solid Surface AMOLED Monochrome theme...")
ArkxiUI:SetTheme("Arkxi-Theme")
if type(ArkxiUI.SetMaterialProfile) == "function" then
    ArkxiUI:SetMaterialProfile("Solid Surface")
end
ArkxiUI:SetIconStyle("linear")

Loader:Step(1, "Building main window...")

-- 2. Main Window (crisp opaque Solid Surface AMOLED defaults; opt-in glass profiles available in Home)
local Window = ArkxiUI:CreateWindow({
    Title = "arkxi",
    Author = "Arkxi-Hub  •  v2.1.0-Arkxi",
    Icon = "crest",
    Folder = "ArkxiUI_Example",
    Size = UDim2.fromOffset(620, 440),
    MinSize = Vector2.new(440, 300),
    MaxSize = Vector2.new(900, 620),
    Theme = "Arkxi-Theme",
    MaterialProfile = "Solid Surface",
    NewElements = true,
    Transparent = false,
    Acrylic = false,
    BlurSize = 0.85,
    GlassAlpha = 0,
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

-- 3. Home Tab (auto-selected on load — CommunityCard, ChangelogCard, Material Profiles, Accessibility)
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
    Version = "v2.1.0-Arkxi",
    Date = "Solid Surface AMOLED Monochrome",
    Entries = {
        "Apple Fluid spring Motion.lua (elastic Toggle, gliding cards, sheen CTA)",
        "Opt-in ScrollWheel picker (cylinder fade, inertia, rubber-band snap)",
        "Fixed Dropdown UIScale/clamp, Input corner blobs, & Scroll-Edge scrims",
        "Minimal single leaping-koi icon (16-24px) + Yin-Yang Dual-Koi hero splash",
        "Dynamic Island OpenPill Flash morph + Solid Surface AMOLED default",
    },
    LayoutOrder = -10,
})

HomeTab:Paragraph({
    Title = "Command Palette (Ctrl+K)",
    Desc = "Press Ctrl+K (or click Search... in the sidebar) to jump between tabs and actions, navigate with arrow keys, press Enter to run, or press Escape to dismiss.",
})

HomeTab:Section({ Title = "Surface & Visuals" })

HomeTab:Dropdown({
    Title = "Material Profile",
    Desc = "Solid Surface is default (crisp opaque obsidian). Glass profiles are opt-in.",
    Values = { "Solid Surface", "Clear Glass", "Frosted Glass", "Dark Glass", "Performance Mode" },
    Value = "Solid Surface",
    Callback = function(selected)
        if type(Window.SetMaterialProfile) == "function" then
            Window:SetMaterialProfile(selected)
        elseif type(ArkxiUI.SetMaterialProfile) == "function" then
            ArkxiUI:SetMaterialProfile(selected)
        end
    end,
})

HomeTab:Toggle({
    Title = "3D Scene Focus Blur (DepthOfField — not backdrop blur)",
    Desc = "Roblox restricts live ScreenGui backdrop blur in published games. This optional toggle uses DepthOfFieldEffect to soften the 3D scene behind the UI (default OFF; disabled in Solid Surface/Performance Mode).",
    Value = false,
    Callback = function(state)
        ArkxiUI:SetAcrylic(state)
    end,
})

HomeTab:Slider({
    Title = "Blur Intensity",
    Desc = "Adjusts DepthOfField NearIntensity when 3D Scene Focus Blur is enabled.",
    Step = 0.02,
    Value = { Min = 0, Max = 1, Default = 0.85 },
    Callback = function(val)
        ArkxiUI:SetBlurSize(val)
    end,
})

HomeTab:Slider({
    Title = "Glass Transparency",
    Desc = "0 = solid opaque AMOLED surface; raise only when using opt-in glass profiles.",
    Step = 0.02,
    Value = { Min = 0, Max = 0.55, Default = 0 },
    Callback = function(val)
        ArkxiUI:SetGlassAlpha(val)
    end,
})

HomeTab:Dropdown({
    Title = "Theme",
    Desc = "AMOLED monochrome defaults first; colored accent palettes are opt-in.",
    Values = {
        "Arkxi-Theme",
        "AMOLED Dark",
        "Arkxi-PureBlack",
        "Arkxi-Sapphire",
        "Arkxi-Indigo",
        "Arkxi-Crimson",
        "Arkxi-Emerald",
    },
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

HomeTab:Section({ Title = "Accessibility" })

HomeTab:Toggle({
    Title = "Reduced Motion",
    Desc = "Shortens or simplifies animations across window transitions and controls.",
    Value = false,
    Callback = function(state)
        if type(ArkxiUI.SetReducedMotion) == "function" then
            ArkxiUI:SetReducedMotion(state)
        else
            ArkxiUI.ReducedMotion = state == true
        end
    end,
})

HomeTab:Toggle({
    Title = "High Contrast",
    Desc = "Increases border clarity and surface separation for readability (pairs with GuiService.PreferredTransparency).",
    Value = false,
    Callback = function(state)
        if type(ArkxiUI.SetHighContrast) == "function" then
            ArkxiUI:SetHighContrast(state)
        else
            ArkxiUI.HighContrast = state == true
        end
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
    Desc = "Pure-procedural monochrome capsule switch (no external spritesheet).",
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
    Desc = "Continuous value slider with clamped drag tracking.",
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
    Desc = "Monochrome focus ring with WCAG AA placeholder contrast.",
    Value = "",
    Placeholder = "Type here...",
    Callback = function() end,
})

InputSec:Keybind({
    Title = "Toggle Window Keybind",
    Desc = "Press a key or MouseLeft/MouseRight to rebind; press Escape to cancel.",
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
    Default = Color3.fromHex("#F5F5F7"),
    Callback = function() end,
})

InputSec:ScrollWheel({
    Title = "Scroll Wheel Picker",
    Desc = "Apple-style cylinder fade with inertia, rubber-band overscroll & detent snaps.",
    Values = { "0.10s", "0.25s", "0.50s", "0.75s", "1.00s", "1.50s", "2.00s" },
    Value = "0.50s",
    Callback = function() end,
})

InputSec:Button({
    Title = "Trigger Notification",
    Desc = "Shows a sleek monochrome Arkxi toast notification.",
    Icon = "solar:bell",
    Callback = function()
        ArkxiUI:Notify({
            Title = "ArkxiUI",
            Content = "Solid Surface AMOLED Monochrome + Squircles + Solar Icons active.",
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
        .. "\nMaterial Profile: " .. tostring(ArkxiUI.MaterialProfileName or ArkxiUI.MaterialProfile or "Solid Surface")
        .. "\nActive Connections: " .. tostring(ArkxiUI:GetActiveConnections())
        .. "\n3D Scene Focus Blur Supported: " .. tostring(ArkxiUI.IsAcrylicSupported()),
})

SysTab:Button({
    Title = "Search Solar Icons ('shield')",
    Desc = "Shows matching Solar icon keys in a toast notification.",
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
    Desc = "Destroys UI, removes DepthOfFieldEffect blur, and disconnects all listeners.",
    Icon = "solar:trash",
    Callback = function()
        ArkxiUI:Destroy()
    end,
})

Loader:Step(1, "Ready")
Loader:Close(function()
    ArkxiUI:Notify({
        Title = "arkxi",
        Content = "ArkxiUI v2.1.0-Arkxi loaded cleanly.",
        Duration = 3.5,
        Icon = "solar:check",
    })
end)
