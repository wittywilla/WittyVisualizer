/*wittyvisualizer
{
  "format": 1, "id": "prism", "name": "Prism Wheel",
  "description": "A kaleidoscope: shards of colour folded into a wheel that gains and loses sides as the song moves on.",
  "tags": ["kaleidoscope"], "cost": 2, "motion": "lively", "feedback": true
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
  vec2 p = centred(uv);
  float r = length(p);
  float sides = 6.0 + 2.0 * mod(floor(beatCount / 16.0), 4.0);
  float slice = TAU / sides;
  float a = mod(atan(p.y, p.x) + flow * 0.09, slice);
  a = abs(a - slice * 0.5);
  vec2 k = vec2(cos(a), sin(a)) * r;
  vec2 m = rot(flow * 0.11) * k;

  float n = fbm(m * 1.9 + vec2(flow * 0.17, -flow * 0.05));
  float facets = abs(fract(n * 4.5 + 0.08 * bass * intensity) - 0.5) * 2.0;
  vec3 c = rose(palette(n * 1.4 + r * 0.25 + flow * 0.035)) * smoothstep(0.15, 0.85, facets);
  c *= (0.66 + 0.12 * calm) + 0.9 * lately(0.4) * intensity;

  c = mix(c, evenly(c, 0.1, 0.55), calm);
  // A line of the spectrum runs along the fold of each slice.
  float along = fract(r * 0.75 - flow * 0.05);
  float heard = lately(along);
  c += rose(palette(r * 0.5 + flow * 0.05 + 0.3)) * heard * heard * smoothstep(0.1, 0.0, k.y) * 1.2;

  vec2 q = k * vec2(0.5 / aspect, 0.5) * (0.97 - 0.02 * bass * intensity) + 0.5;
  vec3 old = prev(q).rgb * 0.84;
  c = max(c, old);
  return vec4(c * smoothstep(1.7, 0.5, r), 1.0);
}
