// Glass over a page: one pane, or with GROUP defined several that flow into each other. Lengths are in device pixels; colours are sRGB, 0..1.
// Where every number comes from: lib/src/laws.dart and doc/provenance.md.
//
// They come as one array: on Metal every uniform of its own takes one of 31 buffers.
//
// With STILL defined it leaves out what only touched or tinted glass needs.
#ifdef STILL
#define HELD(v) (v)
#else
#define HELD(v) ((v) / uHeld.xy) // from the pane as it is drawn to the pane at rest
#endif
#ifdef GROUP
#define PIECES 8
uniform vec4 uAll[76];
#define uSpacing uAll[23].y    // pieces nearer than this reach for each other
#define uCount uAll[23].z
#define uMelt uAll[23].w       // if more than 0, over how much depth they run into each other, whichever way they face
#define uDarkLine uAll[24]     // uLine, uGlow, uFall and uHue again, for dyed glass
#define uDarkGlow uAll[25]
#define uDarkFall uAll[26]
#define uDarkHue uAll[27]
// middle, half size; corner radius, how much of the spacing it reaches over, how fast the light around a finger falls off, 0; easing, stretch;
// tint; where the finger is from the middle, brightness all over, how white the light around the finger is
#define uPiece(k, i) uAll[28 + 6 * k + i]
#else
#ifdef TAIL
uniform vec4 uAll[25];
#define uTail uAll[24]         // the tip's place from the middle, and which way it points
#else
uniform vec4 uAll[24];
#endif
#define uFoot uAll[23].yzw     // uCorner.x and uEase for the two lower corners, or for the two beside the tail
#ifdef TAIL
#define FOOT(c) (dot(c, uTail.zw) > 0.0)
#else
#define FOOT(c) ((c).y > 0.0)
#endif
#endif
#define uSize uAll[0].xy       // the glass
#define uCorner uAll[0].zw     // corner radius; how far in the corner's pull reaches
#define uEase uAll[1].xy       // how much the corner eases into the horizontal and the vertical edges, 0..1
#define uAt uAll[1].zw         // glass to page: origin
#define uTurn uAll[2]          // glass to page: x axis, y axis
#define uPageSize uAll[3].xy
#define uUnit uAll[3].zw       // px per point; 1 for clear glass, 0 for regular
#define uNear uAll[4]          // the part of the page in uSoft: origin, size
#define uFocus uAll[5]         // the part of the page in uMist
#define uSharp uAll[6]         // the part of the page in uPage
#define uLens uAll[7].xyz      // depth, width, lean to the middle
#define uOut uAll[7].w         // how far outside the glass the rim's light comes from; 0 takes the bent page itself
#define uMix uAll[8]           // take up of brighter detail, of darker detail, of the surroundings' colour; that goes with this power of the glass's brightness where it is below 0, of its darkness where it is above
#define uScatter uAll[9]       // regular: detail blur; take up of brighter surroundings, of darker ones, and the power those go with. clear: sharp share at the rim, its fall, its dip
#define uToneL uAll[10]        // brightness: up to the third power
#define uToneC uAll[11]        // colour: quadratic in brightness; then brightness to the fourth power
#define uLine uAll[12]         // bright line at the rim: strength, plus with the brightness of its source and of the glass, width
#define uGlow uAll[13]         // the glow behind it: the same
#define uFall uAll[14]         // how line, glow and colour fall towards the sides; width of the coloured part
#define uHue uAll[15]          // colour taken from the source and from the glass: near the edge, in the glow
#define uHair uAll[16].x       // how much of the dark hairline is left at top and bottom
#define uShade uAll[17]        // offset, from, to, amount
#define uShadow uAll[18].xyz   // amount, blur, drop
#define uHead uAll[18].w       // the rim light's headroom
#define uHeld uAll[19].xyz     // stretch across and down of touched glass, which is larger than uSize by it; half the short side at rest
#define uLift uAll[19].w       // brightness all over touched glass, with a little more colour
#define uBeam uAll[20]         // light around a finger: where, how fast it falls off, how white
#define uTintA uAll[21]        // the tint where the glass would be black; share of the glass's own colour that stays
#define uTintB uAll[22]        // what is added to it where the glass would be white; opacity, 0 for none
#define uThrough uAll[23].x    // how much of the page shows as it is, on the way from one shape to another
uniform sampler2D uPage;
uniform sampler2D uMist; // blurred by 1.47 pt, or by the detail blur where that is more
uniform sampler2D uSoft; // by 16 pt
uniform sampler2D uWide; // by about a third of the glass's short side
uniform sampler2D uAround; // by 0.4 of uOut
out vec4 frag;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

vec2 uvOf(vec2 p) { return clamp((uAt + uTurn.xy * p.x + uTurn.zw * p.y) / uPageSize, 0.0, 1.0); }
vec2 uvIn(vec4 part, vec2 p) { return clamp((uAt + uTurn.xy * p.x + uTurn.zw * p.y - part.xy) / part.zw, 0.0, 1.0); }

#include "outline.glsl"

#ifdef GROUP
// Adds one piece to what the pieces before it make together: depth [t], direction out of them [m], direction of the pull [b].
// Two surfaces reach for each other over a distance that grows with the angle between them: not at all where they face the same way,
// over the whole spacing where they face each other.
void join(vec4 box, vec4 corner, vec4 form, vec2 p, inout float t, inout vec2 m, inout vec2 b, inout float far, out float own) {
  vec2 c = (p - box.xy) / form.zw, e = box.zw - abs(c);
  float most = min(box.z, box.w);
  vec2 m2 = outwards(c, e, min(1.9 * corner.x, most)) / form.zw, b2 = outwards(c, e, min(1.53 * corner.x, most)) / form.zw;
  float k = length(m2);
  own = depth(e, corner.x, form.xy) / k;
  m2 /= k;
  b2 /= length(b2);
  float reach = max(uMelt > 0.0 ? uMelt : uSpacing * min(far, corner.y) * 0.5 * (1.0 - dot(m, m2)), 1e-4), h = max(1.0 - abs(t - own) / reach, 0.0), w = t > own ? 0.5 * h : 1.0 - 0.5 * h;
  if (own > t) far = corner.y;
  t = max(t, own) + 0.25 * h * h * reach;
  m = mix(m, m2, w);
  b = mix(b, b2, w);
}

// Touched glass. A touched piece lights up within its own outline, not on what has flowed out of it.
vec3 shone(vec3 c, vec2 away, float fall, vec2 light) {
  c = clamp(c + light.x * (1.0 + 3.9 * (c - dot(c, LUMA))), 0.0, 1.0);
  return c + (1.0 - c) * light.y * exp(-dot(away, away) * fall);
}
vec3 touched(vec3 c, vec2 p, vec4 box, vec4 corner, vec4 form, vec4 beam) {
  vec2 q = (p - box.xy) / form.zw, e = box.zw - abs(q);
  float own = depth(e, corner.x, form.xy) / length(outwards(q, e, corner.x) / form.zw);
  return mix(c, shone(c, q - beam.xy, corner.z, beam.zw), clamp(own + 0.5, 0.0, 1.0));
}

// A piece's tint over those before it. It covers the glass a little way past its own outline.
void dye(float own, vec4 a2, vec4 b2, inout vec4 a, inout vec4 b) {
  float part = b2.w * (1.0 - smoothstep(1.6, 9.1, -own / uUnit.x));
  if (part <= 0.0) return;
  float all = part + b.w * (1.0 - part), w = part / all;
  a = mix(a, a2, w);
  b = vec4(mix(b.rgb, b2.rgb, w), all);
}

// Depth under the outline of all pieces together, the direction inwards and that of the pull, which is shorter between two pieces.
// Between two pieces it rises more slowly than the distance does: [slope] is how fast.
float outline(vec2 p, out vec2 n, out vec2 pull, out float slope, out vec4 tintA, out vec4 tintB) {
  float t = -1e5, far = 1.0, own;
  vec2 m = vec2(0.0), b = vec2(0.0);
  tintA = vec4(0.0);
  tintB = vec4(0.0);
#define PIECE(k) if (uCount > float(k)) { join(uPiece(k, 0), uPiece(k, 1), uPiece(k, 2), p, t, m, b, far, own); dye(own, uPiece(k, 3), uPiece(k, 4), tintA, tintB); }
  PIECE(0) PIECE(1) PIECE(2) PIECE(3) PIECE(4) PIECE(5) PIECE(6) PIECE(7)
  pull = -b;
  n = -b / max(length(b), 0.05);
  slope = max(length(m), 0.1);
  return t;
}
#else
#ifdef TAIL
// Joins the body, of depth [t] with [m] pointing out of it, with its tail: a wedge of 86 degrees with a round tip, filleted where it leaves
// the body. It ends a little way inside.
float tail(vec2 c, float t, inout vec2 m) {
  float pt = uUnit.x, tip = 3.46 * pt, fillet = 2.4 * pt;
  vec2 u = uTail.zw, v = vec2(-u.y, u.x), to = uTail.xy - c, side = to + u * 0.467 * tip;
  vec2 a = u * 0.6816 - v * 0.7317, b = u * 0.6816 + v * 0.7317, d = vec2(dot(side, a), dot(side, b)); // out of its two sides, depth under them
  bool round = max(d.x, d.y) < tip;
  float own = min(round ? tip - length(to - u * tip) : min(d.x, d.y), 20.0 * pt - dot(to, u)), h = max(1.0 - abs(t - own) / fillet, 0.0);
  vec2 out2 = round ? normalize(u * tip - to) : d.x < d.y ? a : b;
  m = normalize(mix(m, out2, t > own ? 0.5 * h : 1.0 - 0.5 * h) + 1e-6);
  return max(t, own) + 0.25 * h * h * fillet;
}
#endif

// Depth under the outline, the direction inwards and that of the pull.
float outline(vec2 p, out vec2 n, out vec2 pull, out float slope, out vec4 tintA, out vec4 tintB) {
  vec2 c = HELD(p) - uSize * 0.5, e = uSize * 0.5 - abs(c);
  bool low = FOOT(c);
  float r = low ? uFoot.x : uCorner.x;
  vec2 m0 = outwards(c, e, low ? min(1.53 * r, min(uSize.x, uSize.y) * 0.5) : uCorner.y);
  float t = depth(e, r, low ? uFoot.yz : uEase);
#ifdef TAIL
  t = tail(c, t, m0);
#endif
  n = -HELD(m0);
#ifdef STILL
  const float m = 1.0;
#else
  float m = length(n);
  n /= m;
#endif
  pull = uLens.z > 0.0 ? normalize(mix(n, -2.0 * c / uSize, uLens.z) + 1e-6) : n;
  tintA = uTintA;
  tintB = uTintB;
  slope = 1.0;
  return t / m;
}
#endif

vec3 fine(vec2 p, float d) {
  return 0.25 * (texture(uPage, uvIn(uSharp, p + vec2(d, d))).rgb + texture(uPage, uvIn(uSharp, p + vec2(-d, d))).rgb +
      texture(uPage, uvIn(uSharp, p + vec2(d, -d))).rgb + texture(uPage, uvIn(uSharp, p - vec2(d, d))).rgb);
}

// A colour as tinted glass shows it.
vec3 dyed(vec3 c, vec4 a, vec4 b) {
#ifdef STILL
  return c;
#else
  float y = dot(c, LUMA);
  return mix(c, clamp(a.rgb + b.rgb * y + a.w * (c - y), 0.0, 1.0), b.w);
#endif
}

// The shadow lies under regular glass only.
float shade(vec2 p) {
  if (uShadow.x == 0.0) return 0.0;
#ifdef GROUP
  vec2 n, pull;
  vec4 a, b;
  float slope, z = -outline(p - vec2(0.0, uShadow.z), n, pull, slope, a, b) / uShadow.y;
#else
  vec2 c = HELD(p - vec2(0.0, uShadow.z)) - uSize * 0.5;
  float r = FOOT(c) ? uFoot.x : uCorner.x;
  vec2 q = abs(c) - uSize * 0.5 + r;
  float z = (length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r) / uShadow.y;
#endif
  return uShadow.x / (1.0 + exp(z * 1.6 + 0.1 * z * z * z));
}

// What a colour of the page becomes under the glass.
vec3 toned(vec3 x) {
  float y = dot(x, LUMA);
  return uToneL.x + y * (uToneL.y + y * (uToneL.z + y * (uToneL.w + y * uToneC.w))) + (uToneC.x + y * (uToneC.y + y * uToneC.z)) * (x - y);
}

vec4 pane(vec2 p) {
  float pt = uUnit.x, clear = uUnit.y;
  vec2 own = HELD(p);
#ifndef GROUP
  vec2 off = abs(own - uSize * 0.5) - uSize * 0.5;
#ifdef TAIL
  off -= 14.0 * pt;
#endif
  if (max(off.x, off.y) > 2.0 * pt) {
    return vec4(0.0, 0.0, 0.0, shade(p));
  }
#endif
  vec2 n, pull;
  vec4 tintA, tintB;
  float slope, t = outline(p, n, pull, slope, tintA, tintB), deep = max(t, 0.0);
  // The dark hairline just outside goes by the depth, so it is wider between two pieces.
  float hair = clamp((t + 0.504 * pt) / (1.14 * slope) + 0.5, 0.0, 1.0);
  t /= slope;
  if (hair <= 0.0 && t < -0.5) {
    return vec4(0.0, 0.0, 0.0, shade(p));
  }

  float ti = max(t, 0.0);
  // The bevel is a quarter circle: light is turned most at the very edge and not at all past the bevel's width.
  float s = clamp(1.0 - deep / uLens.y, 0.0, 1.0);
  vec2 at = p + pull * uLens.x * (1.0 - sqrt(1.0 - s * s));

  vec3 x;
  if (clear > 0.5) {
    float share = (uScatter.x - uScatter.y * clamp(ti / uHeld.z, 0.0, 1.0)) * (1.0 - uScatter.z * s);
    x = mix(texture(uMist, uvIn(uFocus, at)).rgb, fine(at, 0.213 * pt), share);
  } else {
    vec3 soft = texture(uSoft, uvIn(uNear, p)).rgb;
    vec3 far = texture(uWide, uvOf(p)).rgb - soft;
    float l = dot(far, LUMA), open = clamp(dot(soft, LUMA), 0.001, 0.999);
    if (uMix.w > 0.0) open = 1.0 - open;
    float blur = uScatter.x / pt; // points
    float spread = clamp((blur * blur - 0.0803) / 2.0898, 0.0, 1.0);
    vec3 detail = texture(uMist, uvIn(uFocus, at)).rgb;
    if (spread < 1.0) detail = mix(fine(at, 0.246 * pt), detail, spread);
    vec3 d = detail - soft;
    x = soft + uMix.x * max(d, 0.0) + uMix.y * min(d, 0.0) + uMix.z * pow(open, abs(uMix.w)) * (far - l) + (l > 0.0 ? uScatter.y : uScatter.z) * pow(open, uScatter.w) * l;
  }

  // Regular glass goes over into the page outside it within its last point.
  vec3 around = x;
  if (uOut > 0.0 && ti < 20.0 * pt) {
    around = texture(uAround, uvOf(p - n * uOut)).rgb;
    x = mix(x, around, 0.572 * exp(-2.74 * ti * ti / (pt * pt)));
  }

  vec3 c = toned(x);
  float w = clamp((deep - uShade.x * n.y - uShade.y) / (uShade.z - uShade.y), 0.0, 1.0);
  c = clamp(c * (1.0 - uShade.w * (1.0 - w * w * (3.0 - 2.0 * w))), 0.0, 1.0);

  c = dyed(c, tintA, tintB);
  float yc = dot(c, LUMA);
  vec3 glass = c;
  vec4 l1 = uLine, g1 = uGlow, f1 = uFall, h1 = uHue;
#ifdef GROUP
  if (clear < 0.5 && tintB.w > 0.0) { // dyed glass lights up like dark glass
    l1 = mix(l1, uDarkLine, tintB.w);
    g1 = mix(g1, uDarkGlow, tintB.w);
    f1 = mix(f1, uDarkFall, tintB.w);
    h1 = mix(h1, uDarkHue, tintB.w);
  }
#endif
  if (ti < 8.0 * g1.w) { // further in, the rim's light is gone
    float up = max(1.0 - abs(n.x), 1e-4);
    float line = max(1.0 - ti / l1.w, 0.0) * pow(up, f1.x), near = max(1.0 - ti / f1.w, 0.0) * pow(up, f1.z);
    float glow = exp(-ti / g1.w) * pow(max((up - 0.2) / 0.8, 1e-4), f1.y);
    vec3 from = dyed(around, tintA, tintB);
    float yf = dot(from, LUMA);
    vec3 light = line * (l1.x + l1.y * yf + l1.z * yc) + glow * (g1.x + g1.y * yf + g1.z * yc) +
        (near * h1.x + glow * h1.z) * (from - yf) + (near * h1.y + glow * h1.w) * (c - yc);
    light = min(light, uHead * (line * l1.x + glow * g1.x) * (1.0 - c));
    glass = clamp(c + max(light, 0.0), 0.0, 1.0);
  }

#ifndef STILL
#ifdef GROUP
#define TOUCHED(k) if (uCount > float(k) && (uPiece(k, 5).z != 0.0 || uPiece(k, 5).w > 0.0)) glass = touched(glass, p, uPiece(k, 0), uPiece(k, 1), uPiece(k, 2), uPiece(k, 5));
  TOUCHED(0) TOUCHED(1) TOUCHED(2) TOUCHED(3) TOUCHED(4) TOUCHED(5) TOUCHED(6) TOUCHED(7)
#else
  if (uLift != 0.0 || uBeam.w > 0.0) {
    vec2 away = own - uBeam.xy;
    glass = clamp(glass + uLift * (1.0 + 3.9 * (glass - dot(glass, LUMA))), 0.0, 1.0);
    glass += (1.0 - glass) * uBeam.w * exp(-dot(away, away) * uBeam.z);
  }
#endif
  if (uThrough > 0.0) {
    glass = mix(glass, texture(uPage, uvIn(uSharp, p)).rgb, uThrough);
  }
#endif

  float cover = clamp(t + 0.5, 0.0, 1.0);
  if (cover >= 1.0) {
    return vec4(glass, 1.0);
  }
  // Just outside, a dark hairline: a deeper tone of the page, a little blurred, or of glass over it where that is darker, colour by colour.
  vec3 page = texture(uPage, uvIn(uSharp, p)).rgb, o = page * (1.0 - shade(p));
  // Between two pieces it is fainter as well, the more slowly the distance rises there.
  hair *= mix(uHair, 1.0, min(n.x * n.x * slope * slope, 1.0));
  vec3 near = hair > 0.0 ? fine(p, 0.17 * pt) : page, low = min(near * (1.0 - shade(p)), clamp(toned(near), 0.0, 1.0));
  o = mix(o, low * (0.091 + 0.616 * low), hair);
#ifndef STILL
  if (uMix.w <= 0.0) { // the tint of light and clear glass covers the hairline
    o = mix(o, dyed(o, tintA, tintB), clamp((t + 0.5424 * pt) * min(2.28 / pt, 1.0) + 0.5, 0.0, 1.0));
  }
#endif
  return vec4(mix(o, glass, cover), 1.0);
}
