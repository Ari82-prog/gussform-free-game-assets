// Gussform — Stylized Water Surface (Unreal Engine 5 Custom Material Node)
// Computes 3-wave Gerstner/sine World Position Offset (UE5 Z-up, cm scale).
// See UNREAL-SETUP.md for exact input/output pins & absorption/Fresnel wiring.
// Output Type: CMOT Float 3 (wire to World Position Offset)
// License: Royalty-Free Commercial (see LICENSE.txt)

float2 p = WorldPos.xy * 0.01; // convert cm -> meters
float t = Time * WaveSpeed;
float3 disp = float3(0.0, 0.0, 0.0);

// Wave 1 (primary swell)
{
    float2 d = normalize(float2(1.0, 0.35));
    float f = dot(d, p) * WaveFrequency + t;
    float a = WaveAmplitude * 0.55;
    disp += float3(d.x * WaveSteepness * a * cos(f), d.y * WaveSteepness * a * cos(f), a * sin(f));
}

// Wave 2 (cross-swell)
{
    float2 d = normalize(float2(-0.42, 0.91));
    float f = dot(d, p) * (WaveFrequency * 1.48) + t * 1.28;
    float a = WaveAmplitude * 0.30;
    float q = WaveSteepness * 0.75;
    disp += float3(d.x * q * a * cos(f), d.y * q * a * cos(f), a * sin(f));
}

// Wave 3 (surface chop)
{
    float2 d = normalize(float2(0.28, -0.96));
    float f = dot(d, p) * (WaveFrequency * 2.35) + t * 1.72;
    float a = WaveAmplitude * 0.15;
    float q = WaveSteepness * 0.50;
    disp += float3(d.x * q * a * cos(f), d.y * q * a * cos(f), a * sin(f));
}

// Return displacement converted back to Unreal centimeters
return disp * 100.0;
