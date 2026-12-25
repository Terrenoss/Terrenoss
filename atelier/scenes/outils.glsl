// Les outils : un médaillon par techno, logo gravé, qui se retourne quand la vague passe.
const float E = 1.;
vec3 piece(vec3 p, vec2 c) {
  p -= vec3((c.x - 4.) * E, (.5 - c.y) * E * 1.04, 0);
  float t = fract(u * 1. - c.x / 12. - c.y * .08);
  p.xz *= rot(TAU * smoothstep(0., .3, t) + .16 * sin(u * TAU + c.x));
  return p;
}
vec2 cellule(vec3 p) { return vec2(clamp(round(p.x / E + 4.), 0., 8.), clamp(round(.5 - p.y / E / 1.04), 0., 1.)); }
vec2 map(vec3 p) {
  vec2 c = cellule(p);
  vec3 q = piece(p, c).xzy;
  float d = cyl(q, .4, .035) - .012;
  d = max(d, -max(length(q.xz) - .345, .034 - abs(q.y)));
  return vec2(min(d, .55 - abs(p.x / E + 4. - c.x) + .02), 1.);
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(0, 0, -14.), rd = normalize(vec3(p, 13.3));
  float t = 13.2;
  vec2 d = vec2(1.);
  for (int i = 0; i < 90 && t < 15.; i++) { d = map(ro + rd * t); if (d.x < .001) break; t += d.x * .7; }
  if (d.x > .002) return vec2(0.);
  vec3 x = ro + rd * t, n = normale(x), L = normalize(vec3(-.45, .6, -.75));
  vec2 c = cellule(x);
  vec3 q = piece(x, c);
  float r = length(q.xy), k = max(dot(n, L), 0.), sp = pow(max(dot(reflect(rd, n), L), 0.), 9.);
  float l = .16 + .6 * k + .75 * sp;
  if (r < .345 && abs(q.z) < .06) {
    vec2 uv = q.xy / .5 * vec2(q.z < 0. ? 1. : -1., 1.);
    if (max(abs(uv.x), abs(uv.y)) < .5) {
      vec2 a = vec2((c.x + .5 + uv.x * .75) / 9., ((1. - c.y) + .5 + uv.y * .75) / 2.);
      float m = textureLod(art, a, 0.).r;
      if (m > .5) return vec2(.0, 0.);
    }
    return vec2(l, 0.);
  }
  return vec2(l * 1.25, 0.);
}
