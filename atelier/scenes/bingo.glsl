// Bingo Party : une grille de blocs. Deux équipes prennent des cases à tour de rôle, une diagonale se complète.
const float T = 1.06;
// Ordre de prise de chaque case (0 = jamais) et équipe : l'or gagne sur la diagonale.
int ordre(ivec2 c) {
  int k = c.y * 5 + c.x;
  int o[25] = int[25](1,0,4,0,8, 0,3,0,6,0, 2,0,5,0,0, 0,10,0,7,0, 0,0,12,0,9);
  return o[k];
}
float pris(ivec2 c) { int o = ordre(c); return o == 0 ? 0. : smoothstep(0., .035, u - .04 - float(o) * .046) * smoothstep(.97, .93, u - float(c.x + c.y) * .004 + .02); }
bool ligne(ivec2 c) { return c.x == c.y; }
float equipe(ivec2 c) { return ligne(c) ? 1. : 2.; }
float monte(ivec2 c) {
  float p = pris(c), v = ligne(c) ? smoothstep(.56, .62, u - float(c.x) * .015) * smoothstep(.92, .86, u) : 0.;
  return .2 * p + .7 * v;
}
vec3 repere(vec3 p, ivec2 c) {
  p -= vec3(float(c.x - 2) * T, monte(c), float(c.y - 2) * T);
  float o = float(ordre(c)), t = sat((u - .04 - o * .046) / .06);
  if (o > 0. && t < 1.) p.xy *= rot(PI * smoothstep(0., 1., t));
  return p;
}
vec2 map(vec3 p) {
  vec2 d = vec2(p.y + .62, 0.);
  vec2 g = clamp(round(p.xz / T), -2., 2.);
  for (int a = -1; a <= 1; a++) for (int b = -1; b <= 1; b++) {
    ivec2 c = ivec2(g) + ivec2(a, b) + 2;
    if (c.x < 0 || c.y < 0 || c.x > 4 || c.y > 4) continue;
    d = pose(d, vec2(boite(repere(p, c), vec3(.48), .015), 1.));
  }
  return d;
}
vec2 rendu(vec2 p) {
  float a = .62 + .1 * sin(u * TAU);
  vec3 ro = vec3(-sin(a) * 9., 7.2, -cos(a) * 9.), ta = vec3(0, .1, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(1.25, 0.), 3.7));
  vec2 h = marche(ro, rd, 30.);
  if (h.x < 0.) return vec2(0.);
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.75, .8, -.25));
  float k = max(dot(n, L), 0.) * ombre(x + n * .01, L, 6., 14.), ao = creux(x, n);
  if (h.y < .5) {
    vec2 g = x.xz / T, f = abs(fract(g + .5) - .5);
    float bl = h21(floor(g + .5)), pi = h21(floor(g * 8.));
    return vec2((.3 * k + .03) * ao * (.45 + .5 * bl + .25 * pi) * step(max(f.x, f.y), .47) * smoothstep(9., 3., length(x.xz)), 0.);
  }
  ivec2 c = ivec2(clamp(round(x.xz / T), -2., 2.)) + 2;
  vec3 q = repere(x, c), m = abs(q);
  vec2 f = m.y > max(m.x, m.z) ? q.xz : m.x > m.z ? q.zy : q.xy;
  vec2 e = floor((f + .48) / .96 * 8.);
  float gr = h21(e + vec2(c) * 9. + floor(q.y * .9)), eq = pris(c) > .5 ? equipe(c) : 0.;
  float base = eq > .5 ? .74 + .2 * gr : .24 + .26 * gr;
  // Croix ou rond gravé sur les cases prises : lisible sans la couleur.
  if (eq > .5 && m.y > max(m.x, m.z)) {
    vec2 i = abs(e - 3.5);
    bool signe = eq < 1.5 ? abs(i.x - i.y) < .6 && i.x < 3. : max(i.x, i.y) < 3. && max(i.x, i.y) > 1.2 && min(i.x, i.y) < 2.6 && !(i.x > 2. && i.y > 2.);
    if (signe) return vec2(.0 + .05 * k, 0.);
  }
  return vec2(base * (.3 * ao + .95 * k * ao), eq > 1.5 ? 1. : 0.);
}
