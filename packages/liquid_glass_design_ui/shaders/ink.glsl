// The chosen place of a control and the words on it, at rest: lens.frag draws them while the lens is up, bar.frag into the glass of a bar while
// it is down. It takes uFill, uPlaceGlass, uDark, uHold and uStyled, as lens.frag describes them.

// What the place makes of [x] at rest.
vec3 placeOn(vec3 x) {
  vec3 y = uPlaceGlass < 0.5 ? mix(x, uFill.rgb, uFill.a) : clamp(uFill.x * x + uFill.y * dot(x, vec3(0.2126, 0.7152, 0.0722)) + uFill.z, 0.0, 1.0);
  return y;
}

// How bright a colour is to the eye, as the contrast of words is measured.
float seen(vec3 c) {
  vec3 l = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
  return dot(l, vec3(0.2126, 0.7152, 0.0722));
}

float contrast(float a, float b) { return (max(a, b) + 0.05) / (min(a, b) + 0.05); }

// [ink] taken towards black in a light interface and white in a dark one, as little as keeps uHold against [x]. On a style's glass too dark
// for black words to read, or too light for white ones, they are white, or black (our own rule).
vec3 held(vec3 ink, vec3 x) {
  float under = seen(x);
  vec3 to = vec3(uDark);
  if (contrast(seen(ink), under) >= uHold) return ink;
  if (uStyled > 0.0 && contrast(seen(to), under) < uHold && contrast(seen(1.0 - to), under) > contrast(seen(to), under)) {
    return 1.0 - to;
  }
  float lo = 0.0, hi = 1.0;
  for (int i = 0; i < 8; i++) {
    float m = 0.5 * (lo + hi);
    if (contrast(seen(mix(ink, to, m)), under) >= uHold) {
      hi = m;
    } else {
      lo = m;
    }
  }
  return mix(ink, to, hi);
}

// Coloured words take from the tone under them: in the dark they get brighter by what it shares with them, in the light darker by what it lacks
// of the rest. Black and white stay as they are.
vec3 inkOn(vec3 x, vec4 w) {
  if (uPlaceGlass < 0.5 || w.a < 0.004) return w.rgb;
  vec3 ink = w.rgb / w.a, share = mix(1.0 - ink, ink, uDark);
  float most = max(ink.r, max(ink.g, ink.b)), least = min(ink.r, min(ink.g, ink.b));
  float tone = dot(x, share) / max(share.r + share.g + share.b, 0.001) - 1.0 + uDark;
  vec3 y = tone * mix(0.26 + 0.1 * ink, 0.6 + 0.03 * ink, uDark) + mix(0.08, 0.05, uDark) * (x - (x.r + x.g + x.b) / 3.0);
  vec3 a = clamp(ink + smoothstep(0.0, 0.2, most - least) * y, 0.0, 1.0);
  return (uHold > 0.0 ? held(a, x) : a) * w.a;
}
