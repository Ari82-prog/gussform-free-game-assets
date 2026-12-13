# Gussform — Unreal Engine 5 Custom Material Node Setup

All three shaders in `unreal-ue5/` are production-ready **UE5 Custom Material Expression** snippets. Create a Material, add a **Custom** node, paste the `.hlsl` contents into **Code**, set **Output Type** to `CMOT Float 3`, and wire the exact pins below.

---

## 1. `ps1_bayer_dither.hlsl` (Post Process Material)

Set Material Domain to **Post Process** and Blendable Location to **After Tonemapping** (or **Before Tonemapping** for sharper dither). To snap UVs to `VirtualRes` before sampling `SceneTexture:PostProcessInput0`, feed `(floor(ScreenPosition * VirtualRes) + 0.5) / VirtualRes` into the `SceneTexture` UV pin.

| Pin Name | Direction | Type | Recommended Default / Wire |
| :--- | :--- | :--- | :--- |
| `SceneColor` | Input | `float3` | `SceneTexture:PostProcessInput0` (Color RGB) |
| `UV` | Input | `float2` | `ScreenPosition` (ViewportUV) |
| `VirtualRes` | Input | `float2` | `Constant2Vector` `(320, 240)` |
| `ColorSteps` | Input | `float` | `ScalarParameter` `16.0` (Range `4–32`) |
| `DitherStrength` | Input | `float` | `ScalarParameter` `0.85` (Range `0.0–1.5`) |
| `GammaLift` | Input | `float` | `ScalarParameter` `1.0` (Range `0.7–1.4`) |
| `Result` | Output | `CMOT Float 3` | Wire to **Emissive Color** |

---

## 2. `crt_aperture_barrel.hlsl` (Post Process Material)

Set Material Domain to **Post Process**. Uses `SceneTextureLookup(..., 14, false)` (`PPI_PostProcessInput0`).

| Pin Name | Direction | Type | Recommended Default / Wire |
| :--- | :--- | :--- | :--- |
| `UV` | Input | `float2` | `ScreenPosition` (ViewportUV) |
| `ScreenPos` | Input | `float2` | `ScreenPosition` (PixelPosition) |
| `Curvature` | Input | `float` | `ScalarParameter` `0.18` |
| `ScanlineCount` | Input | `float` | `ScalarParameter` `240.0` |
| `ScanlineIntensity` | Input | `float` | `ScalarParameter` `0.32` |
| `GrilleStrength` | Input | `float` | `ScalarParameter` `0.18` |
| `ChromaOffset` | Input | `float` | `ScalarParameter` `0.0025` |
| `VignetteStrength` | Input | `float` | `ScalarParameter` `0.38` |
| `Result` | Output | `CMOT Float 3` | Wire to **Emissive Color** |

---

## 3. `ps1_affine_jitter.hlsl` (Surface Material — World Position Offset)

Set Material Domain to **Surface** (Unlit or Default Lit with Roughness = `1.0`). Wire the output directly to **World Position Offset**.

| Pin Name | Direction | Type | Recommended Default / Wire |
| :--- | :--- | :--- | :--- |
| `WorldPos` | Input | `float3` | `AbsoluteWorldPosition` (Excluding Material Shader Offsets) |
| `SnapGridSize` | Input | `float` | `ScalarParameter` `2.5` (Unreal cm grid step) |
| `JitterStrength` | Input | `float` | `ScalarParameter` `1.0` (Range `0.0–1.0`) |
| `Result` | Output | `CMOT Float 3` | Wire to **World Position Offset** |

---

© 2026 Gussform — Royalty-Free Commercial License.
