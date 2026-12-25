// Sept petits jeux Unity dans des niches de pierre. N niches par rangée, D : premier jeu (scenes.json).
vec2 jeu(vec3 p, float i) {
  float t = u * TAU;
  vec2 d = vec2(1e3, 1.);
  if (i < .5) { // Super Meat Boy : la scie et le cube qui saute
    vec3 q = p - vec3(.12, .42, 0); q.xy *= rot(t * 2.);
    float a = atan(q.y, q.x), r = length(q.xy);
    d = vec2(max(r - .37 - .06 * abs(fract(a / TAU * 12.) - .5) * 2., abs(q.z) - .035) * .7, 2.);
    d = pose(d, vec2(length(q.xy) < .1 ? length(vec2(length(q.xy), q.z)) - .08 : 1., 1.));
    float s = fract(u * 2.), x = mix(-.6, .75, s);
    if (u > .5) x = -x + .15;
    vec3 m = p - vec3(x, .13 + 3.6 * s * (1. - s), 0);
    d = pose(d, vec2(boite(m, vec3(.13), .02), 3.));
  } else if (i < 1.5) { // World of Goo : la structure qui oscille
    p.xy *= rot(.09 * sin(t) * p.y);
    vec3 n[6] = vec3[6](vec3(-.45, .1, 0), vec3(0, .1, 0), vec3(.45, .1, 0), vec3(-.22, .5, 0), vec3(.22, .5, 0), vec3(0, .9, 0));
    ivec2 e[9] = ivec2[9](ivec2(0, 1), ivec2(1, 2), ivec2(0, 3), ivec2(1, 3), ivec2(1, 4), ivec2(2, 4), ivec2(3, 4), ivec2(3, 5), ivec2(4, 5));
    for (int k = 0; k < 9; k++) d = pose(d, vec2(capsule(p, n[e[k].x], n[e[k].y], .022), 1.));
    for (int k = 0; k < 6; k++) d = pose(d, vec2(length(p - n[k]) - .115, 4.));
    vec3 s = vec3(abs(p.x), p.y - .93, p.z + .1);
    d = pose(d, vec2(length(s - vec3(.05, 0, 0)) - .035, 2.));
  } else if (i < 2.5) { // Zelda-like : l'épée dans son socle
    d = vec2(min(boite(p - vec3(0, .1, 0), vec3(.36, .1, .3), .02), boite(p - vec3(0, .22, 0), vec3(.24, .06, .2), .02)), 1.);
    vec3 q = p - vec3(0, .04 * sin(t), 0); q.xz *= rot(t);
    d = pose(d, vec2(boite(q - vec3(0, .6, 0), vec3(.065, .42, .02), .01), 2.));
    d = pose(d, vec2(min(boite(q - vec3(0, 1.03, 0), vec3(.21, .04, .05), .02), min(cyl(q - vec3(0, 1.17, 0), .035, .13), length(q - vec3(0, 1.32, 0)) - .06)), 3.));
  } else if (i < 3.5) { // Factorio-like : le tapis roulant
    d = vec2(boite(p - vec3(0, .2, 0), vec3(.74, .08, .26), .07), 5.);
    d = pose(d, vec2(boite(p - vec3(0, .07, 0), vec3(.6, .07, .2), .01), 1.));
    for (float k = 0.; k < 3.; k++) {
      float x = fract(u + k / 3.);
      d = pose(d, vec2(boite(p - vec3(mix(-.72, .72, x), .38 - .4 * step(.985, x), 0), vec3(.1) * smoothstep(0., .06, x) * smoothstep(1., .94, x) + .001, .015), k == 1. ? 3. : 2.));
    }
    vec3 g = p - vec3(.5, .82, .3); g.xy *= rot(t / 4.);
    float a = atan(g.y, g.x);
    d = pose(d, vec2(max(max(length(g.xy) - .23 - .05 * step(.5, fract(a / TAU * 8.)), .09 - length(g.xy)), abs(g.z) - .05) * .6, 1.));
  } else if (i < 4.5) { // ShroomWitch Garden : les champignons qui poussent
    for (float k = 0.; k < 4.; k++) {
      float s = (.55 + .5 * h11(k + 2.)) * (.62 + .38 * sin(t + k * 1.6));
      vec3 q = (p - vec3(-.5 + k * .34, 0, .25 * sin(k * 2.4))) / s;
      d = pose(d, vec2(cyl(q - vec3(0, .3, 0), .08, .3) * s * .8, 2.));
      vec3 c = q - vec3(0, .58, 0);
      d = pose(d, vec2(max(ellipsoide(c, vec3(.34, .27, .34)), -c.y) * s * .8, 3.));
    }
  } else if (i < 5.5) { // Tower Defense : la tour qui tire
    d = vec2(min(boite(p - vec3(0, .38, 0), vec3(.2, .38, .2), .02), boite(p - vec3(0, .82, 0), vec3(.27, .07, .27), .02)), 1.);
    vec3 q = p; q.xz = abs(q.xz) - .2;
    d = pose(d, vec2(boite(q - vec3(0, .94, 0), vec3(.07, .07, .07), .01), 1.));
    for (float k = 0.; k < 4.; k++) {
      float a = t + k * TAU / 4.;
      d = pose(d, vec2(length(p - vec3(cos(a) * .66, .1, sin(a) * .66)) - .1, 3.));
    }
    float f = fract(u * 4.), a = TAU * .0 - .8;
    d = pose(d, vec2(length(p - mix(vec3(0, 1.05, 0), vec3(cos(a) * .66, .1, sin(a) * .66), f)) - .045, 2.));
  } else { // ToyBox : la voiture qui tourne sur son circuit
    d = vec2(max(abs(length(p.xz) - .56) - .17, abs(p.y - .05) - .05), length(p.xz) > .54 && length(p.xz) < .58 && fract(atan(p.z, p.x) / TAU * 12.) > .5 ? 2. : 5.);
    vec3 q = p; q.xz *= rot(-t); q -= vec3(.56, .1, 0);
    d = pose(d, vec2(min(boite(q - vec3(0, .12, 0), vec3(.115, .06, .23), .03), boite(q - vec3(0, .2, .1), vec3(.03, .05, .1), .02)), 3.));
    d = pose(d, vec2(boite(q - vec3(0, .21, -.05), vec3(.09, .06, .1), .03), 2.));
    vec3 r = vec3(abs(q.x) - .13, q.y - .07, abs(q.z) - .14);
    d = pose(d, vec2(cyl(r.yxz, .07, .03), 1.));
    d = pose(d, vec2(capsule(p, vec3(0, 0, 0), vec3(0, .95, 0), .025), 2.));
    vec3 f = p - vec3(.22, .8 + .03 * sin(p.x * 9. - t * 2.), 0);
    d = pose(d, vec2(boite(f, vec3(.2, .14, .02), .005), mod(floor((f.x + 1.) * 12.) + floor((f.y + 1.) * 12.), 2.) < .5 ? 2. : 0.));
  }
  return d;
}
const float E = 2.05;
vec2 map(vec3 p) {
  float m = (N - 1.) * .5, i = clamp(round(p.x / E + m), 0., N - 1.);
  vec3 q = p - vec3((i - m) * E, 0, 0);
  vec3 mo = moellons(p.xy + 7., vec2(.62, .31));
  float baie = max(ogive(q.xy, .84, .78), -q.y - .02);
  float mur = max(-.62 - p.z - .035 * smoothstep(0., .04, mo.x) - .05 * h21(mo.yz), -max(baie, p.z - .85));
  mur = max(mur, p.z - 1.2);
  mur = min(mur, 1.05 - p.z);
  float arc = max(max(abs(baie - .07) - .065, abs(p.z + .66) - .1), -q.y - .02);
  vec2 d = pose(vec2(mur, 6.), vec2(arc, 7.));
  d = pose(d, vec2(boite(q - vec3(0, -.12, -.55), vec3(1.03, .1, .3), .02), 7.));
  q.xz *= rot(.3 * sin(u * TAU + i));
  d = pose(d, vec2(cyl(q + vec3(0, .02, 0), .78, .05), 0.));
  vec2 v = jeu(q * 1.08 - vec3(0, .04, 0), i + D); v.x /= 1.08;
  return pose(d, v);
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(0, 1.55, -11.), ta = vec3(0, .74, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p, R.x / R.y * 10.4 / (N * E * .5)));
  vec2 h = marche(ro, rd, 16.);
  if (h.x < 0.) return vec2(0.);
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.4, .6, -.95));
  float k = max(dot(n, L), 0.) * ombre(x + n * .01, L, 3., 12.), ao = creux(x, n);
  float sp = pow(max(dot(reflect(rd, n), L), 0.), 20.);
  float m = h.y, l = .1 * ao + .75 * k * ao;
  float i = clamp(round(x.x / E + (N - 1.) * .5), 0., N - 1.);
  vec3 b = vec3((i - (N - 1.) * .5) * E, 1.35, -.1) - x; // veilleuse en haut de chaque niche
  float ve = (max(dot(n, normalize(b)), 0.) + .15) / (.5 + 1.6 * dot(b, b)) * vacille(i * 3.);
  if (m > 5.5) return vec2((m > 6.5 ? 1.1 : .62 + .4 * h21(moellons(x.xy + 7., vec2(.62, .31)).yz)) * (.05 + .34 * k + .5 * ve * step(-.6, x.z)) * ao, 0.);
  if (m < .5) return vec2(l * .5, 0.);
  if (m < 1.5) return vec2(l * .85 + .06, 0.);
  if (m < 2.5) return vec2(l * 1.25 + .14, 0.);
  if (m < 3.5) return vec2(.24 + l, 1.);
  if (m < 4.5) return vec2(.3 + .5 * k + .9 * sp, 0.);
  return vec2(l * (.5 + .4 * step(.5, fract((x.x + 40.) * 4. - u * 4.))), 0.);
}
