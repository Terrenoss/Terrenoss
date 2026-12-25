// ear (pc) : le bruit arrive en vagues, la réduction de bruit l'aplatit autour de l'égaliseur.
float vague(vec2 g) {
  float r = length(g - vec2(1.9, .2));
  float calme = smoothstep(1.5, 2.5 + .25 * sin(u * TAU), r);
  float b = sin(g.x * 1.6 - u * TAU * 2.) * .22 + sin(g.x * 2.7 + g.y * 2.1 - u * TAU * 3.) * .13 + sin(g.y * 3.3 + u * TAU) * .07;
  return b * calme;
}
// Égaliseur : huit bandes, trois rangs de points chacune, le point du haut en rouge.
const float X0 = 1.95, PX = .4, PY = .235;
float niveau(float b) {
  float v = 4.6 + 1.9 * sin(b * 1.9 + 1.) + 1.5 * sin(u * TAU * (1. + mod(b, 3.)) + b * 2.3) + .8 * sin(u * TAU * 4. + b * 4.1);
  return clamp(floor(v), 1., 8.);
}
vec2 map(vec3 p) {
  vec2 c = round(p.xz / .3);
  float d = 1e3;
  for (int k = 0; k < 4; k++) {
    vec2 g = (floor(p.xz / .3) + vec2(k & 1, k >> 1)) * .3;
    d = min(d, length(p - vec3(g.x, vague(g), g.y)) - .055);
  }
  vec2 r = vec2(d, 1.);
  float b = clamp(round((p.x - X0) / PX + 3.5), 0., 7.);
  for (float k = -1.; k <= 1.; k++) {
    float i = clamp(b + k, 0., 7.), n = niveau(i), y = clamp(round(p.y / PY - 1.), 0., n - 1.);
    r = pose(r, vec2(length(p - vec3(X0 + (i - 3.5) * PX, (y + 1.) * PY, .2)) - .108, y > n - 1.5 ? 4. : 2.));
  }
  return r;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(.4, 2.9, -6.2), ta = vec3(.1, .95, .3);
  vec3 rd = regard(ro, ta) * normalize(vec3(p, 3.1));
  vec2 h = marche(ro, rd, 13.);
  if (h.x < 0.) return vec2(0.);
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.5, .75, -.45));
  float k = max(dot(n, L), 0.);
  if (h.y < 1.5) {
    float a = abs(vague(round(x.xz / .3) * .3));
    return vec2((.3 + .75 * smoothstep(.02, .3, a)) * (.35 + .65 * k) * smoothstep(12.5, 6., h.x), smoothstep(.12, .26, a));
  }
  if (h.y > 2.5) return vec2(.34 + .5 * k, 1.);
  float sp = pow(max(dot(reflect(rd, n), L), 0.), 22.);
  return vec2(.16 + .8 * k + .5 * sp + .25 * pow(1. + dot(rd, n), 3.), 0.);
}
