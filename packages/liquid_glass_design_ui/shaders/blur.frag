#include <flutter/runtime_effect.glsl>
precision highp float;

// One direction of a Gaussian blur of a part of a picture; what lies outside that part counts as its edge.
uniform vec2 uSize;   // the output
uniform vec4 uPart;   // the part, as origin and size in the picture, 0..1
uniform vec2 uStep;   // one output pixel along the blur, in the same units
uniform vec2 uSigma;  // in output pixels, at most 6, or 0 to shrink; 1 where the picture's pixels are as large as the output's, else 0
uniform vec4 uBounds; // first and last readable point of the part
uniform sampler2D uPicture;
out vec4 frag;

vec3 pair(vec2 at, float x) {
  return texture(uPicture, clamp(at + uStep * x, uBounds.xy, uBounds.zw)).rgb + texture(uPicture, clamp(at - uStep * x, uBounds.xy, uBounds.zw)).rgb;
}

// Four readings, each between four pixels: the mean of the 4 x 4 pixels that become one.
vec3 shrunk(vec2 at) {
  vec2 q = 0.25 * uStep, r = vec2(q.x, -q.y);
  return 0.25 * (texture(uPicture, at + q).rgb + texture(uPicture, at - q).rgb + texture(uPicture, at + r).rgb + texture(uPicture, at - r).rgb);
}

vec3 blurred(vec2 at) {
  vec3 c = texture(uPicture, clamp(at, uBounds.xy, uBounds.zw)).rgb;
  float total = 1.0, last = 3.0 * uSigma.x + 0.5;
  // Each weight from the one before: w(x + 1) = w(x) g, and g shrinks by the same factor every step.
  float q = exp(-1.0 / (uSigma.x * uSigma.x)), g = sqrt(q), w = 1.0;
  for (int i = 1; i <= 18; i++) {
    float x = float(i);
    if (uSigma.y > 0.5) {
      // Pixels are equally large: one reading between two of them gives both.
      x = 2.0 * x - 1.0;
      if (x > last) break;
      float a = w * g;
      g *= q;
      w = a * g;
      g *= q;
      c += (a + w) * pair(at, x + w / (a + w));
      total += 2.0 * (a + w);
    } else {
      if (x > last) break;
      w *= g;
      g *= q;
      c += w * pair(at, x);
      total += 2.0 * w;
    }
  }
  return c / total;
}

void main() {
  vec2 at = uPart.xy + FlutterFragCoord().xy / uSize * uPart.zw;
  if (uSigma.x == 0.0) {
    frag = vec4(shrunk(at), 1.0);
  } else {
    frag = vec4(blurred(at), 1.0);
  }
}
