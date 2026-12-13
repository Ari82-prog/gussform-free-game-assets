// Gussform — PS1 4x4 Bayer Ordered Dither & Color Quantization (Unity URP Fullscreen)
// Assign to a URP Full Screen Pass Renderer Feature material.
// © 2026 Gussform — Royalty-Free Commercial License

Shader "Gussform/PostProcess/PS1BayerDither"
{
    Properties
    {
        _VirtualResolution ("Virtual Resolution", Vector) = (320, 240, 0, 0)
        _ColorSteps ("Color Steps Per Channel", Range(4, 32)) = 16
        _DitherStrength ("Bayer Dither Strength", Range(0, 1.5)) = 0.85
        _GammaLift ("Gamma Lift", Range(0.7, 1.4)) = 1.0
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }
        ZWrite Off
        Cull Off
        ZTest Always

        Pass
        {
            Name "GussformPS1BayerDither"

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _VirtualResolution;
                float _ColorSteps;
                float _DitherStrength;
                float _GammaLift;
            CBUFFER_END

            float Bayer4x4(float2 pixelPos)
            {
                int x = (int)fmod(pixelPos.x, 4.0);
                int y = (int)fmod(pixelPos.y, 4.0);
                int idx = y * 4 + x;

                static const float kMatrix[16] = {
                     0.0,  8.0,  2.0, 10.0,
                    12.0,  4.0, 14.0,  6.0,
                     3.0, 11.0,  1.0,  9.0,
                    15.0,  7.0, 13.0,  5.0
                };
                return (kMatrix[idx] / 16.0) - 0.5;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                float2 res = max(_VirtualResolution.xy, float2(32.0, 32.0));
                float2 snappedUV = (floor(input.texcoord * res) + 0.5) / res;

                float3 col = SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_PointClamp, snappedUV).rgb;
                col = pow(max(col, 0.0), _GammaLift);

                float2 vPixel = floor(input.texcoord * res);
                float threshold = Bayer4x4(vPixel) * (_DitherStrength / max(_ColorSteps, 1.0));

                float3 dithered = saturate(col + threshold.xxx);
                float3 quantized = floor(dithered * _ColorSteps + 0.5) / _ColorSteps;

                return half4(quantized, 1.0);
            }
            ENDHLSL
        }
    }
}
