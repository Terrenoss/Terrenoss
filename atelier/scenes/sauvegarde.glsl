// Randomiseur de Resident Evil Requiem : une salle de sauvegarde. À chaque coupure de courant, les objets changent
// de place et la porte change d'occupant. Tout bouge dans le noir : la boucle se referme sans raccord visible.
const float FOND = 2.6, PX = .6;
const float LX = -.3; // lampe
float phase() { return floor(u * 3.); }
float temps() { return fract(u * 3.); }
float courant() { // lampe : s'allume, hésite une fois, faiblit avant la coupure
  float t = temps();
  if (t < .05 || t > .95) return 0.;
  return (t < .13 ? .75 : t < .21 ? .3 : t > .87 ? .45 : 1.) * (.97 + .03 * sin(t * TAU * 6.));
}
float secours() { float t = temps(); return t < .035 || t > .965 ? 0. : .85 + .15 * sin(u * TAU * 3.); }

float rodeur(vec3 p, float pres) { // silhouette à contre-jour, penchée, un bras qui se tend quand elle est proche
  float b = sin(u * TAU * 3.) * .05;
  p.xy *= rot(-.05 + b * smoothstep(0., 1.6, p.y));
  float d = length((p - vec3(.07, 1.6, -.04)) * vec3(1.12, .92, 1.)) - .125;
  d = smin(d, capsule(p, vec3(.04, 1.42, 0), vec3(.06, 1.52, 0), .055), .05);
  d = smin(d, capsule(p, vec3(-.17, 1.36, 0), vec3(.19, 1.3, 0), .075), .08);
  d = smin(d, capsule(p, vec3(-.04, 1.24, 0), vec3(0, .98, 0), .15), .12);
  d = min(d, min(capsule(p, vec3(-.21, 1.34, 0), vec3(-.31, 1.05, .02), .05), capsule(p, vec3(-.31, 1.05, .02), vec3(-.27, .74, -.06), .04)));
  vec3 c = mix(vec3(.34, 1.05, 0), vec3(.42, 1.3, -.22), pres), m = mix(vec3(.33, .77, -.08), vec3(.34, 1.42, -.52), pres);
  d = min(d, min(capsule(p, vec3(.22, 1.29, 0), c, .05), capsule(p, c, m, .04)));
  d = min(d, min(capsule(p, vec3(-.09, .95, 0), vec3(-.13, .48, .02), .08), capsule(p, vec3(-.13, .48, .02), vec3(-.15, 0, 0), .06)));
  return min(d, min(capsule(p, vec3(.08, .95, 0), vec3(.15, .5, -.05), .08), capsule(p, vec3(.15, .5, -.05), vec3(.22, 0, .05), .06)));
}
vec2 machine(vec3 p) { // machine à écrire
  vec2 d = vec2(min(boite(p - vec3(0, .1, 0), vec3(.42, .1, .34), .04), boite(p - vec3(0, .25, .14), vec3(.38, .13, .17), .05)), 3.);
  vec3 q = p - vec3(0, .2, -.17); q.yz *= rot(-.42); // clavier : quatre rangs de touches
  vec2 g = vec2(clamp(round(q.x / .085), -4., 4.), clamp(round(q.z / .085), -1., 1.));
  d = pose(d, vec2(cyl(q - vec3(g.x * .085, .035, g.y * .085), .03, .022) - .004, 6.));
  vec3 r = p - vec3(.05, .42, .2);
  d = pose(d, vec2(cyl(r.yxz, .07, .46), 3.));
  d = pose(d, vec2(cyl(vec3(r.y, abs(r.x) - .5, r.z), .085, .03), 6.));
  vec3 f = p - vec3(.0, .66, .25); f.yz *= rot(.16);
  return pose(d, vec2(boite(f, vec3(.25, .28, .006), .002), 4.));
}
vec2 objet(vec3 p, float i) {
  if (i < .5) { // spray de soin
    vec2 d = vec2(cyl(p - vec3(0, .3, 0), .15, .28) - .015, abs(p.y - .3) < .12 ? (min(abs(p.x), abs(p.y - .3)) < .03 && max(abs(p.x), abs(p.y - .3)) < .09 ? 4. : 5.) : 4.);
    return pose(d, vec2(min(cyl(p - vec3(0, .64, 0), .085, .05), cyl(p - vec3(0, .72, 0), .04, .05)), 6.));
  }
  if (i < 1.5) { // plante en pot
    float r = .15 + .07 * sat(p.y / .26);
    vec2 d = vec2(max(length(p.xz) - r, abs(p.y - .13) - .13) * .8, 5.);
    d = pose(d, vec2(cyl(p - vec3(0, .26, 0), .235, .03), 5.));
    d = pose(d, vec2(capsule(p, vec3(0, .2, 0), vec3(0, .55, 0), .02), 9.));
    for (float k = 0.; k < 7.; k++) {
      vec3 q = p - vec3(0, .33 + .055 * k, 0); q.xz *= rot(k * 2.4); q.xy *= rot(-.55 - .06 * k);
      d = pose(d, vec2(ellipsoide(q - vec3(.17, 0, 0), vec3(.17, .02, .075)) * .7, 9.));
    }
    return d;
  }
  // Boîte de cartouches, quatre cartouches debout devant.
  vec2 d = vec2(boite(p - vec3(0, .2, .1), vec3(.27, .2, .12), .015), abs(p.y - .2) < .08 && p.z < 0. ? 4. : 6.);
  float x = clamp(round(p.x / .135 - .5), -2., 1.) + .5;
  vec3 q = p - vec3(x * .135, 0, -.16);
  d = pose(d, vec2(cyl(q - vec3(0, .06, 0), .055, .055), 6.));
  return pose(d, vec2(cyl(q - vec3(0, .2, 0), .05, .09) - .005, 5.));
}
vec2 map(vec3 p) {
  vec2 g = abs(fract(p.xy / .3) - .5) * .3, c = floor(p.xy / .3);
  float tombe = step(.93, h21(c + 5.)); // carreaux manquants
  float mur = FOND - p.z + .02 * smoothstep(.13, .15, max(g.x, g.y)) + .05 * tombe;
  vec2 o = p.xy - vec2(PX, 1.25);
  mur = max(mur, -max(boite2(o, vec2(.8, 1.42)), p.z - 60.));
  mur = max(mur, p.z - FOND - .3);
  vec2 d = vec2(mur * .9, 1.);
  d = pose(d, vec2(max(abs(boite2(o, vec2(.86, 1.48))) - .06, abs(p.z - FOND) - .07), 6.));
  d = pose(d, vec2(p.y, p.z > FOND ? 7. : 0.));
  if (p.z > FOND) d = pose(d, vec2(min(1.25 - abs(o.x), 3.1 - p.y), 7.)); // couloir
  // Table
  float ta = boite(p - vec3(0, .84, -.1), vec3(2.75, .06, .78), .02);
  vec3 q = vec3(abs(p.x) - 2.5, p.y - .4, abs(p.z + .1) - .62);
  d = pose(d, vec2(min(ta, boite(q, vec3(.07, .42, .07), .01)), 2.));
  vec3 t = p - vec3(-1.47, .9, .02); t.xz *= rot(.18);
  float b = boite(t - vec3(0, .45, 0), vec3(.62, .55, .45), 0.);
  d = pose(d, b > .3 ? vec2(b, 3.) : machine(t));
  float s = p.x < .55 ? 0. : p.x < 1.97 ? 1. : 2.; // la place du milieu reste libre, devant la porte
  vec3 k = p - vec3(s < .5 ? -.52 : s < 1.5 ? 1.66 : 2.3, .9, -.2); k.xz *= rot(.25 * (s - 1.));
  b = boite(k - vec3(0, .45, 0), vec3(.36, .5, .32), 0.);
  d = pose(d, b > .25 ? vec2(b, 6.) : objet(k, mod(s + phase(), 3.)));
  // Lampe suspendue
  vec3 l = p - vec3(LX, 2.72, -.2);
  float ab = max(abs(length(l.xz) - .1 - .42 * sat((.16 - l.y) / .3)) - .02, abs(l.y - .01) - .15) * .6;
  d = pose(d, vec2(min(ab, cyl(l - vec3(0, 1.2, 0), .018, 1.05)), 11.));
  d = pose(d, vec2(length(l + vec3(0, .05, 0)) - .1, 10.));
  if (phase() > .5 && p.z > .8) {
    float pr = phase() - 1.;
    vec3 z = p - mix(vec3(PX + .1, 0, 4.1), vec3(PX - .02, 0, 1.75), pr);
    z /= 1.12;
    float e = boite(z - vec3(0, .9, -.2), vec3(.5, .95, .5), 0.);
    d = pose(d, e > .3 ? vec2(e, 8.) : vec2(rodeur(z, pr) * .9, 8.));
  }
  return d;
}
vec2 rendu(vec2 p) {
  vec2 px = (p * R.y + R) * .5;
  vec3 ro = vec3(-.35, 1.95, -6.6), ta = vec3(0, 1.42, 0);
  const vec2 C = vec2(.98, 0.); const float F = 4.35;
  vec3 rd = regard(ro, ta) * normalize(vec3(p - C, F));
  vec2 h = marche(ro, rd, 18.);
  float I = courant(), S = secours();
  vec2 c = vec2(0.);
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x);
    float ao = creux(x, n), m = h.y;
    vec3 a = vec3(LX, 2.6, -.25) - x; float r2 = dot(a, a); vec3 A = a / sqrt(r2);
    float k = max(dot(n, A), 0.) * ombre(x + n * .02, A, sqrt(r2) - .3, 10.) * I;
    float cone = smoothstep(.25, .75, A.y);              // l'abat-jour coupe la lumière vers le haut
    float la = k * cone * 4.4 / (1. + r2 * .5);
    float ap = .34 * max(dot(n, normalize(vec3(-.4, .35, -.85))), 0.) * (.25 + .75 * I); // débouchage de face
    vec3 r = vec3(PX, 1.7, FOND + .2) - x; float q2 = dot(r, r);
    float se = S * (max(dot(n, normalize(r)), 0.) + .06) / (.5 + q2 * .55); // rouge du couloir
    float sp = pow(max(dot(reflect(rd, n), A), 0.), 16.) * I;
    float l = (.02 + ap + la) * ao, rg = sat(se * 2.4 - l * 1.4);
    if (m < .5) l = l * .6 * (.75 + .35 * mod(floor(x.x / .6) + floor(x.z / .6), 2.)) + se * .7;
    else if (m < 1.5) l = l * (.55 + .3 * h21(floor(x.xy / .3))) * (x.y < 1.5 ? 1. : .72) + se * .55;
    else if (m < 2.5) l = l * (.62 + .2 * step(.3, fract(x.z * 4.3 + .1 * sin(x.x * 3.)))) + se * .5;
    else if (m < 3.5) l = l * .62 + .55 * sp + se * .45 + .05 * pow(1. + dot(rd, n), 2.);
    else if (m < 4.5) { l = l * 1.5 + .1 * I + se * .3; rg = 0.; }
    else if (m < 5.5) { l = .2 + l * .95 + .5 * sp; rg = 1.; }
    else if (m < 6.5) { l = l * 1.15 + .5 * sp + se * .5; }
    else if (m < 7.5) { // couloir : la lumière rouge vient du fond
      float z = (x.z - FOND) / 9.;
      l = S * (.34 + .5 * z + .25 * step(.92, fract(x.z * .8))) * (abs(n.y) > .5 ? 1. : .72); rg = 1.;
    }
    else if (m < 8.5) { float bord = pow(sat(1. + dot(rd, n)), 2.5); l = .42 * bord * S + .08 * la * ao; rg = 1.; }
    else if (m < 9.5) { l = l * 1.25 + .06 * I; rg *= .4; }
    else if (m < 10.5) { l = .12 + I; rg = 0.; }
    else { l = .12 + .5 * max(dot(n, normalize(vec3(-.5, .4, -.8))), 0.) * (.3 + .7 * I); rg = 0.; }
    c = vec2(l, rg);
  } else c = vec2(.85 * S, 1.);
  // Halo poussiéreux sous l'abat-jour
  vec3 o = ro + rd * ((-.2 - ro.z) / rd.z) - vec3(LX, 2.65, 0);
  float ha = smoothstep(.42 - o.y * .62, .1 - o.y * .3, abs(o.x)) * step(o.y, 0.) * smoothstep(-1.7, -.1, o.y) * I;
  c.x += .13 * ha; c.y *= 1. - .6 * ha;
  c.x *= mix(.05, 1., smoothstep(-1.15, -.1, p.x));
  return c;
}
