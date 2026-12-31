#include <flutter/runtime_effect.glsl>
precision highp float;

// A gradient of each kind Flutter has: along a line, out from a point, round one, and from one circle to another. Skia reads the dithering that
// keeps its own from showing stripes out of a small picture, and a shader that reads a picture takes an iPhone's browser a fifth of a second to
// compile, one that reads none a hundredth. Here it is worked out.
uniform vec4 uAcross;    // where a point lies in the gradient's own measure, across: what x and y add, and what is there without them; then its kind
uniform vec4 uDown;      // the same downwards; then what comes past its ends: the last colour, it once more, it there and back, or nothing
uniform vec4 uHow;       // round a point: what a radian adds, and where it begins; between circles: the first, what the other has more, and how far
                         // they are apart; then pixels to a point
uniform float uMany;     // how many colours it has
uniform float uStops[64];
uniform vec4 uInks[64];  // not multiplied by their opacity, as Skia blends them
out vec4 frag;

// Which of a square of two pixels by two gets its next shade first.
float among(vec2 pixel) {
  vec2 p = mod(floor(pixel), 2.0);
  return fract(p.x * 0.5 + p.y * 0.75);
}

void main() {
  vec2 at = FlutterFragCoord().xy, pixel = at * uHow.w,
       p = vec2(dot(at, uAcross.xy) + uAcross.z, dot(at, uDown.xy) + uDown.z);
  float t = p.x, seen = 1.0;
  if (uAcross.w > 2.5) {
    // Of the circles on the way that pass through here the last one shows, if there is any.
    float a = uHow.z * uHow.z - uHow.y * uHow.y, b = p.x * uHow.z + uHow.x * uHow.y, c = dot(p, p) - uHow.x * uHow.x,
          d = b * b - a * c, q = b + (b < 0.0 ? -1.0 : 1.0) * sqrt(max(d, 0.0)), one = c / (abs(q) < 1e-9 ? 1e-9 : q),
          two = abs(a) < 1e-6 ? one : q / a, last = max(one, two);
    t = uHow.x + last * uHow.y < 0.0 ? min(one, two) : last;
    if (d < 0.0 || uHow.x + t * uHow.y < 0.0) seen = 0.0;
  } else if (uAcross.w > 1.5) {
    // Nothing says which angle the middle has, and some chips leave a hole there.
    t = (p.x != 0.0 ? atan(-p.y, -p.x) : sign(p.y) * -1.5707963) * uHow.x + uHow.y;
  } else if (uAcross.w > 0.5) {
    t = length(p);
  }
  if (uDown.w > 2.5) {
    if (t < 0.0 || t > 1.0) seen = 0.0;
  } else if (uDown.w > 1.5) {
    t = abs(mod(t - 1.0, 2.0) - 1.0);
  } else if (uDown.w > 0.5) {
    t = fract(t);
  }
  vec4 ink = uInks[0];
  for (int i = 1; i < 64; i++) {
    if (float(i) >= uMany) break;
    // Where two stops lie in one place, the later colour begins there.
    float room = uStops[i] - uStops[i - 1];
    ink = mix(ink, uInks[i], room > 0.0 ? clamp((t - uStops[i - 1]) / room, 0.0, 1.0) : step(uStops[i], t));
  }
  float first = among(pixel) + among(pixel * 0.5) * 0.25 + among(pixel * 0.25) * 0.0625 - 0.4922;
  frag = vec4(clamp(ink.rgb * ink.a + first / 255.0, 0.0, ink.a), ink.a) * seen;
}
