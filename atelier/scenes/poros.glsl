// PoroTalk : cinq coéquipiers dans le même salon vocal. Chacun parle à son tour.
float parle(float i) { float t = fract(u - i / 5.) * 5.; return smoothstep(0., .15, t) * smoothstep(1.1, .9, t); }
float saut(float i) { return parle(i) * abs(sin(u * TAU * 10.)) * .2; }
vec2 poro(vec3 p, float i) {
  float k = saut(i), v = parle(i);
  p.xz *= rot(-.22 * (i - 2.) * .5 + .12 * sin(u * TAU + i * 2.));
  p.y -= k;
  float ec = 1. + .06 * sin(u * TAU * 2. + i) - v * .1 * cos(u * TAU * 20.);
  vec3 q = p - vec3(0, .47, 0); q.y /= ec;
  float d = ellipsoide(q, vec3(.52, .45, .47));
  if (d < .2) d -= .02 * bruit(q * 9. + i * 9., vec3(512.)) + .03 * bruit(q * vec3(30., 13., 30.) + i, vec3(512.));
  vec2 r = vec2(d * .75, 1.);
  vec3 s = vec3(abs(p.x), p.yz);
  float c = min(capsule(s, vec3(.27, .82 * ec, 0), vec3(.45, .97 * ec, -.02), .075), capsule(s, vec3(.45, .97 * ec, -.02), vec3(.43, 1.14 * ec, -.05), .05));
  r = pose(r, vec2(c, 2.));
  r = pose(r, vec2(length(s - vec3(.19, .56 * ec, -.46)) - .075, 3.));
  r = pose(r, vec2(length(s - vec3(.165, .59 * ec, -.535)) - .02, 5.));
  r = pose(r, vec2(ellipsoide(p - vec3(0, .33 - .03 * v, -.5), vec3(.1, .05 + .09 * v, .06)), 4.));
  r = pose(r, vec2(ellipsoide(s - vec3(.2, .03, -.18), vec3(.12, .07, .17)), 2.));
  return r;
}
vec2 map(vec3 p) {
  float neige = .07 * bruit(vec3(p.x * 1.4, 0., p.z * 1.4) + 60., vec3(256.));
  vec2 d = vec2((p.y + .05 - neige) * .85, 0.);
  vec3 mo = moellons(p.xy, vec2(.7, .34));
  float par = boite(p - vec3(0, .45, 1.9), vec3(60., .45, .2), .02) - .03 * smoothstep(0., .05, mo.x);
  d = pose(d, vec2(par * .85, 6.));
  d = pose(d, vec2((boite(p - vec3(0, .95, 1.9), vec3(60., .06, .27), .06) - .05 * bruit(p * 3. + 60., vec3(256.))) * .8, 0.));
  float xp = p.x - 3.1 * round(p.x / 3.1);
  float pil = boite(vec3(xp, p.y - .95, p.z - 1.85), vec3(.26, .95, .28), .03);
  d = pose(d, vec2(min(pil, boite(vec3(xp, p.y - 1.86, p.z - 1.85), vec3(.34, .07, .36), .03)), 6.));
  d = pose(d, vec2(max(length(vec3(xp, p.y - 1.9, p.z - 1.85) / vec3(.32, .17, .32)) - 1., 1.9 - p.y) * .16, 0.));
  float j = clamp(round(p.x / 1.32) + 2., 0., 4.);
  for (float k = -1.; k <= 1.; k++) {
    float i = j + k;
    if (i < 0. || i > 4.) continue;
    vec3 q = p - vec3((i - 2.) * 1.32, 0, .12 * mod(i, 2.));
    d = pose(d, length(q - vec3(0, .6, 0)) > 1.1 ? vec2(length(q - vec3(0, .6, 0)) - .95, 1.) : poro(q, i));
  }
  return d;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(.5, 1.45, -8.4), ta = vec3(0, .66, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(.95, 0.), 5.1));
  vec2 h = marche(ro, rd, 24.);
  vec2 c = vec2(0.);
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.5, .75, -.55));
    float k = max(dot(n, L), 0.) * ombre(x + n * .02, L, 5., 10.), ao = creux(x, n);
    if (h.y < .5) c = vec2((.1 + .4 * k) * ao, 0.);
    else if (h.y > 5.5) c = vec2((.05 + .3 * k) * ao * (.7 + .4 * h21(moellons(x.xy, vec2(.7, .34)).yz)), 0.);
    else if (h.y < 1.5) c = vec2(.44 * ao + .74 * k * ao + .16 * pow(1. + dot(rd, n), 2.), 0.);
    else if (h.y < 2.5) c = vec2(.12 + .5 * k, 0.);
    else if (h.y < 3.5) c = vec2(0.);
    else if (h.y < 4.5) c = vec2(.7, 1.);
    else c = vec2(1., 0.);
  }
  c.x *= mix(.07, 1., smoothstep(-2.7, .1, p.x - max(p.y, -.5) * .5));
  // Neige qui tombe, sur trois profondeurs.
  vec2 px = floor((p * R.y + R) * .5);
  for (float i = 0.; i < 70.; i++) {
    float v = 1. + floor(h11(i) * 2.);
    vec2 f = vec2(R.x * (.3 + .7 * h11(i + 5.)) + 7. * sin(u * TAU + i), R.y * (1.04 - 1.08 * fract(u * v + h11(i + 9.))));
    if (all(lessThan(abs(px - floor(f)), vec2(.5))) && (h.x < 0. || h11(i + 2.) > .6)) c = vec2(.7 + .3 * h11(i + 1.), 0.);
  }
  // Ondes de la voix, de part et d'autre de celui qui parle.
  for (float i = 0.; i < 5.; i++) {
    float v = parle(i);
    if (v < .1) continue;
    vec3 w = transpose(regard(ro, ta)) * (vec3((i - 2.) * 1.32, .62, -.2) - ro);
    vec2 q = p - w.xy / w.z * 5.1 - vec2(.95, 0.);
    float r = length(q), a = abs(atan(q.y, abs(q.x)));
    for (float m = 0.; m < 2.; m++)
      if (abs(r - .44 - m * .12 - .02 * sin(u * TAU * 10.)) < .018 && a < .42 && fract(u * 25. - m * .3) < .75) c = vec2(.7, 1.);
  }
  return c;
}
