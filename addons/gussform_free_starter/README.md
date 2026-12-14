# Gussform Free UI & Shader Starter (Godot 4)

Production-ready, zero-AI-slop starter pack for **Godot 4** — authored from clean parametric vectors (zero baked-in placeholder text) and genuine `.gdshader` math.

> **Interactive Browser Sandbox (Try Every Pack Live):** https://gussform-game-assets.pages.dev  
> **Unlock the Full Living Mega-Vault (All Full UI Kits + 4-Engine Shaders + Twice-Weekly Lifetime Updates):**  
> - **itch.io:** https://gussform.itch.io/ui-shader-mega-vault  
> - **Gumroad:** https://gussform.gumroad.com/l/zjscbh  

## What's Included in This Godot 4 Starter
1. **`shaders/ps1_bayer_dither.gdshader`** — Authentic 4×4 ordered Bayer dithering + RGB555 color quantization + virtual resolution grid (`canvas_item` post-process for `ColorRect` inside a `CanvasLayer`).
2. **`ui/cozy-survival-hud/`** — 10 blank 9-slice UI assets (SVG + `2x` transparent PNGs + `nine_slice.json`): parchment panel, 4-state terracotta buttons, vital bar frame + health fill, normal/selected slots, and heart icon.
3. **`ui/dark-fantasy-inventory/`** — 10 blank 9-slice dark-fantasy UI assets (SVG + `2x` transparent PNGs + `nine_slice.json`): wrought-iron panel, 4-state crimson buttons, empty/selected/legendary rarity slots, ornate bar frame, and sword icon.

## Quick Setup in Godot 4
- **PS1 Bayer Dither Shader:** Add a `CanvasLayer` → full-rect `ColorRect` (Mouse Filter: `Ignore`) → assign a `ShaderMaterial` with `res://addons/gussform_free_starter/shaders/ps1_bayer_dither.gdshader`.
- **9-Slice UI Panels & Buttons:** Add a `NinePatchRect` or `StyleBoxTexture`, assign any `2x` PNG, and enter the `top/right/bottom/left` margins from `nine_slice.json` (multiplied by `2` for `2x` PNGs).

## Want the Full Vault?
The **Gussform Living Mega-Vault** includes all 30-asset UI kits (`1x`/`2x`/`4x` PNGs + source SVGs + packed sprite sheets), full 3-shader retro CRT/PS1 suites, and every new pack added every Monday & Thursday — royalty-free for unlimited commercial games.

- **Get the Mega-Vault (itch.io):** https://gussform.itch.io/ui-shader-mega-vault
- **Get the Mega-Vault (Gumroad):** https://gussform.gumroad.com/l/zjscbh
- **Live Browser Previews:** https://gussform-game-assets.pages.dev

© 2026 Gussform — Royalty-Free Commercial License (MIT/CC0-compatible for commercial & personal games, no attribution required).
