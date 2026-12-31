# ArkxiUI

Monochrome AMOLED Glass Roblox UI library built for **Arkxi-Hub** (current release: `v2.1.0-Arkxi`).

## Highlights

- **Monochrome AMOLED Glass Identity:** pure black and charcoal tonal surfaces (`#0E0E10` shell, `#0A0A0C` sidebar, `#161618` cards, `#1F1F22` hover, `#26262A` controls, `#2C2C30` borders) paired with restrained white typography (`#F5F5F7`), `#A1A1AA` secondary text, and WCAG AA-compliant `#8A8A93` placeholders (`>= 4.5:1` on `#161618`). Default themes `Arkxi-Theme`, `AMOLED Dark`, and `Arkxi-PureBlack` are pure monochrome; `Arkxi-Sapphire`, `Arkxi-Indigo`, `Arkxi-Crimson`, and `Arkxi-Emerald` remain opt-in secondary palettes.
- **5 Material Profiles:** live switching via `ArkxiUI:SetMaterialProfile(name)` / `Window:SetMaterialProfile(name)` across `Clear Glass`, `Frosted Glass` (default), `Dark Glass`, `Solid Surface`, and `Performance Mode` (forces blur off). Pairs with `GuiService.PreferredTransparency`, Reduced Motion, and High Contrast accessibility hooks.
- **Concentric G² Continuous Squircles:** unified 9-slice shape table (`24px` window → `18px` / `12px` card → `9px` control → `6px` small → `999px` pill) scaled with live `UIScale`.
- **Command Palette (`Ctrl+K`):** top-anchored, viewport-clamped search and action palette with tab/action quick jumps, arrow-key navigation, `Enter` activation, and `Escape` / outside-click dismissal.
- **Adaptive Floating OpenPill:** safe-area aware (`GuiService:GetGuiInset()`), `>= 44px` touch hitbox, native 6-dot drag grip (zero HTTP icon dependency), monochrome ThemeTag reactivity, and compact crest ↔ expanded wordmark morph.
- **Pure-Procedural Capsule Toggle:** spring-animated monochrome capsule switch (`#F5F5F7` ON track with `#0A0A0B` thumb / `#2E2E33` OFF track) with zero external spritesheet texture dependency.
- **Icon Engine & Brand Kit:** lazy-loaded Solar icons (`linear` default, version-busted cache `icons_v2`, transient failure retry, third-party Lucide fallback opt-in only) plus `brand/` Koi-A Crest assets and optional `fonts/`.
- **Built-in Extras & Hardened Lifecycle:** `LoadingScreen`, `ChangelogCard`, `CommunityCard`, `Squircle`, `ValidateImageBytes`, deterministic hash-keyed `GetAsset`, `LoadCustomFont`, explicit `DisplayOrder` hierarchy (`Window=10`, `Dropdown=20`, `Notification=30`, `Dialog/Popup/Palette=40`, `Tooltip=50`), and zero-leak `Destroy()` / `Unload()` clearing `Signals`, `FontObjects`, `Objects`, and `ThemeChangeCallbacks`.

## Honest Blur Disclosure (`UIBlur` vs `DepthOfFieldEffect`)

Roblox does not expose an unrestricted, real-time CSS-style frosted backdrop blur behind arbitrary `ScreenGui` frames in live published experiences. Any native `UIBlur` creation is guarded behind `pcall(Instance.new, "UIBlur")` and remains **OFF by default**.

The optional **3D Scene Focus Blur** toggle (`Acrylic = false` by default) uses Roblox's `DepthOfFieldEffect` to soften the 3D scene behind the UI rather than performing true screen-space backdrop blur. It stays off unless explicitly enabled, respects user off state across `Window:Open()`, and is automatically disabled in `Performance Mode` and low graphics quality levels.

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
