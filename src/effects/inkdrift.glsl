/*wittyvisualizer
{
  "format": 1, "id": "inkdrift", "name": "Ink Drift",
  "description": "Each picture is made from the last, pulled inward and stirred, so a ring of sound leaves trails of ink that curl away.",
  "tags": ["feedback", "warp", "classic"], "cost": 2, "motion": "gentle", "feedback": true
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
  vec2 p = (uv - 0.5) * vec2(aspect, 1.0);
  float push = bass * intensity;
  vec2 stir = vec2(noise(p * 3.0 + vec2(flow * 0.14, 3.0)), noise(p * 3.0 + vec2(9.0, -flow * 0.12))) - 0.5;
  vec2 q = p * (1.012 + 0.012 * push);
  q = rot(0.012 + 0.016 * mid * intensity) * q + stir * (0.006 + 0.012 * level);
  vec3 old = prev(q / vec2(aspect, 1.0) + 0.5).rgb;
  // It dries evenly, in its own colour.
  old *= max(0.0, mix(0.9975, 0.9992, calm) - 0.001 / max(max(old.r, old.g), max(old.b, 0.002)));

  float high = lately(0.7), loud = 0.6 * lately(0.2) + 0.4 * high;
  float at = atan(p.y, p.x) / TAU + 0.5;
  float shape = sin(at * PI);
  float ring = 0.34 + 0.04 * beat + mix(0.115, 0.06, calm) * wave(at) * shape * intensity;
  float d = abs(length(p) - ring);
  vec3 ink = rose(palette(at * 0.5 + flow * 0.05)) * smoothstep(0.014, 0.003, d) * (1.0 + 0.95 * loud) * mix(1.0, 1.35, calm);
  // A wider, slower ring at the edge, led by the highs, feeds the outer part of the swirl.
  float outerAt = 0.72 + 0.04 * sin(at * TAU * 3.0 + flow) + mix(0.1, 0.07, calm) * waveR(at) * shape * intensity;
  ink = max(ink, rose(palette(at * 0.5 + flow * 0.05 + 0.33)) * smoothstep(0.01, 0.002, abs(length(p) - outerAt)) * (1.3 + 1.8 * high));
  // Ink soaks in over a few pictures, so the ring trembles without flickering.
  return vec4(max(old, mix(old, ink, mix(0.3, 0.24, calm))), 1.0);
}
