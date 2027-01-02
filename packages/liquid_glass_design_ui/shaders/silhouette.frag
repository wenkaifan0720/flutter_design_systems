#include <flutter/runtime_effect.glsl>
precision highp float;

// Glass in any shape, such as a letter: the shape comes as a picture of how deep it is, see lib/src/silhouette.dart. The glass goes by the rules
// and the numbers of pane.glsl and lib/src/laws.dart, and by a few of its own for strokes, which are all rim. Lengths are in points.
//
// A function returns at its end alone, and no loop ends before its count: see pane.glsl.
uniform vec4 uAll[28];
#define uMap uAll[0]          // from here to the picture of the shape: offset, scale
#define uForm uAll[1]         // the two blurs of the shape, in red and in green; a device pixel; a pixel of its picture
#define uAt uAll[2].xy        // from here to the page's device pixels: origin
#define uLooser uAll[2].z     // how much wider the finer blur is where the shape flows, which blue has
#define uLarge uAll[2].w      // how large it is, from 0 to 1
#define uTurn uAll[3]         // and the two axes
#define uLens uAll[14]        // how far the rim bends the page, over what width; how far outside the rim's light comes from; how much wider than a button's it is
#define uTakes uAll[15]       // how much brighter and darker detail of the page shows, inside and at the very edge
#define uToneL uAll[16]       // the glass's tone: brightness to the powers 0 to 3
#define uToneC uAll[17]       // colour to the powers 0 to 2, brightness to the power 4
#define uLine uAll[18]        // the line at the rim: strength, more with the source's brightness, with the glass's, width
#define uGlow uAll[19]        // the same for the glow behind it
#define uFalls uAll[20]       // how line, glow and colour fall off to the sides, and the colour's width
#define uHues uAll[21]        // colour from the source and the glass, in the line and in the glow
#define uMore uAll[22]        // the light's headroom; how much of the hairline is left at top and bottom; the shadow; how much of the tone is left out
#define uTintA uAll[23]       // the tint, as in pane.glsl
#define uTintB uAll[24]
#define uRead uAll[25].xyz    // how far it is kept easy to read; the contrast to the page it has then; 1 where the light comes from the left, -1 from the right
#define uGround uAll[26]      // the part of the page that tells whether it goes to white or to black for that, in device pixels: origin, size
uniform sampler2D uPage;      // the page
uniform sampler2D uLooks;     // the page blurred: as glass shows what lies under it, by 16 points, where the rim's light comes from, and uGround
uniform sampler2D uDepth;     // the shape

out vec4 frag;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

// Where one of the five looks at the page shows the page's pixel [q]; see pane.glsl.
#define LOOK(i, q) clamp(uAll[4 + 2 * i].xy + (q) * uAll[4 + 2 * i].zw, uAll[5 + 2 * i].xy, uAll[5 + 2 * i].zw)
vec2 back(vec2 p) { return uAt + uTurn.xy * p.x + uTurn.zw * p.y; }
vec3 pageAt(vec2 p) { return texture(uPage, LOOK(0, back(p))).rgb; }
vec3 fineAt(vec2 p) { return texture(uLooks, LOOK(1, back(p))).rgb; }
vec3 softAt(vec2 p) { return texture(uLooks, LOOK(2, back(p))).rgb; }
vec3 aroundAt(vec2 p) { return texture(uLooks, LOOK(3, back(p))).rgb; }

vec2 at(vec2 p) { return clamp((p + uMap.xy) * uMap.zw, vec2(0.002), vec2(0.998)); }

// How many of its blurs inside a straight edge a place lies where a share [f] is left.
float inside(float f) {
  float x = clamp(2.0 * f - 1.0, -0.985, 0.985), l = log(1.0 - x * x), a = 4.3307 + 0.5 * l;
  return 1.41421 * sign(x) * sqrt(max(sqrt(a * a - l / 0.147) - a, 0.0));
}

// Distance under the outline: by the fine blur near it, by the wide one further in.
float depth(vec2 p) {
  vec3 f = texture(uDepth, at(p)).rgb;
  float a = inside(f.x), b = inside(f.y), fine = uForm.x + uLooser * f.z;
  return mix(a * fine, max(b * uForm.y, a * fine * 0.8), smoothstep(1.0, 2.0, a));
}

vec3 toned(vec3 x) {
  float y = dot(x, LUMA);
  return uToneL.x + y * (uToneL.y + y * (uToneL.z + y * (uToneL.w + y * uToneC.w))) + (uToneC.x + y * (uToneC.y + y * uToneC.z)) * (x - y);
}

// A colour as tinted glass shows it, as in pane.glsl.
vec3 dyed(vec3 c) {
  float y = dot(c, LUMA);
  return mix(c, clamp(uTintA.rgb + uTintB.rgb * y + uTintA.w * (c - y), 0.0, 1.0), uTintB.w);
}

vec3 linear(vec3 c) { return pow(clamp(c, 0.0, 1.0), vec3(2.2)); }

// How light the page is around the middle of [uGround], where the whole of it goes to white or to black to be read: 1 for white.
float whiter() {
  float y = 0.0;
  for (int i = 0; i < 5; i++) {
    y += 0.2 * dot(linear(texture(uLooks, LOOK(4, uGround.xy + uGround.zw * vec2(0.1 + 0.2 * float(i), 0.5))).rgb), LUMA);
  }
  return 1.0 - smoothstep(0.235, 0.265, y);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec3 f = texture(uDepth, at(p)).rgb;
  vec4 all = vec4(0.0);
  // The shadow: faint, a little under the glass.
  float shadow = uMore.z * texture(uDepth, at(p - vec2(0.0, 6.0))).g;
  if (f.x < 0.004) {
    all = vec4(0.0, 0.0, 0.0, shadow);
  } else {
    float e = max(uForm.w, 1.0), t = depth(p);
    float right = depth(p + vec2(e, 0.0)), left = depth(p - vec2(e, 0.0));
    float below = depth(p + vec2(0.0, e)), above = depth(p - vec2(0.0, e));
    vec2 up = vec2(right - left, below - above) / (2.0 * e);
    // Further in the way is taken from further around, where it is smoother.
    float r = max(e, 0.6 * uForm.y);
    vec2 wide = vec2(texture(uDepth, at(p + vec2(r, 0.0))).g - texture(uDepth, at(p - vec2(r, 0.0))).g,
        texture(uDepth, at(p + vec2(0.0, r))).g - texture(uDepth, at(p - vec2(0.0, r))).g) * uForm.y / (0.8 * r);
    float slope = length(up);
    vec2 n = -up / max(slope, 0.05), pull = mix(up, wide, smoothstep(1.0, 5.0, t));
    pull /= max(length(pull), 0.35);
    // Where the outline is tightly curved its blur rises more slowly than the distance does.
    t /= mix(clamp(slope, 0.55, 1.0), 1.0, smoothstep(0.0, 6.0, t));
    // A hole that opens is there in part, all of it alike: no edge, which is a slope. It is glass as in the middle, and it thins out.
    float thin = clamp(4.0 * f.z, 0.0, 1.0) * (1.0 - smoothstep(0.12, 0.45, slope));
    float ti = max(t, 0.0) + 24.0 * thin;

    // The bevel is a quarter circle.
    float even = mix(ti, (right + left + below + above) * 0.25, smoothstep(3.0, 8.0, ti));
    float s = clamp(1.0 - even / uLens.y, 0.0, 1.0);
    vec2 to = p + pull * uLens.x * (1.0 - sqrt(1.0 - s * s));
    // What it shows of the page is never sharp, and blurred more the larger it is: a petal as sharp in it as beside it looks like a fault.
    vec3 soft = softAt(p), d = mix(fineAt(to), aroundAt(to), uLarge) - soft;
    // At the very edge less of the page's detail shows.
    float deep = smoothstep(0.0, 3.0, ti);
    vec3 x = soft + mix(uTakes.z, uTakes.x, deep) * max(d, 0.0) + mix(uTakes.w, uTakes.y, deep) * min(d, 0.0);
    // Letters are all rim: what lies beside them stands bent in it.
    x = mix(x, aroundAt(to), 0.55 * s);
    vec3 around = aroundAt(p + n * uLens.z);
    x = mix(x, around, 0.572 * exp(-2.74 * ti * ti));
    // No words lie on it, so it may leave out some of the glass's own tone (GlassOptics.clarity there).
    vec3 c = dyed(mix(toned(x), x, uMore.w));
    float w = clamp((ti + 5.94 * n.y - 1.41) / 15.42, 0.0, 1.0);
    c = clamp(c * (1.0 - 0.01685 * (1.0 - w * w * (3.0 - 2.0 * w))), 0.0, 1.0);
    if (uRead.x > 0.0) {
      // As light or dark as it takes to be read on the page around it, and no more.
      vec3 bright = linear(c);
      float under = dot(linear(soft), LUMA), own = dot(bright, LUMA);
      float light = clamp(uRead.y * (under + 0.05) - 0.05, 0.0, 1.0), dim = clamp((under + 0.05) / uRead.y - 0.05, 0.0, 1.0);
      vec3 up = mix(bright, vec3(1.0), clamp((light - own) / max(1.0 - own, 1e-3), 0.0, 1.0));
      vec3 down = bright * min(dim / max(own, 1e-3), 1.0);
      c = mix(c, pow(mix(down, up, whiter()), vec3(1.0 / 2.2)), uRead.x);
    }

    // A bright line along the rim and a glow behind it, fading towards the sides.
    // On strokes as large as these it is wider and brighter, as a style with more rim light has it.
    float k = uLens.w;
    float yc = dot(c, LUMA), yf = dot(around, LUMA), level = max(1.0 - abs(n.x), 1e-4);
    float line = max(1.0 - ti / (uLine.w * k), 0.0) * pow(level, uFalls.x), near = max(1.0 - ti / (uFalls.w * k), 0.0) * pow(level, uFalls.z);
    float glow = exp(-ti / (uGlow.w * k)) * pow(max((level - 0.2) / 0.8, 1e-4), uFalls.y);
    vec3 light = line * (uLine.x + uLine.y * yf + uLine.z * yc) + glow * (uGlow.x + uGlow.y * yf + uGlow.z * yc) +
        (near * uHues.x + glow * uHues.z) * (around - yf) + (near * uHues.y + glow * uHues.w) * (c - yc);
    light = min(light, uMore.x * (line * uLine.x + glow * uGlow.x) * (1.0 - c));
    // The light falls from the top start, and leaves again at the other side, fainter.
    float falls = dot(n, normalize(vec2(-0.5 * uRead.z, -1.0))), lit = max(falls, 0.0) * max(falls, 0.0) + 0.35 * max(-falls, 0.0) * max(-falls, 0.0);
    float edge = max(1.0 - ti / (1.5 * k), 0.0), behind = exp(-ti / (3.0 * k));
    light += lit * (0.75 * edge + 0.22 * behind) * (1.0 - c);
    c *= 1.0 - 0.10 * max(-falls, 0.0) * exp(-ti / (4.0 * k));
    vec3 glass = clamp(c + max(light, 0.0) * (1.0 + 0.9 * (k - 1.0)), 0.0, 1.0);

    // Just outside, a dark hairline at the sides.
    float cover = mix(clamp(t / uForm.z + 0.5, 0.0, 1.0), smoothstep(0.08, 0.6, f.x), thin);
    float hair = clamp((t + 0.504) / 1.14 + 0.5, 0.0, 1.0) * mix(uMore.y, 1.0, min(n.x * n.x, 1.0));
    vec3 page = pageAt(p);
    page = min(page, clamp(toned(page), 0.0, 1.0));
    vec4 outer = mix(vec4(0.0, 0.0, 0.0, shadow), vec4(page * (0.091 + 0.616 * page), 1.0), hair);
    all = mix(outer, vec4(glass, 1.0), cover);
  }
  frag = all;
}
