#version 460 core

#include <flutter/runtime_effect.glsl>

// Pro プランの購入カード用: 水面のように光がゆらめく模様。
// 座標はピクセル基準で扱い、小さなアイコンと大きなボタンで模様の細かさを揃える。

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uColorDeep;
uniform vec4 uColorLight;

out vec4 fragColor;

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 uv = pos / uSize;
  vec2 p = pos / 36.0;
  float t = uTime * 0.6;

  // ゆっくりうねる波で、濃い色と明るい色の混ざり具合を揺らす
  float w = sin(p.x * 1.3 + t) +
            sin(p.y * 1.7 - t * 1.2 + p.x * 0.6) +
            sin((p.x + p.y) * 0.9 + t * 0.8);
  float m = clamp(0.5 + w * 0.15 + (uv.x - 0.5) * 0.3, 0.0, 1.0);
  vec3 col = mix(uColorDeep.rgb, uColorLight.rgb, m);

  // 水底に映る光の網目 (コースティクス)
  vec2 q = p + vec2(sin(t * 0.7 + p.y), cos(t * 0.5 + p.x)) * 0.6;
  float c = abs(sin(q.x * 2.1) * sin(q.y * 2.3));
  c = pow(1.0 - c, 8.0);
  col += vec3(c * 0.28);

  fragColor = vec4(col, 1.0);
}
