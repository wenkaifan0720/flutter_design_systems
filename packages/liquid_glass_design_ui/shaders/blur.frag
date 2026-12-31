#include <flutter/runtime_effect.glsl>
precision highp float;

// A part of a picture, blurred both ways at once, or the smaller picture that a wide blur is made of.
uniform vec4 uFrom;  // from where it is drawn to the picture, 0..1: origin, scale
uniform vec4 uEnds;  // the first and the last point that can be read
uniform vec2 uPixel; // one pixel of the picture
uniform float uMany; // how many readings it takes each way, up to 20
uniform float uFall; // how fast its pixels count for less: by the square of how many away, or below 0 by how many
uniform float uAlpha;
uniform float uClear; // 1 where what is clear in the picture stays so, 0 where all of it is a page, which has no holes
uniform sampler2D uPicture;
out vec4 frag;

// One reading takes two pixels side by side, the first of them so far away: where it has to lie between them for each to count as much as it
// should, and how much they count together.
vec2 pair(float first) {
  vec2 d = vec2(first, first + 1.0), w = uFall < 0.0 ? max(1.0 + uFall * abs(d), 0.0) : exp(-uFall * d * d);
  float both = max(w.x + w.y, 1e-9);
  return vec2(first + w.y / both, both);
}

void main() {
  vec2 at = (uFrom.xy + FlutterFragCoord().xy * uFrom.zw) / uPixel;
  // The first pixels it reads. A tenth keeps the choice between two that are as far away the same for all.
  vec2 first = floor(at - 0.4) + 1.5 - uMany - at;
  // Where along a row it reads and how much that counts, once for all rows.
  vec2 row[20];
  float all = 0.0;
  for (int i = 0; i < 20; i++) {
    if (float(i) >= uMany) break;
    vec2 p = pair(first.x + 2.0 * float(i));
    row[i] = vec2(clamp((at.x + p.x) * uPixel.x, uEnds.x, uEnds.z), p.y);
    all += p.y;
  }
  vec4 c = vec4(0.0);
  float rows = 0.0;
  for (int j = 0; j < 20; j++) {
    if (float(j) >= uMany) break;
    vec2 p = pair(first.y + 2.0 * float(j));
    float y = clamp((at.y + p.x) * uPixel.y, uEnds.y, uEnds.w);
    vec4 sum = vec4(0.0);
    for (int i = 0; i < 20; i++) {
      if (float(i) >= uMany) break;
      sum += row[i].y * texture(uPicture, vec2(row[i].x, y));
    }
    c += p.y * sum;
    rows += p.y;
  }
  c /= all * rows;
  frag = vec4(c.rgb, mix(1.0, c.a, uClear)) * uAlpha;
}
