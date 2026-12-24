/*wittyvisualizer
{
  "format": 1, "id": "horizon", "name": "Horizon Run",
  "description": "A wireframe landscape made of the last second of sound: what you hear is at your feet, and the past rolls away to a banded sun.",
  "tags": ["spectrum", "3d", "classic"], "cost": 2, "motion": "lively"
}
*/
const float WIDE = 34.0, DEEP = 34.0;
vec3 land(float x, float row) {
  float z = 0.32 + (row / DEEP) * (row / DEEP) * 3.2;
  float h = history(abs(x / WIDE - 0.5) * 2.0 * 0.75, row / DEEP);
  return vec3((x / WIDE - 0.5) * 3.1, -0.62 + h * h * 0.8 * (0.6 + 0.6 * intensity), z);
}
// Where a point of the landscape is on the screen; "effect" stretches x by 1.25.
vec2 view(vec3 p) { return vec2(p.x / p.z, p.y / p.z + 0.26); }
float rowZ(float row) { return 0.32 + (row / DEEP) * (row / DEEP) * 3.2; }
// The light of the line a-b at the place p: soft across, with straight ends, so lines that meet make no dot.
vec3 wire(vec2 p, vec3 a, vec3 b) {
  vec2 sa = view(a), along = view(b) - sa, to = p - sa;
  float len = length(along) + 0.00001;
  float t = dot(to, along) / (len * len);
  if (t < 0.0 || t > 1.0) return vec3(0.0);
  float across = (to.x * along.y - to.y * along.x) / len / (0.0065 / max(a.z, 0.3) + 0.0012);
  float g = 1.0 - across * across;
  if (g <= 0.0) return vec3(0.0);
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
  // The wireframe. A row's lines are in a narrow band of columns at this pixel: the line across is in the
  // column the pixel is in, and a line going away only where it passes the pixel between two rows. A line is
  // under a tenth of a column wide, which NEAR allows for.
  const float NEAR = 0.12;
  vec2 q = centred(uv) / vec2(1.25, 1.0);
  for (int row = 0; row < 34; row++) {
    float fr = float(row);
    float z0 = rowZ(fr), z1 = rowZ(fr + 1.0);
    float lo = min(-0.64 / z0, -0.64 / z1) + 0.23;
    float hi = max(0.36 / z0, 0.36 / z1) + 0.29;
    if (q.y < lo || q.y > hi) continue;
    float xa = (q.x * z0 / 3.1 + 0.5) * WIDE, xb = (q.x * z1 / 3.1 + 0.5) * WIDE;
    for (int k = 0; k < 2; k++) {
      float x = floor(xa - NEAR) + float(k);
      if (x > xa + NEAR) break;
      if (x >= 0.0 && x < WIDE) c += wire(q, land(x, fr), land(x + 1.0, fr));
    }
    float last = max(xa, xb) + NEAR;
    for (int k = 0; k < 6; k++) {
      float x = ceil(min(xa, xb) - NEAR) + float(k);
      if (x > last) break;
      if (x >= 0.0 && x <= WIDE) c += wire(q, land(x, fr), land(x, fr + 1.0));
    }
  }
  return vec4(c, 1.0);
}
