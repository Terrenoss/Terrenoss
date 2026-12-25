// Pied de page : le feu de camp de Dark Souls, l'épée vrillée plantée dans la cendre.
float flamme(vec3 p) {
  float y = p.y / 1.6;
  if (y < 0. || y > 1.) return 0.;
  vec3 q = vec3(p.x * 2.6, p.y * 2.1 - u * 8., p.z * 2.6) + 32.;
  float n = fbm(q, vec3(64, 8, 64));
  float r = length(p.xz + (n - .5) * .5 * y) ;
  float w = .8 * pow(1. - y, .85) * (.35 + n * 1.15);
  return smoothstep(w, w * .35, r) * smoothstep(0., .08, y);
}
float epee(vec3 p) { // une arme abandonnée, plantée dans la cendre
  float l = boite(p - vec3(0, .55, 0), vec3(.05, .6, .018), .005);
  l = min(l, boite(p - vec3(0, 1.12, 0), vec3(.2, .03, .035), .01));
  return min(l, min(cyl(p - vec3(0, 1.28, 0), .028, .14), length(p - vec3(0, 1.45, 0)) - .05));
}
float ruines(vec3 p) {
  p.z -= 5.2; p.x += .6;
  float c = 2.9, x = p.x - c * clamp(round(p.x / c), -3., 3.), i = clamp(round(p.x / c), -3., 3.);
  float b = max(max(abs(ogive(vec2(x, p.y), 1.02, 1.7)) - .15, abs(p.z) - .25), p.y - 1.5 - 2. * h11(i + 4.) - .5 * bruit(vec3(p.x * 2.5 + 50., 1., 1.), vec3(256.)));
  float xp = p.x - c * (floor(p.x / c) + .5), h = 1.5 + 1.7 * h11(floor(p.x / c) + 8.);
  float f = max(max(abs(xp), abs(p.z)) - .3, p.y - h - .3 * bruit(p * 3. + 50., vec3(256.)));
  return min(b, f) - .02 * bruit(p * 5. + 50., vec3(256.));
}
vec2 map(vec3 p) {
  float tas = .3 * exp(-dot(p.xz, p.xz) * 1.3) + .05 * bruit(p * vec3(7., 0., 7.) + 40., vec3(256.));
  tas += .22 * bruit(vec3(p.x * .7 + 50., 3., p.z * .7 + 50.), vec3(256.)) * smoothstep(1., 3., length(p.xz));
  vec2 d = vec2((p.y - tas) * .7, 0.);
  if (p.z > 3.) d = pose(d, vec2(ruines(p) * .75, 4.));
  for (float i = 0.; i < 8.; i++) {
    vec3 w = p - vec3((i - 3.5) * 1.5 + (h11(i) - .5) * .8 + (i > 3.5 ? .6 : -.6), .08, 1.2 + 2.2 * h11(i + 3.));
    float b = length(w - vec3(0, .7, 0)) - 1.;
    if (b > .2) { d = pose(d, vec2(b, 5.)); continue; }
    w.xy *= rot((h11(i + 6.) - .5) * .7); w.xz *= rot(h11(i + 2.) * 2. - 1.);
    d = pose(d, vec2(epee(w) * .8, 5.));
  }
  vec3 q = p; q.xy *= rot(-.09);
  float a = q.y * 5.2;
  vec3 v = q; v.xz *= rot(a);
  float l = boite(v - vec3(0, 1., 0), vec3(.075, .95, .028), .01) * .6;
  vec3 s = q - vec3(0, 0, 0); s.xz -= .085 * vec2(cos(q.y * 9.), sin(q.y * 9.));
  l = min(l, max(length(s.xz) - .032, abs(q.y - 1.) - .9) * .6);
  d = pose(d, vec2(l, 1.));
  d = pose(d, vec2(boite(q - vec3(0, 1.98, 0), vec3(.36, .05, .06), .02), 2.));
  d = pose(d, vec2(min(cyl(q - vec3(0, 2.2, 0), .045, .2), length(q - vec3(0, 2.44, 0)) - .085), 2.));
  for (float i = 0.; i < 9.; i++) {
    float b = i * .7 + h11(i), r = .45 + .5 * h11(i + 4.);
    vec3 c = vec3(cos(b) * r, .13, sin(b) * r);
    d = pose(d, vec2(capsule(p, c, c + vec3(cos(b * 2.3) * .24, .05, sin(b * 2.3) * .24), .035), 3.));
  }
  return d;
}
vec2 rendu(vec2 p) {
  vec2 px = (p * R.y + R) * .5;
  vec3 ro = vec3(0, 1.45, -6.6), ta = vec3(0, 1.16, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p, 4.6));
  vec2 h = marche(ro, rd, 24.);
  float vac = .82 + .18 * sin(u * TAU * 3.) * sin(u * TAU * 5. + 1.);
  vec2 c = vec2(0.);
  if (h.x < 0.) { // la grande lune, ses mers, les étoiles
    vec2 q = p - vec2(1.12, .34); float r = length(q);
    float mer = fbm(vec3(q * 3.2 + 40., 2.), vec3(256.));
    c.x = r < .5 ? .36 + .5 * smoothstep(.62, .3, mer) + .2 * smoothstep(.44, .5, r) : .34 * exp(-(r - .5) * 3.2);
    vec2 s = floor(px); float e = h21(s);
    if (r > .56 && e > .9965) c.x = .5 + .5 * sin(u * TAU * (1. + floor(h21(s + 9.) * 2.)) + e * 9e3);
  }
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x), b = vec3(0, .75, -.25) - x;
    float ao = creux(x, n), r2 = dot(b, b);
    float br = (max(dot(n, normalize(b)), 0.) + .12) / (.35 + r2 * .55) * vac;
    float k = max(dot(n, normalize(vec3(-.6, .6, -.6))), 0.);
    if (h.y < .5) c = vec2((br * .62 + .2 * k) * ao, smoothstep(.75, 1.7, length(x.xz)) * smoothstep(3.6, 2., length(x.xz)));
    else if (h.y > 3.5) {
      float lu = max(dot(n, normalize(vec3(.75, .45, .3))), 0.), cl = pow(sat(1. + dot(rd, n)), 2.);
      c = vec2((.03 + .3 * k + .35 * lu + .3 * cl + br * 1.1) * ao * (h.y > 4.5 ? 1.5 : .8 + .3 * h21(moellons(x.xy, vec2(.6, .32)).yz)), sat(br * 3. - k * .6));
    }
    else c = vec2(br * .5 + (h.y > 2.5 ? .25 : .1 + .4 * k), h.y > 2.5 ? .2 : 0.);
  }
  float dens = 0., t = 5.6, tm = h.x > 0. ? h.x : 9.;
  for (int i = 0; i < 40; i++) { t += .05; if (t > tm) break; dens += flamme(ro + rd * t) * .05; }
  if (dens > .02) {
    float f = sat(dens * 2.1);
    c = vec2(max(c.x, .36 + f * .72), smoothstep(.62, .22, f));
  }
  float e = etincelles(px, 26, vec2(R.x * .5 - 46., R.x * .5 + 46.), R.y * 1.1, 11.);
  if (e > .05 && px.y > 34.) c = vec2(.68, 1.);
  return c;
}
