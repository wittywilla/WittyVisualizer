/*wittytransition {"id": "fade", "name": "Fade", "description": "One picture fades into the next."} */
vec3 blend(vec2 uv, vec3 a, vec3 b, float t) {
  return mix(a, b, t);
}
