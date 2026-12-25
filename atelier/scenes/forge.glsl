// WidgetForge : un widget rougi sur l'enclume, le marteau tombe deux fois par boucle.
float coup() { return fract(u * 2.); }
float angle() { float t = coup(); return t < .22 ? mix(.78, 0., pow(t / .22, 2.6)) : mix(0., .78, smoothstep(.3, .85, t)); }
const vec3 O = vec3(1.55, 0, 0);
const vec3 FOYER = vec3(3.75, .95, 2.35);
vec2 map(vec3 p) {
  vec3 mo = moellons(p.xy, vec2(.95, .48));
  float mur = 2. - p.z - .05 * smoothstep(0., .05, mo.x) - .06 * h21(mo.yz);
  vec2 b = p.xy - vec2(FOYER.x, .5);
  mur = max(mur, -max(max(ogive(b, .78, .75), -b.y), p.z - 2.9));
  float arc = max(max(abs(ogive(b, .88, .75)) - .1, -b.y), abs(p.z - 1.93) - .12);
  float rebord = boite(p - vec3(FOYER.x, .4, 1.8), vec3(1.2, .1, .3), .02);
  vec2 g = abs(fract(p.xz / 1.1 + .5) - .5) * 1.1;
  vec2 d = pose(vec2(p.y + .02 * smoothstep(.05, 0., min(g.x, g.y)), 0.), vec2(min(mur, min(arc, rebord)) * .85, 6.));
  d = pose(d, vec2(length(p - vec3(FOYER.x, .25, 2.45)) - .5 - .06 * bruit(p * 9., vec3(512.)), 7.)); // braises
  vec3 q = p - O;
  float en = boite(q - vec3(0, 1.02, 0), vec3(.8, .19, .36), .03);
  vec3 c = q - vec3(-.8, 1.08, 0);
  float w = sat(-c.x / .85);
  en = min(en, max(length(c.yz * vec2(1.25, 1.)) - .3 * (1. - w * .93), max(-c.x - .85, c.x)) * .7);
  float t = abs(q.y - .55) / .3;
  en = min(en, boite(q - vec3(.05, .55, 0), vec3(.3 + .16 * t * t, .32, .2 + .1 * t * t), .02) * .8);
  en = min(en, boite(q - vec3(.05, .13, 0), vec3(.62, .13, .4), .03));
  d = pose(d, vec2(en, 1.));
  d = pose(d, vec2(boite(q - vec3(.08, 1.25, 0), vec3(.27, .045, .27), .03), 3.));
  vec3 m = q - vec3(1.75, 1.42, 0);
  m.xy *= rot(angle());
  d = pose(d, vec2(capsule(m, vec3(0, 0, 0), vec3(-1.75, .12, 0), .05), 2.));
  d = pose(d, vec2(boite(m - vec3(-1.68, .12, 0), vec3(.17, .27, .19), .03), 4.));
  return d;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(-.6, 2.2, -6.9), ta = vec3(1.95, 1.22, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(.8, 0.), 4.3));
  vec2 h = marche(ro, rd, 20.);
  float t = coup(), ec = exp(-max(t - .22, 0.) * 7.) * step(.22, t);
  vec3 W = O + vec3(.08, 1.42, 0);
  vec2 c = vec2(0.);
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.55, .8, -.45));
    float k = max(dot(n, L), 0.) * ombre(x + n * .01, L, 6., 12.), ao = creux(x, n);
    vec3 b = W - x; float r2 = dot(b, b);
    float br = max(dot(n, normalize(b)), 0.) / (1. + r2 * 1.8) * (.55 + 1.5 * ec);
    float sp = pow(max(dot(reflect(rd, n), L), 0.), 16.);
    vec3 fo = FOYER - vec3(0, 0, .5) - x; float f2 = dot(fo, fo);
    float four = (max(dot(n, normalize(fo)), 0.) + .08) / (.35 + f2 * .75) * vacille(2.);
    if (h.y > 6.5) { float b = bruit(x * 7. + vec3(0, 0, 40), vec3(512.)); c = vec2(.4 + .6 * b * vacille(b * 9.), smoothstep(.75, .4, b)); }
    else if (h.y > 5.5) c = vec2((.05 + .32 * k + .4 * br + 1.25 * four) * ao * (.65 + .4 * h21(moellons(x.xy, vec2(.95, .48)).yz)), sat(four * 2.2 - k));
    else if (h.y < .5) c = vec2((.16 * k + .02 + .5 * br + .9 * four) * ao, sat(br * 4. + four * 3. - k));
    else if (h.y > 2.5 && h.y < 3.5) c = vec2(.66 + .34 * ec, 1. - ec * .8);
    else c = vec2(.13 * ao + .22 * max(dot(n, normalize(vec3(.3, .1, -1.))), 0.) + .55 * k * ao + .4 * sp + br * .9 + .8 * four * ao, sat(br * 3. + four - k));
    if (h.y > 2.5 && h.y < 3.5 && n.y > .8) {
      vec2 g = abs(x.xz - O.xz - vec2(.08, 0));
      if (max(g.x, g.y) > .19 && max(g.x, g.y) < .225) c = vec2(1., 0.);
    }
  }
  vec3 wf = transpose(regard(ro, ta)) * (vec3(FOYER.x, .6, 2.3) - ro);
  for (float j = -1.; j < 2.; j++) {
    vec2 f = torche((p - vec2(.8, 0.) - (wf.xy + vec2(j * .36, 0)) / wf.z * 4.3) * wf.z / 4.3 / (.95 - .2 * abs(j)), j * 9. + 30.);
    if (f.x > 0. && (h.x < 0. || h.x > wf.z)) c = f;
  }
  c.x *= mix(.05, 1., smoothstep(-1.7, -.2, p.x));
  // Gerbe d'étincelles : trajectoires balistiques, un pixel chacune.
  if (t > .22) {
    float s = (t - .22) / .78;
    mat3 M = transpose(regard(ro, ta));
    for (float i = 0.; i < 34.; i++) {
      float a = h11(i) * TAU, v = 1.2 + 2.6 * h11(i + 5.), vie = .35 + .65 * h11(i + 9.);
      if (s > vie) continue;
      vec3 x = W + vec3(cos(a) * v * s, (1.6 + 2.2 * h11(i + 2.)) * s - 4.6 * s * s, sin(a) * v * .6 * s);
      if (x.y < .02) continue;
      vec3 w = M * (x - ro);
      vec2 d = abs(floor(p * R.y * .5) - floor((w.xy / w.z * 4.3 + vec2(.8, 0.)) * R.y * .5));
      if (max(d.x, d.y) < .5 + step(.8, h11(i + 1.)) * step(s, .3)) c = s < vie * .4 ? vec2(1., 0.) : vec2(.68, 1.);
    }
  }
  return c;
}
