#include <flutter/runtime_effect.glsl>
precision highp float;

// The lens over the chosen place of a control, and the chosen words on it. Clear glass without any scatter: at its rim it shows the page from
// further out and the words from further in, and then splits the colours of all it shows. While it rises it turns from the flat fill into glass.
// Lengths are in device pixels unless a comment says points; colours are sRGB, 0..1. Where the numbers come from: doc/provenance.md.
uniform vec4 uAll[21];
#define uSize uAll[0].xy
#define uUnit uAll[0].z      // px per point
#define uBend uAll[0].w      // how far it has risen: 0 bends nothing
#define uAt uAll[1].xy       // lens to page: origin
#define uTurn uAll[2]        // lens to page: x axis, y axis
#define uDark uAll[3].x      // 1 in a dark interface
#define uGlass uAll[3].y     // 0 a flat fill, 1 glass
#define uGrow uAll[3].z      // how much larger the words are
#define uFine uAll[3].w      // pixels of the words' picture per px
#define uWordsAt uAll[4].xy  // lens to row: origin
#define uWordsSize uAll[4].zw
#define uPlaces uAll[5]      // the row: where the first place starts, how long one is, how many, and the middle across it
#define uFill uAll[6]        // the flat fill, not premultiplied; where the place is glass: how it changes a tone, by its own share, its brightness and a constant
#define uWordsBend uAll[7].xy // how far the words bend, and how far in from the rim, in points
#define uStep uAll[7].z      // points between the places one colour is taken from
#define uFringe uAll[7].w    // how far in from the rim the colours part, in points
#define uStretch uAll[8].xy  // it is drawn this much longer and flatter than a capsule
#define uSide uAll[8].z      // how far the colours part along the row at its ends
#define uPlaceGlass uAll[8].w // 1 where the place at rest is glass, which blurs and deepens what is under it
#define uBack uAll[9].xy     // right at the rim the page bends back: how much, and how far in, in points
#define uReach uAll[9].z     // how far in from the rim the page bends, in points
#define uLine uAll[9].w      // how much of the line and the light around it there is
#define uSoftly uAll[11].x   // how much of the page is seen blurred
#define uFar uAll[11].y      // how much further out the page is shown right at the rim, in points
#define uSteep uAll[11].zw   // how steeply the page bends towards the rim, and back there
#define uShrink uAll[12].xy  // how much further out the page is shown everywhere, and how far from the middle half of that is reached, in points
#define uVeil uAll[12].z     // how much a dark page is lifted towards white
#define uShadow uAll[12].w   // how dark the shadow is
#define uShade uAll[13]      // the shade inside the rim: how dark, how far in and how far down it is darkest, how far it reaches inwards, in points
#define uShadeOut uAll[14].x // how far that reaches towards the rim
#define uZoom uAll[14].yz    // how much smaller the page is shown, along the row and across it
#define uFrost vec2(uAll[14].w, uAll[15].x) // how far what it shows is blurred, along the row and across it, in points
#define uMany uAll[15].y     // 1 takes that from many places of the sharp page, 0 from a few of the blurred one
#define uTones uAll[15].z    // how far the line and the light around it go by the tone under them
#define uCorner uAll[15].w   // how round its corners are, where they aren't as round as a capsule's: the flat fill is a capsule all the same
#define uWide uAll[16].x     // how wide the line around it is, in points
#define uInk uAll[16].y      // and how dark
#define uHold uAll[16].z     // the contrast words keep at the least against the place under them, as 4.5 for 4.5:1; 0 leaves them as they are
#define uUpright uAll[16].w  // 1 where the places lie one under another
// What a page's style adds as it rises, all 0 for the measured lens (see GlassOptics in lib/src/style.dart).
#define uStyled uAll[17].x   // 1 for a style's lens, 0 for the measured one
#define uRimFilm uAll[17].y  // how strongly a thin film's colours show in the light along its rim while it is up
#define uOnly uAll[17].z     // 1 where it draws its words alone, held against the page under them, as a sign on a small round button's glass
// Where [p] of the lens lies in the picture of the page, and in the one of the page blurred, which hold other parts of it too: the way there
// from the page, as an origin and a scale, and the first and the last point that belong to it.
#define LOOK(from, ends, p) clamp(uAll[from].xy + (uAt + uTurn.xy * (p).x + uTurn.zw * (p).y) * uAll[from].zw, uAll[ends].xy, uAll[ends].zw)
uniform sampler2D uPage;
uniform sampler2D uWords;
uniform sampler2D uSoft;
out vec4 frag;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

#include "outline.glsl"

vec3 pageAt(vec2 p) { return texture(uPage, LOOK(10, 18, p)).rgb; }

// The page blurred, as it is seen until the lens is up.
vec3 softAt(vec2 p) { return texture(uSoft, LOOK(19, 20, p)).rgb; }

#include "ink.glsl"

// What is on one place, which grows around its middle. The picture has 2 px more than the row on each side.
vec4 onPlace(vec2 q, float middle) {
  vec2 c = uUpright < 0.5 ? vec2(middle, uPlaces.w) : vec2(uPlaces.w, middle);
  return texture(uWords, clamp(((c + (q - c) / uGrow) * uFine + 2.0) / uWordsSize, 0.0, 1.0));
}

vec4 wordsAt(vec2 p) {
  vec2 q = uWordsAt + p;
  float along = uUpright < 0.5 ? q.x : q.y, last = uPlaces.z - 1.0;
  float i = clamp(floor((along - uPlaces.x) / uPlaces.y), 0.0, last), c = uPlaces.x + (i + 0.5) * uPlaces.y;
  vec4 x = onPlace(q, c);
  // What grows past its place lies under the next one.
  float side = along > c ? 1.0 : -1.0, next = c + side * uPlaces.y;
  if (i + side > -0.5 && i + side < last + 0.5 && abs(along - next) < 0.5 * uPlaces.y * uGrow - 0.5) x += onPlace(q, next) * (1.0 - x.a);
  return x;
}

// Points under the edge at [c] from the middle, and the direction outwards.
vec3 place(vec2 c) {
  vec2 h = uSize * 0.5 / uStretch, e = h - abs(c / uStretch);
  float r = uCorner > 0.0 ? uCorner : min(h.x, h.y);
  vec2 n = outwards(c, e, r) / uStretch;
  float steep = length(n);
  return vec3(n / steep, depth(e, r, clamp((h - r) / (0.6 * r), 0.0, 1.0)) / steep / uUnit);
}

// How much of a pixel the flat fill covers, as glass whose corners aren't round yet lies around it.
float fillAt(vec2 c) {
  vec2 h = uSize * 0.5 / uStretch;
  float r = min(h.x, h.y);
  return clamp(depth(h - abs(c / uStretch), r, clamp((h - r) / (0.6 * r), 0.0, 1.0)) + 0.5, 0.0, 1.0);
}

// The shadow lies a little way below the lens, and hardly beside it.
float shadowAt(vec2 c, vec2 n) {
  float r = min(uSize.x, uSize.y) * 0.5;
  vec2 b = abs(c - vec2(0.0, 6.2 * uUnit)) - uSize * 0.5 + r;
  float z = (length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - r) / uUnit;
  return uShadow * exp(-z * z / 19.2) * (0.35 + 0.65 * max(n.y, 0.0)) * uBend * uGlass;
}

// What a page's style makes of [y] as glass, [ti] points in from the rim, as glass.frag draws it on the glass under the lens: a brightness
// its words read on.
vec3 styled(vec3 y, float ti) {
  // From 6 points in from the rim, where the words lie, it keeps a brightness they read on at 4.5:1.
  vec3 lin = pow(y, vec3(2.2)), kept;
  float l = dot(lin, LUMA);
  kept = uDark > 0.5 ? lin * min(1.0, 0.17 / max(l, 1e-4)) : lin + (1.0 - lin) * max(0.19 - l, 0.0) / max(1.0 - l, 1e-4);
  return mix(y, pow(kept, vec3(1.0 / 2.2)), smoothstep(3.0, 6.0, ti) * uGlass);
}


// Whether whole() leaves the words out.
bool bare = false;

// All of it but the split colours, [c] from the middle.
vec3 whole(vec2 c, vec3 at) {
  vec2 n = at.xy, p = c + uSize * 0.5;
  float t = at.z, ti = max(t, 0.0), cover = clamp(t * uUnit + 0.5, 0.0, 1.0);
  vec3 page = pageAt(p), x = page * (1.0 - shadowAt(c, n));
  if (cover > 0.0) {
    // The page from further out, but never from past the lens.
    float move = uFar * pow(max(1.0 - ti / uReach, 0.0), uSteep.x) * (1.0 - uBack.x * pow(max(1.0 - ti / uBack.y, 0.0), uSteep.y));
    vec2 from = uSize * 0.5 + c * uZoom + (n * move + uShrink.x * c / (length(c) + uShrink.y * uUnit)) * uBend * uUnit;
    vec3 y = pageAt(clamp(from, vec2(0.0), uSize));
    // It may blur what it shows until it is up.
    if (uSoftly > 0.0) {
      vec3 z = vec3(0.0);
      if (uFrost.y > 0.0) {
        vec2 d = uFrost * uUnit * uZoom;
        if (uMany > 0.5) {
          for (int i = -4; i <= 4; i++) {
            for (int j = -4; j <= 4; j++) {
              vec2 k = 0.45 * vec2(float(i), float(j));
              z += exp(-0.5 * dot(k, k)) * softAt(clamp(from + k * d, vec2(0.0), uSize));
            }
          }
          z *= 0.03505;
        } else {
          for (int i = -2; i <= 2; i++) {
            for (int j = -3; j <= 3; j++) {
              vec2 k = vec2(0.8 * float(i), 0.67 * float(j));
              z += exp(-0.5 * dot(k, k)) * softAt(clamp(from + k * d, vec2(0.0), uSize));
            }
          }
          z *= 0.09038;
        }
      } else {
        z = softAt(clamp(from, vec2(0.0), uSize));
      }
      y = mix(y, z, uSoftly);
    }
    // The shade its rim casts inwards, lower than the rim, and the light along the upper and lower rim.
    float deep = ti - uShade.y + uShade.z * n.y, shade = 1.0 - uShade.x * uBend * exp(-deep * deep / (deep < 0.0 ? uShadeOut * uShadeOut : uShade.w * uShade.w));
    y *= shade;
    float light = pow(max(1.0 - abs(n.x), 0.0), 0.75) * (0.67 * exp(-ti / 0.61) + 0.037 * exp(-ti / 12.0));
    float tone = dot(y, vec3(0.2126, 0.7152, 0.0722));
    vec3 any = (1.0 - y) * (0.55 + 0.45 * uDark + 0.9 * (1.0 - uDark) * y);
    y += uLine * light * mix(any, vec3(mix(0.55 - 0.47 * tone + 0.18 * tone * tone, 1.0 - tone, uDark)), uTones);
    if (uRimFilm > 0.0) {
      // A thin film's colours in a fine band along the rim while it is up, as on the glass (see pane.glsl).
      vec2 g = (uAt + uTurn.xy * p.x + uTurn.zw * p.y) / uUnit, r = c / max(uSize, vec2(1.0)) + 0.5;
      float phase = 0.9 * (uSize.x >= uSize.y ? r.x : r.y) + 0.35 * (uSize.x >= uSize.y ? r.y : r.x) + 0.004 * (g.x + 0.6 * g.y) + 0.2 * uGlass;
      vec3 hues = 0.5 * cos(6.2832 * (phase + vec3(0.0, 0.3333, 0.6667)));
      y += uRimFilm * uGlass * exp(-ti / 1.4) * (0.55 + 0.45 * (1.0 - abs(n.x))) * 0.5 * hues;
    }
    y = clamp(y, 0.0, 1.0);
    y += uVeil * uGlass * (1.0 - dot(y, vec3(0.2126, 0.7152, 0.0722)));
    if (uStyled > 0.0) {
      y = styled(y, ti);
    }
    if (uGlass < 1.0) {
      vec3 placed = placeOn(y);
      y = mix(placed, y, uCorner > 0.0 ? mix(1.0, uGlass, fillAt(c)) : uGlass);
    }
    // The words, from further in; a style's go on after the colours part (see lens).
    vec4 w = bare ? vec4(0.0) : wordsAt(p - n * uUnit * uBend * uWordsBend.x * pow(max(1.0 - ti / uWordsBend.y, 0.0), 1.75));
    x = mix(x, y * (1.0 - w.a) + inkOn(y, w), cover);
  }
  // A dark hairline around it, stronger at the sides. It takes the same from any tone, but leaves a third of a dark one. Or it goes by the
  // tone, less dark on a dark one, and is a little weaker up at the corners.
  float out1 = (t + 0.29) / uWide, there = exp(-out1 * out1) * uLine * uInk, side = abs(n.x);
  vec3 any = max(x - there * mix(0.155, 0.27, smoothstep(0.3, 0.9, side)), 0.36 * x);
  float line = mix(0.18, 0.27, smoothstep(0.4, 1.0, side)) * (1.0 - 0.1 * smoothstep(0.0, 1.0, -2.0 * n.y * side));
  return mix(any, max(x - there * line * 1.06 * (1.0 - exp(-x / 0.27)), 0.0), uTones);
}

// The lens at c, its colours split. A style's parts the colours of what lies under its rim, not its words: they lie on it straight and
// whole (our own rule).
vec3 lens(vec2 c, vec3 at) {
  bare = uStyled > 0.0;
  // Towards the rim the colours part: red comes from one side, blue from the other, green from between, each from a few places. All of them
  // are asked for at one place, in a loop: compilers write out every call, and seven made this shader four times as large.
  float part = uStep > 0.0 ? max(1.0 - max(at.z, 0.0) / uFringe, 0.0) * clamp(at.z * uUnit + 0.5, 0.0, 1.0) * uBend : 0.0;
  vec2 d = vec2(at.y - 0.3 * at.x, uSide * at.x + 0.06 * at.y) * uStep * uUnit;
  vec3 x = vec3(0.0), split = vec3(0.0);
  for (int i = 0; i < 7; i++) { // 0, 1, 2, 3, -1, -2, -3 steps out
    float k = i < 4 ? float(i) : float(3 - i), far = abs(k);
    vec3 y = whole(c + k * d, i == 0 ? at : place(c + k * d));
    if (i == 0) {
      x = y;
      if (part <= 0.0) break;
    }
    float side = far < 0.5 ? 0.105 : far < 1.5 ? 0.17 : far < 2.5 ? 0.3 : 0.425;
    split += y * vec3(k < 0.0 ? 0.0 : side, far < 0.5 ? 0.385 : far < 1.5 ? 0.1925 : far < 2.5 ? 0.115 : 0.0, k > 0.0 ? 0.0 : side);
  }
  if (part > 0.0) x = mix(x, split, part);
  if (bare) {
    bare = false;
    vec4 w = wordsAt(c + uSize * 0.5);
    x = mix(x, x * (1.0 - w.a) + inkOn(x, w), clamp(at.z * uUnit + 0.5, 0.0, 1.0));
  }
  return x;
}

void main() {
  vec2 c = FlutterFragCoord().xy - uSize * 0.5;
  if (uOnly > 0.5) {
    // The words alone, as they are where the page under them lets them read and held where it doesn't; nothing else of a lens.
    vec2 p = c + uSize * 0.5;
    vec4 w = wordsAt(p);
    frag = w.a < 0.004 ? vec4(0.0) : vec4(inkOn(softAt(p), w), w.a);
  } else {
    vec3 at = place(c);
    if (at.z < -1.5) {
      frag = vec4(0.0, 0.0, 0.0, shadowAt(c, at.xy));
    } else {
      frag = vec4(lens(c, at), 1.0);
    }
  }
}
