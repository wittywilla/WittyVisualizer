/*wittyvisualizer
{
  "format": 1, "id": "horizon", "name": "Horizon Run",
  "description": "A wireframe landscape made of the last second of sound: what you hear is at your feet, and the past rolls away to a banded sun.",
  "tags": ["spectrum", "3d", "classic"], "cost": 3, "motion": "lively"
}
*/
const float WIDE = 34.0, DEEP = 34.0;
vec3 land(float x, float row) {
  float z = 0.32 + (row / DEEP) * (row / DEEP) * 3.2;
  float h = history(abs(x / WIDE - 0.5) * 2.0 * 0.75, row / DEEP);
  return vec3((x / WIDE - 0.5) * 3.1, -0.62 + h * h * 0.8 * (0.6 + 0.6 * intensity), z);
}
// Where a point of the landscape is on the screen, in centred coordinates.
vec2 scr(vec3 p) { return vec2(p.x / p.z * 1.25, p.y / p.z + 0.26); }
float rowZ(float row) { return 0.32 + (row / DEEP) * (row / DEEP) * 3.2; }
// Adds the line a-b to the picture where the pixel p is near it.
vec3 wire(vec2 p, vec3 a, vec3 b) {
  float w = 0.0065 / max(a.z, 0.3) + 0.0012;
  float r = segment(p, scr(a), scr(b)) / w;
  float g = max(0.0, 1.0 - r * r);
  float high = (a.y + b.y) * 0.5 + 0.62;
  vec3 tint = mix(palette(0.55 + flow * 0.015), palette(0.05 + flow * 0.015) + 0.3, smoothstep(0.02, 0.5, high));
  return tint * 1.15 * smoothstep(3.5, 1.0, a.z) * g * g;
}
vec4 effect(vec2 uv) {
  float sky = uv.y - 0.63;
  vec3 c = mix(vec3(0.015, 0.02, 0.05), palette(0.62 + flow * 0.015) * 0.42, exp(-abs(sky) * 7.0));
  if (sky < 0.0) c *= 0.3;
  vec2 p = (uv - vec2(0.5, 0.74)) * vec2(aspect, 1.0);
  float r = length(p), size = 0.17 + 0.02 * bass * intensity;
  float bands = step(0.0, sin(p.y * 92.0 + time * 1.2) + (p.y + 0.05) * 18.0);
  vec3 sun = mix(vec3(1.0, 0.86, 0.45), palette(0.02 + flow * 0.015) + 0.1, smoothstep(0.12, -0.15, p.y));
  float disc = smoothstep(size + 0.004, size - 0.004, r) * bands * step(0.0, sky);
  c = mix(c, sun, disc);
  c += sun * 0.09 * exp(-r * 4.5) * step(0.0, sky);
  // The wireframe: only the rows and columns near this pixel are looked at.
  vec2 q = centred(uv);
  for (int row = 0; row < 34; row++) {
    float fr = float(row);
    float z0 = rowZ(fr), z1 = rowZ(fr + 1.0);
    float lo = min((-0.62 - 0.02) / z0, (-0.62 - 0.02) / z1) + 0.26 - 0.03;
    float hi = max(0.36 / z0, 0.36 / z1) + 0.26 + 0.03;
    if (q.y < lo || q.y > hi) continue;
    float xa = (q.x / 1.25 * z0 / 3.1 + 0.5) * WIDE, xb = (q.x / 1.25 * z1 / 3.1 + 0.5) * WIDE;
    float first = floor(min(xa, xb)) - 1.0;
    for (int k = 0; k < 4; k++) {
      float x = first + float(k);
      if (x < 0.0 || x >= WIDE) continue;
      c += wire(q, land(x, fr), land(x + 1.0, fr));
    }
    for (int k = 0; k < 5; k++) {
      float x = first + float(k);
      if (x < 0.0 || x > WIDE) continue;
      c += wire(q, land(x, fr), land(x, fr + 1.0));
    }
  }
  return vec4(c, 1.0);
}
