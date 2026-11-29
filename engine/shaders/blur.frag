#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;       // 0..63
    float qt_Opacity;     // 64..67
    vec2 u_texel_step;    // 72..79
};

layout(binding = 1) uniform sampler2D u_src;

void main() {
    vec3 col = texture(u_src, clamp(qt_TexCoord0, 0.001, 0.999)).rgb * 0.227027;
    col += texture(u_src, clamp(qt_TexCoord0 + u_texel_step * 1.384615, 0.001, 0.999)).rgb * 0.316216;
    col += texture(u_src, clamp(qt_TexCoord0 - u_texel_step * 1.384615, 0.001, 0.999)).rgb * 0.316216;
    col += texture(u_src, clamp(qt_TexCoord0 + u_texel_step * 3.230769, 0.001, 0.999)).rgb * 0.070270;
    col += texture(u_src, clamp(qt_TexCoord0 - u_texel_step * 3.230769, 0.001, 0.999)).rgb * 0.070270;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
