// Glass over a page: one pane, or with GROUP defined several that flow into each other. Lengths are in device pixels; colours are sRGB, 0..1.
// Where every number comes from: lib/src/laws.dart and doc/provenance.md.
//
// They come as one array: on Metal every uniform of its own takes one of 31 buffers.
//
// A function returns at its end alone, and no loop ends before its count: where one doesn't, Windows takes seconds over the shader or ends the
// app. test/shader_size_test.dart says why.
//
// With STILL defined it leaves out what only touched or tinted glass needs.
#ifdef STILL
#define HELD(v) (v)
#else
#define HELD(v) ((v) / uHeld.xy) // from the pane as it is drawn to the pane at rest
#endif
#ifdef GROUP
#define PIECES 8
uniform vec4 uAll[92];
#define MATERIAL 83
#define uSpacing uAll[30].y    // pieces nearer than this reach for each other
#define uCount uAll[30].z
#define uMelt uAll[30].w       // if more than 0, over how much depth they run into each other, whichever way they face
#define uDarkLine uAll[31]     // uLine, uGlow, uFall and uHue again, for dyed glass
#define uDarkGlow uAll[32]
#define uDarkFall uAll[33]
#define uDarkHue uAll[34]
// middle, half size; corner radius, how much of the spacing it reaches over, how fast the light around a finger falls off, how much further
// its tint reaches along a thread; easing, stretch;
// tint; where the finger is from the middle, brightness all over, how white the light around the finger is
#define uPiece(k, i) uAll[35 + 6 * k + i]
vec4 deepest; // the middle and half size of the piece a point is deepest in
float pressed; // how far the touched piece a point lies in, or has flowed out of, is pressed, from 0 to 1
float shadow; // how dark the shadow of all pieces is there, where they don't cover it
#else
#ifdef TAIL
uniform vec4 uAll[42];
#define uTail uAll[31]         // the tip's place from the middle, and which way it points
#define uGather uAll[32].xy    // how much of the way to white the light at the tip goes; how fast it falls off
#define MATERIAL 33
#elif defined(MARKED)
uniform vec4 uAll[36];
#define uMark uAll[31]         // the mark on it: its middle, half its size
#define uRound uAll[32].xyz    // its corners: their radius, how much they ease into the horizontal and the vertical edges, 0..1
#define uDark uAll[32].w       // 1 in a dark interface
#define uFill uAll[33]         // how it changes the tone of the glass, as in lens.frag
#define uRowAt uAll[34].xy     // from the glass to the picture of the words on it
#define uRowSize uAll[34].zw
#define uRowTurn uAll[35].x    // pixels of that picture per px
#define uHold uAll[35].y       // as in lens.frag
#define uFrost uAll[35].z      // how far apart the five by five places are that the page under the mark is taken from
#elif defined(STILL)
uniform vec4 uAll[31];
#else
uniform vec4 uAll[40];
#define MATERIAL 31
#endif
#define uUpper uAll[0].zw      // the radii of its upper corners, left and right
#define uLower uAll[1].xy      // and of the lower ones
#define uAcross uAll[29].zw    // where the upper and the lower side pass from the left corner to the right one, from the middle
#define uDown uAll[30].yz      // where the left and the right side pass from the upper corner to the lower one
#endif
#define uSize uAll[0].xy       // the glass
#define uAt uAll[1].zw         // glass to page: origin
#define uTurn uAll[2]          // glass to page: x axis, y axis
// Where one of the five looks at the page shows [p] of the glass. Each is a part of a picture that holds others too: given are the way there
// from the page, as an origin and a scale, and the first and the last point that belong to it.
#define LOOK(i, p) clamp(uAll[3 + 2 * i].xy + (uAt + uTurn.xy * (p).x + uTurn.zw * (p).y) * uAll[3 + 2 * i].zw, uAll[4 + 2 * i].xy, uAll[4 + 2 * i].zw)
#define uLens uAll[13].xyz      // depth, width, lean to the middle
#define uOut uAll[13].w         // how far outside the glass the rim's light comes from; 0 takes the bent page itself
#define uMix uAll[14]           // take up of brighter detail, of darker detail, of the surroundings' colour; that goes with this power of the glass's brightness where it is below 0, of its darkness where it is above
#define uScatter uAll[15]       // regular: detail blur; take up of brighter surroundings, of darker ones, and the power those go with. clear: sharp share at the rim, its fall, its dip, how far it has gone over to its soft colours
#define uToneL uAll[16]        // brightness: up to the third power
#define uToneC uAll[17]        // colour: quadratic in brightness; then brightness to the fourth power
#define uLine uAll[18]         // bright line at the rim: strength, plus with the brightness of its source and of the glass, width
#define uGlow uAll[19]         // the glow behind it: the same
#define uFall uAll[20]         // how line, glow and colour fall towards the sides; width of the coloured part
#define uHue uAll[21]          // colour taken from the source and from the glass: near the edge, in the glow
#define uHair uAll[22].x       // how much of the dark hairline is left at top and bottom
#define uLightest uAll[22].y       // the most light the glass gives back, so that white words can be read on it; 0 for no limit
#define uShade uAll[23]        // offset, from, to, amount
#define uShadow uAll[24].xyz   // amount, blur, drop
#define uUnit uAll[22].zw      // px per point; 1 for clear glass, 0 for regular
#define uHead uAll[24].w       // the rim light's headroom
#define uHeld uAll[25].xyz     // stretch across and down of touched glass, which is larger than uSize by it; half the short side at rest
#define uLift uAll[25].w       // brightness all over touched glass, with a little more colour
#define uBeam uAll[26]         // light around a finger: where, how fast it falls off, how white
#define uTintA uAll[27]        // the tint where the glass would be black; share of the glass's own colour that stays
#define uTintB uAll[28]        // what is added to it where the glass would be white; opacity, 0 for none
#define uRimTake uAll[29].xy    // uMix.xy at the very edge, where the bevel squeezes the page beside the glass into its rim
#define uThrough uAll[30].x    // how much of the page shows as it is, on the way from one shape to another
// What a style's optics add, all 0 for Apple's glass (see GlassOptics in lib/src/style.dart). Not in still.frag.
#ifdef MATERIAL
#define uInk uAll[MATERIAL].x         // the brightness of words on it: 0 dark, 1 light
#define uWhole uAll[MATERIAL].y       // 1: a touched piece lights up the glass it has flowed into as one body with it, without a seam
#define uBacks uAll[MATERIAL].z       // in how many boxes words and symbols lie on it, up to six, from uAll[MATERIAL + 2] on: middle, half size
#define uThin uAll[MATERIAL].w        // how thin a layer of its material it is as a large pane that words are read on: 1 a sheet's, .75 a menu's
#define uRimFilm uAll[MATERIAL + 1].x // how strongly a thin film's colours show in the light along the rim while it is touched
#define uSoftRim uAll[MATERIAL + 1].y // how soft its rim is: the dark hairline outside it fades with it
#define uFrost uAll[MATERIAL + 1].z   // how frosted it is, from 0 to 2 (see GlassOptics.frost)
#define uToned uAll[MATERIAL + 1].w   // 1: its style has a tone of its own, and it keeps a brightness behind words; 0: Apple's tone, which keeps none
#define uApples uAll[MATERIAL + 8]    // uMix.xy and uRimTake as Apple's glass has them
#endif
uniform sampler2D uPage;  // the first look
uniform sampler2D uLooks; // the others
#ifdef MARKED
uniform sampler2D uWords; // what is on the mark
#endif
out vec4 frag;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

// The page at [p] on the glass: as it is; blurred by 1.47 points, or by the detail blur where that is more, and under a mark as much as that
// blurs it; by 16 points; by about a third of the glass's short side; and by 0.4 of uOut.
vec3 pageAt(vec2 p) { return texture(uPage, LOOK(0, p)).rgb; }
vec3 detailAt(vec2 p) { return texture(uLooks, LOOK(1, p)).rgb; }
vec3 softAt(vec2 p) { return texture(uLooks, LOOK(2, p)).rgb; }
vec3 wideAt(vec2 p) { return texture(uLooks, LOOK(3, p)).rgb; }
vec3 aroundAt(vec2 p) { return texture(uLooks, LOOK(4, p)).rgb; }

#include "outline.glsl"

// How dark the shadow is [z] of its blurs outside the outline that casts it.
float shadowAt(float z) { return uShadow.x / (1.0 + exp(z * 1.6 + 0.1 * z * z * z)); }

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
  float share = clamp(own + 0.5, 0.0, 1.0);
#ifdef MATERIAL
  if (uWhole > 0.0) share = smoothstep(-max(uSpacing, 8.0 * uUnit.x), 0.5, own);
#endif
  return mix(c, shone(c, q - beam.xy, corner.z, beam.zw), share);
}

// A piece's tint over those before it. It covers the glass a little way past its own outline, and [thread] further along the thread a
// sticky style draws to glass pulled away from it.
void dye(float own, float thread, vec4 a2, vec4 b2, inout vec4 a, inout vec4 b) {
  float more = thread / uUnit.x, part = b2.w * (1.0 - smoothstep(1.6 + more, 9.1 + more, -own / uUnit.x));
  if (part > 0.0) {
    float all = part + b.w * (1.0 - part), w = part / all;
    a = mix(a, a2, w);
    b = vec4(mix(b.rgb, b2.rgb, w), all);
  }
}

// Depth under the outline of all pieces together, the direction inwards and that of the pull, which is shorter between two pieces.
// Between two pieces it rises more slowly than the distance does: [slope] is how fast.
//
// The pieces are joined at one place, in loops: first for the point itself, then for the one whose shadow falls on it. Compilers write out
// every call, and with four calls for eight pieces a phone took a second to compile this.
float outline(vec2 p, out vec2 n, out vec2 pull, out float slope, out vec4 tintA, out vec4 tintB) {
  float depthHere = -1e5, most = -1e5;
  n = vec2(0.0);
  pull = vec2(0.0);
  slope = 1.0;
  tintA = vec4(0.0);
  tintB = vec4(0.0);
  pressed = 0.0;
  shadow = 0.0;
  bool more = true; // whether the shadow is asked for
  for (int i = 0; i < 2; i++) {
    bool here = i == 0;
    vec2 at = here ? p : p - vec2(0.0, uShadow.z), m = vec2(0.0), b = vec2(0.0);
    float t = -1e5, far = 1.0, own = 0.0;
    for (int k = 0; k < PIECES; k++) {
      if (more && float(k) < uCount) {
        vec4 box = uPiece(k, 0), corner = uPiece(k, 1);
        join(box, corner, uPiece(k, 2), at, t, m, b, far, own);
        if (here) {
          dye(own, corner.w, uPiece(k, 3), uPiece(k, 4), tintA, tintB);
#ifdef MATERIAL
          // A touched piece's press reaches over the glass that has flowed out of it as far as its light does, so that a neck has no seam.
          vec4 beam = uPiece(k, 5);
          pressed = max(pressed, min(clamp(beam.z * 19.6, 0.0, 1.0), smoothstep(0.0, 0.06, beam.w)) * smoothstep(-max(uSpacing, 8.0 * uUnit.x), 0.5, own));
#endif
          if (own > most) {
            most = own;
            deepest = box;
          }
        }
      }
    }
    if (here) {
      depthHere = t;
      pull = -b;
      n = -b / max(length(b), 0.05);
      slope = max(length(m), 0.1);
      more = uShadow.x != 0.0 && t / slope < 0.5; // no shadow, or none to be seen under the glass
    } else if (more) {
      shadow = shadowAt(-t / uShadow.y);
    }
  }
  return depthHere;
}
#else
// The radius of the corner that has the outline nearest to [c], a place from the middle; which [way] it lies, and how much [room] it has along
// its two sides. Where the corners at the ends of a side differ, they share it by their radii (see [split] in laws.dart).
float cornerAt(vec2 c, out vec2 way, out vec2 room) {
  vec2 h = uSize * 0.5, e = h - abs(c);
  way = vec2(c.x < 0.0 ? -1.0 : 1.0, c.y < 0.0 ? -1.0 : 1.0);
  float across = c.y < 0.0 ? uAcross.x : uAcross.y, down = c.x < 0.0 ? uDown.x : uDown.y;
  if (e.x <= e.y) {
    way.y = c.y < down ? -1.0 : 1.0;
    across = way.y < 0.0 ? uAcross.x : uAcross.y;
  } else {
    way.x = c.x < across ? -1.0 : 1.0;
    down = way.x < 0.0 ? uDown.x : uDown.y;
  }
  room = h - way * vec2(across, down);
  vec2 r = way.y < 0.0 ? uUpper : uLower;
  return way.x < 0.0 ? r.x : r.y;
}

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
  vec2 c = HELD(p) - uSize * 0.5, way, room;
  float r = cornerAt(c, way, room);
  vec2 e = uSize * 0.5 - c * way, m0 = outwards(way, e, min(1.53 * r, min(room.x, room.y)));
  float t = depth(e, r, clamp((room - r) / max(0.6 * r, 1e-3), 0.0, 1.0)); // it eases into a side as far as there is room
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
  return 0.25 * (pageAt(p + vec2(d, d)) + pageAt(p + vec2(-d, d)) +
      pageAt(p + vec2(d, -d)) + pageAt(p - vec2(d, d)));
}

#ifdef MARKED
// How much of the mark there is at [p].
float markAt(vec2 p) { return clamp(depth(uMark.zw - abs(p - uMark.xy), uRound.x, uRound.yz) + 0.5, 0.0, 1.0); }

#endif

// A colour as tinted glass shows it.
vec3 dyed(vec3 c, vec4 a, vec4 b) {
#if defined(STILL) && !defined(DYE)
  return c;
#else
  float y = dot(c, LUMA);
  return mix(c, clamp(a.rgb + b.rgb * y + a.w * (c - y), 0.0, 1.0), b.w);
#endif
}

// The shadow lies under regular glass only.
float shade(vec2 p) {
#ifdef GROUP
  return shadow;
#else
  float dark = 0.0;
  if (uShadow.x != 0.0) {
    vec2 c = HELD(p - vec2(0.0, uShadow.z)) - uSize * 0.5, way, room;
    float r = cornerAt(c, way, room);
    vec2 q = c * way - uSize * 0.5 + r;
    dark = shadowAt((length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r) / uShadow.y);
  }
  return dark;
#endif
}

// What a colour of the page becomes under the glass.
vec3 toned(vec3 x) {
  float y = dot(x, LUMA);
  return uToneL.x + y * (uToneL.y + y * (uToneL.z + y * (uToneL.w + y * uToneC.w))) + (uToneC.x + y * (uToneC.y + y * uToneC.z)) * (x - y);
}

// The relative luminance of [c].
float luminance(vec3 c) { return dot(pow(clamp(c, 0.0, 1.0), vec3(2.2)), LUMA); }

#ifdef MATERIAL
// How calm a piece keeps itself for the words and symbols on it, from 0 to 1, at [at0] from its top left, of [size0], whose top left lies
// at [origin] where the boxes are given: across the whole piece, over the stretch of its length they take up, all of them as one, and 2
// points either side; then fading out along it over 20 points, or over the room left to its end if less, but at least 6 (our own rule).
// So it never shows as a shape of its own, and a sign and its word are calm as one. A panel, at least 80 points across both ways, is calm
// all over, up to its rim. [carries] is 1 where any lie on the piece, 0 where none do.
float calmFor(vec2 at0, vec2 size0, vec2 origin, float pt, out float carries) {
  bool wide = size0.x >= size0.y;
  float lo = 1e5, hi = -1e5;
#define SPAN(i) if (uBacks > float(i)) { vec4 r = uAll[MATERIAL + 2 + i]; vec2 m = r.xy - origin; if (abs(m.x - 0.5 * size0.x) < 0.5 * size0.x + r.z && abs(m.y - 0.5 * size0.y) < 0.5 * size0.y + r.w) { lo = min(lo, wide ? m.x - r.z : m.y - r.w); hi = max(hi, wide ? m.x + r.z : m.y + r.w); } }
#ifdef SPANLOOP
  for (int i = 0; i < 6; i++) { SPAN(i) }
#else
  SPAN(0) SPAN(1) SPAN(2) SPAN(3) SPAN(4) SPAN(5)
#endif
#undef SPAN
  carries = hi < lo ? 0.0 : 1.0;
  float a = wide ? at0.x : at0.y, before = lo - a, after = a - hi;
  float fade = clamp((before > after ? lo : (wide ? size0.x : size0.y) - hi) - 2.0 * pt, 6.0 * pt, 20.0 * pt);
  // A panel (a menu, a sheet, an alert) carries words all over: it is calm up to its rim.
  return carries * (min(size0.x, size0.y) >= 80.0 * pt ? 1.0 : 1.0 - smoothstep(2.0 * pt, 2.0 * pt + fade, max(max(before, after), 0.0)));
}
#endif

#ifdef MATERIAL
// How far the glass being drawn is a large pane (see uThin), from 0 to 1.
float paneNow = 0.0;

// The brightness words keep on glass, over [w] from 0 to 1: light glass no darker than a luminance of .21 and dark glass no lighter than
// .15, whatever the page, with a little to spare for what blurs into the letters' edges. A large pane keeps .62 in the light and .035
// in the dark, on which the second rank of its words and coloured ones read well too (our own rule).
vec3 legible(vec3 glass, float w) {
#ifdef NOLEGIBLE
  w = 0.0;
#endif
  if (w > 0.0) {
    vec3 lin = pow(glass, vec3(2.2)), kept;
    float y = dot(lin, LUMA);
    float most = mix(0.15, 0.035, paneNow), least = mix(0.21, 0.62, paneNow);
    kept = uInk > 0.5 ? lin * min(1.0, most / max(y, 1e-4)) : lin + (1.0 - lin) * max(least - y, 0.0) / max(1.0 - y, 1e-4);
    glass = mix(glass, pow(kept, vec3(1.0 / 2.2)), w);
  }
  return glass;
}

// The most luminance light words want behind them: .15, or .035 on a large pane (see legible).
float inkMost() {
  return mix(0.15, 0.035, paneNow);
}

#endif

#ifdef MATERIAL
// The page as glass that words are read on calms it under them: frosted away as behind Apple's glass, so that none of its words read there
// (our own rule). Glass that shows the page [sharp] shows it so as its rim bends it, from [p] to [at], but parts none of its colours: its
// strong bend stays, and none of the page's words or signs, squeezed into its rim, read there or show in colours.
vec3 calmPage(vec2 p, vec2 at, float sharp) {
  vec3 even = softAt(p);
  if (sharp > 0.0) even = mix(even, softAt(at), sharp);
  return even;
}
#endif

#ifdef MARKED
// Where the glass takes the page from at [p]: its light bends within the bevel.
vec2 bent(vec2 p) {
  vec2 n, pull;
  vec4 a, b;
  float slope, s = clamp(1.0 - max(outline(p, n, pull, slope, a, b), 0.0) / uLens.y, 0.0, 1.0);
  return p + pull * uLens.x * (1.0 - sqrt(1.0 - s * s));
}

// The glass under the mark, which shows it blurred: the mean of what lies around [p] on the glass, which takes the page from around [at].
vec3 frosted(vec2 p, vec2 at, vec3 soft) {
#ifdef NOBENT
  vec2 x = vec2(uFrost, 0.0), y = vec2(0.0, uFrost);
#elif defined(BENTLOOP)
  vec2 x = vec2(0.0), y = vec2(0.0);
  for (int i = 0; i < 2; i++) {
    vec2 to = bent(p + (i == 0 ? vec2(uFrost, 0.0) : vec2(0.0, uFrost))) - at;
    if (i == 0) x = to;
    else y = to;
  }
#else
  vec2 x = bent(p + vec2(uFrost, 0.0)) - at, y = bent(p + vec2(0.0, uFrost)) - at;
#endif
#ifdef NOLOOP
  return toned(soft + uMix.x * max(detailAt(at + x + y) - soft, 0.0));
#endif
  vec3 sum = vec3(0.0);
  float all = 0.0;
#ifdef FLATLOOP
  {
    for (int i = 0; i < 25; i++) {
      float row = floor((float(i) + 0.5) / 5.0);
      vec2 k = vec2(row - 2.0, float(i) - 5.0 * row - 2.0);
#else
  for (int i = -2; i <= 2; i++) {
    for (int j = -2; j <= 2; j++) {
      vec2 k = vec2(float(i), float(j));
#endif
      vec3 d = detailAt(at + x * k.x + y * k.y) - soft;
      float w = exp(-0.191 * dot(k, k)); // 1.5 steps square on average
      all += w;
      sum += w * toned(soft + uMix.x * max(d, 0.0) + uMix.y * min(d, 0.0));
    }
  }
  return sum / all;
}
#endif

// The glass at [p], [own] on the pane at rest: [deep] under its outline, which is [t] in distance, and what [outline] tells there.
vec4 within(vec2 p, vec2 own, float t, float deep, float hair, vec2 n, vec2 pull, float slope, vec4 tintA, vec4 tintB
#ifdef ONESHADE
, float dark
#endif
) {
  float pt = uUnit.x, clear = uUnit.y;
  float ti = max(t, 0.0);
  // The bevel is a quarter circle: light is turned most at the very edge and not at all past the bevel's width.
  float s = clamp(1.0 - deep / uLens.y, 0.0, 1.0);
  vec2 at = p + pull * uLens.x * (1.0 - sqrt(1.0 - s * s));
#ifdef MATERIAL
  // Where it lies on the piece it is part of, from its top left, and how large that is.
#ifdef GROUP
  vec2 at0 = p - deepest.xy + deepest.zw, size0 = 2.0 * deepest.zw;
#else
  vec2 at0 = own, size0 = uSize;
#endif
  // How calm it keeps itself for its words (see calmFor): behind them it is as light or dark as they need. Dyed glass has an ink of its
  // own, or a dye that hides the page.
#ifdef GROUP
  vec2 origin = deepest.xy - deepest.zw;
#else
  vec2 origin = vec2(0.0);
#endif
  // How sharp it shows the page, from 0 to 1: frosted less than half as much as Apple's glass, the page's words would read through it. Where
  // it calms the page, that glass calms it right up to its rim (see calmPage).
  float sharp = clamp(1.0 - 2.0 * uFrost, 0.0, 1.0), carries;
  float calm = calmFor(at0, size0, origin, pt, carries), inner = mix(smoothstep(3.0 * pt, 6.0 * pt, ti), 1.0, sharp);
  // Glass that shows the page sharp, frosted less than a quarter as much as Apple's glass, calms it so along the whole of a piece that words
  // or signs lie on, without the brightness kept behind them: the print and signs under its ends would show there bent, their colours parted
  // (our own rule).
  float along = carries * smoothstep(0.5, 1.0, sharp);
  bool lightWords = uInk > 0.5, dyedGlass = tintB.w > 0.6;
  // A large pane that words are read on (see uThin) is one once it is 96 points across both ways and not under 44 (shape), so that a menu
  // turns into one as it unfolds from its button. Its words, 12 points in at the least, keep their brightness from 8 points in, and keep
  // the pane's from 44 points across.
  float across = min(size0.x, size0.y), shape = uThin > 0.0 ? smoothstep(44.0 * pt, 96.0 * pt, across) : 0.0, large = uThin * shape;
  paneNow = uThin > 0.0 ? smoothstep(28.0 * pt, 44.0 * pt, across) : 0.0;
  float wordsIn = mix(inner, smoothstep(8.0 * pt, 12.0 * pt, ti), large);
  // How far it is pressed, 0 at rest: as far as its light all over has come, which comes and goes evenly (all of it at 13 levels), while a
  // finger's light is on it.
#ifdef GROUP
  float press = pressed;
#else
  float press = min(clamp(uLift * 19.6, 0.0, 1.0), smoothstep(0.0, 0.06, uBeam.w));
#endif
#endif

  vec3 x;
#ifdef ONEFINE
  vec3 detail = detailAt(at), keen = detail;
  float blur = uScatter.x / pt, spread = clamp((blur * blur - 0.0803) / 2.0898, 0.0, 1.0);
  if (clear > 0.5 || spread < 1.0) keen = fine(at, (clear > 0.5 ? 0.213 : 0.246) * pt);
  if (clear > 0.5) {
    float share = (uScatter.x - uScatter.y * clamp(ti / uHeld.z, 0.0, 1.0)) * (1.0 - uScatter.z * s);
    x = mix(detail, keen, share);
    if (uScatter.w > 0.0) x = mix(x, softAt(p), uScatter.w);
  } else {
    vec3 soft = softAt(p);
    vec3 far = wideAt(p) - soft;
    float l = dot(far, LUMA), open = clamp(dot(soft, LUMA), 0.001, 0.999);
    if (uMix.w > 0.0) open = 1.0 - open;
    if (spread < 1.0) detail = mix(keen, detail, spread);
#else
  if (clear > 0.5) {
    float share = (uScatter.x - uScatter.y * clamp(ti / uHeld.z, 0.0, 1.0)) * (1.0 - uScatter.z * s);
    x = mix(detailAt(at), fine(at, 0.213 * pt), share);
    if (uScatter.w > 0.0) x = mix(x, softAt(p), uScatter.w);
  } else {
    vec3 soft = softAt(p);
    vec3 far = wideAt(p) - soft;
    float l = dot(far, LUMA), open = clamp(dot(soft, LUMA), 0.001, 0.999);
    if (uMix.w > 0.0) open = 1.0 - open;
    float blur = uScatter.x / pt; // points
    float spread = clamp((blur * blur - 0.0803) / 2.0898, 0.0, 1.0);
    vec3 detail = detailAt(at);
    if (spread < 1.0) detail = mix(fine(at, 0.246 * pt), detail, spread);
#endif
    vec3 d = detail - soft;
    vec2 take = mix(uMix.xy, uRimTake, smoothstep(0.0, 0.6, s));
#ifdef MATERIAL
    // Under words, up to its rim, glass without a tone of its own takes up as much of the page as Apple's does (our own rule).
    if (uToned < 0.5) take = mix(take, mix(uApples.xy, uApples.zw, smoothstep(0.0, 0.6, s)), max(calm, along));
#endif
    x = soft + take.x * max(d, 0.0) + take.y * min(d, 0.0) + uMix.z * pow(open, abs(uMix.w)) * (far - l) + (l > 0.0 ? uScatter.y : uScatter.z) * pow(open, uScatter.w) * l;
  }

  // Regular glass goes over into the page outside it within its last point.
  vec3 around = x;
  if (uOut > 0.0 && ti < 20.0 * pt) {
    around = aroundAt(p - n * uOut);
    x = mix(x, around, 0.572 * exp(-2.74 * ti * ti / (pt * pt)));
  }

  vec3 c = toned(x);
#ifdef MARKED
  float mark = markAt(p);
  if (mark > 0.0) c = mix(c, frosted(p, at, softAt(p)), mark);
#endif
  if (uLightest > 0.0 && clear > 0.5) {
    // Clear glass goes by how bright the page is around, so that snow stays lighter than the sky: it gives up its own haze first, as much as
    // it must, and then darkens the page in the page's own colours.
    vec3 page = softAt(p), hazy = toned(page);
    float knee = 0.67 * uLightest, room = uLightest - knee, y = luminance(hazy);
    if (y > knee) {
      float to = uLightest - room * exp((knee - y) / room), most = min((y - to) / max(y - luminance(page), 1e-4), 1.0);
      c = max(c - most * (toned(x) - x), 0.0) * pow(min(to / max(luminance(mix(hazy, page, most)), 1e-4), 1.0), 0.4545);
    }
  }
  float w = clamp((deep - uShade.x * n.y - uShade.y) / (uShade.z - uShade.y), 0.0, 1.0), shaded = 1.0 - uShade.w * (1.0 - w * w * (3.0 - 2.0 * w));
  c = clamp(c * shaded, 0.0, 1.0);

#ifdef MATERIAL
  // The glass as Apple's shows it, before its material. A large pane frosts the page away right up to its rim, as Apple's glass does under
  // words, so that no scrap of the page's words shows through its rim (our own rule). Its material lies over that.
  if (shape > 0.0) c = mix(c, clamp(toned(calmPage(p, at, sharp)) * shaded, 0.0, 1.0), shape);
#endif
  if (uLightest > 0.0) { // its colour stays, and up to two thirds of the limit it is as it was
    // Clear glass has been darkened evenly by now: only its brightest points are held back, a little above the limit.
    float knee = (clear > 0.5 ? 0.95 : 0.67) * uLightest, most = (clear > 0.5 ? 1.18 : 1.0) * uLightest;
    float y = max(luminance(c), 1e-4);
    if (y > knee) c *= pow((most - (most - knee) * exp((knee - y) / (most - knee))) / y, 0.4545);
  }
#ifdef MATERIAL
  c = dyed(c, tintA, tintB);
  // Under light words dyed glass takes its dye as deep as they need over a white page, all over and evenly (our own rule). A pane is not
  // dyed so.
  float backs = uToned > 0.5 ? uBacks : 0.0;
  if (backs > 0.0 && lightWords && dyedGlass && uThin <= 0.0) {
    float top = dot(pow(clamp(dyed(toned(vec3(1.0)), tintA, tintB), 0.0, 1.0), vec3(2.2)), LUMA);
    c *= pow(min(1.0, inkMost() / max(top, 1e-4)), 1.0 / 2.2);
  }
#else
  c = dyed(c, tintA, tintB);
#endif
#ifdef MATERIAL
  // A large pane keeps the brightness its words read on all over, right up to its rim, so that nothing inside it shows as a plate of its
  // own; its rim's light lies over that (our own rule).
  float body = backs > 0.0 && !dyedGlass ? shape : 0.0;
  if (body > 0.0) c = mix(c, legible(c, 1.0), body);
#endif
  float yc = dot(c, LUMA);
  vec3 glass = c;
#ifdef MATERIAL
  // How far it keeps behind its words a brightness they read well on whatever the page, from 0 to 1, kept for what touches the glass
  // later: in its own colour, lighter under dark words and darker under light ones. Dyed glass keeps it all over, all but its rim, 3 to 6
  // points in, so that nothing on it shows as a shape of its own; other glass over its calm stretch, further on.
  float wordsNear = 0.0;
  if (dyedGlass && backs > 0.0) {
    wordsNear = wordsIn;
    glass = legible(glass, wordsNear);
  }
  if (backs > 0.0 && !dyedGlass) {
    // Other glass frosts over its calm stretch and turns towards the opposite of its words' ink as far as they need to read well, but
    // not in its rim (our own rule).
    wordsNear = calm * wordsIn;
    float frosted = max(wordsNear, along);
    if (frosted > 0.0) {
      // Under them the page is frosted away as behind Apple's glass, so that none of its own words read there: a panel's all of it, smaller
      // glass keeps a trace of its own frost, and glass that shows the page sharp none of it (our own rule). The brightness they read on is
      // kept near them.
      float frost = mix(min(size0.x, size0.y) >= 80.0 * pt ? 1.0 : 0.85, 1.0, sharp);
      vec3 page = mix(glass, dyed(toned(calmPage(p, at, sharp)), tintA, tintB), frost);
      glass = mix(glass, mix(page, legible(page, 1.0), wordsNear / frosted), frosted);
    }
  }
#endif
#ifdef MATERIAL
  // On glass that shows the page sharp, the light along its rim goes by the page as it calms it, so that it draws none of the page's words
  // into its rim either (our own rule).
  float calmed = sharp * max(shape, max(wordsNear, along));
  if (calmed > 0.0) around = mix(around, calmPage(p, at, sharp), calmed);
#endif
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
    glass = clamp(glass + max(light, 0.0), 0.0, 1.0);
#ifdef MATERIAL
    if (uRimFilm > 0.0 && press > 0.0) {
      // A thin film's colours in the light along the rim, as a real one's show where light glances off it: a fine band all round, brighter
      // above, only while it is touched, and never on large glass or under a dye. Several at once along it, drifting as it moves.
      float k = uRimFilm * press * (1.0 - smoothstep(100.0 * pt, 140.0 * pt, min(size0.x, size0.y))) * (1.0 - tintB.w);
      vec2 g = (uAt + uTurn.xy * p.x + uTurn.zw * p.y) / pt, r = at0 / max(size0, vec2(1.0));
      float phase = 0.9 * (size0.x >= size0.y ? r.x : r.y) + 0.35 * (size0.x >= size0.y ? r.y : r.x) + 0.004 * (g.x + 0.6 * g.y) + 0.2 * press;
      vec3 hues = 0.5 * cos(6.2832 * (phase + vec3(0.0, 0.3333, 0.6667)));
      glass = clamp(glass + k * exp(-ti / (1.4 * pt)) * (0.55 + 0.45 * up) * 0.5 * hues, 0.0, 1.0);
    }
#endif
  }

#ifdef TAIL
  // Light gathers towards the tip.
  glass += (1.0 - glass) * uGather.x * exp(-length(uTail.xy + uSize * 0.5 - own) * uGather.y);
#endif

#ifndef STILL
#ifdef MATERIAL
  vec3 untouched = glass;
#endif
#ifdef GROUP
  for (int k = 0; k < PIECES; k++) {
    vec4 beam = uPiece(k, 5);
    if (float(k) < uCount && (beam.z != 0.0 || beam.w > 0.0)) glass = touched(glass, p, uPiece(k, 0), uPiece(k, 1), uPiece(k, 2), beam);
  }
#else
  if (uLift != 0.0 || uBeam.w > 0.0) {
    vec2 away = own - uBeam.xy;
    glass = clamp(glass + uLift * (1.0 + 3.9 * (glass - dot(glass, LUMA))), 0.0, 1.0);
    glass += (1.0 - glass) * uBeam.w * exp(-dot(away, away) * uBeam.z);
  }
#endif
#ifdef MATERIAL
  // A finger's light brightens the glass, but not under light words, and never past what its words read on.
  glass = legible(mix(glass, untouched, lightWords ? wordsNear : 0.0), wordsNear);
#endif
  if (uThrough > 0.0) {
    glass = mix(glass, pageAt(p), uThrough);
  }
#endif

  float cover = clamp(t + 0.5, 0.0, 1.0);
  vec4 all = vec4(glass, 1.0);
  if (cover < 1.0) {
    // Just outside, a dark hairline: a deeper tone of the page, a little blurred, or of glass over it where that is darker, colour by colour.
#ifdef ONESHADE
    float lit = 1.0 - dark;
#else
    float lit = 1.0 - shade(p);
#endif
    vec3 page = pageAt(p), o = page * lit;
    // Between two pieces it is fainter as well, the more slowly the distance rises there.
    hair *= mix(uHair, 1.0, min(n.x * n.x * slope * slope, 1.0));
#ifdef MATERIAL
    hair *= 1.0 - 0.6 * uSoftRim;
#endif
    vec3 near = hair > 0.0 ? fine(p, 0.17 * pt) : page, low = min(near * lit, clamp(toned(near), 0.0, 1.0));
    o = mix(o, low * (0.091 + 0.616 * low), hair);
    // As much of the page itself comes through as shows there, but no more than that has of any colour: it has detail that a small picture of it
    // has not.
    float through = (1.0 - cover) * lit * mix(1.0, 0.091 + 0.616 * dot(low, LUMA), hair);
#if !defined(STILL) || defined(DYE)
    if (uMix.w <= 0.0) { // the tint of light and clear glass covers the hairline
      float tint = clamp((t + 0.5424 * pt) * min(2.28 / pt, 1.0) + 0.5, 0.0, 1.0);
      o = mix(o, dyed(o, tintA, tintB), tint);
      through *= 1.0 - tint * tintB.w;
    }
#endif
    vec3 shown = mix(o, glass, cover), most = shown / max(page, vec3(0.001));
    through = min(through, min(most.r, min(most.g, most.b)));
    all = vec4(shown - through * page, 1.0 - through);
  }
  return all;
}

vec4 pane(vec2 p) {
  float pt = uUnit.x, slope = 1.0, t = -1e5, deep = 0.0, hair = 0.0;
  vec2 own = HELD(p), n = vec2(0.0), pull = vec2(0.0);
  vec4 tintA = vec4(0.0), tintB = vec4(0.0), all;
#ifndef GROUP
  vec2 off = abs(own - uSize * 0.5) - uSize * 0.5;
#ifdef TAIL
  off -= 14.0 * pt;
#endif
  if (max(off.x, off.y) <= 2.0 * pt)
#endif
  {
    t = outline(p, n, pull, slope, tintA, tintB);
    deep = max(t, 0.0);
    // The dark hairline just outside goes by the depth, so it is wider between two pieces.
    hair = clamp((t + 0.504 * pt) / (1.14 * slope) + 0.5, 0.0, 1.0);
    t /= slope;
  }
#ifdef ONESHADE
  float dark = t < 0.5 ? shade(p) : 0.0;
  if (hair <= 0.0 && t < -0.5) {
    all = vec4(0.0, 0.0, 0.0, dark);
  } else {
    all = within(p, own, t, deep, hair, n, pull, slope, tintA, tintB, dark);
  }
#else
  if (hair <= 0.0 && t < -0.5) {
    all = vec4(0.0, 0.0, 0.0, shade(p));
  } else {
    all = within(p, own, t, deep, hair, n, pull, slope, tintA, tintB);
  }
#endif
  return all;
}
