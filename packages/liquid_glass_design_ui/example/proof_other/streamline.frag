#version 460 core
#include <flutter/runtime_effect.glsl>

// streamline_ui: one shape of enamel, chrome or catalin, or its soft shadow.
//
// The web's renderer compiles a program for every combination of shape,
// gradient, clip and blur it meets, with the page held for each. Streamline
// is made of such shapes, so they share this one program: the numbers change,
// the program doesn't. It draws what the canvas's own calls draw: the same
// anti-aliasing, gradients and dithering, and the same Gaussian shadow.
//
// SkSL rules, so one source compiles for Impeller and Skia: constant loop
// bounds, no uniform arrays, no derivatives, every uniform referenced.

precision highp float;

uniform vec4 uBox;         // the shape: left, top, right, bottom (a facet: its first two corners)
uniform vec4 uCorner;      // its corners' radii, clockwise from the top left (a facet: its other two corners)
uniform vec4 uWithin;      // the round box it shows inside of, as uBox
uniform vec4 uWithinCorner;
uniform vec4 uForm;        // half a stroke's width (< 0: filled); a shadow's sigma (0: none; < 0: cast
                           // inward by the shape's surroundings); device px per unit; the kind: the ink's, 0 a
                           // colour, 1 a gradient along a line, 2 one round a point, and 4 times the shape's,
                           // 0 a round box, 1 a facet, 2 the crest
uniform vec4 uAxis;        // along a line: its start, and the step over its whole length; round a point:
                           // the point, and 1 / its radii
uniform vec4 uStopsA;      // where the eight colours stand
uniform vec4 uStopsB;
uniform vec4 uColor0;      // the colours, not premultiplied
uniform vec4 uColor1;
uniform vec4 uColor2;
uniform vec4 uColor3;
uniform vec4 uColor4;
uniform vec4 uColor5;
uniform vec4 uColor6;
uniform vec4 uColor7;

out vec4 fragColor;

// The distance from [p] to the edge of [box], negative inside.
float edge(vec2 p, vec4 box, vec4 corner) {
  vec2 q = p - (box.xy + box.zw) * 0.5;
  float r = q.x < 0.0 ? (q.y < 0.0 ? corner.x : corner.w)
                      : (q.y < 0.0 ? corner.y : corner.z);
  vec2 d = abs(q) - (box.zw - box.xy) * 0.5 + r;
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}

// The distance from [p] to the edge of the facet, its corners clockwise.
float facet(vec2 p) {
  vec2 a = uBox.xy;
  vec2 b = uBox.zw;
  vec2 c = uCorner.xy;
  vec2 d = uCorner.zw;
  vec4 far = vec4(
    dot(p - a, normalize(vec2(b.y - a.y, a.x - b.x))),
    dot(p - b, normalize(vec2(c.y - b.y, b.x - c.x))),
    dot(p - c, normalize(vec2(d.y - c.y, c.x - d.x))),
    dot(p - d, normalize(vec2(a.y - d.y, d.x - a.x))));
  return max(max(far.x, far.y), max(far.z, far.w));
}

// Half the crest's width at [t] up its side: a Bezier curve's, over half its
// foot.
float flank(float t) {
  float u = 1.0 - t;
  return u * u * u + (2.31428571 * u + 2.05714286 * t) * u * t + 0.45714286 * t * t * t;
}

// How far up its side, along the curve, the crest is at height [y].
float risen(float y) {
  float s = clamp((uBox.w - y) / (uBox.w - uBox.y), 0.0, 1.0);
  return 0.5 - sin(asin(1.0 - 2.0 * s) / 3.0);
}

// The distance from [p] to the edge of the crest.
float crest(vec2 p) {
  float half_ = (uBox.z - uBox.x) * 0.5;
  float x = abs(p.x - uBox.x - half_);
  float across = x - half_ * flank(risen(p.y));
  float k = clamp(x / half_, 0.45714286, 1.0);
  float t = (1.0 - k) / 0.54285714;
  for (int i = 0; i < 4; i++) {
    float u = 1.0 - t;
    float fall = 0.68571429 * u * u + 0.51428571 * u * t + 0.68571429 * t * t;
    t = clamp(t + (flank(t) - k) / fall, 0.0, 1.0);
  }
  float up = uBox.w - (uBox.w - uBox.y) * t * t * (3.0 - 2.0 * t) - p.y;
  // Over its flat top, and above it, the edge is straight up or down.
  float d = p.y < uBox.y || x < half_ * 0.45714286
      ? up
      : abs(across * up) / max(length(vec2(across, up)), 1e-4) * (up < 0.0 ? -1.0 : 1.0);
  return max(d, p.y - uBox.w);
}

// How far a round corner of radius [r] draws its side in, [y] into it.
float draw(float r, float y) {
  float k = clamp(y, 0.0, r);
  return r - sqrt(max(r * r - k * k, 0.0));
}

vec4 erf(vec4 x) {
  vec4 a = abs(x);
  vec4 t = 1.0 + (0.278393 + (0.230389 + 0.078108 * (a * a)) * a) * a;
  t *= t;
  return sign(x) * (1.0 - 1.0 / (t * t));
}

// The shape blurred by [sigma]: exact along x, eight rows along y.
float blurred(vec2 p, float sigma, float shape) {
  // Where no corner is near, its sides alone say how much lies at a point.
  float near = max(max(uCorner.x, uCorner.y), max(uCorner.z, uCorner.w)) + 3.0 * sigma;
  if (shape < 0.5
      && ((p.x > uBox.x + near && p.x < uBox.z - near)
          || (p.y > uBox.y + near && p.y < uBox.w - near))) {
    vec4 e = erf((vec4(uBox.xz, uBox.yw) - p.xxyy) / (sigma * 1.41421356));
    return clamp((e.y - e.x) * (e.w - e.z) * 0.25, 0.0, 1.0);
  }
  float from = max(uBox.y, p.y - 3.0 * sigma);
  float step = (min(uBox.w, p.y + 3.0 * sigma) - from) / 8.0;
  if (step <= 0.0) return 0.0;
  float sum = 0.0;
  for (int i = 0; i < 8; i++) {
    float y = from + (float(i) + 0.5) * step;
    float head = uBox.y - y;
    float foot = y - uBox.w;
    vec2 side = vec2(
      uBox.x + draw(uCorner.x, head + uCorner.x) + draw(uCorner.w, foot + uCorner.w),
      uBox.z - draw(uCorner.y, head + uCorner.y) - draw(uCorner.z, foot + uCorner.z));
    if (shape > 1.5) {
      float in_ = (uBox.z - uBox.x) * 0.5 * (1.0 - flank(risen(y)));
      side = vec2(uBox.x + in_, uBox.z - in_);
    }
    vec2 e = erf(((side - p.x) / (sigma * 1.41421356)).xyxy).xy;
    float u = (y - p.y) / sigma;
    sum += exp(-0.5 * u * u) * max(e.y - e.x, 0.0) * 0.5;
  }
  // The rows end three times [sigma] out, short of 0.27 % of the curve.
  return min(sum * step / (sigma * 2.49986087), 1.0);
}

// The canvas's ordered dither, within half a level of 255 either way.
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
  float px = uForm.z;
  float shape = floor(uForm.w / 4.0);
  float ink = uForm.w - 4.0 * shape;
  float cover = 1.0;
  if (uWithin.x > -9e4) cover = clamp(0.5 - edge(p, uWithin, uWithinCorner) * px, 0.0, 1.0);
  if (uForm.y != 0.0) {
    float soft = blurred(p, abs(uForm.y), shape);
    cover *= uForm.y < 0.0 ? 1.0 - soft : soft;
  } else {
    float d = shape < 0.5 ? edge(p, uBox, uCorner) : shape < 1.5 ? facet(p) : crest(p);
    cover *= uForm.x < 0.0
        ? clamp(0.5 - d * px, 0.0, 1.0)
        : clamp(0.5 - (d - uForm.x) * px, 0.0, 1.0)
            * clamp(0.5 + (d + uForm.x) * px, 0.0, 1.0);
  }

  vec4 c = uColor0;
  if (ink > 0.0) {
    vec2 q = p - uAxis.xy;
    float t = clamp(ink < 1.5 ? dot(q, uAxis.zw) : length(q * uAxis.zw), 0.0, 1.0);
    // How far [t] is from each stop to the next: 1 for those it is past.
    vec4 next = vec4(uStopsA.yzw, uStopsB.x);
    vec4 k = clamp((t - uStopsA) / max(next - uStopsA, 1e-6), 0.0, 1.0);
    c += k.x * (uColor1 - uColor0) + k.y * (uColor2 - uColor1)
       + k.z * (uColor3 - uColor2) + k.w * (uColor4 - uColor3);
    if (t > uStopsB.x) {
      vec3 far = clamp((t - uStopsB.xyz) / max(uStopsB.yzw - uStopsB.xyz, 1e-6), 0.0, 1.0);
      c += far.x * (uColor5 - uColor4) + far.y * (uColor6 - uColor5)
         + far.z * (uColor7 - uColor6);
    }
  }
  c.rgb *= c.a;
  if (ink > 0.0) c.rgb = clamp(c.rgb + dither(p * px), 0.0, c.a);
  fragColor = c * cover;
}
