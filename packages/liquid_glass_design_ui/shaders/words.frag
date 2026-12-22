#include <flutter/runtime_effect.glsl>
precision highp float;

// What lies on a piece of glass that opens or closes: larger or smaller than at rest, and bent towards the rim like the page under it.
// Lengths are in device pixels. Where the numbers come from: doc/provenance.md.
uniform vec4 uAll[4];
#define uSize uAll[0].xy
#define uRound uAll[0].z     // the radius of the corners
#define uCorner uAll[0].w    // how far in from both sides the direction to the rim turns
#define uEased uAll[1].xy
#define uBend uAll[1].z      // how much further in the rim shows
#define uOver uAll[1].w      // and how far in from the rim that starts
#define uMiddle uAll[2].xy   // the middle of the glass in the picture
#define uPicture uAll[2].zw  // how large the picture is
#define uStep uAll[3].x      // pixels of the picture per pixel
#define uShare uAll[3].y     // how much of it there is
uniform sampler2D uWords;
out vec4 frag;

#include "outline.glsl"

void main() {
  vec2 c = FlutterFragCoord().xy - uSize * 0.5, e = uSize * 0.5 - abs(c);
  float t = depth(e, uRound, uEased), s = clamp(1.0 - max(t, 0.0) / uOver, 0.0, 1.0);
  vec2 at = (uMiddle + (c - outwards(c, e, uCorner) * uBend * s * s) * uStep) / uPicture;
  float there = step(0.0, min(min(at.x, at.y), min(1.0 - at.x, 1.0 - at.y)));
  frag = texture(uWords, at) * (uShare * there * clamp(t + 0.5, 0.0, 1.0));
}
