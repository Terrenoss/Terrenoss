// Bandeau de titre : une ligne de braises qui couve sous le titre.
vec2 map(vec3 p) { return vec2(1.); }
vec2 rendu(vec2 p) {
  vec2 px = (p * R.y + R) * .5;
  float x = px.x / 26., y = px.y / R.y;
  float n = fbm(vec3(x * 1.6 - y * .8 + .35 * sin(u * TAU), y * 1.6 - u * 4., 5.), vec3(64, 4, 64));
  float m = fbm(vec3(x * .5, 2. + sin(u * TAU) * .4, 9.), vec3(64.));
  float b = smoothstep(R.x * .3, R.x * .62, px.x);
  float f = sat(n * 1.25 * b + m * .3 * b - y * 1.5 - .16);
  vec2 c = vec2(f * 1.2, smoothstep(.75, .42, f));
  float e = etincelles(px, 20, vec2(R.x * .45, R.x), R.y * 1.2, 21.);
  if (e > .05) c = vec2(.68, 1.);
  return c;
}
