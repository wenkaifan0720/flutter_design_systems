#version 460 core
#include <flutter/runtime_effect.glsl>

// The edge of a clear piece on a picture: within a few points of its side the
// glass is round, and shows the picture from further inside, turned back.

precision highp float;

uniform vec4 uBox;    // the piece: left, top, width, height
uniform vec4 uGround; // the whole picture, in the same coordinates
uniform vec4 uEdge;   // the corner, how deep the edge is, how far it bends, how bright its rim is
uniform float uShown; // how far the piece has come in
uniform float uFaded; // how far the picture has come in
uniform vec4 uBefore; // the colour it comes in over; clear where that isn't known
uniform sampler2D uPicture;

out vec4 fragColor;

// The picture as the round edge shows it at [p] from the [middle], [inside] the
// side by [x] of the edge's depth; [q] says which side.
vec4 bent(vec2 p, vec2 middle, vec2 q, float inside, float x) {
  vec2 to = (q.x > 0.0 && q.y > 0.0)
      ? normalize(q)
      : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
  to *= vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);

  // The side is a quarter of a circle: flat where it meets the piece, upright
  // at the very edge.
  // Much of the picture is pressed into the last points: each pixel takes the
  // middle of what falls on it, or thin lines would flicker as the page moves.
  vec4 color = vec4(0.0);
  for (int i = 0; i < 6; i++) {
    float at = clamp(x + (float(i) - 2.5) * 0.06 / uEdge.y, 0.0, 1.0);
    float away = 1.0 - sqrt(at * (2.0 - at));
    vec2 from = middle + p - to * away * uEdge.z;
    color += texture(uPicture, clamp((from - uGround.xy) / uGround.zw, 0.0, 1.0));
  }
  color /= 6.0;

  // The rim is the picture's own colour, brighter.
  float rim = 1.0 - smoothstep(0.5, 1.3, inside);
  color.rgb = min(color.rgb * (1.0 + uEdge.w * rim) + 0.07 * uEdge.w * rim, vec3(color.a));

  // The edge comes in as the picture does, over the same colour.
  color = mix(uBefore, color, uFaded);

  // Its inner end lies on the same picture: no seam.
  return color * uShown * smoothstep(1.0, 0.85, x);
}

void main() {
  vec2 half_ = uBox.zw * 0.5;
  vec2 middle = uBox.xy + half_;
  vec2 p = FlutterFragCoord().xy - middle;

  // How far the point is from the side, and which way the side is.
  vec2 q = abs(p) - half_ + uEdge.x;
  float inside = uEdge.x - length(max(q, 0.0)) - min(max(q.x, q.y), 0.0);
  float x = clamp(inside / uEdge.y, 0.0, 1.0);
  // One way out of main() for every pixel, and no loop to run where the piece
  // is flat: a shader that reads a picture and returns early may not compile on
  // Windows (flutter/flutter#190809).
  vec4 edge = vec4(0.0);
  if (x < 1.0) {
    edge = bent(p, middle, q, inside, x);
  }
  fragColor = edge;
}
