# Gussform — Unreal Engine 5 Custom Material Node Setup (Free Sample)

## `stylized_water_surface.hlsl` (Gerstner Wave WPO)

Use a subdivided water plane mesh. Set Blend Mode to **Translucent**, insert a **Custom** node, paste `stylized_water_surface.hlsl` into **Code**, set **Output Type** to `CMOT Float 3`, and wire the exact pins below. Pair with a **DepthFade** node (Fade Distance `180.0`) lerping `ShallowColor` (`#48A8A0`) to `DeepColor` (`#0C3340`) and a **Fresnel** node (Exponent `3.5`) lerping toward `SkyReflectColor` (`#CFE0DE`).

| Pin Name | Direction | Type | Recommended Default / Wire |
| :--- | :--- | :--- | :--- |
| `WorldPos` | Input | `float3` | `AbsoluteWorldPosition` (Excluding Material Shader Offsets) |
| `Time` | Input | `float` | `Time` node |
| `WaveAmplitude` | Input | `float` | `ScalarParameter` `0.14` (meters, Range `0.0–0.6`) |
| `WaveFrequency` | Input | `float` | `ScalarParameter` `1.15` (Range `0.2–4.0`) |
| `WaveSpeed` | Input | `float` | `ScalarParameter` `1.25` (Range `0.0–4.0`) |
| `WaveSteepness` | Input | `float` | `ScalarParameter` `0.38` (Range `0.0–0.85`) |
| `Result` | Output | `CMOT Float 3` | Wire to **World Position Offset** |

© 2026 Gussform — Royalty-Free Commercial License.
