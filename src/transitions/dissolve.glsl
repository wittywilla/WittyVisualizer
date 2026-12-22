/*wittytransition {"id": "dissolve", "name": "Dissolve", "description": "One picture melts into the next through soft clouds."} */
vec3 blend(vec2 uv, vec3 a, vec3 b, float t) {
  float n = 0.5 + 0.25 * sin(uv.x * 9.0 + uv.y * 4.0) + 0.25 * sin(uv.y * 13.0 - uv.x * 3.0);
  return mix(a, b, smoothstep(n, n + 0.3, t * 1.3));
}
