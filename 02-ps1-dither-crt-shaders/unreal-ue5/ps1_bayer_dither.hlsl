// Gussform — PS1 4x4 Bayer Ordered Dither & Color Quantization (Unreal Engine 5)
// Paste into a Custom Material Expression inside a Post Process Material (Output Type: CMOT Float 3).
// Inputs: SceneColor (float3), UV (float2), VirtualRes (float2), ColorSteps (float), DitherStrength (float), GammaLift (float)
// © 2026 Gussform — Royalty-Free Commercial License

float2 res = max(VirtualRes, float2(32.0, 32.0));
float2 vPixel = floor(UV * res);

int x = (int)fmod(vPixel.x, 4.0);
int y = (int)fmod(vPixel.y, 4.0);
int idx = y * 4 + x;

float kMatrix[16] = {
     0.0,  8.0,  2.0, 10.0,
    12.0,  4.0, 14.0,  6.0,
     3.0, 11.0,  1.0,  9.0,
    15.0,  7.0, 13.0,  5.0
};

float bayer = (kMatrix[idx] / 16.0) - 0.5;
float3 col = pow(max(SceneColor, 0.0), GammaLift);
float steps = max(ColorSteps, 1.0);
float threshold = bayer * (DitherStrength / steps);

float3 dithered = saturate(col + threshold.xxx);
return floor(dithered * steps + 0.5) / steps;
