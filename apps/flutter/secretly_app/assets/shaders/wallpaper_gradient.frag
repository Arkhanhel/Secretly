#version 460 core
#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uSize;
uniform vec2 uP0;
uniform vec2 uP1;
uniform vec2 uP2;
uniform vec2 uP3;
uniform vec3 uC0;
uniform vec3 uC1;
uniform vec3 uC2;
uniform vec3 uC3;
uniform float uSaturation;
uniform float uBrightness;

out vec4 fragColor;

float weight(vec2 p, vec2 q) {
  float w = max(0.0, 0.9 - distance(p, q));
  w *= w;
  return w * w;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec2 c = uv - 0.5;

  // Swirl: rotation grows with distance from center.
  float sw = 0.35 * length(c);
  float th = sw * sw * 6.4;
  float s = sin(th);
  float co = cos(th);
  vec2 p = clamp(vec2(0.5 + c.x * co - c.y * s, 0.5 + c.x * s + c.y * co), 0.0, 1.0);

  float w0 = weight(p, uP0);
  float w1 = weight(p, uP1);
  float w2 = weight(p, uP2);
  float w3 = weight(p, uP3);
  float sum = max(w0 + w1 + w2 + w3, 1e-5);

  vec3 col = (uC0 * w0 + uC1 * w1 + uC2 * w2 + uC3 * w3) / sum;

  float l = dot(col, vec3(0.2126, 0.7152, 0.0722));
  col = clamp(mix(vec3(l), col, uSaturation) * uBrightness, 0.0, 1.0);

  fragColor = vec4(col, 1.0);
}
