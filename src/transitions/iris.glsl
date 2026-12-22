/*wittytransition {"id": "iris", "name": "Iris", "description": "The next picture opens from the middle."} */
vec3 blend(vec2 uv, vec3 a, vec3 b, float t) {
  float r = length((uv - 0.5) * vec2(iView.z, 1.0)) / (0.5 * sqrt(iView.z * iView.z + 1.0));
  return mix(a, b, smoothstep(r, r + 0.25, t * 1.25));
}
