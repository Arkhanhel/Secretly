#version 460 core
#include <flutter/runtime_effect.glsl>

// Затухание списка у краёв без отдельного слоя (05.12.2026, kPerfCheapFades).
// Маска dstIn давала строка·α + фон·(1−α). То же самое получается, если
// поверх строк нарисовать фон страницы с прозрачностью (1−α): строка·α +
// фон·(1−α). Фон — линейный градиент страницы (до 4 точек), α — линейно
// по высоте, как у прежней маски.

precision highp float;

// t градиента фона = uT.x * x + uT.y * y + uT.z (координаты — свои, локальные).
uniform vec3 uT;
uniform vec4 uStops;
uniform float uCount;
uniform vec4 uC0;
uniform vec4 uC1;
uniform vec4 uC2;
uniform vec4 uC3;
// x — где кончается верхнее затухание, y — где начинается нижнее, z — высота.
// x <= 0 — сверху затухания нет; y >= z — снизу нет.
uniform vec3 uFade;

out vec4 fragColor;

vec4 seg(vec4 a, vec4 b, float s0, float s1, float t) {
  float d = s1 - s0;
  return d <= 0.0 ? b : mix(a, b, clamp((t - s0) / d, 0.0, 1.0));
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float t = clamp(uT.x * p.x + uT.y * p.y + uT.z, 0.0, 1.0);

  vec4 c;
  if (t <= uStops.x) {
    c = uC0;
  } else if (t <= uStops.y || uCount < 2.5) {
    c = seg(uC0, uC1, uStops.x, uStops.y, t);
  } else if (t <= uStops.z || uCount < 3.5) {
    c = seg(uC1, uC2, uStops.y, uStops.z, t);
  } else {
    c = seg(uC2, uC3, uStops.z, uStops.w, t);
  }

  // Видимость строки, как у прежней маски.
  float alpha = 1.0;
  if (uFade.x > 0.0 && p.y < uFade.x) {
    alpha = clamp(p.y / uFade.x, 0.0, 1.0);
  }
  if (uFade.y < uFade.z && p.y > uFade.y) {
    alpha = min(alpha, clamp((uFade.z - p.y) / (uFade.z - uFade.y), 0.0, 1.0));
  }
  float a = (1.0 - alpha) * c.a;
  fragColor = vec4(c.rgb * a, a);
}
