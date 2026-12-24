/*wittyvisualizer
{
  "format": 1, "id": "lissajous", "name": "Lantern Knots",
  "description": "Left against right: the stereo image drawn as a looping line of light that knots and opens with the mix.",
  "tags": ["scope", "stereo"], "cost": 2, "motion": "gentle", "feedback": true
}
*/
// Light that adds up to no more than "most", in its own colour: it never goes to white, or to grey when it's dimmed.
vec3 soft(vec3 c, float most) {
  float top = max(max(c.r, c.g), max(c.b, 0.0001));
  return c * (most * (1.0 - exp(-top / most)) / top);
}
// A pure red counts as a flash far sooner than any other colour, and is held back for it: red is a rose or an ember here.
vec3 rose(vec3 c) {
  float lack = max(0.0, 0.38 * c.r * c.r - c.g * c.g - c.b * c.b);
  return vec3(c.r, sqrt(max(c.gb, vec2(0.0)) * max(c.gb, vec2(0.0)) + 0.5 * lack));
}
vec2 knot(float x) {
  // Left against a moment later on the right: loops open up even in a mono recording.
  vec2 s = vec2(waveL(x), waveR(fract(x + 0.07)));
  return rot(flow * 0.07) * (s * (1.4 + 0.8 * intensity));
}
vec4 effect(vec2 uv) {
  vec2 q = (uv - 0.5) * (0.992 - 0.01 * bass * intensity) + 0.5;
  float hold = 0.955 + 0.01 * calm;
  vec3 old = prev(q).rgb * hold;
  // Strokes that cross add up to little more than the brightest of them, in their own colours.
  vec3 light = vec3(0.0);
  float sum = 0.0;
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
    float s = bright * g * g;
    sum += s * s;
    light += rose(palette(f * 0.8 + flow * 0.04)) * s * s;
    a = b;
  }
  // The beam warms the glass over a few pictures, so a knot that jumps doesn't flicker.
  light = max(old, mix(old, soft(light / sqrt(max(sum, 0.0001)) * 3.2, 1.0), mix(0.7, 0.55, calm)));
  return vec4(light + vec3(0.02, 0.02, 0.04) * (1.0 - hold), 1.0);
}
