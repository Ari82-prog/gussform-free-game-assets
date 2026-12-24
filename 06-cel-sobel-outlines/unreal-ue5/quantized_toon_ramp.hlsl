// Gussform — Quantized 3-Band Toon Ramp (Unreal Engine 5 Custom Material Node)
// Output Type: CMOT Float 3 (wire to Emissive Color in an Unlit Material, or BaseColor).
// Inputs:
//   WorldNormal (float3), LightDir (float3), ViewDir (float3),
//   BaseColor (float3), ShadowTintCool (float3), MidtoneTintWarm (float3), RimColor (float3),
//   Band1Threshold (float), Band2Threshold (float), TerminatorSoftness (float),
//   ShadowTintMix (float), MidtoneTintMix (float),
//   RimThreshold (float), RimPower (float), RimStrength (float),
//   SpecularThreshold (float), SpecularStrength (float)
// License: Gussform Royalty-Free Commercial License.

float3 N = normalize(WorldNormal);
float3 L = normalize(LightDir);
float3 V = normalize(ViewDir);

float ndotl = dot(N, L);
float soft = max(TerminatorSoftness, 0.001);

// 3-band quantized cel ramp (Deep Shadow -> Warm Midtone -> Sunlit Key)
float midMask = smoothstep(Band1Threshold - soft, Band1Threshold + soft, ndotl);
float litMask = smoothstep(Band2Threshold - soft, Band2Threshold + soft, ndotl);

// Hue-shifted shadow & midtone colors
float3 deepCol = lerp(BaseColor * 0.34, BaseColor * ShadowTintCool * 1.15, saturate(ShadowTintMix));
float3 midCol  = lerp(BaseColor * 0.78, BaseColor * lerp(float3(1.0, 1.0, 1.0), MidtoneTintWarm, 0.55), saturate(MidtoneTintMix));
float3 litCol  = BaseColor * 1.06;

float3 celCol = lerp(deepCol, midCol, midMask);
celCol = lerp(celCol, litCol, litMask);

// Hard-edged Blinn-Phong specular highlight
float3 H = normalize(L + V);
float ndoth = saturate(dot(N, H));
float specBand = smoothstep(SpecularThreshold - soft, SpecularThreshold + soft, ndoth) * litMask;
float3 specContrib = RimColor * (specBand * SpecularStrength);

// View-dependent Fresnel rim light gated toward the lit hemisphere
float fresnel = pow(saturate(1.0 - saturate(dot(N, V))), max(RimPower, 0.5));
float rimGate = smoothstep(-0.15, 0.35, ndotl);
float rimBand = smoothstep(RimThreshold - soft * 1.5, RimThreshold + soft * 1.5, fresnel * rimGate);
float3 rimContrib = RimColor * (rimBand * RimStrength);

return celCol + rimContrib + specContrib;
