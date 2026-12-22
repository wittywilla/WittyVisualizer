/*wittyvisualizer
{
  "format": 1, "id": "warpstars", "name": "Warp Field",
  "description": "A starfield in three dimensions. The stars stretch into streaks when the bass pushes, and turn slowly around you.",
  "tags": ["starfield", "classic"], "cost": 2, "motion": "lively", "feedback": true
}
*/
vec4 effect(vec2 uv) {
  vec3 old = prev(uv).rgb * (0.62 + 0.1 * calm);
  vec2 p = centred(uv);
  float haze = fbm(rot(flow * 0.02) * p * 1.1 + flow * 0.015);
  vec3 c = max(old, palette(0.55 + flow * 0.012) * pow(haze, 3.0) * 0.17);
  float stretch = 0.012 + 0.05 * bass * intensity + 0.03 * beat;
  mat2 turn = rot(flow * 0.04);
  for (int i = 0; i < 160; i++) {
    float f = float(i) * 6.875;
    vec2 xy = turn * ((vec2(hash(f * 1.31), hash(f * 2.77)) - 0.5) * 2.4);
    float z = max(fract(hash(f * 0.73) - flow * 0.14), 0.002);
    vec2 head = 0.6 * xy / max(z, 0.02), tail = 0.6 * xy / max(z + stretch, 0.02);
    float w = (0.004 + 0.009 * (1.0 - z)) * (1.0 + 0.5 * treble);
    float r = segment(p, tail, head) / w;
    float near = smoothstep(1.0, 0.72, z);
    float g = max(0.0, 1.0 - r * r);
    c += mix(vec3(1.0), palette(f * 0.013 + flow * 0.02), 0.8) * near * (0.6 + 0.8 * level) * g * g;
  }
  return vec4(c, 1.0);
}
