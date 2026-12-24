/*wittyvisualizer
{
  "format": 1, "id": "horizon", "name": "Horizon Run",
  "description": "A wireframe landscape made of sound: what you hear is at your feet, and the past rolls away to a banded sun.",
  "tags": ["spectrum", "3d", "classic"], "cost": 2, "motion": "lively", "feedback": true
}
*/
const float WIDE = 34.0, DEEP = 34.0;
// The ground is kept from picture to picture in a corner of this effect's own last picture, in the alpha nobody sees:
// two pixels for each place where lines meet, for sixteen bits. Column 0 is the middle. The first 35 rows are the
// music as it rolls away, the next 35 the hills made of it.
const vec2 KEPT = vec2(36.0, 70.0);
float kept(float column, float row) {
  vec2 at = vec2(column * 2.0 + 0.5, row + 0.5);
  float high = floor(prev(at / resolution).a * 255.0 + 0.5), low = prev((at + vec2(1.0, 0.0)) / resolution).a * 255.0;
  return max(high * 256.0 + low - 256.0, 0.0) / 65279.0;
}
float keep(float column, float row) {
  if (row > 34.5) {
    // Hills that come nearer at a walk, as high as the music that has got to them.
    row -= 35.0;
    float hill = noise(vec2(column * 0.45 + 7.0, row * 0.42 + time * 0.294));
    return kept(column, row) * (0.55 + 0.95 * hill) * (0.68 + 0.32 * smoothstep(0.0, 5.0, column));
  }
  // Before there is a last picture: the last second as it is.
  if (prev(vec2(0.5) / resolution).a < 0.002) return history(column / WIDE * 1.5, row / DEEP);
  // The music goes from row to row, slowly and softening on its way, so no line jumps.
  float from = 0.0;
  if (row < 0.5) {
    for (int i = 0; i < 16; i++) {
      float s = (float(i) + 0.5) / 16.0;
      from += history(column / WIDE * 1.5, s * 0.8) * (1.0 - cos(TAU * s)) / 16.0;
    }
  } else {
    from = kept(column, row - 1.0);
  }
  return mix(kept(column, row), from, 1.0 - exp(-dt * 8.0));
}
vec3 land(float x, float row) {
  float z = 0.32 + (row / DEEP) * (row / DEEP) * 3.2;
  float h = min(kept(abs(x - WIDE * 0.5), row + 35.0), 1.0);
  return vec3((x / WIDE - 0.5) * 3.1, -0.62 + h * h * 0.8 * (0.6 + 0.6 * intensity), z);
}
// Where a point of the landscape is on the screen; "effect" stretches x by 1.25.
vec2 view(vec3 p) { return vec2(p.x / p.z, p.y / p.z + 0.26); }
float rowZ(float row) { return 0.32 + (row / DEEP) * (row / DEEP) * 3.2; }
// A colour as bright as every other this makes, so the light of a line doesn't change when its colour does. A dark
// blue gets paler for it, but not so pale that it would turn grey when it's shown dimmer.
vec3 even(vec3 c) {
  c = max(c, vec3(0.0));
  float top = max(max(c.r, c.g), max(c.b, 0.001));
  c /= top;
  float low = min(min(c.r, c.g), c.b), light = dot(c * c, vec3(0.2126, 0.7152, 0.0722));
  // A pure red counts as a flash far sooner than any other colour, so red is a rose here.
  float red = c.r > 0.999 ? (0.32 - c.g * c.g - c.b * c.b) * 1.35 : 0.0;
  c = mix(c, vec3(1.0), clamp(max((0.46 - light) * 1.1, red), 0.0, 0.52));
  // Never closer to white than this.
  low = min(min(c.r, c.g), c.b);
  c = vec3(1.0) - (vec3(1.0) - c) * clamp(0.42 / max(1.0 - low, 0.001), 1.0, 5.0);
  light = dot(c * c, vec3(0.2126, 0.7152, 0.0722));
  return c * min(1.0, sqrt(0.38 / light));
}
// The line a-b at the place p, soft across and with round ends: how high it is there, and its light. Everything
// about it goes evenly from a to b, so where two lines meet they agree.
vec2 wire(vec2 p, vec3 a, vec3 b) {
  vec2 sa = view(a), along = view(b) - sa, to = p - sa;
  float t = clamp(dot(to, along) / max(dot(along, along), 0.0000001), 0.0, 1.0);
  float z = mix(a.z, b.z, t);
  float w = 0.008125 / max(z, 0.3) + 0.0012;
  to -= along * t;
  float g = max(0.0, 1.0 - dot(to, to) / (w * w));
  return vec2(mix(a.y, b.y, t) + 0.62, smoothstep(3.5, 1.0, z) * g * g);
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
  // under a seventh of a column wide, which NEAR allows for.
  const float NEAR = 0.15;
  vec2 q = centred(uv) / vec2(1.25, 1.0);
  // Lines that meet or cross add up to little more than the brightest of them, so a joint is no dot and a
  // crowd of lines no white patch: "sum" is of their squares, and "high" their mean height by those.
  float sum = 0.0, high = 0.0, top = 0.48 * (1.0 + intensity) - 0.6;
  for (int row = 0; row < 34; row++) {
    float fr = float(row);
    float z0 = rowZ(fr), z1 = rowZ(fr + 1.0);
    float lo = min(-0.64 / z0, -0.64 / z1) + 0.23;
    float hi = max(top / z0, top / z1) + 0.29;
    if (q.y < lo || q.y > hi) continue;
    float xa = (q.x * z0 / 3.1 + 0.5) * WIDE, xb = (q.x * z1 / 3.1 + 0.5) * WIDE;
    // The corners the line across lies between; a line going away starts at one of them.
    float x0 = floor(xa - NEAR);
    vec3 corner0 = land(x0, fr), corner1 = land(x0 + 1.0, fr);
    for (int k = 0; k < 2; k++) {
      float x = x0 + float(k);
      if (x > xa + NEAR) break;
      if (x >= 0.0 && x < WIDE) {
        vec2 l = k == 0 ? wire(q, corner0, corner1) : wire(q, corner1, land(x + 1.0, fr));
        float g = l.y * l.y;
        sum += g;
        high += l.x * g;
      }
    }
    float last = max(xa, xb) + NEAR;
    for (int k = 0; k < 6; k++) {
      float x = ceil(min(xa, xb) - NEAR) + float(k);
      if (x > last) break;
      if (x >= 0.0 && x <= WIDE) {
        vec2 l = wire(q, x == x0 ? corner0 : x == x0 + 1.0 ? corner1 : land(x, fr), land(x, fr + 1.0));
        float g = l.y * l.y;
        sum += g;
        high += l.x * g;
      }
    }
  }
  if (sum > 0.0) {
    // High ground has a warmer colour, and a beat warms all of it: a change of colour, not of light.
    vec3 tint = even(mix(palette(0.55 + flow * 0.015), palette(0.05 + flow * 0.015), min(smoothstep(0.02, 0.5, high / sum) + 0.25 * beat, 1.0)));
    float light = min(1.1 * sqrt(sum), 1.0);
    c = mix(c, tint, light);
  }
  float corner = 1.0;
  vec2 pixel = floor(uv * resolution);
  if (pixel.x < KEPT.x && pixel.y < KEPT.y) {
    float v = floor(clamp(keep(floor(pixel.x * 0.5), pixel.y), 0.0, 1.0) * 65279.0) + 256.0, high = floor(v / 256.0);
    corner = (mod(pixel.x, 2.0) < 0.5 ? high : v - high * 256.0) / 255.0;
  }
  return vec4(c, corner);
}
