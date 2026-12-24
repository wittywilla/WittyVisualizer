/*wittyvisualizer
{
  "format": 1, "id": "cascade", "name": "Cascade",
  "description": "A waterfall of sound: a second of the music laid out in light, mirrored from the middle and falling toward you.",
  "tags": ["spectrum", "waterfall"], "cost": 1, "motion": "gentle"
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
// The colour c with this much light in it, whatever its hue, so that a change of colour is no change of light.
vec3 lit(vec3 c, float light) {
  c = max(c, vec3(0.0)) + 0.001;
  c = rose(c / max(max(c.r, c.g), c.b));
  const vec3 EYE = vec3(0.2126, 0.7152, 0.0722);
  c = mix(c, vec3(1.0), clamp((light - dot(c * c, EYE)) * 1.2, 0.0, 0.6));
  return c * min(1.0, sqrt(light / dot(c * c, EYE)));
}
vec4 effect(vec2 uv) {
  float away = pow(uv.y, 1.25);
  float wide = mix(1.0, 0.55, uv.y);
  float x = abs((uv.x - 0.5) / wide) * 2.0;
  if (x > 1.0) return vec4(0.0, 0.0, 0.0, 1.0);
  float age = 1.0 - away;
  float loud = history(x * 0.92, age);
  float heat = pow(loud, 1.5);
  // The water keeps the light of the whole last second, and what is falling in it shows as colour.
  float body = smoothstep(0.05, 0.7, 0.5 * lately(x * 0.92) + 0.46 * peak(x * 0.92));
  vec3 c = lit(palette(heat * 0.8 + x * 0.1 + flow * 0.02), mix(0.51, 0.46, calm) * body * mix(0.85 + 0.15 * heat, 1.0, 0.6 * calm));
  // A thin crest where a sound began.
  float crest = smoothstep(0.08, 0.4, loud - history(x * 0.92, age + 0.025));
  c += (1.0 - c) * palette(x * 0.1 + flow * 0.02 + 0.6) * crest * mix(0.16, 0.08, calm);
  c *= smoothstep(1.0, 0.6, uv.y) * 0.75 + 0.25;
  c *= smoothstep(1.0, 0.86, x);
  // A line of light marks now.
  float now = smoothstep(0.012, 0.0, abs(uv.y - 0.985));
  c += palette(flow * 0.02) * now * 0.5;
  return vec4(c + vec3(0.006, 0.008, 0.016), 1.0);
}
