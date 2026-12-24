#version 300 es
// Gussform — Quantized 3-Band Toon Ramp Fragment Shader (WebGL2 MRT)
// Outputs cel-shaded color (location 0) and encoded world normal + linear depth (location 1)
// for downstream halftone/crosshatch and 3x3 Sobel outline passes.
// License: Gussform Royalty-Free Commercial License.

precision highp float;

in vec3 vWorldPos;
in vec3 vWorldNormal;
in vec3 vViewPos;
in vec3 vAlbedo;

uniform vec3 uCameraPos;
uniform vec3 uLightDir;
uniform float uFarPlane;

uniform vec3 uShadowTintCool;
uniform vec3 uMidtoneTintWarm;
uniform vec3 uRimColor;

uniform float uBand1Threshold;
uniform float uBand2Threshold;
uniform float uTerminatorSoftness;
uniform float uShadowTintMix;
uniform float uMidtoneTintMix;

uniform float uRimThreshold;
uniform float uRimPower;
uniform float uRimStrength;
uniform float uSpecularThreshold;
uniform float uSpecularStrength;

layout(location = 0) out vec4 oColor;
layout(location = 1) out vec4 oNormalDepth;

void main() {
    vec3 N = normalize(vWorldNormal);
    vec3 L = normalize(uLightDir);
    vec3 V = normalize(uCameraPos - vWorldPos);

    float ndotl = dot(N, L);
    float soft = max(uTerminatorSoftness, 0.001);

    // 3-band quantized cel ramp (Deep Shadow -> Warm Midtone -> Sunlit Key)
    float midMask = smoothstep(uBand1Threshold - soft, uBand1Threshold + soft, ndotl);
    float litMask = smoothstep(uBand2Threshold - soft, uBand2Threshold + soft, ndotl);

    // Hue-shifted shadow & midtone colors instead of flat greyscale darkening
    vec3 deepCol = mix(vAlbedo * 0.34, vAlbedo * uShadowTintCool * 1.25, uShadowTintMix);
    vec3 midCol  = mix(vAlbedo * 0.78, vAlbedo * mix(vec3(1.0), uMidtoneTintWarm, 0.55), uMidtoneTintMix);
    vec3 litCol  = vAlbedo * 1.07;

    vec3 celCol = mix(deepCol, midCol, midMask);
    celCol = mix(celCol, litCol, litMask);

    // Hard-edged Blinn-Phong stylized specular highlight
    vec3 H = normalize(L + V);
    float ndoth = max(dot(N, H), 0.0);
    float specBand = smoothstep(uSpecularThreshold - soft, uSpecularThreshold + soft, ndoth) * litMask;
    vec3 specContrib = uRimColor * specBand * uSpecularStrength;

    // View-dependent Fresnel rim light gated toward the lit hemisphere
    float fresnel = pow(clamp(1.0 - max(dot(N, V), 0.0), 0.0, 1.0), uRimPower);
    float rimGate = smoothstep(-0.15, 0.35, ndotl);
    float rimBand = smoothstep(uRimThreshold - soft * 1.5, uRimThreshold + soft * 1.5, fresnel * rimGate);
    vec3 rimContrib = uRimColor * rimBand * uRimStrength;

    float linearDepth = clamp(-vViewPos.z / max(uFarPlane, 1.0), 0.0, 1.0);

    oColor = vec4(celCol + rimContrib + specContrib, 1.0);
    oNormalDepth = vec4(N * 0.5 + 0.5, linearDepth);
}
