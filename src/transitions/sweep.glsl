/*wittytransition {"id": "sweep", "name": "Sweep", "description": "The next picture sweeps in from one side."} */
vec3 blend(vec2 uv, vec3 a, vec3 b, float t) {
  return mix(a, b, smoothstep(uv.x, uv.x + 0.2, t * 1.2));
}
