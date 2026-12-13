#version 460 core
#include <flutter/runtime_effect.glsl>

// Hologram's material: one program for every surface.
//
// It paints a surface's light and nothing else: a faint fill crossed by a
// horizontal scan raster, a 1 px edge with an analytic bloom (no blur pass),
// slow interference banding, light that rises from the emitter line under the
// surface, and the moments a state change plays (the press pulse, the focus
// beam, the scan front an overlay builds behind, the error's jitter, a rare
// dropped raster row). Words, glyphs and chart lines are drawn above it by the
// parts themselves, so they stay solid and crisp.
//
// Coordinates are the canvas's local logical pixels on every backend
// (FlutterFragCoord on Impeller and Skia alike). The draw covers the shape
// grown by the bloom's margin; every term fades to zero before that margin
// ends, so the light is never cut by a box.
//
// Every effect is a uniform, never a different paint, clip or layer, so the
// backend builds one pipeline for every state of every part.

precision highp float;

uniform vec4 uRect;   // the shape: left, top, width, height
uniform vec4 uShape;  // radius, margin, device pixels per logical pixel, seed
uniform vec4 uSides;  // edge weight per side: top, right, bottom, left
uniform vec4 uLight;  // night: the light; day: the ink of lines. a: day (0 or 1)
uniform vec4 uTint;   // night: the hot core; day: the film's tint. a: opacity
uniform vec4 uA;      // fill, ink (day), edge, bloom
uniform vec4 uB;      // bloom radius, raster depth, raster pitch, banding depth
uniform vec4 uC;      // banding period, rise, base emitter, focus beam
uniform vec4 uD;      // pulse (< 0 off), build (1 whole), build direction, jitter
uniform vec4 uE;      // cone, fringe, raster phase, banding phase
uniform vec4 uF;      // dropout depth, dropout row, unused, unused
uniform vec4 uG;      // the panel under a raised surface: rgb, and how much it blanks

out vec4 fragColor;

float hash(float n) { return fract(sin(n * 91.3458) * 47453.5453); }

float sdRR(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Which side a point is nearest, weighted by that side's edge.
float sideW(vec2 p) {
  vec4 e = vec4(p.y - uRect.y, uRect.x + uRect.z - p.x,
                uRect.y + uRect.w - p.y, p.x - uRect.x);
  float m = min(min(e.x, e.y), min(e.z, e.w));
  vec4 w = exp(-(e - m) / 2.0);
  return dot(w, uSides) / (w.x + w.y + w.z + w.w);
}

// A 1 px line just inside the boundary, with a soft 0.9 px fall (light, not ink).
float edgeLine(float d) {
  return 1.0 - smoothstep(0.3, 1.2, abs(d + 0.5));
}

vec4 over(vec4 a, vec4 b) { return a + b * (1.0 - a.a); }

void main() {
  vec2 p = FlutterFragCoord().xy;
  float radius = uShape.x;
  float margin = uShape.y;
  float px = 1.0 / max(uShape.z, 1.0);
  float seed = uShape.w;

  float fill0 = uA.x;
  float ink0 = uA.y;
  float edgeK = uA.z;
  float bloomK = uA.w;
  float bloomR = max(uB.x, 0.5);
  float raster = uB.y;
  float pitch = max(uB.z, 1.0);
  float bandK = uB.w;
  float bandP = max(uC.x, 1.0);
  float rise = uC.y;
  float baseK = uC.z;
  float beam = uC.w;
  float pulseAt = uD.x;
  float build = uD.y;
  float buildDir = uD.z;
  float jitter = uD.w;
  float coneK = uE.x;
  float fringe = uE.y;
  float phase = uE.z;
  float bandPh = uE.w;
  float dropK = uF.x;
  float dropRow = uF.y;
  float day = uLight.a;
  float opacity = uTint.a;

  float row = floor((p.y + phase) / pitch);
  if (jitter > 0.0) {
    // A few bands of rows slip sideways, once.
    float h = hash(floor(row / 3.0) + seed * 17.0);
    p.x += step(0.5, h) * (h > 0.75 ? 1.0 : -1.0) * jitter;
  }
  vec2 hb = 0.5 * uRect.zw;
  vec2 c = uRect.xy + hb;
  float r = min(radius, min(hb.x, hb.y));
  float d = sdRR(p - c, hb, r);
  float top = uRect.y;
  float bot = uRect.y + uRect.w;
  float yN = clamp((p.y - top) / max(uRect.w, 1.0), 0.0, 1.0);
  float inside = 1.0 - smoothstep(-0.5 * px, 0.5 * px, d);
  float ax = abs(p.x - c.x);
  float hx = 1.0 - smoothstep(hb.x - 1.0, hb.x + 0.5, ax);

  // Materialise: the plane exists between its emitter line and the scan front.
  float front = buildDir > 0.0 ? bot - build * uRect.w : top + build * uRect.w;
  float built = buildDir > 0.0 ? smoothstep(front - 1.0, front + 1.0, p.y)
                               : 1.0 - smoothstep(front - 1.0, front + 1.0, p.y);
  if (build >= 0.999) built = 1.0;
  // The front is as wide as the shape is at its height, rounded corners and
  // all, so near the end it never pokes past them.
  float dF = sdRR(vec2(p.x, clamp(front, top, bot)) - c, hb, r);
  float frontLine = build < 0.999
      ? (1.0 - smoothstep(-1.0, 0.5, dF)) * exp(-abs(p.y - front) / 0.9) * (0.6 + 0.4 * build)
      : 0.0;

  // Scan raster, interference banding, a rare dropped row, and the rise: light
  // brightest at the base, about 40% dimmer at the top.
  float fr = fract((p.y + phase) / pitch);
  float lit = smoothstep(0.0, 0.18, fr) * (1.0 - smoothstep(0.52, 0.70, fr));
  float band = 1.0 + bandK * sin(6.28318 * (p.y + bandPh) / bandP);
  float drop = 1.0 - dropK * (1.0 - step(0.5, abs(row - dropRow)));
  float grad = 1.0 - rise * 0.42 * (1.0 - yN) + rise * 0.08 * yN;

  // Keyboard focus: the projector locks on, an emitter bar under the part and
  // light rising into it.
  float hw = max(hb.x * 0.42, min(hb.x, 10.0));
  float ey = bot + 4.0;
  float emit = beam * (1.0 - smoothstep(hw - 3.0, hw, ax)) * exp(-abs(p.y - ey) / 0.75);
  emit += beam * 0.3 * (1.0 - smoothstep(hw, hw + 12.0, ax)) * exp(-abs(p.y - ey) / 4.0);
  float gapY = step(bot, p.y) * step(p.y, ey);
  emit += beam * 0.22 * gapY * (1.0 - smoothstep(hw, hw + (ey - p.y) * 1.5 + 1.0, ax));
  float beamFill = beam * inside * pow(yN, 1.5) * 0.10
      * (1.0 - 0.5 * smoothstep(hw, hb.x, ax)) * (1.0 - clamp(fill0 * 2.2, 0.0, 0.8));

  // The base emitter: the line a surface is projected from, as wide as its
  // straight bottom edge; in the full projection a cone joins it to the base.
  float sx = max(hb.x - r, 0.5 * hb.x);
  float by = bot + (coneK > 0.0 ? 9.0 : 3.0);
  float base = baseK * (1.0 - smoothstep(sx - 2.0, sx + 1.0, ax)) * exp(-abs(p.y - by) / 0.6);
  base += baseK * 0.25 * (1.0 - smoothstep(sx, sx + 8.0, ax)) * exp(-abs(p.y - by) / 3.0);
  // A surface building down from its top line has its emitter there: the
  // base under it shows only once it is whole.
  if (buildDir < 0.0) base *= smoothstep(0.85, 1.0, build);
  float gap2 = step(bot, p.y) * step(p.y, by);
  float cone = coneK * 0.16 * gap2 * (1.0 - smoothstep(sx, sx + (by - p.y) * 0.8 + 1.0, ax))
      * ((p.y - bot) / max(by - bot, 1.0)) * (buildDir < 0.0 ? smoothstep(0.85, 1.0, build) : 1.0);

  float sw = sideW(p);
  float rastB = 1.0 - min(raster * (1.0 + 0.35 * beam), 0.95) * (1.0 - lit);
  float pool = baseK * 0.17 * yN * yN;   // a column of light rising from its emitter
  float fill = (fill0 + beamFill + pool) * inside * rastB * band * drop * grad;
  float e0 = edgeLine(d);
  float edge = edgeK * e0 * sw * (1.0 - rise * 0.55 * (1.0 - yN));
  // Bloom leans upward, away from the emitter, and is zero before the margin
  // ends. The lean follows the direction from the shape smoothly (straight up
  // 1, sideways 0), so no seam runs along its top or bottom.
  float dOut = max(d, 0.5);
  float above = clamp((top - p.y) / dOut, 0.0, 1.0);
  float below = clamp((p.y - bot) / dOut, 0.0, 1.0);
  float bR = bloomR * (1.0 + 0.6 * rise * above - 0.3 * rise * below);
  float bo = exp(-max(d, 0.0) / bR) * smoothstep(-0.5 * px, 0.5 * px, d)
      * (1.0 - smoothstep(0.45 * margin, 0.92 * margin, d))
      * (1.0 + 0.3 * rise * above - 0.4 * rise * below);
  float bi = exp(min(d, 0.0) / (0.6 * bloomR)) * inside;
  float bloomO = bloomK * sw * 0.55 * bo;
  float bloomI = bloomK * sw * 0.45 * bi * rastB;

  float pulse = 0.0;
  if (pulseAt >= 0.0) {
    // One bright scan line rising from the emitter.
    float py = bot - pulseAt * uRect.w;
    pulse = inside * (exp(-abs(p.y - py)) + 0.22 * step(py, p.y) * exp(-(p.y - py) / 12.0));
  }

  vec3 light = uLight.rgb;
  vec3 tint = uTint.rgb;
  vec4 o;
  if (day < 0.5) {
    // Night: emitted light, added over the room.
    float I = (fill + bloomI + bloomO + 0.7 * pulse) * built + emit + cone + base + 0.9 * frontLine;
    vec3 col = light * I;
    if (fringe > 0.0) {
      // The full projection splits the edge: red and blue slip sideways.
      float eR = edgeK * edgeLine(sdRR(p + vec2(fringe, 0.0) - c, hb, r)) * sw;
      float eB = edgeK * edgeLine(sdRR(p - vec2(fringe, 0.0) - c, hb, r)) * sw;
      col += vec3(light.r * eR, light.g * edge, light.b * eB) * built;
    } else {
      col += light * edge * built;
    }
    float It = I + edge * built;
    col = mix(col, tint * It, clamp((It - 0.75) * 1.2, 0.0, 0.5));   // only hot cores go white
    col = min(col, vec3(1.0));
    o = vec4(col, max(col.r, max(col.g, col.b)));
    // A raised surface blanks the projection behind it: its light stands on
    // the room's own dark, so the page does not show through.
    float blank = uG.a * inside * built;
    o = over(o, vec4(uG.rgb * blank, blank));
  } else {
    // Day: a projection table in a lit room. Planes add a pale tinted film,
    // lines are drawn in saturated ink because thin light washes out.
    float L = clamp(fill * built, 0.0, 1.0);
    float halo = clamp(bloomO * 0.9 * built, 0.0, 1.0);
    float inkF = clamp(ink0 * inside * built * (1.0 - 0.18 * raster * (1.0 - lit)) * band
        * (0.72 + 0.28 * grad), 0.0, 1.0);
    float rInk = inside * built * raster * (1.0 - lit) * 0.07 * step(0.001, fill0 + ink0);
    float lines = clamp(edge * built + emit + cone + base + frontLine, 0.0, 1.0);
    float pl = clamp(0.8 * pulse * built, 0.0, 1.0);
    o = vec4(mix(vec3(1.0), tint, 0.16) * L, L);
    o = over(vec4(tint * halo * 0.6, halo * 0.6), o);
    o = over(vec4(light * inkF, inkF), o);
    o = over(vec4(light * rInk, rInk), o);
    vec3 pc = mix(light, vec3(1.0), step(0.5, ink0));   // an ink line, or a light line on solid ink
    o = over(vec4(pc * pl, pl), o);
    o = over(vec4(light * lines, lines), o);
    float blank = uG.a * inside * built;
    o = over(o, vec4(uG.rgb * blank, blank));
  }
  fragColor = o * opacity;
}
