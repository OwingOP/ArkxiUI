# ArkxiUI

Monochrome AMOLED Glass Roblox UI library built for **Arkxi-Hub**.

- **Apple G² Continuous Squircles:** concentric 9-slice radii (`24px` window → `16px` panel → `12px` card → `9px` control → `999px` pill)
- **Apple Liquid Glass Elements:** wide capsule toggles, pill slider thumbs, grouped stacks, crisp `1px` specular hairline borders, Dynamic Island open pill
- **Hardened `ArkxiAcrylic` Blur:** visibility-coupled, single coalesced dirty-check `RenderStepped` loop, `ViewportPointToRay` alignment for `IgnoreGuiInset = true`, `CurrentCamera` swap rebinding, automatic low-graphics fallback (`SavedQualityLevel` 1–3), zero-leak teardown
- **Built-in Monochrome Themes:** `Arkxi-Theme` (default), `AMOLED Dark`, `Arkxi-PureBlack`
- **Lazy-Loaded Icon Engine:** `7,330` Solar icons (`linear` default, cached locally) with automatic fallback
- **Koi-A Crest Brand Kit:** `brand/` (18 PNGs + favicons), `icons/Icons.lua`, `fonts/` (optional `arkxi-sans` & `jetbrains-mono` TTFs)
- **Built-in Extras:** `LoadingScreen`, `ChangelogCard`, `CommunityCard`, `Squircle`, `ValidateImageBytes`, `GetAsset`, `LoadCustomFont`, `Destroy` / `Unload`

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
