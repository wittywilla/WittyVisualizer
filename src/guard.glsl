// The flash guard, as two passes the app runs on every picture before it reaches the screen.
// Flashing can harm people with photosensitive epilepsy, so no effect can get around it.
//
// "guard" looks at the picture in a few tiles of the screen (a target of 8 x 5 pixels,
// rgba8), and for each tile remembers how bright that tile has lately been at its darkest.
// It lets a tile rise above that only by a small step, and lets the memory itself climb
// only slowly. So a repeated swing of the picture's brightness, however the music or the
// effect try to make it, can't be both large and quick:
//
//   swing within any 1/3 second <= dead band + rise / 3 < 0.1 of relative luminance
//
// and 0.1 is the size below which WCAG 2.3.1 doesn't count a change as a flash at all.
// The same sums are FlashGuard in witty-visualizer-core.
//
// Output: r, g = the tile's remembered brightness to 16 bits, b = gain for "present".
// iGuardP = (dt, dead band, rise per second, 0); the app picks the standard or the calm limits.

float flashMetric(vec3 srgb) {
  vec3 c = pow(max(srgb, vec3(0.0)), vec3(2.2));
  float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
  // WCAG treats saturated red as worse: a change of 20/320 in R - G - B is a flash.
  float sum = c.r + c.g + c.b;
  float red = sum > 0.0 && c.r / sum >= 0.8 ? (c.r - c.g - c.b) * 1.6 : 0.0;
  return max(lum, red);
}

vec4 shade_guard(vec2 uv) {
  vec2 tile = vec2(8.0, 5.0);
  vec3 sum = vec3(0.0);
  for (int y = 0; y < 3; y++) {
    for (int x = 0; x < 4; x++) {
      // Fixed places within a tile, so a still picture measures still.
      vec2 f = vec2(float(x) + (y == 1 ? 0.75 : 0.25), float(y) + 0.5) / vec2(4.0, 3.0);
      sum += WV_TEX_LOD(iPicture, WV_RT((floor(uv * tile) + f) / tile)).rgb;
    }
  }
  float cur = flashMetric(sum / 12.0);
  vec4 was = WV_TEX_NEAR(iGuard, WV_RT(uv));
  float memory = (was.r * 255.0 * 256.0 + was.g * 255.0) / 65535.0;
  memory = min(cur, memory + iGuardP.z * iGuardP.x);
  float allowed = memory + iGuardP.y;
  // A plain limit: smoothing this would itself make the picture swing.
  float gain = cur > allowed ? allowed / cur : 1.0;
  float m = floor(memory * 65535.0 + 0.5);
  return vec4(floor(m / 256.0) / 255.0, mod(m, 256.0) / 255.0, gain, 1.0);
}

vec4 shade_present(vec2 uv) {
  vec3 c = WV_TEX_LOD(iPicture, WV_RT(uv)).rgb;
  float gain = WV_TEX_NEAR(iGuard, WV_RT(uv)).b;
  // The gain is for light, and these colours are as the screen shows them.
  return vec4(c * pow(gain, 1.0 / 2.2), 1.0);
}
