/*wittyvisualizer
{
  "format": 1, "id": "sundial", "name": "Sun Dial",
  "description": "The spectrum wrapped around a disc of light: every note a ray, mirrored into a slowly turning flower.",
  "tags": ["spectrum", "radial"], "cost": 1, "motion": "gentle"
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
vec4 effect(vec2 uv) {
  vec2 p = centred(uv);
  p = rot(flow * 0.045) * p;
  float r = length(p);
  float a = atan(p.y, p.x) / TAU + 0.5;
  // Mirrored, with the low notes in four petals and the highs between them.
  float folded = abs(fract(a * 2.0) * 2.0 - 1.0);
  float rays = 64.0;
  float cell = (floor(folded * rays) + 0.5) / rays;
  float across = fract(folded * rays);
  float h = spectrum(pow(cell, 1.4));
  float low = lately(0.12), inner = 0.26 + 0.05 * low * intensity;
  float top = peak(pow(cell, 1.4)), held = mix(0.5, 0.7, calm) * lately(pow(cell, 1.4)) + mix(0.46, 0.27, calm) * top, outer = inner + 0.06 + mix(max(h, held), held, calm) * 0.72;
  float slot = smoothstep(0.1, 0.22, across) * smoothstep(0.9, 0.78, across);
  vec3 tint = rose(palette(cell * 0.7 + flow * 0.03));
  float along = clamp((r - inner) / max(outer - inner, 0.001), 0.0, 1.0);
  vec3 c = tint * slot * step(inner, r) * step(r, outer) * mix(0.66 + 0.78 * along, 0.84 + 0.3 * along, calm) * mix(1.0, 0.78, smoothstep(-0.02, 0.02, r - inner - 0.06 - min(h, held) * 0.72));
  float cap = smoothstep(0.012, 0.004, abs(r - (inner + 0.06 + top * 0.72)));
  c += (1.0 - c) * mix(tint, vec3(1.0, 0.96, 0.88), 0.4) * mix(0.8, 0.3, calm) * cap * slot * step(0.02, top);

  // The disc itself, with the sound's shape as its rim.
  float rim = inner - 0.03 + mix(0.02, 0.006, calm) * wave(folded) * intensity;
  float disc = smoothstep(rim + 0.006, rim - 0.006, r);
  c = mix(c, palette(0.08 + flow * 0.02) * (0.18 + 0.12 * calm + 0.55 * smoothstep(rim, 0.0, r) * (0.6 + 0.6 * low)), disc);
  c += palette(0.1 + flow * 0.02) * mix(0.14, 0.4, calm) * exp(-max(r - rim, 0.0) * 3.2) * (0.6 + low);
  return vec4(c, 1.0);
}
