/*wittyvisualizer
{
  "format": 1, "id": "hearth", "name": "Hearth",
  "description": "A pixel fire in the old demo style, fed from below by the music: bass burns in the middle, and the highs at the edges.",
  "tags": ["fire", "feedback", "classic"], "cost": 1, "motion": "gentle", "feedback": true
}
*/
// A pure red counts as a flash far sooner than any other colour, and is held back for it: red is a rose or an ember here.
vec3 rose(vec3 c) {
  float lack = max(0.0, 0.38 * c.r * c.r - c.g * c.g - c.b * c.b);
  return vec3(c.r, sqrt(max(c.gb, vec2(0.0)) * max(c.gb, vec2(0.0)) + 0.5 * lack));
}
// How loud a note has been over the last second, the middle of it counting most, so that a beat leaves no ripple
// in it: light may follow it.
float lately(float x) {
  return 0.0246 * (history(x, 0.125) + history(x, 0.875)) + 0.0621 * (history(x, 0.208) + history(x, 0.792))
    + 0.1055 * (history(x, 0.292) + history(x, 0.708)) + 0.143 * (history(x, 0.375) + history(x, 0.625))
    + 0.1648 * (history(x, 0.458) + history(x, 0.542));
}
vec4 effect(vec2 uv) {
  // Tongues that climb at their own pace, so a sudden sound doesn't go up as one flat line.
  float rise = dt * 0.62 * (0.45 + 1.1 * noise(vec2(uv.x * 11.0 + 3.0, uv.y * 3.0 - time * 1.3)));
  vec2 cell = 1.0 / resolution;
  float sway = (noise(vec2(uv.x * 12.0, uv.y * 7.0 - time * 1.6)) - 0.5) * 0.008;
  vec2 q = vec2(uv.x + sway, uv.y - rise);
  float heat = prev(q).a * 0.5
    + prev(q + vec2(cell.x * 2.0, 0.0)).a * 0.17
    + prev(q - vec2(cell.x * 2.0, 0.0)).a * 0.17
    + prev(q - vec2(0.0, cell.y * 2.0)).a * 0.16;
  float cool = (mix(0.5, 0.8, calm) + mix(1.3, 0.65, calm) * noise(vec2(uv.x * 28.0, uv.y * 18.0 - time * 3.0))) * dt * 0.86;
  heat = max(0.0, heat - cool * (0.6 + uv.y * 1.3));
  // The fuel: what's playing, with the lows in the middle.
  float fromMiddle = abs(uv.x - 0.5) * 2.0;
  // The fire burns as high as the last second was loud; the moment itself only makes it lick.
  float glow = lately(fromMiddle * 0.85), lick = spectrum(fromMiddle * 0.85) - glow;
  float fuel = (glow + mix(0.25, 0.1, calm) * lick) * (0.9 + 0.35 * noise(vec2(uv.x * 40.0, time * 5.0))) * (0.72 + 0.75 * intensity);
  fuel = max(fuel, 0.12 * noise(vec2(uv.x * 14.0, time)));
  heat = mix(heat, max(heat, fuel), smoothstep(0.03, 0.0, uv.y));
  // Tongues of deeper and paler orange climb through the fire: too fine to change how much light a part of it gives.
  float bend = noise(vec2(uv.x * 9.0, uv.y * 5.0 - time * 1.1));
  float tongue = noise(vec2(uv.x * 24.0 + bend * 3.0, uv.y * 4.5 - time * 1.5 + bend));
  float hot = heat + (tongue - 0.5) * 0.62 * smoothstep(0.25, 0.5, heat);
  // Black, through a colour of the moment, to orange and amber. White-hot would be grey when the light is held
  // back, and so much deep red counts as flashing that the fringe is kept thin and warm.
  vec3 tint = rose(mix(vec3(0.9, 0.34, 0.08), palette(0.05 + flow * 0.01), 0.15));
  vec3 c = tint * smoothstep(0.03, 0.3, heat);
  c = mix(c, vec3(1.0, 0.6, 0.15), smoothstep(0.2, 0.46, heat));
  c = mix(c, vec3(0.95, 0.53, 0.18), 0.9 * smoothstep(0.42, 0.16, hot) * smoothstep(0.25, 0.5, heat));
  c = mix(c, vec3(1.0, 0.8, 0.33), smoothstep(0.42, 0.95, hot));
  // The fire's light on the wall behind it.
  c = max(c, vec3(1.0, 0.6, 0.24) * (mix(0.27, 0.36, calm) + 0.5 * lately(0.25)) * exp(-uv.y * mix(2.5, 2.0, calm)));
  return vec4(c, heat);
}
