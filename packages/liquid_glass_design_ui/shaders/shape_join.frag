#include <flutter/runtime_effect.glsl>
precision highp float;

// Puts two pictures of shapes together, each blurred a little in red and more in green: where one is, the other's blur doesn't count, unless they all
// but touch and run into each other there. How loose it is lies in blue: the second as much as it says, the first not at all.
uniform vec2 uOne;   // one pixel of the first, which the result is as large as
uniform vec4 uTwo;   // from a pixel here to the second: offset, scale
uniform float uMelt; // less than this much of a shape doesn't reach the other
uniform float uLoose;
uniform sampler2D uFirst;
uniform sampler2D uSecond;

out vec4 frag;

void main() {
  vec2 p = FlutterFragCoord().xy, q = (p + uTwo.xy) * uTwo.zw, off = abs(q - 0.5);
  vec2 a = texture(uFirst, p * uOne).rg, b = texture(uSecond, q).rg * (max(off.x, off.y) < 0.5 ? 1.0 : 0.0);
  vec2 most = max(a, b), least = min(a, b);
  float loose = clamp(2.0 * b.x / max(most.x, 0.002) - 1.0, 0.0, 1.0) * uLoose;
  frag = vec4(min(most + max(least - uMelt, 0.0) * 0.5 / (0.5 - uMelt), 1.0), loose, 1.0);
}
