#version 460 core
#include <flutter/runtime_effect.glsl>

// Hologram's material: one program for every surface.
//
// It paints a surface's light and nothing else: a faint fill crossed by a
// horizontal scan raster, a 1 px edge with an analytic bloom (no blur pass),
// slow interference banding, light that rises from the emitter (the
// surface's own bottom edge), and the moments a state change plays (the press
// pulse, the focus bar, the scan front an overlay builds behind, the error's
// jitter, a rare dropped raster row). Words, glyphs and chart lines are drawn above it by the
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
uniform vec4 uTint;   // night: the hot core; day: the light's vivid body. a: opacity
uniform vec4 uA;      // fill, ink (day), edge, bloom
uniform vec4 uB;      // bloom radius, raster depth, raster pitch, banding depth
uniform vec4 uC;      // banding period, rise, base emitter, focus beam
uniform vec4 uD;      // pulse (< 0 off), build (1 whole), build direction, jitter
uniform vec4 uE;      // pool (the cone dial), fringe, raster phase, banding phase
uniform vec4 uF;      // dropout depth, dropout row, ink by day (0 or 1), emitter half width
uniform vec4 uG;      // the panel under a raised surface: rgb, and how much it blanks
uniform vec2 uH;      // the outline between the corners (1 whole), a bracket's arm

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
  // The raster rows stay on the page's grid whichever way a surface faces.
  float row = floor((p.y + uE.z) / max(uB.z, 1.0));
  float fr = fract((p.y + uE.z) / max(uB.z, 1.0));
  // A surface projected from its top (a menu below its anchor) is drawn
  // upside down: its emitter, rise, lean and build all face the anchor.
  if (uD.z < 0.0) p.y = 2.0 * uRect.y + uRect.w - p.y;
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
  float bandPh = uE.w;
  float dropK = uF.x;
  float dropRow = uF.y;
  float day = uLight.a;
  float opacity = uTint.a;

  if (jitter > 0.0) {
    // A few bands of rows slip sideways, once.
    float h = hash(floor(row / 3.0) + seed * 17.0);
    p.x += step(0.5, h) * (h > 0.75 ? 1.0 : -1.0) * jitter;
  }
  // Materialise: while it builds, the pane is as tall as it has risen from
  // its emitter, rounded and bloomed like a whole one, so nothing is cut.
  float b01 = clamp(build, 0.0, 1.0);
  float hgt = build >= 0.999 ? uRect.w : max(uRect.w * b01, 0.5);
  float bot = uRect.y + uRect.w;
  float top = bot - hgt;
  vec2 hb = vec2(0.5 * uRect.z, 0.5 * hgt);
  vec2 c = vec2(uRect.x + hb.x, top + hb.y);
  float r = min(radius, min(hb.x, hb.y));
  float d = sdRR(p - c, hb, r);
  float yN = clamp((p.y - top) / max(hgt, 1.0), 0.0, 1.0);
  float inside = 1.0 - smoothstep(-0.5 * px, 0.5 * px, d);
  float ax = abs(p.x - c.x);

  // It comes up out of nothing, and its leading edge burns brighter.
  float built = build >= 0.999 ? 1.0 : smoothstep(0.0, 0.14, b01);
  float frontLine = build < 0.999
      ? 0.9 * (1.0 - b01 * 0.6) * edgeLine(d) * clamp((c.y - p.y) / max(hb.y, 1.0), 0.0, 1.0)
      : 0.0;

  // Scan raster, interference banding, a rare dropped row, and the rise: light
  // brightest at the base, about 40% dimmer at the top.
  float lit = smoothstep(0.0, 0.18, fr) * (1.0 - smoothstep(0.52, 0.70, fr));
  float band = 1.0 + bandK * sin(6.28318 * (p.y + bandPh) / bandP);
  float drop = 1.0 - dropK * (1.0 - step(0.5, abs(row - dropRow)));
  float grad = 1.0 - rise * 0.42 * (1.0 - yN) + rise * 0.08 * yN;

  // The emitter is the surface's own bottom edge, across its straight part
  // (half width uF.w, from the shape it was laid out at): nothing stands
  // apart under a surface, so it never reads as a divider. At rest a base
  // burns that edge a little brighter, with light pooled just under it;
  // keyboard focus burns it into a bar, light rising into the part.
  float sx = uF.w > 0.0 ? min(uF.w, hb.x) : max(hb.x - r, 0.5 * hb.x);
  float ey = bot - 1.25;
  float emit = beam * (1.0 - smoothstep(sx - 3.0, sx, ax)) * exp(-abs(p.y - ey) / 0.75);
  float emitHalo = beam * 0.3 * (1.0 - smoothstep(sx, sx + 12.0, ax)) * exp(-abs(p.y - ey) / 4.0);
  float beamFill = beam * inside * pow(yN, 1.5) * 0.10
      * (1.0 - 0.5 * smoothstep(sx, hb.x, ax)) * (1.0 - clamp(fill0 * 2.2, 0.0, 0.8));

  // How much of the outline stands here: whole at each corner, as far as a
  // bracket's arm goes along either side, and uH.x of it between two arms. The
  // glow ends softly where the line ends sharply.
  vec2 q = hb - abs(p - c);
  float along = max(q.x, q.y);
  float cornered = mix(uH.x, 1.0, 1.0 - smoothstep(uH.y - 0.5, uH.y + 0.5, along));
  float corneredGlow = mix(uH.x, 1.0, 1.0 - smoothstep(0.2 * uH.y, uH.y + 10.0, along));

  float by = bot - 1.0;
  float base = baseK * cornered * (1.0 - smoothstep(sx - 2.0, sx + 1.0, ax)) * exp(-abs(p.y - by) / 0.6);
  base += baseK * corneredGlow * 0.25 * (1.0 - smoothstep(sx, sx + 8.0, ax)) * exp(-abs(p.y - by) / 3.0);
  // The pool: light under the edge, a few pixels deep, deeper on a raised
  // plane in the full projection (the cone dial). The deeper it is, the softer
  // it ends to either side, or it would be cut off in a line.
  float ends = min(2.0 + 9.0 * coneK, 0.5 * sx);
  float under = step(bot, p.y) * exp(-max(p.y - bot, 0.0) / (2.5 + coneK))
      * (1.0 - smoothstep(sx - ends, sx + 2.0, ax));
  float cone = max(baseK * corneredGlow * (0.5 + 0.15 * min(coneK, 3.0)), beam * 0.6) * under;

  float side = sideW(p);
  float sw = side * cornered;
  float swGlow = side * corneredGlow;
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
  float bloomO = bloomK * swGlow * 0.55 * bo;
  // The raster stays off the last pixels inside the edge, so the side
  // edges read as one line, not a dashed one.
  float bloomI = bloomK * swGlow * 0.45 * bi * mix(1.0, rastB, smoothstep(1.0, 4.0, -d));

  float pulse = 0.0;
  if (pulseAt >= 0.0) {
    // A wash of light rising from the emitter through the pane: broad and
    // soft, so it never reads as a line through the words.
    float py = bot - pulseAt * hgt * 1.2;
    float s = max(hgt * 0.45, 6.0);
    float w = (p.y - py) / s;
    pulse = inside * exp(-w * w) * (1.0 - 0.6 * pulseAt) * rastB;
  }

  vec3 light = uLight.rgb;
  vec3 tint = uTint.rgb;
  vec4 o;
  if (day < 0.5) {
    // Night: emitted light, added over the room.
    float I = (fill + bloomI + bloomO + 0.32 * pulse) * built + emit + emitHalo + cone + base
        + frontLine;
    float eP = edge * (1.0 + 0.8 * pulse);
    vec3 col = light * I + light * eP * built;
    if (fringe > 0.0) {
      // The full projection's ghost: a faint second edge a little above, as
      // a projector out of register shows (one colour, never an RGB split).
      float g = edgeK * edgeLine(sdRR(p - vec2(0.0, -1.4 * fringe) - c, hb, r)) * sw * 0.22;
      col += light * g * (1.0 - inside) * built;
    }
    float It = I + eP * built;
    col = mix(col, tint * It, clamp((It - 0.75) * 1.2, 0.0, 0.5));   // only hot cores go white
    col = min(col, vec3(1.0));
    o = vec4(col, max(col.r, max(col.g, col.b)));
    // A raised surface blanks the projection behind it: its light stands on
    // the room's own dark, so the page does not show through.
    float blank = uG.a * inside * built;
    o = over(o, vec4(uG.rgb * blank, blank));
  } else if (uF.z > 0.5) {
    // Day in ink (the Classic look): planes add a pale tinted film, lines and
    // dense light are drawn in the hue's saturated ink, because thin light
    // washes out in a lit room.
    float L = clamp(fill * built, 0.0, 1.0);
    float inkF = clamp(ink0 * inside * built * (1.0 - 0.18 * raster * (1.0 - lit)) * band
        * (0.72 + 0.28 * grad), 0.0, 1.0);
    float rInk = inside * built * raster * (1.0 - lit) * 0.07 * step(0.001, fill0 + ink0);
    float lines = clamp(edge * built * (1.0 + 0.6 * pulse) + emit + base + frontLine, 0.0, 1.0);
    // The light's own glow by day is a pale film of its colour, never a shade.
    float glow = clamp((emitHalo + cone) * 0.5, 0.0, 0.5);
    float solid = step(0.5, ink0);
    float pl = clamp(0.22 * pulse * built, 0.0, 0.3);
    o = vec4(mix(vec3(1.0), tint, 0.16) * L, L);
    o = over(vec4(mix(tint, light, 0.25) * glow, glow), o);
    o = over(vec4(light * inkF, inkF), o);
    o = over(vec4(light * rInk, rInk), o);
    // Solid ink shows its raster as paler rows.
    float sRows = inside * built * solid * lit * 0.13 * min(raster * 4.0, 1.0);
    o = over(vec4(vec3(sRows), sRows), o);
    // A press washes the pane with its light; on solid ink, with white.
    vec3 pc = mix(light, vec3(1.0), solid);
    o = over(vec4(pc * pl, pl), o);
    o = over(vec4(light * lines, lines), o);
    float blank = uG.a * inside * built;
    o = over(o, vec4(uG.rgb * blank, blank));
  } else {
    // Day: a projection table in a lit room. Light is whatever is brighter
    // or more vivid than the table, never a shade: planes are a luminous
    // film, dense light a vivid body with dark words on it. Lines keep a deep
    // core so a boundary still reads against the table, with a bright rim
    // outside it as a lit tube has. By day a part's light stays in its own
    // shape but for that rim: a haze round it would lie over its label and
    // its neighbours, and an ancestor's clip would cut it square.
    vec3 vivid = tint;
    vec3 haze = mix(vec3(1.0), vivid, 0.42);
    float rows = raster * (1.0 - lit);
    float L = clamp(fill * built, 0.0, 1.0);
    // The film: more vivid toward its emitter, its scan rows faintly so.
    vec3 film = mix(vec3(1.0), vivid, 0.14 + 0.10 * rise * yN + 0.16 * rows);
    float inkF = clamp(ink0 * inside * built * band, 0.0, 1.0);
    float solid = step(0.5, ink0);
    // Dense light: paler toward its emitter, its scan rows deeper.
    vec3 body = mix(vivid, vec3(1.0), 0.22 * rise * yN) * (1.0 - 0.09 * rows);
    // The focus bar by day burns the bottom edge into a lit tube: a vivid
    // body with a deep core, its haze rising into the part, so it reads as
    // light, not a shadow. The core is the lines' ink, about 3 px across:
    // the vivid body alone is too pale on a day page to find the focus by
    // (under 2:1), the core holds 3:1 against it.
    float span = beam * (1.0 - smoothstep(sx - 3.0, sx, ax));
    float ty = abs(p.y - ey);
    float tube = clamp(span * (1.0 - smoothstep(2.25, 3.25, ty)), 0.0, 1.0);
    float core = span * (1.0 - smoothstep(1.0, 1.75, ty));
    float lines = clamp(edge * built * (1.0 + 0.6 * pulse) + core + base + frontLine, 0.0, 1.0);
    float rim = clamp(edgeK * sw * built * 0.75 * exp(-max(d, 0.0) / 1.3)
        * smoothstep(-0.5 * px, 0.5 * px, d), 0.0, 0.8);
    float glow = clamp((1.8 * emitHalo + 1.2 * cone) * 0.9, 0.0, 0.75);
    float hot = clamp(bloomI * built * (0.25 + 0.45 * solid), 0.0, 0.6);
    float pl = clamp(0.3 * pulse * built, 0.0, 0.4);
    o = vec4(film * L, L);
    o = over(vec4(haze * glow, glow), o);
    o = over(vec4(mix(vec3(1.0), vivid, 0.6) * rim, rim), o);
    o = over(vec4(body * inkF, inkF), o);
    // Light piles up just inside the edge: a whiter rim, strongest on dense
    // light.
    o = over(vec4(vec3(hot), hot), o);
    // A press washes the pane with its light; dense light, with white.
    vec3 pc = mix(vivid, vec3(1.0), solid);
    o = over(vec4(pc * pl, pl), o);
    o = over(vec4(vivid * tube, tube), o);
    o = over(vec4(light * lines, lines), o);
    float blank = uG.a * inside * built;
    o = over(o, vec4(uG.rgb * blank, blank));
  }
  fragColor = o * opacity;
}
