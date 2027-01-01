#version 460 core
#include <flutter/runtime_effect.glsl>

// ui_core: a gradient along a line, round a point or round in a circle, of up to
// twelve colours.
//
// A browser's renderer builds a program for every combination of a gradient's
// colours, the shape it fills and the clip it is under, with the page held for
// each. Its own gradients read a texture as well, for their grain, and such a
// program takes a phone five to ten times as long to build. This one draws the
// same and reads none: however the colours lie, one program a shape is left.
//
// SkSL rules, so one source compiles for Impeller and Skia: constant loop
// bounds, no uniform arrays, no derivatives, every uniform referenced.

precision highp float;

uniform vec4 uTurn;   // the gradient's own space from the shape's: x' = x turn.x + y turn.z + move.x,
uniform vec4 uMove;   // y' = x turn.y + y turn.w + move.y; the kind: 0 a line, 1 a point, 2 a turn;
                      // device px per unit
uniform vec4 uAxis;   // a line: its start, and the step over its whole length; a point: its middle,
                      // 1 / its radius; a turn: its middle, its first angle, 1 / how far it goes
uniform vec4 uFocus;  // a point: where its light stands, off the middle, in radii; past the ends:
                      // 0 the last colour, 1 the same again, 2 there and back
uniform vec4 uStopsA; // where the twelve colours stand
uniform vec4 uStopsB;
uniform vec4 uStopsC;
uniform vec4 uColor0; // the colours, not premultiplied
uniform vec4 uColor1;
uniform vec4 uColor2;
uniform vec4 uColor3;
uniform vec4 uColor4;
uniform vec4 uColor5;
uniform vec4 uColor6;
uniform vec4 uColor7;
uniform vec4 uColor8;
uniform vec4 uColor9;
uniform vec4 uColor10;
uniform vec4 uColor11;

out vec4 fragColor;

// The renderer's ordered dither, within half a level of 255 either way.
float dither(vec2 at) {
  vec2 p = mod(floor(at), 8.0);
  vec2 b0 = mod(p, 2.0);
  vec2 b1 = mod(floor(p * 0.5), 2.0);
  vec2 b2 = floor(p * 0.25);
  float m = mod(b0.x + b0.y, 2.0) * 32.0 + b0.x * 16.0
          + mod(b1.x + b1.y, 2.0) * 8.0 + b1.x * 4.0
          + mod(b2.x + b2.y, 2.0) * 2.0 + b2.x;
  return (m / 64.0 - 63.0 / 128.0) / 255.0;
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 q = vec2(dot(p, uTurn.xz), dot(p, uTurn.yw)) + uMove.xy - uAxis.xy;
  float t;
  if (uMove.z < 0.5) {
    t = dot(q, uAxis.zw);
  } else if (uMove.z < 1.5) {
    // From the light's place the circles grow to the whole one.
    vec2 g = uFocus.xy;
    vec2 d = q * uAxis.z - g;
    float along = dot(d, g);
    float room = 1.0 - dot(g, g);
    t = (along + sqrt(max(along * along + room * dot(d, d), 0.0))) / room;
  } else {
    float angle = atan(q.y, q.x);
    if (angle < 0.0) angle += 6.28318531;
    t = (angle - uAxis.z) * uAxis.w;
  }
  float again = t - floor(t);
  float back = 1.0 - abs(t - 2.0 * floor(t * 0.5) - 1.0);
  t = clamp(uFocus.z < 0.5 ? t : uFocus.z < 1.5 ? again : back, 0.0, 1.0);

  // How far [t] is from each stop to the next: 1 for those it is past.
  vec4 next = vec4(uStopsA.yzw, uStopsB.x);
  vec4 k = clamp((t - uStopsA) / max(next - uStopsA, 1e-6), 0.0, 1.0);
  vec4 c = uColor0 + k.x * (uColor1 - uColor0) + k.y * (uColor2 - uColor1)
         + k.z * (uColor3 - uColor2) + k.w * (uColor4 - uColor3);
  next = vec4(uStopsB.yzw, uStopsC.x);
  k = clamp((t - uStopsB) / max(next - uStopsB, 1e-6), 0.0, 1.0);
  c += k.x * (uColor5 - uColor4) + k.y * (uColor6 - uColor5)
     + k.z * (uColor7 - uColor6) + k.w * (uColor8 - uColor7);
  vec3 far = clamp((t - uStopsC.xyz) / max(uStopsC.yzw - uStopsC.xyz, 1e-6), 0.0, 1.0);
  c += far.x * (uColor9 - uColor8) + far.y * (uColor10 - uColor9)
     + far.z * (uColor11 - uColor10);
  c.rgb *= c.a;
  fragColor = vec4(clamp(c.rgb + dither(p * uMove.w), 0.0, c.a), c.a);
}
