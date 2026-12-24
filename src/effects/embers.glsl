/*wittyvisualizer
{
  "format": 1, "id": "embers", "name": "Ember Fountain",
  "description": "Thousands of sparks. A steady fountain rises from below, and every beat throws a fresh burst into the air.",
  "tags": ["particles"], "cost": 2, "motion": "lively", "feedback": true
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
vec3 spark(vec2 p, vec2 at, float size, float glow, float tone) {
  vec2 c = (p - at) / size;
  float d = max(0.0, 1.0 - dot(c, c));
  return rose(palette(tone + flow * 0.02) + vec3(0.25, 0.15, 0.05)) * glow * mix(0.9, 0.62, calm) * d * d;
}
vec4 effect(vec2 uv) {
  float loud = (lately(0.15) + lately(0.4) + lately(0.65)) / 3.0;
  vec3 old = prev(uv + vec2(0.0, -0.0012)).rgb * (0.74 + 0.08 * calm);
  vec3 c = max(old, rose(palette(0.05)) * mix(0.3, 0.6, calm) * (1.0 - uv.y) * (1.0 - uv.y) * (0.6 + 0.8 * loud));
  vec2 p = centred(uv);
  // The fountain: each spark loops on its own clock.
  for (int i = 0; i < 110; i++) {
    float f = float(i) * 9.0;
    float life = 1.5 + hash(f * 0.91) * 1.5;
    float run = time / life + hash(f * 1.37);
    float cycle = floor(run), u = fract(run);
    float s = f + cycle * 13.7;
    float where = (hash(s * 0.31) - 0.5) * 1.2 * aspect;
    float ang = (hash(s * 0.77) - 0.5) * 1.1 + 0.25 * sin(flow * 0.3 + where);
    float speed = 1.1 + 1.5 * hash(s * 1.71);
    float age = u * life;
    vec2 at = vec2(where, -1.05) + vec2(sin(ang), cos(ang)) * speed * age - vec2(0.0, 0.62 * age * age);
    at.x += 0.05 * sin(age * 3.0 + f);
    c += spark(p, at, 0.02 + 0.018 * hash(f * 3.3), (1.0 - u) * (0.55 + 0.9 * loud), hash(f * 0.17) * 0.35 + u * 0.3);
  }
  // The bursts: the last four beats, each from its own place.
  for (int b = 0; b < 4; b++) {
    float age = iBeats[b];
    if (age > 4.0) continue;
    float id = beatCount - float(b);
    vec2 centre = (vec2(hash(id * 3.17 + seed), hash(id * 7.31 + seed)) - 0.5) * vec2(1.5 * aspect, 1.2);
    float slow = (1.0 - exp(-age * 2.4)) / 2.4;
    // It opens before it is bright, so a burst begins as sparks and not as a flash.
    float glow = exp(-age * 1.8) * (0.4 + 0.65 * intensity) * smoothstep(0.0, 0.3, age);
    for (int k = 0; k < 28; k++) {
      float f = float(k) * 7.0;
      float ang = hash(f * 1.13 + id) * TAU;
      float speed = 0.35 + 1.25 * hash(f * 2.11 + id);
      vec2 at = centre + vec2(cos(ang), sin(ang)) * speed * slow - vec2(0.0, 0.3 * age * age);
      c += spark(p, at, 0.02 + 0.016 * hash(f), glow, hash(id * 0.61) + age * 0.15);
    }
  }
  // Where sparks lie on each other they keep their colour.
  return vec4(c / max(1.0, max(max(c.r, c.g), c.b)), 1.0);
}
