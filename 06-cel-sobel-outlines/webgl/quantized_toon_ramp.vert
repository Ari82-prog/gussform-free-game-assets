#version 300 es
// Gussform — Quantized 3-Band Toon Ramp Vertex Shader (WebGL2)
// License: Gussform Royalty-Free Commercial License.

precision highp float;

layout(location = 0) in vec3 aPosition;
layout(location = 1) in vec3 aNormal;
layout(location = 2) in vec3 aColor;

uniform mat4 uModel;
uniform mat4 uView;
uniform mat4 uProj;
uniform mat3 uNormalMatrix;

out vec3 vWorldPos;
out vec3 vWorldNormal;
out vec3 vViewPos;
out vec3 vAlbedo;

void main() {
    vec4 worldPos = uModel * vec4(aPosition, 1.0);
    vec4 viewPos = uView * worldPos;
    vWorldPos = worldPos.xyz;
    vWorldNormal = normalize(uNormalMatrix * aNormal);
    vViewPos = viewPos.xyz;
    vAlbedo = aColor;
    gl_Position = uProj * viewPos;
}
