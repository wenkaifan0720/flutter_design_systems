// The chosen place of a control and the words on it, at rest: lens.frag draws them while the lens is up, bar.frag into the glass of a bar while
// it is down. It takes uFill, uPlaceGlass, uDark, uHold and uStyled, as lens.frag describes them.

// What the place makes of [x] at rest. Where its words hold a contrast, the mark under them is kept where they can, their hue kept: in the dark
// no brighter than a light step of the accent holds it on (the luminance 0.69 of Apple's lighter blue over violet), in the light no darker
// than black words do (our own rule: over a bright photograph in the dark the mark deepens a step, as Apple's does over violet).
vec3 placeOn(vec3 x) {
  vec3 y = uPlaceGlass < 0.5 ? mix(x, uFill.rgb, uFill.a) : clamp(uFill.x * x + uFill.y * dot(x, vec3(0.2126, 0.7152, 0.0722)) + uFill.z, 0.0, 1.0);
  if (uHold > 0.0 && uPlaceGlass > 0.5 && uStyled < 0.5) {
    vec3 lin = pow(y, vec3(2.2));
    float l = dot(lin, LUMA), most = 0.74 / uHold - 0.05, least = 0.05 * uHold - 0.05;
    vec3 night = lin * min(1.0, most / max(l, 1e-4)), day = lin + (1.0 - lin) * max(least - l, 0.0) / max(1.0 - l, 1e-4);
    y = pow(mix(day, night, uDark), vec3(1.0 / 2.2));
  }
  return y;
}

// How bright a colour is to the eye, as the contrast of words is measured.
float seen(vec3 c) {
  vec3 l = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
  return dot(l, vec3(0.2126, 0.7152, 0.0722));
}

float contrast(float a, float b) { return (max(a, b) + 0.05) / (min(a, b) + 0.05); }

// [ink] taken towards black in a light interface and white in a dark one, as little as keeps uHold against [x].
vec3 held(vec3 ink, vec3 x) {
  float under = seen(x), lo = 0.0, hi = 0.0;
  vec3 to = vec3(uDark);
#ifndef NOHELD
  if (contrast(seen(ink), under) < uHold) {
    hi = 1.0;
    for (int i = 0; i < 8; i++) {
      float m = 0.5 * (lo + hi);
      if (contrast(seen(mix(ink, to, m)), under) >= uHold) {
        hi = m;
      } else {
        lo = m;
      }
    }
  }
#endif
  return mix(ink, to, hi);
}

// Coloured words take from the tone under them: in the dark they get brighter by what it shares with them, in the light darker by what it lacks
// of the rest. Black and white stay as they are.
vec3 inkOn(vec3 x, vec4 w) {
  vec3 shown = w.rgb;
  if (uPlaceGlass >= 0.5 && w.a >= 0.004) {
    vec3 ink = w.rgb / w.a, share = mix(1.0 - ink, ink, uDark);
    float most = max(ink.r, max(ink.g, ink.b)), least = min(ink.r, min(ink.g, ink.b));
    float tone = dot(x, share) / max(share.r + share.g + share.b, 0.001) - 1.0 + uDark;
    vec3 y = tone * mix(0.26 + 0.1 * ink, 0.6 + 0.03 * ink, uDark) + mix(0.08, 0.05, uDark) * (x - (x.r + x.g + x.b) / 3.0);
    vec3 a = clamp(ink + smoothstep(0.0, 0.2, most - least) * y, 0.0, 1.0);
    if (uHold > 0.0) a = held(a, x);
    shown = a * w.a;
  }
  return shown;
}
