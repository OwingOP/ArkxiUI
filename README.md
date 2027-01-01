# ArkxiUI

**Solid Surface AMOLED Monochrome** Roblox UI library built for **Arkxi-Hub** (`v2.2` UX & animation update; library `Version = "2.1.0-Arkxi"` retained for existing stale-build guards).

## Highlights

- **Solid Surface AMOLED Monochrome Default:** crisp, fully opaque 3-step obsidian elevation (`Transparent = false`, `GlassAlpha = 0`, `Acrylic = false`, zero glass haze, zero skybox bleed, zero noise grain by default) — `#0C0C0E` shell, `#08080A` sidebar, `#141417` cards, `#1C1C20` hover, `#222226` controls, `#2E2E33` / `#36363D` borders, `#F5F5F7` primary text/accent, `#A1A1AA` secondary text, and WCAG AA-compliant `#8A8A93` placeholders (`>= 4.5:1`). Default themes `Arkxi-Theme`, `AMOLED Dark`, and `Arkxi-PureBlack` are pure monochrome; `Arkxi-Sapphire`, `Arkxi-Indigo`, `Arkxi-Crimson`, and `Arkxi-Emerald` remain opt-in secondary palettes.
- **5 Material Profiles:** live switching via `ArkxiUI:SetMaterialProfile(name)` / `Window:SetMaterialProfile(name)` with **`Solid Surface`** as the default; `Clear Glass`, `Frosted Glass`, `Dark Glass`, and `Performance Mode` (forces blur off) are opt-in. Pairs with `GuiService.PreferredTransparency`, Reduced Motion, and High Contrast accessibility hooks.
- **Concentric G² Continuous Squircles:** unified 9-slice shape table (`24px` window → `18px` / `12px` card → `9px` control → `6px` small → `999px` pill) scaled with live `UIScale`.
- **v2.2 Interaction & Animation Polish:** Airflow-inspired native behaviors without external imports — cached `TweenInfo` dictionary, window drag-fade snapshot/restore preserving `NoDragFade` handles with zero drift, `UIScale` window open/close (`0.94 ↔ 1.0`), generation-guarded tab switches (`_tabGen`) with optional sliding `TabHighlight` support, `Window:ArkxiTab` alias (`Window.Tab` kept for compatibility), Topbar magnifying-glass Search trigger wired to Command Palette, and mobile touch fixes across `Toggle` (stuck-input recovery + angled thumb scroll guard), `Dropdown` (`0.12s` open grace + dual-Y `IgnoreGuiInset` hit-check), `Colorpicker` (scroll lock while dragging), and `ScrollWheel` (parent scroll lock while dragging).
- **Command Palette (`Ctrl+K`):** compact, opaque, top-anchored, viewport-clamped search and action palette with tab/action quick jumps, arrow-key navigation, `Enter` activation, and `Escape` / outside-click dismissal.
- **Adaptive Floating OpenPill:** safe-area aware (`GuiService:GetGuiInset()`), `>= 44px` touch hitbox, native 6-dot drag grip (zero HTTP icon dependency), monochrome ThemeTag reactivity, and compact crest ↔ expanded wordmark morph.
- **Pure-Procedural Capsule Toggle:** spring-animated monochrome capsule switch (`#F5F5F7` ON track with `#0A0A0B` thumb / `#2E2E33` OFF track) with zero external spritesheet texture dependency.
- **Icon Engine & Brand Kit:** lazy-loaded Solar icons (`linear` default, verified aliases, version-busted cache `icons_v2`, transient failure retry, third-party Lucide fallback opt-in only) plus `brand/` Koi-A Crest assets and optional `fonts/`.
- **Built-in Extras & Hardened Lifecycle:** `LoadingScreen`, `ChangelogCard`, `CommunityCard`, `Squircle`, `ValidateImageBytes`, deterministic hash-keyed `GetAsset`, `LoadCustomFont`, explicit `DisplayOrder` hierarchy (`Window=10`, `Dropdown=20`, `Notification=30`, `Dialog/Popup/Palette=40`, `Tooltip=50`), and zero-leak `Destroy()` / `Unload()` clearing `Signals`, `ActiveTweens`, `FontObjects`, `Objects`, and `ThemeChangeCallbacks`.

## Honest Blur Disclosure (`UIBlur` vs `DepthOfFieldEffect`)

Roblox does not expose an unrestricted, real-time CSS-style frosted backdrop blur behind arbitrary `ScreenGui` frames in live published experiences. Any native `UIBlur` creation is guarded behind `pcall(Instance.new, "UIBlur")` and remains **OFF by default**.

The optional **3D Scene Focus Blur** toggle (`Acrylic = false` by default) uses Roblox's `DepthOfFieldEffect` to soften the 3D scene behind the UI rather than performing true screen-space backdrop blur. It stays off unless explicitly enabled, respects user off state across `Window:Open()`, and is disabled in `Solid Surface`, `Performance Mode`, and low graphics quality levels.

## Quick Loadstring

```lua
local ArkxiUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI.lua"))()
```

Run the full showcase:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI_Example.lua"))()
```

## Rebuild `ArkxiUI.lua` from `src/`

The bundler outputs Lua 5.1- and Lua 5.4-compatible `ArkxiUI.lua`:

```bash
python3 build/bundle.py
```

Verify syntax before committing:

```bash
luac5.1 -p ArkxiUI.lua && luac5.4 -p ArkxiUI.lua
```

## CodeRabbit PR Workflow

Pull requests targeting `main` are reviewed automatically via `.coderabbit.yaml` (v2 schema, `chat.auto_reply: true`, assertive review profile). Generated bundle and static asset paths (`ArkxiUI.lua`, `brand/**`, `icons/**`, `fonts/**`) are excluded from review noise, while `src/**/*.lua` is checked for Lua 5.1/Luau compatibility, connection leaks, `UIScale` math, `pcall` guards, theme reactivity, and monochrome brand compliance.

## Community & License

- **Discord:** https://discord.gg/sMCHwCjEnp
- **License:** MIT (`LICENSE`)
