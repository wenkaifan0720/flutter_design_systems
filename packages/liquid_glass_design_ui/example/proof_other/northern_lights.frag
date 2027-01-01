#version 460 core
#include <flutter/runtime_effect.glsl>

// Northern Lights: one program for every piece that is lit.
//
// Every edge holds separate patches of colour. They show only through an
// opening: under the pointer, along the ring a press sends out, round a piece
// that works. A piece that is on, chosen, main or running has a flare as
// well: a line of light on its lower (or upper) edge that the colours rise
// from. Over a running panel they rise from the hem of a curtain instead,
// uneven and brighter in some places than in others, as in the sky. In the
// dark look the colours are light and add up; in the light one they lie on
// white as pigment.
//
// Coordinates are the canvas's logical pixels on every backend. The draw is
// the piece's own box and nothing leaves its rounded outline. Opacity, the
// clip of a piece inside another and every state are numbers here, never a
// layer, a clip or another paint, so a backend builds one pipeline.

precision highp float;

const int PATCHES = 14;
const int RAYS = 9;
const int STRIPS = 8;

uniform vec4 uBox;    // centre x, y, half width, half height
uniform vec4 uShape;  // corner radius, device pixels per logical, opacity, light look (0 or 1)
uniform vec4 uFill;   // the face's colour , the amount of light; red -1: no face, the light lies on what is behind; red -2: only the piece's shadow, green its blur
uniform vec4 uEdge;   // hairline, focus line, its width, how far the whole edge is open
uniform vec4 uTouch;  // the opening under the pointer: x, y from the centre, amount, radius
uniform vec4 uRing;   // the opening a press sends out: x, y from the centre, radius, amount
uniform vec4 uHead;   // the opening that runs round: place (0 to 1), amount; the flare's amount, its side (1 below, -1 above)
uniform vec4 uHot;    // the flare's middle x, half width, whiteness; how high a curtain's hem hangs, 0 for none
uniform vec4 uHang;   // the curtain's half width, its time; how light falls off (a power), how high it rises (1 as designed)
uniform vec4 uClip;   // the piece this one lies in: centre x, y, half width, half height
uniform vec4 uClipR;  // its corner radius, negative for none
uniform vec4 uP[PATCHES];  // a patch on the edge: x, y from the centre, width (negative on an upright side), depth
uniform vec4 uQ[PATCHES];  // its colour (linear), its strength
uniform vec4 uX[RAYS];     // a ray of the flare: x from the centre, half width, height
uniform vec4 uY[RAYS];     // its colour (linear), its strength

out vec4 fragColor;

float hash2(vec2 p) {
  vec3 a = fract(vec3(p.xyx) * 0.1031);
  a += dot(a, a.yzx + 33.33);
  return fract((a.x + a.y) * a.z);
}

float sdRR(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

// How far along the edge a point lies, 0 to 1, clockwise from the start of
// the top side.
float along(vec2 p, vec2 b, float r) {
  vec2 c = max(b - r, 0.0);
  float h = 1.5707963;
  float qa = h * r;
  float L = 4.0 * (c.x + c.y) + 4.0 * qa;
  vec2 a = abs(p) - c;
  float s;
  if (a.x > 0.0 && a.y > 0.0) {
    float g = atan(a.y, a.x);
    if (p.x > 0.0 && p.y <= 0.0) s = 2.0 * c.x + (h - g) * r;
    else if (p.x > 0.0) s = 2.0 * c.x + qa + 2.0 * c.y + g * r;
    else if (p.y > 0.0) s = 4.0 * c.x + 2.0 * qa + 2.0 * c.y + (h - g) * r;
    else s = 4.0 * c.x + 3.0 * qa + 4.0 * c.y + g * r;
  } else if (abs(p.y) - b.y > abs(p.x) - b.x) {
    float x = clamp(p.x, -c.x, c.x);
    s = p.y < 0.0 ? x + c.x : 2.0 * c.x + 2.0 * qa + 2.0 * c.y + (c.x - x);
  } else {
    float y = clamp(p.y, -c.y, c.y);
    s = p.x > 0.0 ? 2.0 * c.x + qa + (y + c.y) : 4.0 * c.x + 3.0 * qa + 2.0 * c.y + (c.y - y);
  }
  return s / max(L, 1.0);
}

// Light goes with a power of what is left of its depth: the square, unless an
// app sets another.
float fall(float t) {
  t = clamp(1.0 - t, 0.0, 1.0);
  return t <= 0.0 ? 0.0 : pow(t, uHang.z);
}

float rise(float t) {
  float a = clamp(1.0 - t, 0.0, 1.0);
  a = a <= 0.0 ? 0.0 : pow(a, uHang.z * 1.5);
  return a * 0.86 + fall(t * 0.42) * 0.16;
}

// A curtain's hem: how high it hangs at x (-1 to 1), and how bright it is
// there (0 to 1). Waves of several lengths, each at a speed of its own.
vec2 hem(float x, float s, float time) {
  float y = sin(x * 0.0066 + s + time * 0.10) * 0.50
      + sin(x * 0.0158 - time * 0.16 + s * 2.3) * 0.31
      + sin(x * 0.0390 + time * 0.24 + s * 4.1) * 0.13
      + sin(x * 0.0830 - time * 0.33 + s * 1.9) * 0.05;
  float a = 0.5 + 0.5 * sin(x * 0.0150 - time * 0.21 + s * 3.1 + 1.5 * sin(x * 0.0057 + time * 0.12 + s));
  return vec2(y, clamp(a * (0.70 + 0.30 * sin(x * 0.0290 + time * 0.29 + s * 1.7)), 0.0, 1.0));
}

// The error function (Abramowitz and Stegun, 7.1.27).
vec2 erf(vec2 x) {
  vec2 a = abs(x);
  vec2 d = 1.0 + (0.278393 + (0.230389 + (0.000972 + 0.078108 * a) * a) * a) * a;
  d *= d;
  return sign(x) * (1.0 - 1.0 / (d * d));
}

// The shadow of a rounded box, blurred by s: exact across, in strips down.
float shadow(vec2 p, vec2 b, float r, float s) {
  float from = max(p.y - b.y, -3.0 * s);
  float to = min(p.y + b.y, 3.0 * s);
  if (to <= from) return 0.0;
  float high = (to - from) / float(STRIPS);
  float sum = 0.0;
  for (int k = 0; k < STRIPS; k++) {
    float y = from + (float(k) + 0.5) * high;
    float bend = max(abs(p.y - y) - b.y + r, 0.0);
    float wide = b.x - r + sqrt(max(r * r - bend * bend, 0.0));
    vec2 e = erf((p.x + vec2(wide, -wide)) * (0.70710678 / s));
    sum += (e.x - e.y) * exp(-y * y / (2.0 * s * s));
  }
  return sum * high * 0.19947114 / s;
}

float ripple(float x) {
  float i = floor(x);
  float f = x - i;
  return mix(hash2(vec2(i, 5.0)), hash2(vec2(i + 1.0, 5.0)), f * f * (3.0 - 2.0 * f));
}

void main() {
  vec2 v = FlutterFragCoord().xy;
  float dpr = uShape.y;
  float r = uShape.x;
  vec2 p = v - uBox.xy;
  vec2 b = uBox.zw;
  if (uFill.r < -1.5) {
    // Noise keeps so wide a blur free of steps.
    float a = shadow(p, b, r, uFill.g) * uShape.z;
    vec2 at = floor(v * dpr);
    a += (hash2(at) + hash2(at.yx + 19.19) - 1.0) / 255.0 * min(a * 40.0, 1.0);
    fragColor = vec4(0.0, 0.0, 0.0, clamp(a, 0.0, 1.0));
    return;
  }
  float sd = sdRR(p, b, r);
  float inner = uClipR.x < 0.0
      ? 1.0
      : clamp(0.5 - sdRR(v - uClip.xy, uClip.zw, uClipR.x) * dpr, 0.0, 1.0);
  float cov = clamp(0.5 - sd * dpr, 0.0, 1.0) * inner * uShape.z;
  if (cov < 0.002) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 px = floor(v * dpr);
  float n = (hash2(px) + hash2(px.yx + 19.19) - 1.0) / 255.0;
  float i = max(-sd, 0.0);
  float edge = clamp((1.0 - i) * dpr + 0.5, 0.0, 1.0);

  vec3 body = vec3(0.0);
  vec3 rim = vec3(0.0);
  vec3 flare = vec3(0.0);
  float wb = 0.0;
  float wr = 0.0;
  float wf = 0.0;
  float hot = 0.0;
  float sheen = 0.0;
  float core = 0.0;

  // The colours that live in the edge, seen only through an opening.
  float open = uEdge.w;
  if (uTouch.z > 0.001) {
    vec2 d = p - uTouch.xy;
    float g = uTouch.z * exp(-dot(d, d) / (uTouch.w * uTouch.w));
    open += g;
    hot += g * g * 0.55;
  }
  if (uRing.w > 0.001) {
    float x = (length(p - uRing.xy) - uRing.z) / (22.0 + uRing.z * 0.30);
    float g = uRing.w * exp(-x * x);
    open += g;
    hot += g * 0.4;
  }
  if (uHead.y > 0.001) {
    float u = fract(along(p, b, r) - uHead.x + 0.5) - 0.5;
    float x = u / 0.062;
    float y = u / 0.15;
    open += uHead.y * smoothstep(-0.37, -0.10, u) * (1.0 - smoothstep(0.12, 0.29, u));
    hot += uHead.y * 0.62 * exp(-x * x);
    sheen += uHead.y * exp(-y * y);
  }
  if (open > 0.002) {
    for (int k = 0; k < PATCHES; k++) {
      vec4 P = uP[k];
      vec4 Q = uQ[k];
      if (Q.a <= 0.0) break;
      vec2 d = p - P.xy;
      float a = P.z > 0.0 ? d.x : d.y;
      float e = abs(P.z > 0.0 ? d.y : d.x);
      float g = exp(-a * a / (P.z * P.z));
      float x = g * fall(e / P.w) * Q.a;
      float y = g * fall(e / (P.w * 1.6)) * Q.a;
      body += Q.rgb * x;
      wb += x;
      rim += Q.rgb * y;
      wr += y;
    }
    body *= open;
    wb *= open;
    rim *= open * 0.55;
    wr *= open * 0.55;
  }

  // The flare: a bright line, and the colours that rise from it.
  float band = 0.0;
  float f = uHead.z;
  if (f > 0.001) {
    float x = p.x;
    float from = uHead.w > 0.0 ? b.y - p.y : b.y + p.y;
    float low = smoothstep(r + 7.0, r * 0.18, from);
    bool dark = uShape.w < 0.5;
    // How much of a curtain there is, and how high this point lies over its
    // hem and over a second fold that leaves the hem and comes back to it.
    float hung = min(uHot.w * 0.2, 1.0);
    float t = from;
    float t2 = from;
    float soft = 3.0;
    float bright = 0.0;
    float bright2 = 0.0;
    if (hung > 0.08) {
      // A narrow panel has as many folds as a wide one.
      float z = pow(522.0 / max(uHang.x, 1.0), 0.8);
      float e = (x - uHot.x) / (max(uHang.x, 1.0) * 0.76);
      e *= e;
      float here = exp(-e * e) * (0.35 + 0.65 * exp(-e * 0.7));
      vec2 a = hem(x * z, 0.7, uHang.y);
      vec2 c = hem(x * z * 1.17 + 170.0, 2.9, uHang.y * 1.27);
      t = from - uHot.w * here * (0.60 + 0.80 * a.x);
      t2 = from - uHot.w * here * (0.74 + 0.92 * c.x);
      float away = (t2 - t) / 9.0;
      bright = a.y * here;
      bright2 = c.y * here * exp(-away * away);
      bright2 *= bright2;
      // Colour ends sharply under the hem where that is bright.
      soft = mix(3.0, mix(dark ? 11.0 : 15.0, dark ? 3.4 : 7.0, smoothstep(0.05, 0.6, bright)), hung);
      bright = bright * bright * (3.0 - 2.0 * bright);
    }
    for (int k = 0; k < RAYS; k++) {
      vec4 X = uX[k];
      vec4 Q = uY[k];
      if (Q.a <= 0.0) break;
      float d = (x - X.x) / X.y;
      // Too far to one side to be seen.
      if (abs(d) > 3.2) continue;
      float a = t >= 0.0 ? rise(t / X.z) : exp(t / soft);
      if (hung > 0.08) {
        a *= 1.0 - 0.26 * hung;
        a += 0.30 * hung * (t2 >= 0.0 ? rise(t2 / (X.z * 0.8)) : exp(t2 / 9.0));
      }
      a *= exp(-d * d) * Q.a * f;
      flare += Q.rgb * a;
      wf += a;
      float e = exp(-d * d * 0.7) * Q.a * f * low;
      rim += Q.rgb * e * 1.15;
      wr += e;
    }
    float h = (x - uHot.x) / uHot.y;
    float c = h / 0.62;
    h = exp(-h * h);
    hot += f * uHot.z * h * low * (1.0 - hung);
    sheen += f * h * low * 0.6;
    core = f * uHot.z * exp(-c * c) * fall(max(t, 0.0) / ((9.0 + uHot.y * 0.16) * max(uHang.w, 0.02)))
        * (1.0 - hung);
    if (hung > 0.08) {
      // Where the hem is bright it has a thin pale line, and light goes up
      // from it in soft pleats.
      float up = max(t, 0.0);
      float up2 = max(t2, 0.0);
      float s = ripple(x * 0.034 + uHang.y * 0.30) * 0.6 + ripple(x * 0.083 - uHang.y * 0.41 + 9.0) * 0.4;
      float w = mix(0.9, 2.5, bright);
      float thin = exp(-t * t / (w * w * (t > 0.0 ? 3.4 : 1.0)));
      float veil = t > 0.0 ? exp(-up / (5.0 + 24.0 * bright * (0.55 + 0.9 * s))) : exp(t / 2.2);
      band = thin * bright * (dark ? 0.46 : 0.40) + veil * bright * 0.17;
      w = mix(0.7, 1.7, bright2);
      thin = exp(-t2 * t2 / (w * w * (t2 > 0.0 ? 4.0 : 1.0)));
      veil = t2 > 0.0 ? exp(-up2 / (5.0 + 18.0 * bright2)) : exp(t2 / 2.0);
      band = (band + (thin * 0.24 + veil * 0.08) * bright2) * f * hung;
      float glow = 1.0 + 0.75 * bright * (t > 0.0 ? exp(-up / (16.0 + 18.0 * s)) : exp(t / 3.0)) * (0.7 + 0.6 * s);
      glow *= 1.0 + (s - 0.5) * (dark ? 0.46 : 0.30) * smoothstep(0.0, 26.0, up) * exp(-up / 90.0);
      glow = mix(1.0, glow, hung);
      flare *= glow;
      wf *= glow;
    }
  }

  float gain = uFill.a;
  bool bare = uFill.r < 0.0;
  vec3 col = bare ? vec3(uShape.w < 0.5 ? 0.0 : 1.0) : uFill.rgb;
  if (uShape.w < 0.5) {
    // Dark look: light, added in linear light and rolled off before it burns out.
    vec3 acc = body * 0.17 + flare * 0.36 + vec3(sheen * 0.016 * fall(i / 12.0))
        + mix(vec3(1.0, 0.95, 0.94), flare / max(wf, 0.001) * 1.25, 0.52) * band * 0.78
        + vec3(1.0, 0.93, 0.92) * core * 0.17;
    acc += edge * (rim * 0.62 + vec3(1.0, 0.96, 0.94) * hot * 0.40);
    // Where next to no light is left exp can come out a hair over 1. Light alone
    // has no face that keeps the sum over 0, and a root of less draws a hole.
    col = sqrt(max(col * col + (1.0 - exp(-acc * gain * 1.25)), 0.0));
    col += uEdge.x * edge;
  } else {
    // Light look: pigment on white, a thin dark line where the dark look is brightest.
    body = body * 0.5 + flare;
    wb = wb * 0.5 + wf;
    vec3 c = wb > 0.0005 ? body / wb : vec3(1.0);
    col = mix(col, sqrt(c), 1.0 - exp(-wb * 0.66 * gain));
    c = wr > 0.0005 ? rim / wr : vec3(0.0);
    col = mix(col, sqrt(c) * 0.82, edge * (1.0 - exp(-wr * 1.5 * gain)));
    col = mix(col, vec3(0.07), edge * clamp(hot * 0.55 * gain, 0.0, 0.7));
    col = mix(col, vec3(1.0), clamp(band * min(gain, 1.0), 0.0, 0.92));
    col = mix(col, vec3(0.05), edge * uEdge.x * (1.0 - clamp(wr * 1.6 * gain, 0.0, 0.8)));
  }
  if (uEdge.y > 0.001) {
    // A light grey line (a dark one in the light look); light that is stronger stays.
    col = mix(col, uShape.w < 0.5 ? max(col, vec3(0.78)) : min(col, vec3(0.35)),
        uEdge.y * clamp((uEdge.z - i) * dpr + 0.5, 0.0, 1.0));
  }
  if (bare) {
    // Only what the light adds to the dark, or takes from the white.
    col = clamp(col, 0.0, 1.0);
    float a = uShape.w < 0.5 ? max(col.r, max(col.g, col.b)) : 1.0 - min(col.r, min(col.g, col.b));
    fragColor = vec4(uShape.w < 0.5 ? col : col - (1.0 - a), a) * cov;
    return;
  }
  fragColor = vec4(clamp(col + n, 0.0, 1.0) * cov, cov);
}
