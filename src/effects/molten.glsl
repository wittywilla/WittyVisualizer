/*wittyvisualizer
{
  "format": 1, "id": "molten", "name": "Molten Glass",
  "description": "Sine plasma with a glassy sheen. Bass swells the folds, and the colours roll through it.",
  "tags": ["plasma", "classic"], "cost": 1, "motion": "gentle"
}
*/
// Brings the light of c nearer to "light" by the share k, so that shapes stand apart by colour more than by light.
vec3 evenly(vec3 c, float light, float k) {
  c *= pow(light / max(dot(c * c, vec3(0.2126, 0.7152, 0.0722)), 0.02), 0.5 * k);
  return c / max(1.0, max(max(c.r, c.g), c.b));
}
// A pure red counts as a flash far sooner than any other colour, and is held back for it: red is a rose or an ember here.
vec3 rose(vec3 c) {
  float lack = max(0.0, 0.38 * c.r * c.r - c.g * c.g - c.b * c.b);
  return vec3(c.r, sqrt(max(c.gb, vec2(0.0)) * max(c.gb, vec2(0.0)) + 0.5 * lack));
}
// How loud a note has been over the last second, the middle of it counting most, so that a beat leaves next to no
// ripple in it: light may follow it.
float lately(float x) {
  return 0.0538 * (history(x, 0.143) + history(x, 0.857)) + 0.1746 * (history(x, 0.286) + history(x, 0.714))
    + 0.2716 * (history(x, 0.429) + history(x, 0.571));
}
vec4 effect(vec2 uv) {
  vec2 p = centred(uv) * 1.3;
  float t = flow * 0.42;
  float swell = 0.28 + 0.55 * lately(0.08) * intensity;
  p += swell * 0.5 * vec2(sin(p.y * 2.1 + t), cos(p.x * 1.9 - t * 0.8));
  float v = sin(p.x * 2.8 + t)
    + sin(p.y * 3.4 - t * 1.3)
    + sin((p.x + p.y) * 2.2 + t * 0.7)
    + sin(length(p * vec2(1.3, 0.9) + vec2(sin(t * 0.3), cos(t * 0.4))) * 5.0 - t * 1.7);
  v = v * 0.25 + 0.5;
  vec3 c = rose(palette(v * 1.1 + flow * 0.03));
  c = evenly(c, 0.3, 0.25 + 0.32 * calm);
  float bands = 0.5 + 0.5 * sin(v * TAU * 3.0 + lately(0.4) * 2.0);
  c *= mix(0.72 + 0.3 * bands, 0.8 + 0.2 * bands, calm);
  // The sheen is where the folds turn fastest.
  float sheen = pow(0.5 + 0.5 * sin(v * TAU * 6.0 + t), 14.0);
  c += (1.0 - c) * (0.35 + 0.65 * c) * sheen * (0.2 + 0.5 * lately(0.75));
  vec2 m = uv - 0.5;
  c *= 1.0 - 0.9 * dot(m, m);
  return vec4(c, 1.0);
}
