// Gussform — Stylized Water Surface Shader (Unity URP)
// Gerstner/sine multi-wave vertex displacement, analytical normals,
// Beer-Lambert shallow-to-deep absorption, Schlick Fresnel sheen, and sun glints.
// Requires URP Depth Texture & Opaque Texture enabled on the URP Asset.
// License: Royalty-Free Commercial (see LICENSE.txt)

Shader "Gussform/Water/StylizedWaterSurface"
{
    Properties
    {
        [Header(Colors)]
        _ShallowColor ("Shallow Color", Color) = (0.282, 0.659, 0.627, 0.72)
        _MidColor ("Mid Color", Color) = (0.090, 0.420, 0.471, 0.88)
        _DeepColor ("Deep Color", Color) = (0.047, 0.200, 0.251, 0.98)
        _SkyReflectColor ("Sky Reflect Color", Color) = (0.812, 0.878, 0.871, 1)
        _SunSpecColor ("Sun Specular Color", Color) = (0.996, 0.976, 0.910, 1)

        [Header(Depth Absorption)]
        _DepthAbsorption ("Depth Absorption", Range(0.05, 3.0)) = 0.65
        _MidBlendDepth ("Mid Blend Depth", Range(0.2, 8.0)) = 1.8
        _RefractionStrength ("Refraction Strength", Range(0.0, 0.08)) = 0.018

        [Header(Waves)]
        _WaveAmplitude ("Wave Amplitude", Range(0.0, 0.6)) = 0.14
        _WaveFrequency ("Wave Frequency", Range(0.2, 4.0)) = 1.15
        _WaveSpeed ("Wave Speed", Range(0.0, 4.0)) = 1.25
        _WaveSteepness ("Wave Steepness", Range(0.0, 0.85)) = 0.38

        [Header(Fresnel and Specular)]
        _FresnelPower ("Fresnel Power", Range(1.0, 8.0)) = 3.5
        _FresnelStrength ("Fresnel Strength", Range(0.0, 1.0)) = 0.55
        _SpecSharpness ("Specular Sharpness", Range(16.0, 256.0)) = 110.0
        _SpecStrength ("Specular Strength", Range(0.0, 2.5)) = 1.15
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite On
            Cull Back

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half4 _ShallowColor;
                half4 _MidColor;
                half4 _DeepColor;
                half4 _SkyReflectColor;
                half4 _SunSpecColor;
                float _DepthAbsorption;
                float _MidBlendDepth;
                float _RefractionStrength;
                float _WaveAmplitude;
                float _WaveFrequency;
                float _WaveSpeed;
                float _WaveSteepness;
                float _FresnelPower;
                float _FresnelStrength;
                float _SpecSharpness;
                float _SpecStrength;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 worldPos : TEXCOORD0;
                float3 worldNormal : TEXCOORD1;
                float4 screenPos : TEXCOORD2;
                float waveHeight : TEXCOORD3;
            };

            float3 GerstnerWave(
                float2 pos, float2 dir, float steepness, float freq, float amp, float phase,
                inout float3 tangent, inout float3 binormal)
            {
                float2 d = normalize(dir);
                float f = dot(d, pos) * freq + phase;
                float s = sin(f);
                float c = cos(f);

                tangent += float3(
                    -d.x * d.x * (steepness * s),
                    d.x * (amp * freq * c),
                    -d.x * d.y * (steepness * s)
                );
                binormal += float3(
                    -d.x * d.y * (steepness * s),
                    d.y * (amp * freq * c),
                    -d.y * d.y * (steepness * s)
                );
                return float3(d.x * (steepness * amp * c), amp * s, d.y * (steepness * amp * c));
            }

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                float3 baseWS = TransformObjectToWorld(IN.positionOS.xyz);
                float t = _Time.y * _WaveSpeed;

                float3 tangent = float3(1.0, 0.0, 0.0);
                float3 binormal = float3(0.0, 0.0, 1.0);
                float3 disp = 0.0;

                disp += GerstnerWave(baseWS.xz, float2(1.0, 0.35), _WaveSteepness, _WaveFrequency, _WaveAmplitude * 0.55, t, tangent, binormal);
                disp += GerstnerWave(baseWS.xz, float2(-0.42, 0.91), _WaveSteepness * 0.75, _WaveFrequency * 1.48, _WaveAmplitude * 0.30, t * 1.28, tangent, binormal);
                disp += GerstnerWave(baseWS.xz, float2(0.28, -0.96), _WaveSteepness * 0.5, _WaveFrequency * 2.35, _WaveAmplitude * 0.15, t * 1.72, tangent, binormal);

                float3 worldPos = baseWS + disp;
                OUT.worldPos = worldPos;
                OUT.worldNormal = normalize(cross(binormal, tangent));
                OUT.positionCS = TransformWorldToHClip(worldPos);
                OUT.screenPos = ComputeScreenPos(OUT.positionCS);
                OUT.waveHeight = disp.y;
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float2 screenUV = IN.screenPos.xy / IN.screenPos.w;
                float rawDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams);
                float surfaceEyeDepth = IN.screenPos.w;
                float waterDepth = max(sceneEyeDepth - surfaceEyeDepth, 0.0);

                // Beer-Lambert shallow-to-deep absorption
                float absorb = 1.0 - exp(-waterDepth * _DepthAbsorption);
                float midT = saturate(waterDepth / max(_MidBlendDepth, 0.001));
                half3 waterTint = lerp(_ShallowColor.rgb, _MidColor.rgb, smoothstep(0.0, 1.0, midT));
                waterTint = lerp(waterTint, _DeepColor.rgb, smoothstep(0.25, 1.0, absorb));

                // Screen-space refraction
                float3 n = normalize(IN.worldNormal);
                float2 refractUV = saturate(screenUV + n.xz * _RefractionStrength * saturate(waterDepth * 0.5));
                half3 seabed = SampleSceneColor(refractUV);
                float opacity = lerp(_ShallowColor.a, _DeepColor.a, saturate(absorb * 1.15));
                half3 col = lerp(seabed * lerp(half3(1, 1, 1), _ShallowColor.rgb * 1.35h, 0.45h), waterTint, opacity);

                // Subsurface crest scatter
                float crest = smoothstep(0.0, max(_WaveAmplitude, 0.001), IN.waveHeight);
                col += _ShallowColor.rgb * (crest * 0.14h);

                // Schlick Fresnel reflection
                float3 v = normalize(GetWorldSpaceViewDir(IN.worldPos));
                float ndotv = saturate(dot(n, v));
                float fresnel = pow(1.0 - ndotv, _FresnelPower) * _FresnelStrength;
                col = lerp(col, _SkyReflectColor.rgb, saturate(fresnel));

                // Stylized sun specular glint
                Light mainLight = GetMainLight();
                float3 l = normalize(mainLight.direction);
                float3 h = normalize(l + v);
                float specRaw = pow(max(dot(n, h), 0.0), _SpecSharpness);
                float specCrisp = smoothstep(0.18, 0.62, specRaw) * 0.65 + specRaw * 0.35;
                col += _SunSpecColor.rgb * mainLight.color * (specCrisp * _SpecStrength);

                return half4(col, 1.0h);
            }
            ENDHLSL
        }
    }
}
