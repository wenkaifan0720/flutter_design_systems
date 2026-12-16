#version 460 core
#include <flutter/runtime_effect.glsl>

// polariscope_ui: clear moulded plastic seen between two polarisers.
//
// A part's colour is the interference colour of its retardation: the
// principal-stress difference (a 2-vector field D, so stresses add and
// interfere) times the material's birefringence and thickness (uOpt.x),
// looked up in a Michel-Levy table computed from the CIE 1931 observer and a
// 6504 K lamp. Crossed polarisers give the dark field (night), parallel ones
// the light field (day).
//
// Stress comes from: the moulding (a skin along every edge, pockets in sharp
// corners), a slot, moulded grooves, engraved ticks, an error
// notch, and up to four contact loads. Keyboard focus slides a tint plate
// over the part.
// A load near a free edge follows Flamant and fades by depth, so every fringe
// closes inside the plastic; a window cut into a plate is a hole its loads
// fade toward.
//
// One program for every part: coverage (the anti-aliased shape) and opacity
// are computed here, never by a canvas clip, an Opacity layer or paint alpha,
// each of which would make the renderer build another copy of the program.
//
// SkSL rules, so one source compiles for Impeller and Skia: constant loop
// bounds, no uniform arrays, no derivatives, no sampler parameters, every
// uniform referenced. At most 28 uniform declarations (Metal gives each one
// its own buffer slot).

precision highp float;

uniform vec4 uGeo;      // part size (logical px) xy, corner radius, shape: 0 part, 1 window, 2 protractor, 3 ring
uniform vec4 uOpt;      // orders at unit stress, field (0 dark, 1 light), device px per logical px, opacity
uniform vec4 uOrigin;   // the part's top-left in the canvas (logical px) xy, canvas margin, light from: 1 left, -1 right
uniform vec4 uGround;   // the zero-order colour (rgb, sRGB) and the silhouette strength
uniform vec4 uEdge;     // residual: edge amplitude, skin width, corner boost
uniform vec4 uAna;      // focus: the tint plate in (0..1), its share over the face (< 0: round ink, the plate alone),
                        // a ring's inner radius, its retardation (nm)
uniform vec4 uJig;      // the focused box inside a one-piece part: centre xy, half size zw (z = 0: the whole part)
uniform vec4 uSlot;     // a slot: x0, x1, y, half width (0 = none)
uniform vec4 uGroove;   // up to four moulded grooves across the part: x each (< 0 = none)
uniform vec4 uGrooveP;  // groove amplitude, inset, skin width; the strongest resting colour a mouse may bring
uniform vec4 uNotch;    // an error notch on an edge: x, y, size, amplitude (0 = none)
uniform vec4 uTicks;    // engraved ticks on the top edge: spacing, length, amplitude, major every n
uniform vec4 uLoad0;    // contact loads: x, y, force, core radius (< 0: a pointer's tip, ending at 1.6 cores)
uniform vec4 uLoad1;
uniform vec4 uLoad2;
uniform vec4 uLoad3;
uniform vec4 uLoadN0;   // per load: inward normal of the nearest free edge xy, Flamant weight, distance to it
uniform vec4 uLoadN1;
uniform vec4 uLoadN2;
uniform vec4 uLoadN3;
uniform vec4 uLoadB;    // per load: the depth band over which its field fades toward the outline
uniform vec4 uPrint;    // a printed face: centre xy, half size zw (zero when none)
uniform vec4 uPrintC;   // its ink: rgb, and its corner radius
uniform vec4 uPrintR;   // the bands' width and their colours (xy); the luminance a print keeps, 2 more where it is a floor (an ink lighter than its words), < 0 a neutral ink (z); an accent dye (w)

// The colour a piece holds at rest.
uniform vec4 uFilm;     // how strong (0 none), the piece's x in the window, the eye's lean xy
uniform vec4 uFilmBox;  // the piece's size xy; this part's origin in it zw
uniform vec4 uFilmR;    // the piece's corner radius, the number it was cast with, its y in the window, how much is covered

uniform sampler2D uLut; // dark-field colour by retardation 0..3300 nm (x), prefilter level (y), sRGB

out vec4 fragColor;

const float GMAX = 3300.0;
const float LAMBDA = 550.0;
// An error notch's ring: its gap past the root and its reach, logical pixels
// (kNotchRingGap and kNotchRingReach in surface.dart).
const float kNotchGap = 1.5;
const float kNotchReach = 2.75;

// An accent dye's transmission (linear), packed by the surface into one float
// (eight bits a channel, plus one): + a part moulded of the dyed resin, - a
// part whose focus glow alone passes the dye, 0 none.
vec3 dyeOf(float v) {
  float p = abs(v) - 1.0;
  vec3 c = vec3(floor(p / 65536.0), mod(floor(p / 256.0), 256.0), mod(p, 256.0));
  return pow(c / 255.0, vec3(2.2));
}

float sdBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float smaxk(float a, float b, float k) {
  if (k <= 0.0) return max(a, b);
  float h = max(k - abs(a - b), 0.0) / k;
  return max(a, b) + h * h * k * 0.25;
}

// The depth field of a rounded box: exact out to the corner radius, then the
// iso-lines round off in proportion to their depth.
float sdBoxS(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  float m = max(q.x, q.y);
  if (m < 0.0) return smaxk(q.x, q.y, -1.5 * m) - r;
  return length(max(q, 0.0)) - r;
}

float sdCapsule(vec2 p, vec2 a, vec2 b, float r) {
  vec2 pa = p - a;
  vec2 ba = b - a;
  float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
  return length(pa - ba * h) - r;
}

// The outward normal of a rounded box's outline nearest p.
vec2 gradBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  vec2 s = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
  if (q.x > 0.0 && q.y > 0.0) return normalize(q) * s;
  return q.x > q.y ? vec2(s.x, 0.0) : vec2(0.0, s.y);
}

vec2 gradCapsule(vec2 p, vec2 a, vec2 b) {
  vec2 pa = p - a;
  vec2 ba = b - a;
  float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
  vec2 v = pa - ba * h;
  float l = length(v);
  return l > 1e-4 ? v / l : vec2(0.0, 1.0);
}

// [c] (luminance L) brought to luminance Ln keeping its hue; past white it
// pales toward the grey of Ln.
vec3 fitLight(vec3 c, float L, float Ln) {
  if (L < 1e-4) return vec3(Ln);
  vec3 s = c * (Ln / L);
  float top = max(s.r, max(s.g, s.b));
  if (top > 1.0) s = vec3(Ln) + (s - vec3(Ln)) * (1.0 - Ln) / max(top - Ln, 1e-4);
  return s;
}

// [s] departs from [b] (the ink at the same luminance) by up to twice as
// much, as far as the light allows: a band brought dark or pale stays a
// colour (a deep blue, a rust, a violet), not a grey or an olive. Its
// luminance stays, and where the plastic holds no stress it is the ink.
vec3 vivid(vec3 s, vec3 b) {
  vec3 h = s - b;
  float k = 2.0;
  if (h.r > 1e-5) k = min(k, (1.0 - b.r) / h.r);
  if (h.g > 1e-5) k = min(k, (1.0 - b.g) / h.g);
  if (h.b > 1e-5) k = min(k, (1.0 - b.b) / h.b);
  if (h.r < -1e-5) k = min(k, b.r / -h.r);
  if (h.g < -1e-5) k = min(k, b.g / -h.g);
  if (h.b < -1e-5) k = min(k, b.b / -h.b);
  return b + h * max(k, 1.0);
}

// A printed face at the fringe light df: the fringes run over the ink as over
// clear plastic. A light ink darkens with them (as in the light field), a
// dark one lights (as in the dark field). The face's luminance stays on the
// far side of its words, so they keep 5.5:1 (the softer ones too): at or
// over 0.34 under dark words, at or under the ink's own or 0.08 under light
// ones.
// An ink whose colour is its meaning (danger) keeps its hue: it filters the
// fringe light, which shows through it as bands of lighter and deeper ink, a
// light ink no darker than the floor, a dark one no deeper than 0.45 of
// itself.
// The share [soft] of the stress a resting mouse puts there shows plain: the
// bands held at the bound, no deeper colour, so a mouse that rests on a
// printed key loads it as softly as a plain one.
vec3 printFace(vec3 ink, vec3 df, float keep, float soft) {
  vec3 W = vec3(0.2126, 0.7152, 0.0722);
  float Li = dot(ink, W);
  bool light = abs(keep) > 1.5;
  if (keep > 0.0) {
    float m = dot(df, ink) / max(ink.r + ink.g + ink.b, 1e-3);
    float k = light ? max(1.0 - m, min(0.34 / Li, 1.0)) : mix(1.0, 0.45, m);
    // A deeper shade is a richer one, not the ink dimmed: pink goes to rose,
    // never to dust.
    vec3 T = ink / max(ink.r, max(ink.g, ink.b));
    vec3 c = ink * pow(max(T, vec3(0.02)), vec3(1.4 * (1.0 - k)));
    return min(c * (k * Li / max(dot(c, W), 1e-4)), vec3(1.0));
  }
  vec3 face = light ? ink * (1.0 - df) : 1.0 - (1.0 - ink) * (1.0 - df);
  float L = dot(face, W);
  vec3 plain = face;
  if (light && L < 0.34) plain = mix(face, vec3(1.0), (0.34 - L) / (1.0 - L));
  if (!light && L > max(Li, 0.08)) plain *= max(Li, 0.08) / L;
  // The bands ease into the bound rather than stopping flat at it, so they
  // keep their light and read as rings, not as one muddy disc.
  float Ln = light
      ? Li - (Li - 0.34) * (1.0 - exp(-2.5 * max(Li - L, 0.0) / max(Li, 1e-3))) / (1.0 - exp(-2.5))
      : Li + (max(Li, 0.08) - Li) * (1.0 - exp(-3.0 * max(L - Li, 0.0) / max(1.0 - Li, 1e-3))) / (1.0 - exp(-3.0));
  vec3 b = min(ink * (Ln / max(Li, 1e-4)), vec3(1.0));
  return mix(vivid(fitLight(face, L, Ln), b), plain, soft);
}

// How much of a soft load is a resting mouse's (0.15 of a press) rather than
// a press's: 1 at rest, 0 from most of a press on. A fingertip's is a press.
float resting(vec4 L) {
  return L.w > 0.0 ? 1.0 - smoothstep(0.25, 0.9, L.z) : 0.0;
}

// Tangential skin stress along an edge with normal n, amplitude m.
vec2 skin(vec2 n, float m) {
  return m * vec2(n.x * n.x - n.y * n.y, 2.0 * n.x * n.y);
}

// The Lame field of a point contact.
vec2 lame(vec2 r, float m) {
  float rr = dot(r, r);
  return -m * vec2(r.x * r.x - r.y * r.y, 2.0 * r.x * r.y) / max(rr, 1e-3);
}

vec2 contact(vec2 p, vec4 L, vec4 E, float band, float dep) {
  if (L.z <= 0.0) return vec2(0.0);
  vec2 r = p - L.xy;
  float rr = dot(r, r);
  float c2 = L.w * L.w;
  float m;
  if (L.w < 0.0) {
    // A pointer's tip: its field ends 1.6 cores out, falling steeply at the
    // end, so its fringes stand as rings round the pointer and its first
    // order is a thin rim, with no glow trailing off them.
    m = L.z * sqrt(max(1.0 - sqrt(rr) / (-1.6 * L.w), 0.0));
    // In coloured plastic it thins out smoothly into the bands round it.
    float far = max(1.0 - rr / (4.8 * L.w * L.w), 0.0);
    m = mix(m, L.z * far * far, min(uFilm.x * 6.0, 1.0));
  } else {
    m = L.z * c2 / (rr + c2);
    float R = L.w * 6.0;
    m *= 1.0 - smoothstep(R * 0.5, R, sqrt(rr));
  }
  // A free edge inside the field's reach: the field fades over the
  // ligament, so every fringe closes inside the plastic.
  if (band > 0.0) m *= smoothstep(0.0, band, dep);
  if (E.z > 0.0) {
    // Measured from the load's foot on the edge: cos(theta) falls to zero
    // only along the edge itself; and the fringes meet the edge only under
    // the contact.
    vec2 rE = r + E.xy * E.w;
    m *= mix(1.0, 1.5 * max(dot(rE, E.xy) / max(length(rE), 1e-3), 0.0), E.z);
    float lat = abs(rE.x * E.y - rE.y * E.x);
    float cw = abs(L.w);
    m *= mix(1.0, mix(1.0, smoothstep(0.0, 1.2 * cw, dep), smoothstep(0.25 * cw, 0.9 * cw, lat)), E.z);
  }
  // The field's direction turns about its centre, its strength does not:
  // no point there reads apart from the load round it.
  return rr < 1e-4 ? vec2(-m, 0.0) : lame(r, m);
}

vec2 groove(vec2 p, float gx) {
  if (gx < 0.0 || uGrooveP.x <= 0.0) return vec2(0.0);
  float dy = max(max(uGrooveP.y - p.y, p.y - (uGeo.y - uGrooveP.y)), 0.0);
  float eg = length(vec2(p.x - gx, dy)) / uGrooveP.z;
  return skin(vec2(1.0, 0.0), uGrooveP.x * exp(-eg * eg));
}

// Depth inside a rounded box: concentric with its corners, and rounder the
// deeper it goes, so no line of equal depth comes to a point. The line at
// depth e is the box's inset by e with corners of radius max(r, 1.6 e) - e.
float depthIn(vec2 q, vec2 b, float r) {
  float m = min(b.x, b.y);
  float e = max(-sdBox(q, b, r), 0.0);
  e = mix(e, max(-sdBox(q, b, min(max(r, 1.6 * e), m)), 0.0), 0.6);
  e = mix(e, max(-sdBox(q, b, min(max(r, 1.6 * e), m)), 0.0), 0.6);
  return mix(e, max(-sdBox(q, b, min(max(r, 1.6 * e), m)), 0.0), 0.6);
}

// The retardation a piece was cast with (nm): where the melt came in, how far
// it ran, how it curled and whether a second stream met it all follow from
// its own number. [q] is the point as the loads have drawn the plastic
// toward them, [at] where it lies.
float castFlow(vec2 q, vec2 at, vec2 hs, float r, float seed, vec2 lean) {
  float m = min(hs.x, hs.y);
  float small = 1.0 - smoothstep(52.0, 84.0, m);
  float wide = max(uPrintR.x, 0.2);
  vec2 b = hs * 0.5;
  float e = depthIn(at - b, b, r);
  q += lean * mix(22.0, 7.0, small);
  vec4 h = fract(seed * vec4(0.6180340, 0.7320508, 0.2360680, 0.6457513) + vec4(0.11, 0.37, 0.71, 0.53));
  vec4 a = 6.2831853 * h;
  // The gate: on one of the four sides, just outside it.
  float way = h.x * 4.0;
  float on = fract(way) * 0.8 + 0.1;
  vec2 gate = way < 1.0 ? vec2(on, 0.0) : way < 2.0 ? vec2(1.0, on) : way < 3.0 ? vec2(1.0 - on, 1.0) : vec2(0.0, 1.0 - on);
  gate = gate * hs + sign(gate - 0.5) * step(0.499, abs(gate - 0.5)) * 0.07 * m;
  float run = mix(clamp(0.46 * max(hs.x, hs.y), 110.0, 210.0), clamp(2.4 * m, 44.0, 118.0), small) * mix(0.84, 1.26, h.y);
  q += run * 0.17 * vec2(sin(q.y / (0.40 * run) + a.y), sin(q.x / (0.52 * run) + a.z));
  vec2 v = (q - gate) * vec2(mix(1.2, 0.86, h.z), mix(0.9, 1.22, h.z));
  float u = length(v);
  vec2 nv = v / max(u, 1e-3);
  float wob = 0.13 * sin(3.1 * nv.y + 2.0 * nv.x + a.w) + 0.07 * sin(5.3 * nv.y + u / (0.42 * run) + a.y);
  run *= max(wide, 1.0);
  float s = u * (1.0 + wob) / run + 0.30 * exp(-e / mix(16.0, 8.0, small));
  // The orders crowd at the gate and thin out far from it, with one late weld
  // line. Each wall froze first and holds a thin band of its own.
  float wall = exp(-e / (mix(7.0, 5.0, small) * mix(0.7, 1.0, min(wide, 1.6))));
  float g = mix(1420.0, 860.0, small) * exp(-s * s * 0.95)
      + 430.0 * exp(-pow((s - 1.75 - 0.75 * h.w) / 0.34, 2.0))
      + 400.0 * wall * (1.0 - 0.7 * exp(-s * s));
  // In about half of them a second, thinner stream came in across from it.
  vec2 w = (q - (hs - gate) - 0.2 * hs * (h.yw - 0.5)) * vec2(1.0, 1.1);
  float s2 = length(w) / (run * 0.72);
  g += mix(820.0, 420.0, small) * smoothstep(0.42, 0.62, h.z) * exp(-s2 * s2 * 1.2);
  // How much of the piece it covers: from the walls in to the depth at which
  // that share of its area is taken, further where the flow is thick. The
  // depth here has no ridge down the middle, so the clear part has no points.
  // Near 1 the clear parts take colour too.
  float cover = uFilmR.w;
  float round_ = hs.x + hs.y;
  float in_ = 1.0 - 0.5 * (round_ - sqrt(max(round_ * round_ - 4.0 * cover * hs.x * hs.y, 0.0))) / m;
  float reach = max(0.25 * m * (1.0 - in_ * in_), 4.0);
  vec2 c = at - b;
  vec2 dw = (b * b - c * c) / hs;
  float k = 0.10 * m;
  float deep = max(-k * log(exp(-dw.x / k) + exp(-dw.y / k)), 0.0);
  float past = deep / reach * mix(1.35, 0.66, clamp(g / 900.0, 0.0, 1.0));
  // Narrower bands fold back on themselves, so there are more of them over
  // the same stretch. What is covered stays as it was.
  float folds = max(1.0 / wide - 1.0, 0.0);
  g *= 1.0 - 0.55 * min(folds * 2.0, 1.0) * smoothstep(300.0, 720.0, g) * (0.5 - 0.5 * cos(5.6 * s * folds));
  g *= 1.0 - smoothstep(0.7, 1.2, past) * (1.0 - smoothstep(0.88, 1.0, cover));
  float full = 430.0 + 90.0 * sin(q.x / (0.9 * run) + a.x) * sin(q.y / (0.7 * run) + a.w);
  g = mix(g, sqrt(g * g + full * full), smoothstep(0.80, 1.0, cover));
  return max(g * uPrintR.y * (1.0 + 0.06 * dot(lean, nv)), 0.0);
}

// How far a load draws the plastic round it toward itself.
vec2 drawn(vec2 p, vec4 L) {
  if (L.z <= 0.0) return vec2(0.0);
  vec2 r = p - L.xy;
  float R = 2.3 * abs(L.w) + 6.0;
  return r * 1.5 * (1.0 - exp(-3.0 * L.z)) * exp(-dot(r, r) / (R * R));
}

// A printed face at rest: coloured plastic with the same stress in it, at the
// retardation G. A neutral ink takes the field's own colours, as glints in
// dark plastic or tints in pale. An ink with a hue passes only its own light,
// so its bands run in its own shades, light to deep (a thicker dye is a
// deeper one). Either keeps to its words' side of [uPrintR.z].
vec3 restingInk(vec3 ink, vec3 glint, vec3 tint, float G, float s) {
  vec3 W = vec3(0.2126, 0.7152, 0.0722);
  float Li = dot(ink, W);
  bool light = abs(uPrintR.z) > 1.5;
  float bound = abs(uPrintR.z) - (light ? 2.0 : 0.0);
  vec3 c;
  if (uPrintR.z < 0.0) {
    c = light ? ink * mix(vec3(1.0), tint, 0.9 * s) : ink + glint * vec3(0.5, 0.85, 1.0) * 0.8 * s * smoothstep(320.0, 460.0, G);
  } else {
    float w = sin(3.14159265 * G / LAMBDA);
    w *= w;
    float held = smoothstep(90.0, 330.0, G) * s;
    vec3 T = ink / max(ink.r, max(ink.g, ink.b));
    vec3 deep = ink * pow(max(T, vec3(0.02)), vec3(0.7)) * (light ? 0.62 : 0.42);
    vec3 pale = light ? mix(ink, vec3(1.0), 0.42) : ink * clamp(bound / max(Li, 1e-3), 1.0, 1.9);
    c = mix(ink, mix(pale, deep, w), held);
  }
  float L = dot(c, W);
  if (light && L < bound) c = mix(c, ink, clamp((bound - L) / max(Li - L, 1e-4), 0.0, 1.0));
  if (!light && L > bound) c *= bound / L;
  return c;
}

// Where the sun lies on the plastic: long soft streaks that move as the eye does.
float sunlight(vec2 q, vec2 lean) {
  float a = 0.5 + 0.5 * sin((q.x * 0.82 + q.y * 0.57) / 96.0 + 0.9 * sin((q.y - 0.4 * q.x) / 190.0 + 0.8) + 2.4 * lean.x - 1.8 * lean.y);
  return a * a * (3.0 - 2.0 * a);
}

void main() {
  vec2 p = FlutterFragCoord().xy - uOrigin.xy;
  vec2 size = uGeo.xy;
  vec2 b = size * 0.5;
  vec2 pc = p - b;
  float shape = uGeo.w;
  float px = uOpt.z;
  float pad = uOrigin.z;
  float r = min(uGeo.z, min(b.x, b.y));

  float d;
  vec2 n;
  float corner = 0.0;
  float lobe = 0.0;
  float dS = 0.0;
  float e0 = uEdge.y * 1.2;
  if (shape > 1.5 && shape < 2.5) {
    // Protractor: a half disc, flat side down, with a half-disc window.
    vec2 q = p - vec2(b.x, size.y);
    float R = b.x;
    float ri = R * 0.42;
    float lq = length(q);
    d = max(max(lq - R, q.y), ri - lq);
    float ks = 3.0 * uEdge.y;
    dS = smaxk(smaxk(lq - R, q.y, ks), ri - lq, ks);
    // The stress direction turns smoothly from the arc's to the flat edge's.
    float er = min(R - lq, lq - ri);
    float aR = atan(q.y, q.x + 1e-4);
    float aD = mod(3.1415927 - aR, 3.1415927) - 1.5707963;
    float tB = 1.0 / (1.0 + exp((-q.y - er) / (1.0 + 0.5 * max(min(er, -q.y), 0.0))));
    float aN = aR + tB * aD;
    n = vec2(cos(aN), sin(aN));
    float sA = R * 0.055;
    float sC = R * 0.04;
    vec2 o1 = vec2(0.7071, -0.7071) * e0 * 1.4;
    vec2 qa = vec2(abs(q.x), q.y);
    vec2 dA = qa - (vec2(R, 0.0) + vec2(-o1.x, o1.y));
    vec2 dC = qa - (vec2(ri, 0.0) + o1);
    lobe = max(exp(-dot(dA, dA) / (sA * sA)), exp(-dot(dC, dC) / (sC * sC)));
  } else if (shape > 2.5) {
    // A ring (progress ring): the annulus between uAna.z and the outer radius.
    float R = min(b.x, b.y);
    float l = length(pc);
    float dO = l - R;
    float dI = uAna.z - l;
    d = max(dO, dI);
    n = (-dO < -dI) ? pc / max(l, 1e-4) : -pc / max(l, 1e-4);
    dS = d;
  } else {
    d = sdBox(pc, b, r);
    float rS = min(max(r, 2.5 * uEdge.y), min(b.x, b.y));
    dS = sdBoxS(pc, b, rS);
    // The stress direction follows the depth field's gradient: no crease on
    // the medial axis, no notch where a cap meets a straight edge.
    vec2 gD = vec2(
      sdBoxS(pc + vec2(0.5, 0.0), b, rS) - sdBoxS(pc - vec2(0.5, 0.0), b, rS),
      sdBoxS(pc + vec2(0.0, 0.5), b, rS) - sdBoxS(pc - vec2(0.0, 0.5), b, rS));
    n = dot(gD, gD) > 1e-10 ? normalize(gD) : vec2(0.0, 1.0);
    // A corner pocket: a crescent on the corner's bisector, fading out where
    // the arc meets the straight edge and toward the corner's centre.
    vec2 w = abs(pc) - (b - rS);
    corner = (w.x > 0.0 && w.y > 0.0)
        ? smoothstep(0.0, 1.0, 2.0 * min(w.x, w.y) / max(w.x + w.y, 1e-3)) * smoothstep(0.1 * rS, 0.45 * rS, length(w))
        : 0.0;
    // Pills and discs have no corners: an even skin all round.
    corner *= 1.0 - step(min(b.x, b.y) - 0.5, r);
  }

  bool cut = shape > 0.5 && shape < 1.5;
  float inside = cut ? -d : d;
  float e = cut ? dS : -dS;
  vec2 D = vec2(0.0);
  float line = 0.0;
  // The pointer's loads at their resting level apart: a print shows their
  // share plain, and as a load rises to a press its bands turn vivid.
  vec2 Ds = vec2(0.0);
  if (inside < 0.5) {
    float wE = uEdge.y * (1.0 + 0.2 * corner);
    float ee = max(e, 0.0) / wE;
    float bump = smoothstep(0.0, e0, e);
    float m = uEdge.x * ((1.0 + uEdge.z * corner) * exp(-ee * ee) + 1.9 * uEdge.z * lobe * bump);
    if (cut) {
      m *= 1.0 - smoothstep(pad * 0.45, pad * 0.9, e);
    }
    D += skin(n, m);
    if (uTicks.x > 0.0) {
      float s = uTicks.x;
      float k = floor((p.x - uGeo.z) / s + 0.5);
      float tx = uGeo.z + k * s;
      float major = (mod(k, uTicks.w) < 0.5) ? 1.7 : 1.0;
      float dt = length(vec2(p.x - tx, max(p.y - uTicks.y * major, 0.0)));
      if (tx > uGeo.z * 0.5 && tx < size.x - uGeo.z * 0.5) D += skin(vec2(1.0, 0.0), uTicks.z * major * exp(-dt / 1.6));
    }
    if (uSlot.w > 0.0) {
      vec2 sa = vec2(uSlot.x, uSlot.z);
      vec2 sc = vec2(uSlot.y, uSlot.z);
      float ds = sdCapsule(p, sa, sc, uSlot.w);
      inside = max(inside, -ds);
      float es = max(ds, 0.0) / (uEdge.y * 0.8);
      D += skin(gradCapsule(p, sa, sc), uEdge.x * 0.32 * exp(-es * es));
    }
    vec2 gv = groove(p, uGroove.x) + groove(p, uGroove.y) + groove(p, uGroove.z) + groove(p, uGroove.w);
    // On coloured plastic a groove is the thin line it refracts, no colour.
    if (uFilm.x > 0.0) line = clamp(length(gv) / max(uGrooveP.x, 1e-3), 0.0, 1.0);
    else D += gv;
    if (uNotch.w > 0.0) {
      // A V notch cut into the edge; the field concentrates at its root.
      vec2 q = p - uNotch.xy;
      float s = uNotch.z;
      bool side = uNotch.x < 0.5 || uNotch.x > size.x - 0.5;
      float outward = side ? (uNotch.x < b.x ? -1.0 : 1.0) : (uNotch.y > b.y ? 1.0 : -1.0);
      if (side) q = q.yx;
      float dir = -outward * (cut ? -1.0 : 1.0);
      float tri = max(abs(q.x) * 1.2 + (q.y * dir) * 0.5 - s * 0.6, -(q.y * dir));
      inside = max(inside, -tri);
      // Its ring stands in the plastic ahead of the root, clear of the cut's
      // outline and of the words beyond.
      vec2 rr = q - vec2(0.0, dir * (s * 1.2 + kNotchGap + kNotchReach));
      vec2 dq = lame(rr, uNotch.w * 9.0 / (dot(rr, rr) + 9.0) * (1.0 - smoothstep(kNotchReach * 0.5, kNotchReach, length(rr))));
      D += side ? vec2(-dq.x, dq.y) : dq;
    }
    vec2 c0 = contact(p, uLoad0, uLoadN0, uLoadB.x, -d);
    vec2 c1 = contact(p, uLoad1, uLoadN1, uLoadB.y, -d);
    vec2 c2 = contact(p, uLoad2, uLoadN2, uLoadB.z, -d);
    vec2 c3 = contact(p, uLoad3, uLoadN3, uLoadB.w, -d);
    D += c0 + c1 + c2 + c3;
    Ds = c0 * resting(uLoad0) + c1 * resting(uLoad1)
       + c2 * resting(uLoad2) + c3 * resting(uLoad3);
    // A window's plate is drawn only inside the canvas margin: every field
    // dies out before it.
    if (cut) D *= 1.0 - smoothstep(pad * 0.55, pad * 0.95, e);
  }

  float plastic = 1.0 - smoothstep(-0.5, 0.5, inside * px);
  // The edge rounds over: retardation falls to zero at every boundary.
  float tau = max(max(1.25, 1.5 / px), 0.45 * uEdge.y);
  float xr = clamp(-inside / tau, 0.0, 1.0);
  float th = sqrt(max(1.0 - (1.0 - xr) * (1.0 - xr), 0.0));
  float sD = length(D);
  float G = clamp(uOpt.x * sD * plastic * th * LAMBDA, 0.0, GMAX - 1.0);
  // The table level that averages the orders one device pixel spans.
  float dth = xr < 1.0 ? (1.0 - xr) / max(th, 0.05) / tau : 0.0;
  float wG = uOpt.x * sD * plastic * LAMBDA * dth / px;
  float lod = clamp(log2(max(wG * 1024.0 / GMAX, 1.0)), 0.0, 7.0);
  // At rest the piece holds the stress it was cast with, and a load adds its
  // own to it: one field, whose bands bend toward the pointer, gather round a
  // press and flow back.
  float soft = length(Ds) * uOpt.x * plastic * th * LAMBDA;
  float hard = length(D - Ds) * uOpt.x * plastic * th * LAMBDA;
  bool resting_ = uFilm.x > 0.0;
  vec2 at = p + uFilmBox.zw;
  float flow = 0.0;
  if (resting_) {
    vec2 q = at + drawn(p, uLoad0) + drawn(p, uLoad1) + drawn(p, uLoad2) + drawn(p, uLoad3);
    flow = castFlow(q, at, uFilmBox.xy, uFilmR.x, uFilmR.y, uFilm.zw);
    G = clamp(flow + 2.0 * soft + hard, 0.0, GMAX - 1.0);
  }
  vec2 uv = vec2(G / GMAX, (lod + 0.5) / 16.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  vec3 df = pow(texture(uLut, uv).rgb, vec3(2.2));
  // The ink is read without the tint plate: focus shows round a print,
  // never recolours it.
  vec3 dfInk = df;
  // How far the tint plate covers this point, and the lit edge's share of it.
  float slid = 0.0;
  float lit = 0.0;
  if (uAna.x > 0.0 && (shape < 1.5 || shape > 2.5)) {
    // Keyboard focus: a full-wave tint plate slides over the part, or over
    // the focused item's box. Over the face a share of it shows, adding to
    // the stress's as a vector, so labels keep their contrast and a press
    // still shows through. In the edge's own fringe band the moulding stress
    // works against it: the rim reads the order just below, a deeper shade of
    // the same hue, no wider than the rim was. A window has no face of its
    // own: only its cut edge takes the tint, never the plate round it. A
    // ring (a dial's bezel) takes it over its band, both rims included.
    float mk = 1.0;
    if (uJig.z > 0.0) {
      mk = 1.0 - smoothstep(-0.5, 0.5, sdBox(pc - uJig.xy, uJig.zw, min(r, min(uJig.z, uJig.w))) * px);
    }
    float band = max(e, 0.0) / uEdge.y;
    float rim = exp(-band * band);
    // Round ink the clear margin takes the tint plate alone: the moulding
    // stress near the part's edges would add to it on one side of the ink
    // and take from it on the other, and the band would show on one side.
    bool inked = uAna.y < 0.0;
    vec2 Dt = (inked ? vec2(0.0) : D * (uOpt.x * plastic * th * LAMBDA)) + vec2(0.0, uAna.w * plastic);
    float Gt = clamp(mix(length(Dt), 0.0, rim), 0.0, GMAX - 1.0);
    vec3 dt = pow(texture(uLut, vec2(Gt / GMAX, uv.y)).rgb, vec3(2.2));
    // With an accent, the focus glow comes through the dye.
    if (uPrintR.w != 0.0) dt = min(dt * dyeOf(uPrintR.w) * 1.5, vec3(1.0));
    df = mix(df, dt, uAna.x * mk * mix(cut ? 0.0 : abs(uAna.y), 1.0, rim));
    slid = uAna.x * mk;
    lit = slid * (inked ? 0.85 : rim);
  }
  vec3 g = pow(uGround.rgb, vec3(2.2));
  float share = 1.0;
  vec3 col = uOpt.y < 0.5 ? 1.0 - (1.0 - g) * (1.0 - df) : g * (1.0 - df);
  vec3 glint = vec3(0.0);
  vec3 tint = vec3(1.0);
  float s = 0.0;
  if (resting_) {
    vec2 day = vec2(G / GMAX, 8.5 / 16.0);
    vec2 night = vec2(G / GMAX, 9.5 / 16.0);
#ifdef IMPELLER_TARGET_OPENGLES
    day.y = 1.0 - day.y;
    night.y = 1.0 - night.y;
#endif
    tint = pow(texture(uLut, day).rgb, vec3(2.2)) / 0.92;
    glint = pow(texture(uLut, night).rgb, vec3(2.2));
    // One sun for the page: full colour in its light, part of it in the
    // shade. A resting mouse warms the colour a little where it is.
    float sun = mix(uOpt.y < 0.5 ? 0.62 : 0.5, 1.0, sunlight(at + vec2(uFilm.y, uFilmR.z), uFilm.zw));
    s = uFilm.x * sun;
    s = mix(s, max(uGrooveP.w, s), 0.45 * (1.0 - exp(-soft / 60.0)));
    vec3 rest = uOpt.y < 0.5 ? g + glint * s : g * mix(vec3(1.0), tint, s);
    if (slid > 0.0 && uAna.y >= 0.0) {
      // Under the focus tint plate the bands calm into the plate's colour,
      // with a trace of their own flow, and no stronger than words can stand
      // on; a load still bends it.
      float Gf = clamp(mix(flow, uAna.w, 0.8 * slid) + 2.0 * soft + hard, 0.0, GMAX - 1.0);
      float row = (uOpt.y < 0.5 ? 9.5 : 8.5) / 16.0;
#ifdef IMPELLER_TARGET_OPENGLES
      row = 1.0 - row;
#endif
      vec3 plate = pow(texture(uLut, vec2(Gf / GMAX, row)).rgb, vec3(2.2));
      if (uOpt.y > 0.5) plate /= 0.92;
      float sf = mix(s, 0.8 * uGrooveP.w, slid);
      rest = uOpt.y < 0.5 ? g + plate * sf : g * mix(vec3(1.0), plate, sf);
    }
    // A press brings out the plastic's full colour, but not the grey of the
    // first order: round a press on clear plastic it would stand as a glow.
    share = (1.0 - exp(-hard / 120.0)) * smoothstep(190.0, 420.0, G);
    col = mix(rest, col, max(share, lit));
  }
  if (uPrintR.w > 0.0) {
    // Moulded of dyed resin: all light through it passes the dye, so its
    // fringes come in the dye's own colours, never a light it stops. By
    // night a faint body of it; by day the lamp's light through it, the
    // body in the dye's colour.
    vec3 T = dyeOf(uPrintR.w);
    col = uOpt.y < 0.5
        ? 1.0 - (1.0 - g) * (1.0 - df * T) + T * 0.05
        : g * T * (1.0 - df);
  }
  // The moulded edge refracts a thin line in both fields, inside the outline.
  float sil = plastic * (1.0 - smoothstep(0.0, tau + 0.3, max(cut ? d : -d, 0.0))) * uGround.a;
  sil = max(sil, line * plastic * (uOpt.y < 0.5 ? 0.55 : 1.4));
  col = uOpt.y < 0.5 ? col + vec3(sil * 0.16) : col * (1.0 - sil * 0.22);
  if (uPrint.z > 0.0) {
    // A face printed in ink on the plastic, its fringes over the ink.
    float dp = sdBox(p - uPrint.xy, uPrint.zw, uPrintC.a);
    float onPrint = (1.0 - smoothstep(-0.5, 0.5, dp * px)) * plastic;
    float sh = length(Ds);
    float plain = sh / max(sh + length(D - Ds), 1e-6);
    vec3 ink = pow(uPrintC.rgb, vec3(2.2));
    vec3 face = printFace(ink, dfInk, uPrintR.z, plain);
    if (resting_) face = mix(restingInk(ink, glint, tint, G, s), face, share);
    col = mix(col, face, onPrint);
  }
  float cover = plastic * (cut ? 1.0 - smoothstep(pad * 0.55, pad * 0.95, e) : 1.0) * uOpt.w;
  vec3 c = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
  // A grain of one level of the screen, so dark bands don't step.
  if (resting_) c += (fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
  float a = 1.0;
  if (cut) {
    // A window's ring lies on its own plate, so it is drawn only where it
    // differs from the plate: clear where the plastic holds no stress, and
    // the field's words beside it show.
    vec3 gs = clamp(uGround.rgb, 0.0, 1.0);
    vec3 lift = uOpt.y < 0.5 ? (c - gs) / max(1.0 - gs, 1e-3) : (gs - c) / max(gs, 1e-3);
    a = clamp(max(max(lift.r, lift.g), lift.b), 0.0, 1.0);
    c = max(c - (1.0 - a) * gs, vec3(0.0));
    if (resting_) {
      // The plate's own bands run up to the cut: only a load, a notch and the
      // cut edge's line are drawn over them.
      a = clamp(max(share, sil * 0.5), 0.0, 1.0);
      c = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2)) * a;
    }
  }
  fragColor = vec4(c * cover, a * cover);
}
