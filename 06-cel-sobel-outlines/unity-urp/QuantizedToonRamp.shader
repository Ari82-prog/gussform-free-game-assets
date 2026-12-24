// Gussform — Quantized 3-Band Toon Ramp Shader (Unity URP)
// 3-band quantized cel-shading with crisp shadow terminator, warm/cool hue-shifted
// shadow tinting, stepped Blinn-Phong specular, and view-dependent Fresnel rim light.
// Zero external textures required.
// License: Gussform Royalty-Free Commercial License.

Shader "Gussform/Cel/QuantizedToonRamp"
{
    Properties
    {
        [Header(Surface Palette)]
        _BaseColor ("Albedo Color", Color) = (0.851, 0.306, 0.204, 1.0)
        _ShadowTintCool ("Shadow Tint (Cool)", Color) = (0.180, 0.267, 0.400, 1.0)
        _MidtoneTintWarm ("Midtone Tint (Warm)", Color) = (0.902, 0.663, 0.302, 1.0)
        _RimColor ("Rim & Specular Color", Color) = (1.000, 0.965, 0.878, 1.0)

        [Header(Cel Bands)]
        _Band1Threshold ("Band 1 Threshold (Shadow -> Mid)", Range(-0.5, 0.5)) = 0.12
        _Band2Threshold ("Band 2 Threshold (Mid -> Lit)", Range(0.1, 0.9)) = 0.56
        _TerminatorSoftness ("Terminator Softness", Range(0.002, 0.2)) = 0.025
        _ShadowTintMix ("Shadow Tint Mix", Range(0.0, 1.0)) = 0.62
        _MidtoneTintMix ("Midtone Tint Mix", Range(0.0, 1.0)) = 0.22

        [Header(Rim and Specular)]
        _RimThreshold ("Rim Threshold", Range(0.1, 0.95)) = 0.58
        _RimPower ("Rim Power", Range(1.0, 8.0)) = 3.2
        _RimStrength ("Rim Strength", Range(0.0, 1.5)) = 0.78
        _SpecularThreshold ("Specular Threshold", Range(0.5, 0.99)) = 0.86
        _SpecularStrength ("Specular Strength", Range(0.0, 1.5)) = 0.45
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Opaque"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Geometry"
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _SHADOWS_SOFT

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                half4 _ShadowTintCool;
                half4 _MidtoneTintWarm;
                half4 _RimColor;
                float _Band1Threshold;
                float _Band2Threshold;
                float _TerminatorSoftness;
                float _ShadowTintMix;
                float _MidtoneTintMix;
                float _RimThreshold;
                float _RimPower;
                float _RimStrength;
                float _SpecularThreshold;
                float _SpecularStrength;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS   : TEXCOORD1;
            };

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                VertexPositionInputs posInputs = GetVertexPositionInputs(IN.positionOS.xyz);
                VertexNormalInputs normInputs = GetVertexNormalInputs(IN.normalOS);
                OUT.positionCS = posInputs.positionCS;
                OUT.positionWS = posInputs.positionWS;
                OUT.normalWS   = normInputs.normalWS;
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float3 N = normalize(IN.normalWS);
                float3 V = normalize(GetWorldSpaceViewDir(IN.positionWS));

                float4 shadowCoord = TransformWorldToShadowCoord(IN.positionWS);
                Light mainLight = GetMainLight(shadowCoord);
                float3 L = normalize(mainLight.direction);

                float ndotl = dot(N, L);
                float atten = mainLight.shadowAttenuation * mainLight.distanceAttenuation;
                float litSignal = ndotl * atten;

                float soft = max(_TerminatorSoftness, 0.001);
                float midMask = smoothstep(_Band1Threshold - soft, _Band1Threshold + soft, litSignal);
                float litMask = smoothstep(_Band2Threshold - soft, _Band2Threshold + soft, litSignal);

                half3 albedo = _BaseColor.rgb;
                half3 deepCol = lerp(albedo * 0.34h, albedo * _ShadowTintCool.rgb * 1.15h, (half)_ShadowTintMix);
                half3 midCol  = lerp(albedo * 0.78h, albedo * lerp(half3(1.0h, 1.0h, 1.0h), _MidtoneTintWarm.rgb, 0.55h), (half)_MidtoneTintMix);
                half3 litCol  = albedo * 1.06h;

                half3 celCol = lerp(deepCol, midCol, (half)midMask);
                celCol = lerp(celCol, litCol, (half)litMask);

                // Stepped Blinn-Phong specular highlight
                float3 H = normalize(L + V);
                float ndoth = saturate(dot(N, H));
                float specBand = smoothstep(_SpecularThreshold - soft, _SpecularThreshold + soft, ndoth) * litMask;
                half3 specContrib = _RimColor.rgb * (half)(specBand * _SpecularStrength);

                // View-dependent Fresnel rim light gated toward lit hemisphere
                float fresnel = pow(saturate(1.0 - saturate(dot(N, V))), _RimPower);
                float rimGate = smoothstep(-0.15, 0.35, ndotl);
                float rimBand = smoothstep(_RimThreshold - soft * 1.5, _RimThreshold + soft * 1.5, fresnel * rimGate);
                half3 rimContrib = _RimColor.rgb * (half)(rimBand * _RimStrength * atten);

                half3 finalColor = (celCol + rimContrib + specContrib) * mainLight.color;
                return half4(finalColor, _BaseColor.a);
            }
            ENDHLSL
        }
    }
}
