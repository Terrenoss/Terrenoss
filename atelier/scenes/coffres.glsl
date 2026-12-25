// Randomiseur d'Ocarina of Time : trois coffres s'ouvrent, leurs trésors changent de place, puis se referment.
// Les coffres sont clos au raccord : la boucle n'a pas à remettre les objets dans l'ordre.
const float E = 1.75, FOND = 2.3;
float ouvre() { return smoothstep(.05, .15, u) * smoothstep(.95, .87, u); }
float sort() { return smoothstep(.12, .27, u) * smoothstep(.88, .76, u); }
vec3 tresor(float i) { // du coffre i au coffre suivant ; le dernier revient au premier en passant devant
  float t = smoothstep(.3, .72, u), x = i < 1.5 ? i + t : mix(2., 0., t), a = sin(t * PI);
  return vec3((x - 1.) * E, .42 + 1.35 * sort() + (i < 1.5 ? .16 : -.12) * a, .1 + (i < 1.5 ? .35 : -1.) * a);
}
vec2 objet(vec3 q, float i) {
  q.xz *= rot(u * TAU * 3. + i * 1.3);
  if (i < .5) { // rubis
    vec3 a = abs(q);
    float c = max(a.x * .8 + a.y * .52, a.x) - .25;
    return vec2(max(max(c, a.y - .46), a.z + max(a.x, a.y * .55) * .55 - .24) * .7, 3.);
  }
  if (i < 1.5) { // cœur
    vec2 h = vec2(abs(q.x), q.y + .08);
    float d = h.y + h.x > .42 ? length(h - vec2(.17, .25)) - .235 : max((h.x + abs(h.y) * .0 - h.y * .95 - .27) * .72, h.y - .42);
    return vec2(max(d, abs(q.z) + .5 * max(d + .2, 0.) - .13) * .7, 4.);
  }
  float d = tore(q.xzy - vec3(0, 0, .26), .15, .05); // clé du boss
  d = min(d, capsule(q, vec3(0, .1, 0), vec3(0, -.42, 0), .045));
  d = min(d, boite(q - vec3(.12, -.36, 0), vec3(.11, .035, .03), .01));
  d = min(d, boite(q - vec3(.1, -.22, 0), vec3(.08, .035, .03), .01));
  return vec2(d, 3.);
}
vec2 coffre(vec3 p) {
  const vec3 B = vec3(.62, .3, .4);
  float o = ouvre() * 1.5;
  vec3 q = p - vec3(0, B.y, 0);
  float caisse = max(boite(q, B, .03), -boite(q - vec3(0, .2, 0), B - vec3(.07, .1, .07), .01));
  vec3 c = p - vec3(0, B.y * 2., B.z); c.yz *= rot(-o); c.z += B.z;
  float dos = max(max(max(length(c.yz * vec2(1.12, 1.)) - B.z, -c.y), abs(c.x) - B.x), -max(length(c.yz * vec2(1.12, 1.)) - B.z + .07, abs(c.x) - B.x + .07)) * .85;
  vec2 d = pose(vec2(caisse, boite(q - vec3(0, .2, 0), B - vec3(.055, .085, .055), .01) < 0. ? 5. : 1.), vec2(dos, 1.));
  // Ferrures : cornières, bandeau, serrure.
  float xf = min(abs(abs(p.x) - B.x + .05), abs(abs(p.x) - .2)) - .055;
  d = pose(d, vec2(max(max(boite(q, B + .025, .03), -boite(q - vec3(0, .2, 0), B - vec3(.05, .1, .05), .01)), min(xf, abs(q.y - .24) - .05)), 2.));
  d = pose(d, vec2(max(max(max(length(c.yz * vec2(1.12, 1.)) - B.z - .025, -c.y), abs(c.x) - B.x - .02) * .85, max(min(xf, abs(c.y - .03) - .045), -max(length(c.yz * vec2(1.12, 1.)) - B.z + .05, abs(c.x) - B.x + .05))), 2.));
  d = pose(d, vec2(boite(c - vec3(0, .0, -B.z - .03), vec3(.1, .13, .04), .02), 3.));
  return d;
}
vec2 map(vec3 p) {
  vec3 m = moellons(p.xy, vec2(.9, .46));
  float mur = FOND - p.z - .05 * smoothstep(.0, .05, m.x) - .05 * h21(m.yz);
  float i = clamp(round(p.x / E), -1., 1.), xl = p.x - i * E;
  mur = max(mur, -max(ogive(vec2(xl, p.y), .6, 1.35), p.z - FOND - .5));
  float cadre = max(abs(ogive(vec2(xl, p.y), .68, 1.35)) - .07, abs(p.z - FOND + .02) - .1);
  vec2 g = abs(fract(p.xz / .95 + .5) - .5) * .95;
  float sol = p.y + .025 * smoothstep(.05, .0, min(g.x, g.y));
  vec2 d = pose(vec2(min(mur, cadre) * .8, 0.), vec2(sol, 6.));
  // Marche sous les coffres, colonnes et vasques entre les niches.
  d = pose(d, vec2(boite(p - vec3(0, .06, .55), vec3(2.75, .06, .95), .02), 7.));
  float xc = clamp(round(p.x / E - .5), -2., 1.) + .5;
  vec3 k = p - vec3(xc * E, 0, FOND - .12);
  d = pose(d, vec2(min(cyl(k - vec3(0, 1.4, 0), .13, 1.4), min(cyl(k - vec3(0, .12, 0), .22, .12), cyl(k - vec3(0, 2.62, 0), .22, .1))), 7.));
  d = pose(d, vec2(max(length(k - vec3(0, 1.56, -.32)) - .16, k.y - 1.58), 2.));
  vec3 q = p - vec3(i * E, .12, .45);
  float b = boite(q - vec3(0, .7, .1), vec3(.75, .8, .8), 0.);
  d = pose(d, b > .4 ? vec2(b, 1.) : coffre(q));
  for (float j = 0.; j < 3.; j++) {
    vec3 t = p - tresor(j) - vec3(0, .12, .35);
    float r = length(t) - .62;
    d = pose(d, r > .3 ? vec2(r, 3.) : objet(t, j));
  }
  return d;
}
vec2 rendu(vec2 p) {
  vec2 px = (p * R.y + R) * .5;
  vec3 ro = vec3(-.5, 2.05, -7.4), ta = vec3(0, 1.22, .4);
  const vec2 C = vec2(.98, 0.); const float F = 4.15;
  mat3 M = regard(ro, ta);
  vec3 rd = M * normalize(vec3(p - C, F));
  vec2 h = marche(ro, rd, 14.);
  vec2 c = vec2(0.);
  float o = ouvre(), tm = h.x > 0. ? h.x : 14.;
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.55, .8, -.6));
    float ao = creux(x, n), k = max(dot(n, L), 0.) * ombre(x + n * .02, L, 6., 12.);
    float feu = 0., tr = 0.;
    for (float j = -2.; j < 2.; j++) { // vasques
      vec3 b = vec3((j + .5) * E, 1.9, FOND - .6) - x; float r2 = dot(b, b);
      feu += (max(dot(n, normalize(b)), 0.) + .15) / (.5 + r2 * 2.2) * vacille(j * 2.);
    }
    for (float j = -1.; j < 2.; j++) { // lumière qui sort des coffres
      vec3 b = vec3(j * E, .95, .35) - x; float r2 = dot(b, b);
      tr += o * (max(dot(n, normalize(b)), 0.) + .1) / (.4 + r2 * 2.4);
    }
    float sp = pow(max(dot(reflect(rd, n), L), 0.), 18.);
    float m = h.y, l = .05 * ao + .3 * k * ao + (.62 * feu + .75 * tr) * ao, rg = sat(feu * 1.1 - tr * 1.6 - k * .5) * .75;
    if (m < .5) { vec3 b = moellons(x.xy, vec2(.9, .46)); l *= .62 + .4 * h21(b.yz + 3.); }
    else if (m < 1.5) { l = min(l, x.y > .8 && o > .3 ? .34 + .22 * k : .62) * (.72 + .25 * step(.12, fract(x.y * 7.))); rg *= .4; }
    else if (m < 2.5) { l = l * 1.35 + .1 + .5 * sp; rg = 0.; }
    else if (m < 3.5) { l = .3 + .55 * k + .3 * max(dot(n, vec3(-.3, .3, -.9)), 0.) + .8 * sp; rg = 0.; }
    else if (m < 4.5) { l = .36 + .28 * max(dot(n, vec3(-.4, .5, -.76)), 0.) + .9 * pow(sp, 2.); rg = sp > .8 ? 0. : 1.; }
    else if (m < 5.5) { l = o * 1.1; rg = 0.; }
    else if (m < 6.5) { l *= .8 + .35 * h21(floor(x.xz / .95 + .5)); }
    c = vec2(l, rg);
  }
  // Rayons au-dessus des coffres ouverts, et flammes des vasques.
  for (float j = -1.; j < 2.; j++) {
    float t = (.8 - ro.z) / rd.z; if (t > tm + .5) continue;
    vec3 x = ro + rd * t; float y = x.y - .7;
    float r = smoothstep(.5 + y * .16, .1, abs(x.x - j * E)) * smoothstep(0., .1, y) * exp(-y * .8) * o;
    c.x += r * (.2 + .14 * sin(x.x * 22. + sin(u * TAU) * 3. + j)); c.y *= 1. - r;
  }
  for (float j = -2.; j < 2.; j++) {
    vec3 w = transpose(M) * (vec3((j + .5) * E, 1.7, FOND - .44) - ro);
    vec2 f = torche((p - C - w.xy / w.z * F) * w.z / F / .46, j * 7. + 20.);
    if (f.x > 0. && w.z < tm + .5) c = f;
  }
  c.x *= mix(.06, 1., smoothstep(-.95, .1, p.x));
  float e = etincelles(px, 26, vec2(R.x * .42, R.x), R.y * 1.05, 5.);
  if (e > .05) c = vec2(.68, 1.);
  return c;
}
