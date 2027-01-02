# ArkxiUI

**Solid Surface AMOLED Monochrome** Roblox UI library built for **Arkxi-Hub** (v2.3 + P0/P1/P2 update; `Version = "2.1.0-Arkxi"` retained for existing stale-build guards).

## Core Design & Defaults

- **Solid Surface AMOLED Monochrome Default:** fully opaque 3-step obsidian elevation (`MaterialProfile = "Solid Surface"`, `Transparent = false`, `GlassAlpha = 0`, `Acrylic = false`) — `#0C0C0E` shell, `#08080A` sidebar, `#141417` cards, `#1C1C20` hover, `#222226` controls, `#2E2E33` / `#36363D` borders, `#F5F5F7` primary text/accent, `#A1A1AA` secondary text, and WCAG AA `#8A8A93` placeholders (`>= 4.5:1`). Colored themes (`Arkxi-Sapphire`, `Arkxi-Indigo`, `Arkxi-Crimson`, `Arkxi-Emerald`) and glass profiles (`Clear Glass`, `Frosted Glass`, `Dark Glass`, `Performance Mode`) are opt-in.
- **Concentric G² Continuous Squircles:** unified 9-slice shape table (`24px` window → `18px`/`12px` card → `9px` control → `6px` small → `999px` pill) scaled with live `UIScale`.
- **Hardened Lifecycle:** explicit `DisplayOrder` hierarchy (`Window=10`, `Dropdown=20`, `Notification=30`, `Dialog/Popup/Palette=40`, `Tooltip=50`), `ClaimInput`/`ReleaseInput` pointer arbitration, `GuiService:GetGuiInset()` safe-area centering with `_fitScale`, `Command Palette` (`Ctrl+K`), Solar icons (`linear` default), and zero-leak `Destroy()` clearing `Signals`, `ActiveTweens`, `FontObjects`, `Objects`, and `ThemeChangeCallbacks`.

## Feature Highlights

### P0 — Telemetry, Actions & Persistence
- **`Status`** — 6 monochrome variants (`Plain`, `Row`, `Badge`, `Dot`, `Bar`, `Stat`) with `:Set()`, `:SetValue()`, `:SetProgress(val, max)`, and `:SetTone()`.
- **`Log`** — timestamped ring-buffer console with `MaxEntries`, `MaxRows`, tones, `:Add()`, `:Clear()`, `:Get()`, `:Count()`, and `:SetMaxEntries()`.
- **`ButtonRow`** — equal-width inline button rows with `Primary`/`Secondary`/`Danger`/`Ghost` variants, `:SetText()`, `:SetCallback()`, `:Lock()`, and `:Unlock()`.
- **Theme CRUD** — `ListThemes`, `CreateTheme`, `SaveTheme`, `LoadTheme`, `DeleteTheme` (protects built-in `Arkxi-Theme`), and `SetDefaultTheme` / `GetDefaultTheme`.
- **`ConfigManager:RenameConfig`** — atomic disk move preserving `Elements`, `CustomData`, `AutoLoad`, and active config pointer, with traversal/collision guards.

### P1 — Sections, Drag Previews, Dynamic Island & Subtabs
- **`Section` Collapse & Pop-Out** — generation-guarded (`collapseGen`) expand/collapse with `:ToggleCollapse()` / `:IsCollapsed()`, plus opt-in `PopOut = true` detachable floating panels (`:PopOut()`, `:Dock()`, `:IsPoppedOut()`) clamped inside `ViewportSize` minus `GuiInset` and reusing `Creator.Drag`.
- **`DragStyles`** — exposed on `ArkxiUI.DragStyles` and `Creator.DragStyles`: `"Outline"`, `"Brackets"`, `"Ghost"`, `"Frame"`, and `"Off"` (default, keeps drag-fade snapshot/restore with zero drift). Switch live via `Window:SetDragStyle(style)`.
- **Dynamic Island (`OpenButtonMain`)** — extends the existing floating pill with `:MorphMinimize()`, `:MorphRestore(onDone)`, and `:SetIslandMode(enabled)`, preserving `SetCompact`, `SetIcon`, `SetScale`, `Edit`, `Flash`, and the 6-dot grip.
- **`Tabbox`** — horizontal scrollable subtab pill bar + `CanvasGroup` pages (with `Frame` fallback) sharing `TabFactory.AnimateSwitch` with main tabs. (`TabHighlight` remains intentionally disabled/`nil`.)

### P2 — Appearance Controls & Composite Managers
- **Adjustable Corner Radius** — `SetCornerRadius(mult)` / `SetRoundness(mult)` / `GetRoundness()` on `DynamicShape`, `ArkxiUI`, and `Window` (default `1.0`, clamped `[0, 1.5]`; skips pill/full-round shapes with radius `0` or `>= 99`).
- **Density Presets** — `Window:SetDensity(mode)` / `Window:GetDensity()` supporting `"Compact"`, `"Default"` (baseline spacing unchanged), and `"Comfortable"` with tracked live-element listener cleanup.
- **`ThemeManager`** — composite card combining `Status`, `Dropdown`, `Input`, `Colorpicker`s, `ButtonRow`s, and `Log` for full theme CRUD.
- **`ConfigManager`** — composite card for config create/save/load/rename/delete/AutoLoad, degrading gracefully when executor FS APIs are unavailable.
- **`SettingsPanel`** — composite card exposing `UI Scale`, `Density`, `Corner Radius`, `Drag Style`, `Material Profile`, `Glass Transparency`, `Background Image URL`, `Reduced Motion`, and `High Contrast` without mutating defaults on init.

## Honest Blur Disclosure (`UIBlur` vs `DepthOfFieldEffect`)

Roblox does not expose an unrestricted, real-time CSS-style frosted backdrop blur behind arbitrary `ScreenGui` frames in published experiences. Native `UIBlur` creation is guarded behind `pcall(Instance.new, "UIBlur")` and stays **OFF by default**.

The optional **3D Scene Focus Blur** toggle (`Acrylic = false` by default) uses Roblox's `DepthOfFieldEffect` to soften the 3D scene behind the UI rather than performing screen-space backdrop blur. It stays off unless explicitly enabled, respects user off state across `Window:Open()`, and is disabled in `Solid Surface`, `Performance Mode`, and low graphics quality levels.

## Quick Loadstring (`main`)

```lua
local ArkxiUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI.lua"))()
```

Run the unified showcase:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/OwingOP/ArkxiUI/main/ArkxiUI_Example.lua"))()
```

## Rebuild & Verify

```bash
python3 build/bundle.py
luac5.1 -p ArkxiUI.lua ArkxiUI_Example.lua && luac5.4 -p ArkxiUI.lua ArkxiUI_Example.lua
```

## CodeRabbit PR Workflow

Pull requests targeting `main` are reviewed via `.coderabbit.yaml`. Generated bundle and static asset paths (`ArkxiUI.lua`, `brand/**`, `icons/**`, `fonts/**`) are excluded while `src/**/*.lua` is checked for Lua 5.1/Luau compatibility, connection leaks, `UIScale` math, `pcall` guards, theme reactivity, and monochrome brand compliance.

## Community & License

- **Discord:** https://discord.gg/sMCHwCjEnp
- **License:** MIT (`LICENSE`)
