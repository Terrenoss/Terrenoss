// CashBack et Rift : un histogramme de stats fait de piles de pièces, et la mise qui tourne au-dessus.
const float E = .15, PAS = 1.02;
float hauteur(float i) {
  float v = 4.6 + 2.2 * sin(i * 1.7 + 1.) + i * .75;
  return floor(max(v + 1.8 * sin(u * TAU + i * .9), 1.));
}
const float BZ = 2.6, BE = 2.3;
vec2 map(vec3 p) {
  vec3 mo = moellons(p.xy, vec2(.95, .48));
  float mur = BZ - p.z - .05 * smoothstep(0., .05, mo.x) - .05 * h21(mo.yz);
  float xb = p.x - .4 - BE * round((p.x - .4) / BE);
  float baie = ogive(vec2(xb, p.y), .72, 1.1);
  mur = max(mur, -max(baie, p.z - BZ - .6));
  mur = min(mur, max(abs(baie - .1) - .09, abs(p.z - BZ) - .13));
  vec2 g = abs(fract(p.xz / 1.05 + .5) - .5) * 1.05;
  vec2 d = pose(vec2(p.y + .02 * smoothstep(.05, 0., min(g.x, g.y)), 1.), vec2(mur * .85, 6.));
  vec2 ce = floor(p.xz / .62); // pièces tombées par terre
  if (h21(ce) > .45 && p.z < 2.) {
    vec2 o = (ce + .5 + .3 * (vec2(h21(ce + 3.), h21(ce + 7.)) - .5)) * .62;
    d = pose(d, vec2(cyl(p - vec3(o.x, .035, o.y), .17, .028) - .006, 2.));
  }
  float i = clamp(round(p.x / PAS), -4., 4.);
  for (float k = -1.; k <= 1.; k++) {
    float j = clamp(i + k, -4., 4.), n = hauteur(j);
    vec3 q = p - vec3(j * PAS, 0, 0);
    float y = clamp(floor(q.y / E), 0., n - 1.);
    vec3 c = q - vec3((h11(j * 7. + y) - .5) * .07, (y + .5) * E, (h11(j * 3. + y * 5.) - .5) * .07);
    float piece = cyl(c, .4, E * .5 - .012) - .008;
    d = pose(d, vec2(piece, j == 4. ? 3. : 2.));
  }
  vec3 q = p - vec3(4. * PAS, hauteur(4.) * E + .75 + .08 * sin(u * TAU * 2.), 0);
  q.xz *= rot(u * TAU * 2.);
  q.xy *= rot(PI * .5);
  float m = max(cyl(q, .42, .045) - .01, -max(length(q.xz) - .33, .03 - abs(q.y)));
  float cr = max(abs(q.y) - .05, max(abs(q.x) + abs(q.z) - .26, -9.));
  return pose(d, m < cr ? vec2(m, 2.) : vec2(cr, 3.));
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(-1.4, 2.3, -7.6), ta = vec3(.35, .85, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(.75, -.12), 4.1));
  vec2 h = marche(ro, rd, 22.);
  if (h.x < 0.) return vec2(0.);
  float vig = mix(.05, 1., smoothstep(-2.6, -.9, p.x - p.y * .5));
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.55, .75, -.5));
  float s = ombre(x + n * .01, L, 7., 12.), ao = creux(x, n);
  float k = max(dot(n, L), 0.) * s, sp = pow(max(dot(reflect(rd, n), L), 0.), 18.) * s;
  vec3 to = vec3(4. * PAS, 1.6, -.2) - x; float lueur = 1. / (.7 + .8 * dot(to, to)); // éclat rouge de la mise
  if (h.y > 5.5) return vec2((.05 + .3 * k + .55 * lueur) * ao * (.68 + .4 * h21(moellons(x.xy, vec2(.95, .48)).yz)) * vig, sat(lueur * 3. - k));
  if (h.y < 1.5) return vec2((.26 * k + .03 + .4 * lueur) * ao * vig, sat(lueur * 2. - k));
  float l = .1 * ao + .84 * k * ao + .8 * sp + .12 * max(n.x, 0.) * ao;
  return vec2(l * mix(vig, 1., step(.3, x.y)), h.y > 2.5 ? 1. : 0.);
}
