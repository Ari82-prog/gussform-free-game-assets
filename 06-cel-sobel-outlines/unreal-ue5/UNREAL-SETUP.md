# Gussform — Unreal Engine 5 Setup (`quantized_toon_ramp.hlsl` Free Sample)

Create a **Surface** Material (Shading Model: **Unlit** or wire to **Emissive Color**), insert a **Custom** Material Expression node, paste `quantized_toon_ramp.hlsl` into **Code**, and wire the pins below:

| Pin Name | Direction | Type | Recommended Default / Wire |
| :--- | :--- | :--- | :--- |
| `WorldNormal` | Input | `float3` | `PixelNormalWS` |
| `LightDir` | Input | `float3` | `VectorParameter` `(0.55, 0.42, 0.72)` |
| `ViewDir` | Input | `float3` | `CameraVectorWS` |
| `BaseColor` | Input | `float3` | `VectorParameter` `(0.851, 0.306, 0.204)` |
| `ShadowTintCool` | Input | `float3` | `VectorParameter` `(0.180, 0.267, 0.400)` |
| `MidtoneTintWarm` | Input | `float3` | `VectorParameter` `(0.902, 0.663, 0.302)` |
| `RimColor` | Input | `float3` | `VectorParameter` `(1.000, 0.965, 0.878)` |
| `Band1Threshold` | Input | `float` | `ScalarParameter` `0.12` |
| `Band2Threshold` | Input | `float` | `ScalarParameter` `0.56` |
| `TerminatorSoftness` | Input | `float` | `ScalarParameter` `0.025` |
| `ShadowTintMix` | Input | `float` | `ScalarParameter` `0.62` |
| `MidtoneTintMix` | Input | `float` | `ScalarParameter` `0.22` |
| `RimThreshold` | Input | `float` | `ScalarParameter` `0.58` |
| `RimPower` | Input | `float` | `ScalarParameter` `3.2` |
| `RimStrength` | Input | `float` | `ScalarParameter` `0.78` |
| `SpecularThreshold` | Input | `float` | `ScalarParameter` `0.86` |
| `SpecularStrength` | Input | `float` | `ScalarParameter` `0.45` |
| `Result` | Output | `CMOT Float 3` | Wire to **Emissive Color** |

© 2026 Gussform — Royalty-Free Commercial License.
