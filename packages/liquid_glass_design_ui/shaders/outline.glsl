// The outline all glass shares: a rounded box whose corners ease into its sides.

// How far a corner of radius 1 stays inside the circle and its straight side, at distance s from the corner.
float ease(float s) {
  if (s < 0.3354) return 0.0;
  float u = max((1.6007 - s) / 1.2653, 0.0), c = max(1.0 - s, 0.0);
  return max(u * u * (0.11036 + u * (-0.20096 + u * (0.02837 + u * (0.49601 + u * -0.18100)))) - 1.0 + sqrt(1.0 - c * c), 0.0);
}

// Depth under the edge of a rounded box (negative outside). [c] is the place from its middle, [e] how far inside its straight sides.
float depth(vec2 e, float r, vec2 eased) {
  vec2 a = max(r - e, 0.0);
  float t = (a.x > 0.0 && a.y > 0.0) ? r - length(a) : min(e.x, e.y);
  return t - r * (e.y < e.x ? ease(e.x / r) * eased.x : ease(e.y / r) * eased.y);
}

// The direction outwards, turning around a point [corner] inside both sides.
vec2 outwards(vec2 c, vec2 e, float corner) {
  vec2 q = max(corner - e, 0.0);
  float g = length(q);
  return (g > 0.0 ? q / g : (e.x <= e.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0))) * vec2(c.x < 0.0 ? -1.0 : 1.0, c.y < 0.0 ? -1.0 : 1.0);
}
