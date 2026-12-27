#version 440
layout(location = 0) in vec2 offset;
layout(location = 1) in vec4 tint;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  vec4 c0, c1, c2, c3, c4, c5, c6;
  vec2 view;
  float clock, first;
};
void main() {
  fragColor = tint * smoothstep(1., .55, length(offset)) * qt_Opacity;
}
