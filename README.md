# ArkxiUI

Apple iOS 26 Dark Liquid Glass Roblox UI library built for **Arkxi-Hub**.

- **Apple G² Continuous Squircles:** concentric 9-slice radii (`24px` window → `16px` panel → `12px` card → `9px` control → `999px` pill)
- **Apple Dark Liquid Glass Themes:** `Arkxi-Sapphire` (default `#0A84FF` + `#30D158` toggle), `Arkxi-Indigo`, `Arkxi-Crimson`, `Arkxi-Emerald`, plus optional `AMOLED Dark` and `Arkxi-PureBlack`
- **Elevated Card Hierarchy:** frosted dark slate window shell + elevated `#171C26` cards (zero muddy glass-on-glass washout)
- **Dynamic Island Open Pill:** native 6-dot drag grip (zero HTTP icon dependency) + Koi-A Crest
- **Hardened `ArkxiAcrylic` Blur:** visibility-coupled, single coalesced dirty-check `RenderStepped` loop, `ViewportPointToRay` alignment for `IgnoreGuiInset = true`, `CurrentCamera` swap rebinding, automatic low-graphics fallback (`SavedQualityLevel` 1–3), zero-leak teardown
- **Lazy-Loaded Icon Engine:** `7,330` Solar icons (`linear` default, cached locally) with automatic fallback
- **Koi-A Crest Brand Kit:** `brand/` (18 PNGs + favicons), `icons/Icons.lua`, `fonts/` (optional `arkxi-sans` & `jetbrains-mono` TTFs)
- **Built-in Extras:** `LoadingScreen` (crest + `arkxi` wordmark + theme-aware progress bar), `ChangelogCard`, `CommunityCard`, `Squircle`, `ValidateImageBytes`, `GetAsset`, `LoadCustomFont`, `Destroy` / `Unload`

## Quick Loadstring

```lua
local ArkxiUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI.lua"))()
```

Run the full showcase:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI_Example.lua"))()
```

## Rebuild `ArkxiUI.lua` from `src/`

```bash
python3 build/bundle.py
```

## Community & License

- **Discord:** https://discord.gg/sMCHwCjEnp
- **License:** MIT (`LICENSE`)
