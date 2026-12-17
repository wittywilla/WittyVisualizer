/*wittyvisualizer
{
  "format": 1, "id": "lissajous", "name": "Lantern Knots",
  "description": "Left against right: the stereo image drawn as a looping line of light that knots and opens with the mix.",
  "tags": ["scope", "stereo"], "cost": 2, "motion": "gentle", "feedback": true
}
*/
vec2 knot(float x) {
  // Left against a moment later on the right: loops open up even in a mono recording.
  vec2 s = vec2(waveL(x), waveR(fract(x + 0.07)));
  return rot(flow * 0.07) * (s * (1.4 + 0.8 * intensity));
}
vec4 effect(vec2 uv) {
  vec2 q = (uv - 0.5) * (0.992 - 0.01 * bass * intensity) + 0.5;
  vec3 old = prev(q).rgb * (0.88 - 0.03 * calm);
  vec3 c = old + vec3(0.002, 0.002, 0.004);
  vec2 p = centred(uv);
  vec2 a = knot(0.0);
  for (int i = 0; i < 96; i++) {
    float f = float(i + 1) / 96.0;
    vec2 b = knot(f);
    float len = length(b - a);
    float w = 0.02;
    float r = segment(p, a, b) / w;
    // A real beam spends less time on a long stroke, so it's dimmer there.
    float bright = 1.3 / (1.0 + len * 6.0) + 0.12;
    float g = max(0.0, 1.0 - r * r);
    c += palette(f * 0.8 + flow * 0.04) * bright * g * g;
    a = b;
  }
  return vec4(c, 1.0);
}
