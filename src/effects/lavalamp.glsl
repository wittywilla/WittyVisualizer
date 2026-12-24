/*wittyvisualizer
{
  "format": 1, "id": "lavalamp", "name": "Lava Lamp",
  "description": "Soft blobs that swell, merge and split as they drift, lit from below. Slow and easy on the eye.",
  "tags": ["metaballs", "calm"], "cost": 2, "motion": "gentle"
}
*/
// How loud a note has been over the last second, the middle of it counting most, so that a beat leaves next to no
// ripple in it: light may follow it.
float lately(float x) {
  return 0.0538 * (history(x, 0.143) + history(x, 0.857)) + 0.1746 * (history(x, 0.286) + history(x, 0.714))
    + 0.2716 * (history(x, 0.429) + history(x, 0.571));
}
// A pure red counts as a flash far sooner than any other colour, and is held back for it: red is a rose or an ember here.
vec3 rose(vec3 c) {
  float lack = max(0.0, 0.38 * c.r * c.r - c.g * c.g - c.b * c.b);
  return vec3(c.r, sqrt(max(c.gb, vec2(0.0)) * max(c.gb, vec2(0.0)) + 0.5 * lack));
}
vec4 effect(vec2 uv) {
  vec2 p = centred(uv);
  float field = 0.0;
  vec2 pull = vec2(0.0);
  // The blobs swell with the last second, and lean with the moment.
  float low = lately(0.08), middle = lately(0.4), top = lately(0.7);
  for (int i = 0; i < 7; i++) {
    float n = float(i);
    vec2 at = vec2(sin(flow * (0.17 + n * 0.031) + n * 2.1) * (0.35 + 0.09 * n) * aspect, sin(flow * (0.13 + n * 0.023) + n * 4.3) * 0.82);
    float size = 0.17 + 0.03 * n + 0.1 * (i < 3 ? low : i < 5 ? middle : top) * intensity;
    vec2 d = p - at;
    float w = size * size / (dot(d, d) + 0.002);
    field += w;
    pull -= d * w * w;
  }
  vec3 back = rose(palette(0.55 + flow * 0.01)) * (0.05 + 0.18 * smoothstep(1.0, -1.0, p.y));
  float body = smoothstep(0.95, 1.1, field);
  vec2 n = pull / (length(pull) + 0.001);
  float light = 0.55 + 0.45 * dot(n, normalize(vec2(0.1, -1.0))) * smoothstep(5.0, 1.5, field);
  vec3 wax = rose(palette(min(field, 2.6) * 0.14 + p.y * 0.12 + flow * 0.015));
  vec3 c = mix(back, min(wax * (0.53 + 0.76 * light), vec3(1.0)), body);
  float rim = smoothstep(0.75, 0.97, field) * (1.0 - body);
  c += wax * rim * 0.75;
  float highlight = pow(max(0.0, 1.0 - abs(field - 1.5) * 1.3), 8.0) * max(0.0, dot(n, normalize(vec2(-0.3, -0.9))));
  c += (1.0 - c) * vec3(1.0, 0.95, 0.85) * highlight * 0.3;
  return vec4(c, 1.0);
}
