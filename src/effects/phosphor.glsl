/*wittyvisualizer
{
  "format": 1, "id": "phosphor", "name": "Phosphor Trace",
  "description": "An oscilloscope: the sound's own shape drawn by a glowing beam, left and right, on a lab screen that holds its afterglow.",
  "tags": ["scope", "classic"], "cost": 1, "motion": "gentle", "feedback": true
}
*/
// Light that adds up to no more than "most", in its own colour: it never goes to white, or to grey when it's dimmed.
vec3 soft(vec3 c, float most) {
  float top = max(max(c.r, c.g), max(c.b, 0.0001));
  return c * (most * (1.0 - exp(-top / most)) / top);
}
float beam(vec2 uv, float centre, float scale, float side, float px) {
  float e = 0.004;
  float a = side < 0.5 ? waveL(uv.x) : waveR(uv.x);
  float b = side < 0.5 ? waveL(uv.x + e) : waveR(uv.x + e);
  float y = centre + a * scale;
  float slope = (b - a) * scale / e / aspect;
  float d = abs(uv.y - y) / sqrt(1.0 + slope * slope);
  float w = 2.2 * px;
  return exp(-d * d / (w * w)) + 0.22 * exp(-d / (9.0 * px));
}

vec4 effect(vec2 uv) {
  float px = 1.0 / resolution.y;
  float hold = 0.89 + 0.065 * calm;
  vec3 old = prev(uv).rgb * hold;
  vec2 g = abs(fract(uv * vec2(10.0, 8.0) + 0.5) - 0.5) / vec2(10.0, 8.0);
  float grid = smoothstep(1.5 * px, 0.5 * px, min(g.x / aspect, g.y));
  vec2 fromMiddle = (uv - 0.5) * 2.0;
  float tube = 1.0 - 0.45 * dot(fromMiddle, fromMiddle);
  vec3 tint = mix(vec3(0.25, 1.0, 0.45), palette(0.2 + flow * 0.02), 0.45);
  vec3 tintR = mix(vec3(0.3, 0.75, 1.0), palette(0.6 + flow * 0.02), 0.45);
  float scale = 0.2 * (0.7 + 0.5 * intensity);
  vec3 c = tint * beam(uv, 0.70, scale, 0.0, px) + tintR * beam(uv, 0.30, scale, 1.0, px);
  c += vec3(0.05, 0.12, 0.08) * grid;
  // The glass takes a moment to light up and longer to go dark, so a jumping beam doesn't flicker.
  c = max(old, mix(old, soft(c * tube * 1.6, 1.0), mix(0.6, 0.36, calm)));
  return vec4(c + vec3(0.022, 0.066, 0.045) * (1.0 + 0.6 * calm) * (1.0 - hold), 1.0);
}
