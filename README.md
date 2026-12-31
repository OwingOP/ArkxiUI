# ArkxiUI v1.0.0

Monochrome AMOLED Glass Roblox UI library built from the ground up for **Arkxi-Hub** (source-rebranded and upgraded from MIT-licensed `Footagesus/WindUI` v1.6.66).

- **Apple G² Continuous Squircles:** concentric 9-slice radii (`18px` window → `14px` panel → `12px` card → `8px` control → `999px` pill)
- **Hardened `ArkxiAcrylic` Blur:** visibility-coupled, single coalesced dirty-check `RenderStepped` loop, `ViewportPointToRay` alignment for `IgnoreGuiInset = true`, `CurrentCamera` swap rebinding, automatic low-graphics fallback (`SavedQualityLevel` 1–3), zero-leak teardown
- **Built-in Monochrome Themes:** `Arkxi-Theme` (default AMOLED glass), `AMOLED Dark`, `Arkxi-PureBlack`
- **Lazy-Loaded Icon Engine:** `7,330` Solar icons (`linear` default, cached locally) with automatic Lucide fallback and optional packs on demand
- **Koi-A Crest Brand Kit:** `brand/` (18 PNGs + favicons), `icons/Icons.lua`, `fonts/` (lean `arkxi-sans` & `jetbrains-mono` TTFs)
- **Native Components:** `LoadingScreen`, `ChangelogCard`, `CommunityCard`, `Squircle`, `ValidateImageBytes`, `GetAsset`, `LoadCustomFont`, `Destroy` / `Unload`

## Quick Loadstring

```lua
local ArkxiUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/assets/main/ArkxiUI.lua"))()

local Loader = ArkxiUI:LoadingScreen({ Title = "arkxi", Total = 3, Acrylic = true })
Loader:Step(1, "Building window...")

local Window = ArkxiUI:CreateWindow({
    Title = "arkxi",
    Author = "Arkxi-Hub",
    Icon = "solar:layers",
    Theme = "Arkxi-Theme",
    Acrylic = true,
    Transparent = true,
    Radius = 18,
    ElementsRadius = 12,
    IconStyle = "linear",
})

local Home = Window:Tab({ Title = "Home", Icon = "solar:home" })
ArkxiUI:CommunityCard(Home, { Name = "Arkxi-Hub | Official", Invite = "https://discord.gg/sMCHwCjEnp" })
ArkxiUI:ChangelogCard(Home, { Version = ArkxiUI.Version, Entries = { "Full source-level ArkxiUI v1.0.0 release" } })

Loader:Step(2, "Ready")
Loader:Close()
```

Full showcase:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/assets/main/ArkxiUI_Example.lua"))()
```

## Rebuild Single-File `ArkxiUI.lua` from `src/`

No Node or DarkLua required — pure Python 3:
```bash
python3 build/bundle.py
```

## Repository Contents

- `ArkxiUI.lua` — single-file bundled release (`60` modules, zero external runtime build deps)
- `ArkxiUI_Example.lua` — full showcase script
- `ArkxiKeySystem(PVP)Bf.lua` — matching squircle + Acrylic key system UI (Junkie backend untouched)
- `ArkxiPvP.txt` — UI-updated main PvP script pointing at `ArkxiUI.lua`
- `src/` — full un-minified source tree (`WindUI` renamed to `ArkxiUI` everywhere)
- `build/` — `bundle.py`, `header.lua`, `package.lua`
- `brand/` — Koi-A Crest, wordmarks, Discord/YouTube banners, favicons
- `icons/` — Solar Icons (`7,330` icons)
- `fonts/` — lean `arkxi-sans` & `jetbrains-mono` TTFs (optional runtime loader via `ArkxiUI:LoadCustomFont("arkxi-sans")`)
- `templates/LAUNCH_KIT.md` — ready-to-paste Discord & YouTube launch copy + Blender's video formula
- `youtube_thumbnail_base.png` — `1280x720` thumbnail template (drop your UI screenshot on the right card)

## Community & License

- **Discord:** https://discord.gg/sMCHwCjEnp
- **License:** MIT (see `LICENSE`) — base UI engine derived from `Footagesus/WindUI` v1.6.66.
