#include <flutter/runtime_effect.glsl>
precision highp float;
#define DYE
#define ONESHADE
#define ONEFINE
#define BENTLOOP

// The glass of a tab bar that nobody touches, with the mark of the chosen tab on it: still.frag, and lens.frag while the lens is down, in one.
// The lens would take a picture of the glass first and blur it, again for every frame in which the page scrolls below.
#define STILL
#define MARKED
#include "pane.glsl"
#define uPlaceGlass 1.0
#define uStyled 0.0
#include "ink.glsl"

void main() {
  vec2 p = FlutterFragCoord().xy;
  float cover = markAt(p);
  vec4 x = pane(p);
  if (cover > 0.0) {
    vec3 y = placeOn(x.rgb);
    vec4 w = texture(uWords, clamp((uRowAt + p * uRowTurn) / uRowSize, 0.0, 1.0));
    x.rgb = mix(x.rgb, y * (1.0 - w.a) + inkOn(y, w), cover);
  }
  frag = x;
}
