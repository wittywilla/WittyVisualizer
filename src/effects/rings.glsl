/*wittyvisualizer
{
  "format": 1, "id": "rings", "name": "Aurora Rings",
  "description": "Glowing rings that swell with the bass and ripple outward in the colours of the theme. Slow and soft.",
  "tags": ["calm", "rings"], "cost": 2, "motion": "gentle"
}
*/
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
// Light that adds up to no more than "most", in its own colour: it never goes to white, or to grey when it's dimmed.
vec3 soft(vec3 c, float most) {
  float top = max(max(c.r, c.g), max(c.b, 0.0001));
  return c * (most * (1.0 - exp(-top / most)) / top);
}
vec4 effect(vec2 uv) {
  vec2 p = centred(uv);
  float r = length(p);
  float a = atan(p.y, p.x);
  vec3 c = mix(vec3(0.01, 0.01, 0.03), vec3(0.03, 0.02, 0.07), smoothstep(1.1, 0.0, r));
  float low = lately(0.06), middle = lately(0.3), top = lately(0.55);
  vec3 light = vec3(0.0);
  float sum = 0.0;
  for (int i = 0; i < 6; i++) {
    float n = float(i) / 6.0;
    float radius = 0.16 + n * 0.17 + 0.05 * low * intensity + 0.012 * sin(flow * 0.3 + n * 6.0);
    float wobble = 0.012 * sin(a * (3.0 + float(i)) + flow * (0.25 + n * 0.2)) * (0.4 + middle * intensity);
    float d = abs(r - radius - wobble);
    float glow = exp(-d * d * 700.0) + 0.35 * exp(-d * 18.0) * 0.25;
    float heard = n < 0.4 ? mix(low, middle, n * 2.5) : mix(middle, top, (n - 0.4) * 2.5);
    // Where rings cross, the brighter one lies on top in its own colour, so the weave shows without extra light.
    float g = glow * (0.5 + 1.1 * heard * intensity);
    sum += g * g;
    light += rose(palette(0.3 + n * 0.75 + flow * 0.01)) * g * g;
  }
  c += soft(light / sqrt(max(sum, 0.000001)) * 6.0, 0.95);
  return vec4(c, 1.0);
}
